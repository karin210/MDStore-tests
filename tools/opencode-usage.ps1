<#
.SYNOPSIS
Rolls up the usage of one OpenCode session into the figures of a test's
"Usage and performance details" table.

.DESCRIPTION
OpenCode keeps its sessions in a local SQLite database
(~\.local\share\opencode\opencode.db) and serves them from its local API. The
script reads them through that API with `opencode api get`, so it needs no other
tool:
- /api/session/<session-id> gives the session's details and its own token totals;
- /api/session/<session-id>/message gives its messages, oldest first;
- /api/session?parentID=<session-id> gives the subagent sessions it started.

Every "assistant" message is one model call and carries its usage in `tokens`
{input, output, reasoning, cache {read, write}} and its times in `time`
{created, firstToken, streamed, completed}. Streamed chunks are stored in the
same message, so there are no duplicates to remove. Output does not include
reasoning: OpenCode counts the reasoning tokens separately, and the older
`tokens.total` is input + output + reasoning + cache read + cache write.
Reasoning is not sent back with the next call, so it is not part of the context.
An assistant message that stopped before the provider reported usage has no
`tokens`: it is reported on its own line and not counted as a call.

The script:
1. Reads the session and its subagent sessions, recursively.
2. Follows the API's pagination (200 messages per page) and collects every
   assistant message, plus the user messages of the main session.
3. Calculates the figures as the testing procedure defines them
   (mdstore\docs\testing-procedure.md, "OpenCode").

Context before the skill ran is the first main call's prompt (input + cache read
+ cache write), so both ends of net context growth come from the API's own
counts. When the tester's first message holds the prompt itself instead of its
path, pass -PromptTokensInFirstMessage so the prompt is not counted as starting
context.

Turns after the test ended (for example, asking the agent for its usage) must be
left out: pass the last message of the test with -UntilMessage, or the user
message that starts the next turn. The script lists the user messages with their
IDs and times so you can pick one.

Not calculated here: static skill size (once per prompt version).

The session's own totals (in /api/session/<session-id>, and as `info.tokens` in
`opencode session export`) are updated while the model streams, so they can
include usage from a call that was interrupted, or that was still streaming when
the script ran, before its message was stored. They are printed as a cross-check
only.

The script fails if an assistant message has usage fields it doesn't know,
because that means the API format changed and the figures would be wrong.

.PARAMETER SessionId
The ID of the test's session, as `opencode session list` shows it.

.PARAMETER Since
Optional. Ignore the messages before this time, for sessions where something
else ran before the test started (e.g. '2026-12-01T11:05:00').

.PARAMETER UntilMessage
Optional. The last message that belongs to the test; later messages are ignored.
Pass the user message that starts the next turn to leave that turn out.

.PARAMETER PromptTokensInFirstMessage
Optional. The static skill size, in tokens, to subtract from the first call when
the tester pasted the prompt into the first message. Leave it out (0) when the
first message only gives the prompt's path.

.EXAMPLE
pwsh C:\Users\KARIN\Documents\programming\mdstore-tests\tools\opencode-usage.ps1 `
  -SessionId ses_dcd6e735cffeL23DhMaKxON2nR
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$SessionId,

    [datetime]$Since,

    [string]$UntilMessage,

    [ValidateRange(0, [long]::MaxValue)]
    [long]$PromptTokensInFirstMessage = 0
)

$ErrorActionPreference = 'Stop'

function Invoke-OpencodeApi {
    param([string]$Path)

    $text = & opencode api get $Path
    if ($LASTEXITCODE -ne 0) {
        throw "opencode api get $Path failed (exit code $LASTEXITCODE). Run it by hand to see the error."
    }
    try { return ($text -join "`n" | ConvertFrom-Json -Depth 100) }
    catch { throw "Unexpected response from OpenCode for $Path. Its API format may have changed." }
}

function Convert-EpochMs {
    param($Milliseconds)

    if ($null -eq $Milliseconds) { return $null }
    return [DateTimeOffset]::FromUnixTimeMilliseconds([long]$Milliseconds).LocalDateTime
}

function Get-MessageTime {
    param($Message)

    $time = $Message.time
    if ($null -eq $time) { return $null }
    $value = if ($null -ne $time.completed) { $time.completed }
             elseif ($null -ne $time.streamed) { $time.streamed }
             elseif ($null -ne $time.firstToken) { $time.firstToken }
             else { $time.created }
    return Convert-EpochMs $value
}

function Get-Messages {
    param([string]$Id, [string]$Type)

    $items = [System.Collections.Generic.List[object]]::new()
    $seen = [System.Collections.Generic.HashSet[string]]::new()
    $url = "/api/session/$Id/message?order=asc&limit=200"
    if ($Type) { $url += "&type=$Type" }

    for ($page = 0; $page -lt 100; $page++) {
        $response = Invoke-OpencodeApi $url
        $data = @($response.data)
        $new = 0
        foreach ($item in $data) {
            if ($seen.Add([string]$item.id)) { $items.Add($item); $new++ }
        }
        if ($new -lt 200) { break }
        $next = $response.cursor.next
        if (-not $next) { break }
        $url = "/api/session/$Id/message?limit=200&cursor=$([uri]::EscapeDataString([string]$next))"
        if ($Type) { $url += "&type=$Type" }
    }
    return $items
}

function Get-Subagents {
    param([string]$ParentId)

    $items = @()
    $url = "/api/session?parentID=$ParentId&order=asc&limit=200"
    for ($page = 0; $page -lt 50; $page++) {
        $response = Invoke-OpencodeApi $url
        $data = @($response.data)
        $items += $data
        if ($data.Count -lt 200) { break }
        $next = $response.cursor.next
        if (-not $next) { break }
        $url = "/api/session?parentID=$ParentId&limit=200&cursor=$([uri]::EscapeDataString([string]$next))"
    }
    return $items
}

function ConvertTo-Call {
    param($Message, [string]$SessionId, [string]$Origin)

    $tokens = $Message.tokens
    if ($null -eq $tokens.input -or $null -eq $tokens.output) {
        throw "Message $($Message.id) has an unknown usage format. The API format may have changed."
    }

    $created = Convert-EpochMs $Message.time.created
    if ($null -eq $created) {
        throw "Message $($Message.id) has no creation time. The API format may have changed."
    }

    $model = if ($Message.model) { "$($Message.model.providerID)/$($Message.model.id)" } else { 'unknown' }

    [pscustomobject]@{
        Message    = [string]$Message.id
        Session    = $SessionId
        Origin     = $Origin
        Model      = $model
        Created    = $created
        Completed  = Get-MessageTime $Message
        Input      = [long]$tokens.input
        Output     = [long]$tokens.output
        Reasoning  = [long]($tokens.reasoning ?? 0)
        CacheRead  = [long]($tokens.cache.read ?? 0)
        CacheWrite = [long]($tokens.cache.write ?? 0)
    }
}

# The session itself.
$root = (Invoke-OpencodeApi "/api/session/$SessionId").data
if ($null -eq $root -or -not $root.id) { throw "Session not found: $SessionId" }

# Its subagent sessions, recursively.
$subagents = [System.Collections.Generic.List[object]]::new()
$seen_sessions = [System.Collections.Generic.HashSet[string]]::new()
$seen_sessions.Add([string]$root.id) | Out-Null
$pending = [System.Collections.Generic.Queue[string]]::new()
$pending.Enqueue([string]$root.id)
while ($pending.Count -gt 0) {
    $parent = $pending.Dequeue()
    foreach ($child in @(Get-Subagents -ParentId $parent)) {
        if (-not $seen_sessions.Add([string]$child.id)) { continue }
        $subagents.Add($child)
        $pending.Enqueue([string]$child.id)
    }
}

# The main session's messages, all types: calls, user turns and the cutoff.
$root_messages = @(Get-Messages -Id $root.id)
$calls = [System.Collections.Generic.List[object]]::new()
$ignored_calls = 0
foreach ($message in $root_messages) {
    if ($message.type -ne 'assistant') { continue }
    if ($null -eq $message.tokens) { continue }
    $call = ConvertTo-Call -Message $message -SessionId $root.id -Origin 'main'
    if ($Since -and $call.Created -lt $Since) { $ignored_calls++; continue }
    $calls.Add($call)
}

$subagent_calls = [System.Collections.Generic.List[object]]::new()
$calls_without_usage = 0
$subagent_messages_without_usage = [System.Collections.Generic.List[object]]::new()
foreach ($subagent in $subagents) {
    foreach ($message in @(Get-Messages -Id $subagent.id -Type 'assistant')) {
        if ($null -eq $message.tokens) { $subagent_messages_without_usage.Add($message); continue }
        $call = ConvertTo-Call -Message $message -SessionId $subagent.id -Origin "subagent $($subagent.id)"
        if ($Since -and $call.Created -lt $Since) { $ignored_calls++; continue }
        $calls.Add($call)
    }
}

# Resolve the end of the test, then drop the calls after it.
$cutoff = $null
if ($UntilMessage) {
    $until = $root_messages | Where-Object { $_.id -eq $UntilMessage } | Select-Object -First 1
    if ($null -eq $until) { throw "Message $UntilMessage was not found in session $($root.id)." }
    $cutoff = Get-MessageTime $until
    if ($null -eq $cutoff) { throw "Message $UntilMessage has no time. The API format may have changed." }
    $before = $calls.Count
    $calls = @($calls | Where-Object { $_.Created -le $cutoff })
    $ignored_calls += $before - $calls.Count
}

# Count the assistant messages without usage, inside the test only, on their own.
foreach ($message in $root_messages) {
    if ($message.type -ne 'assistant' -or $null -ne $message.tokens) { continue }
    $created = Convert-EpochMs $message.time.created
    if ($Since -and $created -lt $Since) { continue }
    if ($cutoff -and $created -gt $cutoff) { continue }
    $calls_without_usage++
}
foreach ($message in $subagent_messages_without_usage) {
    $created = Convert-EpochMs $message.time.created
    if ($Since -and $created -lt $Since) { continue }
    if ($cutoff -and $created -gt $cutoff) { continue }
    $calls_without_usage++
}

$main_calls = @($calls | Where-Object { $_.Origin -eq 'main' } | Sort-Object Created)
$all_calls = @($calls | Sort-Object Created)
if ($main_calls.Count -eq 0) { throw "No API calls found in session $($root.id)$(if ($Since) { " after $Since" })." }

$sum = { param($property) [long]($all_calls | Measure-Object -Property $property -Sum).Sum }
$input_tokens = & $sum 'Input'
$output_tokens = & $sum 'Output'
$reasoning_tokens = & $sum 'Reasoning'
$cache_read = & $sum 'CacheRead'
$cache_write = & $sum 'CacheWrite'
$total_tokens = $input_tokens + $output_tokens + $reasoning_tokens + $cache_read + $cache_write

$peak_prompt = ($all_calls | ForEach-Object { $_.Input + $_.CacheRead + $_.CacheWrite } | Measure-Object -Maximum).Maximum

$first_call = $main_calls | Select-Object -First 1
$last_call = $main_calls | Select-Object -Last 1
$start_context = $first_call.Input + $first_call.CacheRead + $first_call.CacheWrite - $PromptTokensInFirstMessage
if ($start_context -lt 0) { throw "-PromptTokensInFirstMessage ($PromptTokensInFirstMessage) is larger than the first call's prompt." }
$end_context = $last_call.Input + $last_call.CacheRead + $last_call.CacheWrite + $last_call.Output

$user_messages = @($root_messages | Where-Object { $_.type -eq 'user' })
$test_messages = @($user_messages | Where-Object {
    $created = Convert-EpochMs $_.time.created
    (-not $Since -or $created -ge $Since) -and (-not $cutoff -or $created -le $cutoff)
})
$start_time = if ($test_messages.Count -gt 0) { Convert-EpochMs $test_messages[0].time.created } else { $first_call.Created }
$end_time = if ($null -ne $last_call.Completed) { $last_call.Completed } else { $last_call.Created }
$duration = $end_time - $start_time

$format = { param($n) '{0:N0}' -f $n }
$duration_text = if ($duration.TotalMinutes -ge 1) {
    '{0:N0} min ({1}m {2:00}s)' -f $duration.TotalMinutes, [math]::Floor($duration.TotalMinutes), $duration.Seconds
} else {
    '{0:N0} s' -f $duration.TotalSeconds
}

Write-Output "Session: $($root.id) ($($root.title))"
Write-Output "Directory: $($root.location.directory)"
if ($subagents.Count -gt 0) {
    Write-Output "Subagent sessions: $($subagents.Count)"
    foreach ($subagent in $subagents) { Write-Output "- $($subagent.id): $($subagent.title)" }
} else {
    Write-Output 'Subagent sessions: none'
}
if ($ignored_calls -gt 0) { Write-Output "Calls ignored by -Since or -UntilMessage: $ignored_calls" }
if ($calls_without_usage -gt 0) { Write-Output "Assistant messages without usage (not counted as calls): $calls_without_usage" }
Write-Output ''

Write-Output 'Summary metrics (static skill size is calculated once per version):'
Write-Output "- Net context growth: $(& $format ($end_context - $start_context))"
Write-Output "- API calls: $($all_calls.Count)"
Write-Output "- Total tokens processed: $(& $format $total_tokens)"
Write-Output "- Run duration: $duration_text"
Write-Output ''

Write-Output '| Metric | Value |'
Write-Output '|---|---|'
Write-Output "| Input tokens | $(& $format $input_tokens) (uncached input) |"
Write-Output "| Output tokens | $(& $format $output_tokens) (excludes reasoning) |"
Write-Output "| Reasoning tokens | $(& $format $reasoning_tokens) (separate from output) |"
Write-Output "| Cache read tokens | $(& $format $cache_read) (cumulative: the context re-read on every call, not the context size) |"
Write-Output "| Cache write tokens | $(& $format $cache_write) |"
Write-Output "| Input + output | $(& $format ($input_tokens + $output_tokens)) |"
Write-Output "| API calls | $($all_calls.Count) ($($main_calls.Count) main, $($all_calls.Count - $main_calls.Count) from subagents) |"
Write-Output "| Peak prompt per call | $(& $format $peak_prompt) (input + cache read + cache write) |"
$start_note = if ($PromptTokensInFirstMessage -gt 0) { "first call's prompt − $(& $format $PromptTokensInFirstMessage) prompt tokens in the first message" } else { "first call's prompt" }
Write-Output "| Context before the skill ran | $(& $format $start_context) ($start_note) |"
Write-Output "| Context at the end of the run | $(& $format $end_context) (last main call's prompt + its output) |"
Write-Output "| Run duration | $duration_text (first user message to the last main call's completion) |"
Write-Output ''

Write-Output 'API calls per model and origin:'
$all_calls | Group-Object Origin, Model | Sort-Object Name | ForEach-Object { "- $($_.Name): $($_.Count)" }

$owned = @($root) + @($subagents)
$owned_input = [long](($owned | ForEach-Object { [long]($_.tokens.input ?? 0) } | Measure-Object -Sum).Sum)
$owned_output = [long](($owned | ForEach-Object { [long]($_.tokens.output ?? 0) } | Measure-Object -Sum).Sum)
$owned_reasoning = [long](($owned | ForEach-Object { [long]($_.tokens.reasoning ?? 0) } | Measure-Object -Sum).Sum)
$owned_cache_read = [long](($owned | ForEach-Object { [long]($_.tokens.cache.read ?? 0) } | Measure-Object -Sum).Sum)
$owned_cache_write = [long](($owned | ForEach-Object { [long]($_.tokens.cache.write ?? 0) } | Measure-Object -Sum).Sum)
if ($ignored_calls -eq 0 -and ($owned_input + $owned_output + $owned_reasoning + $owned_cache_read + $owned_cache_write) -gt 0) {
    Write-Output ''
    Write-Output "Cross-check with the sessions' own totals (updated live, so they can include a call that was interrupted or still streaming):"
    Write-Output "- input $(& $format $owned_input) (calls $(& $format $input_tokens)), output $(& $format $owned_output) (calls $(& $format $output_tokens)), reasoning $(& $format $owned_reasoning) (calls $(& $format $reasoning_tokens)), cache read $(& $format $owned_cache_read) (calls $(& $format $cache_read)), cache write $(& $format $owned_cache_write) (calls $(& $format $cache_write))"
}

Write-Output ''
Write-Output 'User messages (use -UntilMessage to cut off turns after the test):'
foreach ($message in $user_messages) {
    $created = Convert-EpochMs $message.time.created
    if ($Since -and $created -lt $Since) { continue }
    $text = ($message.text -replace '\s+', ' ').Trim()
    if ($text.Length -gt 80) { $text = $text.Substring(0, 80) + '...' }
    Write-Output "- $($message.id) ($($created.ToString('yyyy-MM-dd HH:mm:ss'))): $text"
}

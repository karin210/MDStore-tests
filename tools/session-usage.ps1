<#
.SYNOPSIS
Rolls up the usage of one Claude Code session file into the figures of a test's
"Usage and performance details" table.

.DESCRIPTION
Claude Code writes one session file per conversation, at
~\.claude\projects\<project-folder>\<session-id>.jsonl, and the sessions of its subagents
in ~\.claude\projects\<project-folder>\<session-id>\subagents\*.jsonl.

The script:
1. Finds the API calls: the "assistant" entries with a usage block. Entries from the
   "<synthetic>" model are messages Claude Code writes itself, not API calls, so they are skipped.
2. Removes streamed duplicates: one API call is logged once per content block, all with the
   same message ID and the same usage, so only the last entry of each message ID is kept.
3. Adds the subagent sessions found beside the session file, and reports them separately.
4. Calculates the figures as the testing procedure defines them
   (mdstore\docs\testing-procedure.md, "Claude Code").

Context before the skill ran is the first main API call's prompt (input + cache read + cache
write), so both ends of net context growth come from the API's own counts. /context is not
used for it: before the first call it only estimates the context and leaves part of the
overhead out. When the tester's first message holds the prompt itself instead of its path,
pass -PromptTokensInFirstMessage so the prompt is not counted as starting context.

Not calculated here: static skill size (once per prompt version). Cross-check the totals
with /usage.

The script fails if an API call has no usage fields it knows, because that means the
session file format changed and the figures would be wrong.

.PARAMETER SessionFile
Path to the session's <session-id>.jsonl.

.PARAMETER Since
Optional. Ignore the API calls before this time, for sessions where something else ran
before the test started (e.g. '2026-11-29T17:30:00').

.PARAMETER PromptTokensInFirstMessage
Optional. The static skill size, in tokens, to subtract from the first call when the tester
pasted the prompt into the first message. Leave it out (0) when the first message only gives
the prompt's path.

.EXAMPLE
pwsh C:\Users\KARIN\Documents\programming\mdstore-tests\tools\session-usage.ps1 `
  -SessionFile "$env:USERPROFILE\.claude\projects\C--Users-KARIN-foxwood\25386a63-f298-4cff-a5d3-3b013af8cf7b.jsonl"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$SessionFile,

    [datetime]$Since,

    [ValidateRange(0, [long]::MaxValue)]
    [long]$PromptTokensInFirstMessage = 0
)

$ErrorActionPreference = 'Stop'

function Read-ApiCalls {
    param([string]$Path, [string]$Origin)

    $calls_by_id = [ordered]@{}
    foreach ($line in [IO.File]::ReadLines($Path)) {
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        try { $entry = $line | ConvertFrom-Json -Depth 50 } catch { continue }
        if ($entry.type -ne 'assistant' -or $null -eq $entry.message.usage) { continue }
        if ($entry.message.model -eq '<synthetic>') { continue }

        $usage = $entry.message.usage
        if ($null -eq $usage.input_tokens -or $null -eq $usage.output_tokens) {
            throw "Unknown usage format in $Path (message $($entry.message.id)). The session file format may have changed."
        }

        $timestamp = [datetime]$entry.timestamp
        if ($Since -and $timestamp -lt $Since) { continue }

        $key = if ($entry.message.id) { $entry.message.id } else { $entry.requestId }
        # Later entries of the same call carry the same (final) usage; keep the last one.
        $calls_by_id[$key] = [pscustomobject]@{
            Origin      = $Origin
            Model       = $entry.message.model
            Timestamp   = $timestamp
            Input       = [long]$usage.input_tokens
            Output      = [long]$usage.output_tokens
            Thinking    = [long]($usage.output_tokens_details.thinking_tokens ?? 0)
            CacheRead   = [long]($usage.cache_read_input_tokens ?? 0)
            CacheWrite  = [long]($usage.cache_creation_input_tokens ?? 0)
        }
    }
    return $calls_by_id.Values
}

function Read-FirstUserTime {
    param([string]$Path)
    foreach ($line in [IO.File]::ReadLines($Path)) {
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        try { $entry = $line | ConvertFrom-Json -Depth 50 } catch { continue }
        if ($entry.type -ne 'user' -or -not $entry.timestamp) { continue }
        $timestamp = [datetime]$entry.timestamp
        if ($Since -and $timestamp -lt $Since) { continue }
        return $timestamp
    }
    return $null
}

$session_path = (Resolve-Path $SessionFile).Path
$main_calls = @(Read-ApiCalls -Path $session_path -Origin 'main')
if ($main_calls.Count -eq 0) { throw "No API calls found in $session_path." }

$subagent_folder = Join-Path (Split-Path $session_path) ([IO.Path]::GetFileNameWithoutExtension($session_path)) | Join-Path -ChildPath 'subagents'
$subagent_calls = @()
if (Test-Path $subagent_folder) {
    foreach ($file in Get-ChildItem $subagent_folder -Filter *.jsonl) {
        $subagent_calls += @(Read-ApiCalls -Path $file.FullName -Origin "subagent $($file.BaseName)")
    }
}

$all_calls = @($main_calls) + @($subagent_calls)
$sum = { param($property) ($all_calls | Measure-Object -Property $property -Sum).Sum }

$input_tokens = & $sum 'Input'
$output_tokens = & $sum 'Output'
$thinking_tokens = & $sum 'Thinking'
$cache_read = & $sum 'CacheRead'
$cache_write = & $sum 'CacheWrite'

$peak_call = $all_calls | Sort-Object { $_.Input + $_.CacheRead + $_.CacheWrite } -Descending | Select-Object -First 1
$peak_prompt = $peak_call.Input + $peak_call.CacheRead + $peak_call.CacheWrite

$first_call = $main_calls | Sort-Object Timestamp | Select-Object -First 1
$start_context = $first_call.Input + $first_call.CacheRead + $first_call.CacheWrite - $PromptTokensInFirstMessage
if ($start_context -lt 0) { throw "-PromptTokensInFirstMessage ($PromptTokensInFirstMessage) is larger than the first call's prompt." }

$last_call = $main_calls | Sort-Object Timestamp | Select-Object -Last 1
$end_context = $last_call.Input + $last_call.CacheRead + $last_call.CacheWrite + $last_call.Output

$first_user = Read-FirstUserTime -Path $session_path
$start_time = if ($first_user) { $first_user } else { ($main_calls | Sort-Object Timestamp | Select-Object -First 1).Timestamp }
$duration = $last_call.Timestamp - $start_time

$format = { param($n) '{0:N0}' -f $n }

Write-Output "Session: $session_path"
Write-Output ''
Write-Output '| Metric | Value |'
Write-Output '|---|---|'
Write-Output "| Input tokens | $(& $format $input_tokens) (uncached input) |"
Write-Output "| Output tokens | $(& $format $output_tokens) (includes reasoning) |"
Write-Output "| Reasoning tokens | $(& $format $thinking_tokens) (included in output) |"
Write-Output "| Cache read tokens | $(& $format $cache_read) |"
Write-Output "| Cache write tokens | $(& $format $cache_write) |"
Write-Output "| Input + output | $(& $format ($input_tokens + $output_tokens)) |"
Write-Output "| Total tokens processed | $(& $format ($input_tokens + $output_tokens + $cache_read + $cache_write)) |"
Write-Output "| API calls | $($all_calls.Count) ($($main_calls.Count) main, $($subagent_calls.Count) from subagents) |"
Write-Output "| Peak prompt per call | $(& $format $peak_prompt) (input + cache read + cache write) |"
$start_note = if ($PromptTokensInFirstMessage -gt 0) { "first call's prompt − $(& $format $PromptTokensInFirstMessage) prompt tokens in the first message" } else { "first call's prompt" }
Write-Output "| Context before the skill ran | $(& $format $start_context) ($start_note) |"
Write-Output "| Context at the end of the run | $(& $format $end_context) (last call's prompt + its output) |"
Write-Output "| Net context growth | $(& $format ($end_context - $start_context)) (end − before the skill ran) |"
Write-Output "| Run duration (timestamps) | $([math]::Round($duration.TotalMinutes)) min (first user message to last API call; record the /usage value) |"
Write-Output ''
Write-Output 'API calls per model:'
$all_calls | Group-Object Origin, Model | Sort-Object Name | ForEach-Object { "- $($_.Name): $($_.Count)" }

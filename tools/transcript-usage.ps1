<#
.SYNOPSIS
Rolls up the usage of one Antigravity CLI conversation transcript into the figures of a
test's "Usage and performance details" table and summary metrics.

.DESCRIPTION
Antigravity CLI writes one transcript per conversation, at
~\.gemini\antigravity-cli\brain\<conversation-id>\.system_generated\logs\transcript.jsonl.
Each step is one line with a type (USER_INPUT, PLANNER_RESPONSE, SYSTEM_MESSAGE,
ERROR_MESSAGE, tool steps, ...), a step_index and a created_at timestamp. Only the
PLANNER_RESPONSE steps are model calls, and they carry input_tokens, cache_read_tokens and
output_tokens.

The script applies the Antigravity CLI method of the testing procedure
(mdstore\docs\testing-procedure.md, "Antigravity CLI"):
- API calls: the PLANNER_RESPONSE steps, each step counted once.
- ERROR_MESSAGE steps (e.g. "model output must contain either output text or tool calls")
  carry no token data, so they are not API calls; they are counted on their own line.
- Cache write: Antigravity reports none, so it is 0 (not available).
- Reasoning: kept as text in the "thinking" field and counted inside output tokens.
- Context before the skill ran: the prompt of the first PLANNER_RESPONSE.
- Run duration: the first USER_INPUT to the last PLANNER_RESPONSE (the final message).

Turns after the test ended (for example, asking the agent for its conversation ID) must be
left out: pass the last step of the test with -UntilStep. The script lists every USER_INPUT
step so you can pick it.

Not calculated here: static skill size (once per prompt version).

The script stops with an error if a PLANNER_RESPONSE has no token fields. Older Antigravity
versions wrote transcripts without them, and a changed format would give wrong figures.

.PARAMETER ConversationId
The conversation ID; the transcript path is built from it.

.PARAMETER TranscriptFile
The path to transcript.jsonl, instead of -ConversationId.

.PARAMETER UntilStep
Optional. The last step_index that belongs to the test; later steps are ignored.

.EXAMPLE
pwsh C:\Users\KARIN\Documents\programming\mdstore-tests\tools\transcript-usage.ps1 -ConversationId d885e3e2-8403-4aef-9d64-40e88adbca97 -UntilStep 120
#>
[CmdletBinding(DefaultParameterSetName = 'ById')]
param(
    [Parameter(Mandatory, ParameterSetName = 'ById')]
    [string]$ConversationId,

    [Parameter(Mandatory, ParameterSetName = 'ByFile')]
    [string]$TranscriptFile,

    [int]$UntilStep = [int]::MaxValue
)

$ErrorActionPreference = 'Stop'

if ($PSCmdlet.ParameterSetName -eq 'ById') {
    $TranscriptFile = Join-Path $env:USERPROFILE ".gemini\antigravity-cli\brain\$ConversationId\.system_generated\logs\transcript.jsonl"
}
if (-not (Test-Path $TranscriptFile)) { throw "Transcript not found: $TranscriptFile" }
$transcript_path = (Resolve-Path $TranscriptFile).Path

# One entry per step_index, in step order.
$steps_by_index = @{}
foreach ($line in [IO.File]::ReadLines($transcript_path)) {
    if ([string]::IsNullOrWhiteSpace($line)) { continue }
    try { $step = $line | ConvertFrom-Json -Depth 50 } catch { continue }
    if ($null -eq $step.step_index) { continue }
    $steps_by_index[[int]$step.step_index] = $step
}
$all_steps = $steps_by_index.Keys | Sort-Object | ForEach-Object { $steps_by_index[$_] }
$steps = @($all_steps | Where-Object { [int]$_.step_index -le $UntilStep })

$calls = @($steps | Where-Object type -eq 'PLANNER_RESPONSE')
if ($calls.Count -eq 0) { throw "No PLANNER_RESPONSE steps found in $transcript_path." }

$calls_without_tokens = @($calls | Where-Object { $null -eq $_.input_tokens -or $null -eq $_.output_tokens })
if ($calls_without_tokens.Count -gt 0) {
    throw "$($calls_without_tokens.Count) of $($calls.Count) PLANNER_RESPONSE steps have no token fields (first: step $($calls_without_tokens[0].step_index)). This transcript doesn't record usage, or its format changed."
}

$prompt_of = { param($call) [long]$call.input_tokens + [long]($call.cache_read_tokens ?? 0) }

$input_tokens = ($calls | ForEach-Object { [long]$_.input_tokens } | Measure-Object -Sum).Sum
$cache_read = ($calls | ForEach-Object { [long]($_.cache_read_tokens ?? 0) } | Measure-Object -Sum).Sum
$output_tokens = ($calls | ForEach-Object { [long]$_.output_tokens } | Measure-Object -Sum).Sum
$total_tokens = $input_tokens + $output_tokens + $cache_read

$peak_prompt = ($calls | ForEach-Object { & $prompt_of $_ } | Measure-Object -Maximum).Maximum
$first_call = $calls[0]
$last_call = $calls[-1]
$context_before = & $prompt_of $first_call
$context_end = (& $prompt_of $last_call) + [long]$last_call.output_tokens

$user_inputs = @($steps | Where-Object type -eq 'USER_INPUT')
$start_time = if ($user_inputs.Count -gt 0) { [datetime]$user_inputs[0].created_at } else { [datetime]$first_call.created_at }
$duration = [datetime]$last_call.created_at - $start_time

$errors = @($steps | Where-Object type -eq 'ERROR_MESSAGE')
$ignored = @($all_steps | Where-Object { [int]$_.step_index -gt $UntilStep })

$format = { param($n) '{0:N0}' -f $n }
$duration_text = '{0}m {1:00}s' -f [math]::Floor($duration.TotalMinutes), $duration.Seconds

Write-Output "Transcript: $transcript_path"
Write-Output "Steps counted: $($steps[0].step_index) to $($steps[-1].step_index)$(if ($ignored.Count) { " ($($ignored.Count) later steps ignored)" })"
Write-Output ''
Write-Output 'Summary metrics (static skill size is calculated once per version):'
Write-Output "- Net context growth: $(& $format ($context_end - $context_before))"
Write-Output "- API calls: $($calls.Count)"
Write-Output "- Total tokens processed: $(& $format $total_tokens)"
Write-Output "- Run duration: $duration_text"
Write-Output ''
Write-Output '| Metric | Value |'
Write-Output '|---|---|'
Write-Output "| Input tokens | $(& $format $input_tokens) (uncached input) |"
Write-Output "| Output tokens | $(& $format $output_tokens) (includes reasoning) |"
Write-Output '| Reasoning tokens | not reported separately (included in output) |'
Write-Output "| Cache read tokens | $(& $format $cache_read) |"
Write-Output '| Cache write tokens | 0 (not available for Antigravity CLI) |'
Write-Output "| Input + output | $(& $format ($input_tokens + $output_tokens)) |"
Write-Output "| API calls | $($calls.Count) PLANNER_RESPONSE steps; $($errors.Count) ERROR_MESSAGE steps not counted |"
Write-Output "| Peak prompt per call | $(& $format $peak_prompt) (input + cache read, the largest call) |"
Write-Output "| Context before the skill ran | $(& $format $context_before) (prompt of the first step) |"
Write-Output "| Context at the end of the run | $(& $format $context_end) (last prompt + its output) |"
Write-Output "| Run duration | $duration_text (first USER_INPUT to the final message, including the tester's answer time) |"
Write-Output ''
Write-Output 'API calls per model:'
$calls | Group-Object model | ForEach-Object { "- $($_.Name): $($_.Count)" }
Write-Output ''
Write-Output 'USER_INPUT steps (use -UntilStep to cut off turns after the test):'
foreach ($input_step in @($all_steps | Where-Object type -eq 'USER_INPUT')) {
    $text = ($input_step.content -replace '<[^>]+>', ' ' -replace '\s+', ' ').Trim()
    if ($text.Length -gt 80) { $text = $text.Substring(0, 80) + '...' }
    Write-Output "- step $($input_step.step_index) ($($input_step.created_at)): $text"
}

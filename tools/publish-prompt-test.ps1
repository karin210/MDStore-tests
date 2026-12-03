<#
.SYNOPSIS
Publishes the test runs of one prompt version to the revision under review on
mdstore, so the review page and, once approved, the listing show its usage and
performance.

.DESCRIPTION
Reads every test of a version (tests\<version>\<test-id>\test.md) and sends the
figures of each run to the site's staff endpoint, POST /api/v1/staff/test-runs.
From each test.md it takes:
- the "Test details" table: Test ID, Scenario, Framework, Agent (and its
  version), Model (its name and exact ID), Effort (`n/a` is sent as none) and
  Date;
- the "Usage and performance summary": net context growth, total tokens
  processed and run duration (in minutes).

A test whose figures are still `_pending_` is skipped and listed; a value that
can't be read stops the script, so a run is never published half-read.

The runs go to the revision whose file is the version's snapshot
(tests\<version>\PROMPT_V<x>.md): the script sends the SHA-256 of the snapshot's
UTF-8 bytes (without a BOM, as the site stores uploads), and the site attaches
the runs to the newest revision of the post with exactly that file. A file that
differs by one character matches no revision; test the revision's own file, or
pass -Revision to name the revision yourself. Publishing again updates the runs
by test ID; a run an admin left out on the review page stays left out.

The version (-Version without its "v", e.g. 3.1) is sent with the runs and
labels that revision. Approving it makes it the listing's version, the one the
site and the mdstore CLI show; publishing to the live revision changes it at
once. A version lower than the live one is refused.

The post's slug comes from <prompt-folder>\publish.json: { "slug": "..." }.

Only admins can publish. The script signs in to the site's Supabase project with
your admin account and sends the session's access token. Set:
- MDSTORE_API_URL: the site, e.g. http://localhost:3000 (default: production);
- MDSTORE_SUPABASE_URL and MDSTORE_SUPABASE_KEY: the project's URL and
  publishable key (the site's NEXT_PUBLIC_SUPABASE_URL and
  NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY; both are public by design);
- MDSTORE_ADMIN_EMAIL: your admin account's email;
- MDSTORE_ADMIN_PASSWORD (optional): otherwise the script asks for it.

.PARAMETER Prompt
The prompt's folder in mdstore-tests, e.g. visual-identity-aligner-prompt.

.PARAMETER Version
The tested version, as its folder under tests\ is named, e.g. v3.1: one to
three numbers without leading zeros. It becomes the listing's version.

.PARAMETER Revision
Optional. The revision number to publish to, instead of matching the snapshot.

.PARAMETER DryRun
Read and check the tests and print what would be sent, without signing in.

.EXAMPLE
pwsh C:\Users\KARIN\Documents\programming\mdstore-tests\tools\publish-prompt-test.ps1 `
  -Prompt visual-identity-aligner-prompt -Version v3.1 -DryRun
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$Prompt,

    [Parameter(Mandatory)]
    [ValidatePattern('^v(0|[1-9]\d{0,5})(\.(0|[1-9]\d{0,5})){0,2}$')]
    [string]$Version,

    [ValidateRange(1, [int]::MaxValue)]
    [int]$Revision,

    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

$production_url = 'https://mdstore-seven.vercel.app'
$tests_root = Split-Path -Parent $PSScriptRoot
$prompt_folder = Join-Path $tests_root $Prompt
$version_folder = Join-Path $prompt_folder "tests\$Version"

# ---------------------------------------------------------------------------
# Reading test.md
# ---------------------------------------------------------------------------

function Test-Pending {
    param([string]$Value)
    return [string]::IsNullOrWhiteSpace($Value) -or $Value.Trim() -match '^_pending_|^_$'
}

function Get-TestDetails {
    param([string[]]$Lines)

    $details = @{}
    $in_table = $false
    foreach ($line in $Lines) {
        if ($line -match '^###\s+Test details') { $in_table = $true; continue }
        if ($in_table -and $line -match '^#') { break }
        if ($in_table -and $line -match '^\|\s*([^|]+?)\s*\|\s*(.*?)\s*\|\s*$') {
            $field = $Matches[1]
            if ($field -ne 'Field' -and $field -notmatch '^-+$') { $details[$field] = $Matches[2] }
        }
    }
    return $details
}

function Get-SummaryValue {
    param([string[]]$Lines, [string]$Label)

    $line = $Lines | Where-Object { $_ -match "^\s*-\s+\*\*$([regex]::Escape($Label)):\*\*\s*(.*)$" } | Select-Object -First 1
    if (-not $line) { return $null }
    $null = $line -match "^\s*-\s+\*\*$([regex]::Escape($Label)):\*\*\s*(.*)$"
    return $Matches[1]
}

function ConvertTo-Count {
    param([string]$Value, [string]$What, [string]$File)

    if ($Value -notmatch '^\s*~?([\d,]+)') { throw "${File}: can't read $What from '$Value'." }
    return [long]($Matches[1] -replace ',', '')
}

function Get-FirstCode {
    param([string]$Value)
    if ($Value -match '`([^`]+)`') { return $Matches[1].Trim() }
    return $Value.Trim()
}

function Read-TestRun {
    param([System.IO.FileInfo]$File)

    $relative = $File.FullName.Substring($tests_root.Length + 1)
    $lines = Get-Content -LiteralPath $File.FullName -Encoding utf8
    $details = Get-TestDetails -Lines $lines

    $values = [ordered]@{
        'Test ID'                = $details['Test ID']
        'Scenario'               = $details['Scenario']
        'Framework'              = $details['Framework']
        'Agent'                  = $details['Agent']
        'Model'                  = $details['Model']
        'Effort'                 = $details['Effort']
        'Date'                   = $details['Date']
        'Net context growth'     = Get-SummaryValue -Lines $lines -Label 'Net context growth'
        'Total tokens processed' = Get-SummaryValue -Lines $lines -Label 'Total tokens processed'
        'Run duration'           = Get-SummaryValue -Lines $lines -Label 'Run duration'
    }
    $pending = @($values.Keys | Where-Object { Test-Pending $values[$_] })
    if ($pending.Count -gt 0) {
        return [pscustomobject]@{ File = $relative; Pending = $pending; Run = $null }
    }

    $agent = Get-FirstCode $values['Agent']
    $agent_version = if ($values['Agent'] -match '`[^`]+`\s*v?(\d[\w.\-+]*)') { $Matches[1] } else { $null }

    # `<short-name>` (<Model name>, `<exact-model-id>`)
    if ($values['Model'] -notmatch '\(\s*([^,]+?)\s*,\s*`([^`]+)`\s*\)') {
        throw "${relative}: can't read the model from '$($values['Model'])'. Expected: ``short`` (Name, ``exact-id``)."
    }
    $model_name = $Matches[1]
    $model_id = $Matches[2]

    $effort = Get-FirstCode $values['Effort']
    if ($effort -match '^(n/?a|none|-+)$') { $effort = $null }

    if ($values['Date'] -notmatch '(\d{4}-\d{2}-\d{2})') { throw "${relative}: can't read the date from '$($values['Date'])'." }
    $run_date = $Matches[1]

    if ($values['Run duration'] -notmatch '^\s*([\d,]+)\s*min') {
        throw "${relative}: can't read the run duration in minutes from '$($values['Run duration'])'."
    }
    $duration = [int]($Matches[1] -replace ',', '')

    $run = [ordered]@{
        test_id            = Get-FirstCode $values['Test ID']
        scenario           = $values['Scenario'].Trim()
        framework          = Get-FirstCode $values['Framework']
        agent              = $agent
        agent_version      = $agent_version
        model_id           = $model_id
        model_name         = $model_name
        effort             = $effort
        run_date           = $run_date
        net_context_growth = ConvertTo-Count $values['Net context growth'] 'the net context growth' $relative
        total_tokens       = ConvertTo-Count $values['Total tokens processed'] 'the total tokens processed' $relative
        duration_minutes   = $duration
    }
    if ($run.test_id -ne $File.Directory.Name) {
        throw "${relative}: its Test ID ($($run.test_id)) doesn't match its folder ($($File.Directory.Name))."
    }
    return [pscustomobject]@{ File = $relative; Pending = @(); Run = $run }
}

# ---------------------------------------------------------------------------
# The version: slug, snapshot hash and runs
# ---------------------------------------------------------------------------

if (-not (Test-Path -LiteralPath $version_folder -PathType Container)) {
    throw "No tests folder at $version_folder."
}

$publish_file = Join-Path $prompt_folder 'publish.json'
if (-not (Test-Path -LiteralPath $publish_file)) {
    throw "Missing $publish_file. Create it with the post's slug: { `"slug`": `"my-prompt`" }."
}
$slug = (Get-Content -LiteralPath $publish_file -Raw -Encoding utf8 | ConvertFrom-Json).slug
if ([string]::IsNullOrWhiteSpace($slug)) { throw "$publish_file has no `"slug`"." }

$sha256 = $null
if (-not $Revision) {
    $snapshot = Join-Path $version_folder ("PROMPT_{0}.md" -f $Version.ToUpper())
    if (-not (Test-Path -LiteralPath $snapshot)) {
        throw "No snapshot at $snapshot. Add it, or name the revision with -Revision."
    }
    $bytes = [System.IO.File]::ReadAllBytes($snapshot)
    # The site stores uploads without a byte order mark, so the hash leaves it out too.
    $offset = if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) { 3 } else { 0 }
    $hash = [System.Security.Cryptography.SHA256]::HashData([byte[]]$bytes[$offset..($bytes.Length - 1)])
    $sha256 = [System.Convert]::ToHexString($hash).ToLowerInvariant()
}

$results = @(Get-ChildItem -LiteralPath $version_folder -Directory |
    ForEach-Object { Get-Item -LiteralPath (Join-Path $_.FullName 'test.md') -ErrorAction SilentlyContinue } |
    Where-Object { $_ } |
    Sort-Object FullName |
    ForEach-Object { Read-TestRun -File $_ })

$skipped = @($results | Where-Object { $_.Pending.Count -gt 0 })
$runs = @($results | Where-Object { $_.Run } | ForEach-Object { $_.Run })

Write-Output "Prompt:   $Prompt ($slug), $Version"
Write-Output ($(if ($Revision) { "Revision: $Revision" } else { "Snapshot: sha256 $sha256" }))
Write-Output ''
foreach ($run in $runs) {
    $effort_text = if ($run.effort) { $run.effort } else { 'no effort setting' }
    Write-Output ("- {0}: {1} {2}, {3} ({4}), {5:N0} context growth, {6:N0} tokens, {7} min" -f `
        $run.test_id, $run.agent, $run.agent_version, $run.model_id, $effort_text, $run.net_context_growth, `
        $run.total_tokens, $run.duration_minutes)
}
foreach ($item in $skipped) {
    Write-Output "- skipped $($item.File): still pending ($($item.Pending -join ', '))"
}
if ($runs.Count -eq 0) { throw 'No test of this version is ready to publish.' }

if ($DryRun) {
    Write-Output ''
    Write-Output "Dry run: $($runs.Count) run(s) ready, nothing sent."
    return
}

# ---------------------------------------------------------------------------
# Sign in and publish
# ---------------------------------------------------------------------------

function Get-RequiredEnv {
    param([string]$Name)
    $value = [Environment]::GetEnvironmentVariable($Name)
    if ([string]::IsNullOrWhiteSpace($value)) { throw "Set $Name first (see Get-Help $PSCommandPath -Full)." }
    return $value.Trim()
}

$api_url = ([Environment]::GetEnvironmentVariable('MDSTORE_API_URL'), $production_url | Where-Object { $_ } | Select-Object -First 1).TrimEnd('/')
$supabase_url = (Get-RequiredEnv 'MDSTORE_SUPABASE_URL').TrimEnd('/')
$supabase_key = Get-RequiredEnv 'MDSTORE_SUPABASE_KEY'
$email = Get-RequiredEnv 'MDSTORE_ADMIN_EMAIL'
$password = [Environment]::GetEnvironmentVariable('MDSTORE_ADMIN_PASSWORD')
if ([string]::IsNullOrEmpty($password)) {
    $password = [System.Net.NetworkCredential]::new('', (Read-Host "Password for $email" -AsSecureString)).Password
}

try {
    $session = Invoke-RestMethod -Method Post -Uri "$supabase_url/auth/v1/token?grant_type=password" `
        -Headers @{ apikey = $supabase_key } -ContentType 'application/json' `
        -Body (@{ email = $email; password = $password } | ConvertTo-Json)
} catch {
    throw "Couldn't sign in as $email at $supabase_url`: $($_.ErrorDetails.Message ?? $_.Exception.Message)"
}

$body = [ordered]@{ slug = $slug; version = $Version.Substring(1); runs = $runs }
if ($Revision) { $body.revision = $Revision } else { $body.sha256 = $sha256 }

try {
    $result = Invoke-RestMethod -Method Post -Uri "$api_url/api/v1/staff/test-runs" `
        -Headers @{ Authorization = "Bearer $($session.access_token)" } -ContentType 'application/json; charset=utf-8' `
        -Body ([System.Text.Encoding]::UTF8.GetBytes(($body | ConvertTo-Json -Depth 5)))
} catch {
    $message = $_.ErrorDetails.Message ?? $_.Exception.Message
    throw "The site refused the runs ($api_url): $message"
}

Write-Output ''
Write-Output ("Published to revision {0} of {1} as version {2}{3}: {4} added, {5} updated." -f `
    $result.revision_number, $slug, $result.version, `
    $(if ($result.is_live) { ' (live: the listing shows this version now)' } else { ' (under review: approving publishes this version)' }), `
    $result.inserted, $result.updated)
Write-Output "Check them in the review's Tests tab: $api_url/en/prompts/$slug/review?tab=tests"

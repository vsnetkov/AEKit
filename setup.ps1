#Requires -Version 5.1
[CmdletBinding()]
param(
    [string]$Root,
    [ValidateSet('New','Extend')][string]$Mode='New',
    [ValidateSet('minimal','developer','studio','full')][string]$Preset,
    [ValidateSet('ru','en')][string]$Language='ru',
    [string]$Config,
    [switch]$Apply,
    [string]$ExpectedPlanHash,
    [switch]$Json
)
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
try {
    if ($env:OS -ne 'Windows_NT') { throw 'This installer supports Windows only.' }
    $kit = [IO.Path]::GetFullPath($PSScriptRoot)
    . (Join-Path $kit 'deploy\validation.ps1')
    Assert-Chain $kit
    . (Join-Path $kit 'deploy\plan.ps1')
    . (Join-Path $kit 'deploy\wizard.ps1')
    $defs = Read-Text (Join-Path $kit 'deploy\resources.json') | ConvertFrom-Json
    $interactive = -not $PSBoundParameters.Count
    if ($interactive) {
        $choice = Invoke-Wizard $defs
        $Root=$choice.Root; $Mode=$choice.Mode; $raw=$choice.Config
    } else {
        if (-not $Root) { throw 'Specify -Root or start setup.ps1 with no arguments for the wizard.' }
        if ($Config -and $Preset) { throw 'Use -Config or -Preset, not both.' }
        if ($Config) {
            $configText = Read-Text $Config
            try { $raw = $configText | ConvertFrom-Json } catch { throw 'Invalid configuration JSON.' }
        } else {
            if (-not $Preset) { $Preset='developer' }
            $raw=New-PresetConfig $Preset $Language $defs
        }
        if ($Apply -and -not $ExpectedPlanHash) { throw 'Apply requires -ExpectedPlanHash from the preview.' }
        if (-not $Apply -and $ExpectedPlanHash) { throw 'ExpectedPlanHash is only for Apply.' }
    }
    $normalized=Normalize-Config $raw $defs
    $plan=New-SetupPlan $Root $Mode $normalized $defs $kit
    if ($interactive) {
        Show-SetupPlan $plan.Public
        Write-Host $choice.Message.warning
        $answer=Read-Host $choice.Message.confirm
        if ($answer -cne 'APPLY') { Write-Host 'Cancelled. No changes.'; exit 0 }
        $Apply=$true; $ExpectedPlanHash=$plan.Public.planHash
    }
    if (-not $Apply) {
        if ($Json) { $plan.Public | ConvertTo-Json -Depth 12 }
        else { Show-SetupPlan $plan.Public }
        exit 0
    }
    $report=Invoke-SetupPlan $plan $normalized $defs $kit $ExpectedPlanHash
    $report | ConvertTo-Json -Depth 12
    if ($report.result -ne 'PASS_CREATED_SCOPE') { exit 1 }
    exit 0
} catch {
    $failure=[ordered]@{result='BLOCKED';error=$_.Exception.Message;note='No apply started, or preflight did not complete.'}
    $failure | ConvertTo-Json -Depth 5
    exit 1
}

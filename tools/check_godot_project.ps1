param(
	[Parameter(Mandatory = $true)]
	[string]$GodotExecutable
)

$ErrorActionPreference = "Stop"
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\")).Path

if (-not (Test-Path -LiteralPath $GodotExecutable -PathType Leaf)) {
	$godotCommand = Get-Command $GodotExecutable -ErrorAction SilentlyContinue
	if ($null -eq $godotCommand) {
		throw "Godot console executable was not found: $GodotExecutable"
	}
	$godotPath = $godotCommand.Source
} else {
	$godotPath = (Resolve-Path -LiteralPath $GodotExecutable).Path
}

$versionOutput = & $godotPath --version 2>&1
if ($LASTEXITCODE -ne 0 -or ($versionOutput -join "") -notmatch "^4\.7\.2") {
	throw "Godot 4.7.2 console executable required. Reported version: $($versionOutput -join ' ')"
}
Write-Output "Godot version: $($versionOutput -join ' ')"

$scriptErrors = [System.Collections.Generic.List[string]]::new()
$observedWarnings = [System.Collections.Generic.List[string]]::new()
$environmentNotices = [System.Collections.Generic.List[string]]::new()

function Invoke-GodotValidationStep {
	param(
		[string]$StepName,
		[string[]]$Arguments
	)

	Write-Output "--- $StepName ---"
	$stepOutput = @(& $godotPath @Arguments 2>&1)
	$stepExitCode = $LASTEXITCODE
	foreach ($line in $stepOutput) {
		$text = [string]$line
		Write-Output $text
		if ($text -match "Safe save failed") {
			$environmentNotices.Add("$StepName`: $text")
		} elseif ($text -match "SCRIPT ERROR:|Parse Error:|Compile Error:|Failed to load script|Failed to load resource|ERROR:") {
			$scriptErrors.Add("$StepName`: $text")
		} elseif ($text -match "WARNING:") {
			$observedWarnings.Add("$StepName`: $text")
		}
	}
	if ($stepExitCode -ne 0) {
		$scriptErrors.Add("$StepName exited with code $stepExitCode.")
	}
}

Invoke-GodotValidationStep -StepName "Import and editor parse scan" -Arguments @(
	"--headless", "--path", $repoRoot, "--editor", "--import", "--quit"
)

Invoke-GodotValidationStep -StepName "Automated tests and scene smoke test" -Arguments @(
	"--headless", "--path", $repoRoot, "--scene", "res://tests/P1TestRunner.tscn", "--quit-after", "3600"
)

Invoke-GodotValidationStep -StepName "Save/load validation and checkpoint recovery" -Arguments @(
	"--headless", "--path", $repoRoot, "--scene", "res://tests/P3SaveTestRunner.tscn", "--quit-after", "3600"
)

if ($observedWarnings.Count -gt 0) {
	Write-Output "--- Godot warnings observed ($($observedWarnings.Count)) ---"
	$observedWarnings | ForEach-Object { Write-Output $_ }
}
if ($environmentNotices.Count -gt 0) {
	Write-Output "--- Environment notices ($($environmentNotices.Count)) ---"
	$environmentNotices | ForEach-Object { Write-Output $_ }
}
if ($scriptErrors.Count -gt 0) {
	Write-Error "Godot validation failed with $($scriptErrors.Count) project error(s)."
}
Write-Output "Godot validation finished: project errors=$($scriptErrors.Count), warnings=$($observedWarnings.Count), environment notices=$($environmentNotices.Count)."

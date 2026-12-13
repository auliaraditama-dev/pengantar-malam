param(
	[Parameter(Mandatory = $true)]
	[string]$GodotExecutable,
	[ValidateSet("debug", "release")]
	[string]$Configuration = "release"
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

$templateDirectory = Join-Path $repoRoot ".godot\godot_appdata\Godot\export_templates\4.7.2.stable.mono"
$requiredTemplates = if ($Configuration -eq "release") {
	@("windows_release_x86_64.exe")
} else {
	@("windows_debug_x86_64.exe", "windows_debug_x86_64_console.exe")
}
foreach ($templateName in $requiredTemplates) {
	$templatePath = Join-Path $templateDirectory $templateName
	if (-not (Test-Path -LiteralPath $templatePath -PathType Leaf)) {
		throw "Missing Godot 4.7.2 Mono export template: $templatePath. Install the matching Windows x86_64 template, then rerun."
	}
}

$env:APPDATA = Join-Path $repoRoot ".godot\godot_appdata"
$outputDirectory = Join-Path $repoRoot "build\windows"
New-Item -ItemType Directory -Force -Path $outputDirectory | Out-Null
$outputName = if ($Configuration -eq "release") { "PengantarMalam.exe" } else { "PengantarMalam-debug.exe" }
$outputPath = Join-Path $outputDirectory $outputName
$exportFlag = if ($Configuration -eq "release") { "--export-release" } else { "--export-debug" }

Write-Output "Godot: $($versionOutput -join ' ')"
Write-Output "Configuration: $Configuration"
Write-Output "Output: $outputPath"
& $godotPath --headless --path $repoRoot $exportFlag "Windows Desktop" $outputPath
if ($LASTEXITCODE -ne 0) {
	throw "Godot $Configuration export failed with exit code $LASTEXITCODE."
}
if (-not (Test-Path -LiteralPath $outputPath -PathType Leaf)) {
	throw "Godot returned success but the exported executable is missing: $outputPath"
}

$smokeRoot = Join-Path $env:TEMP ("PengantarMalam-WindowsSmoke-" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $smokeRoot | Out-Null
$smokeExecutable = Join-Path $smokeRoot $outputName
Copy-Item -LiteralPath $outputPath -Destination $smokeExecutable
$smokeAppData = Join-Path $smokeRoot "AppData"
New-Item -ItemType Directory -Path $smokeAppData | Out-Null

$processInfo = [Diagnostics.ProcessStartInfo]::new()
$processInfo.FileName = $smokeExecutable
$processInfo.Arguments = "--headless --quit-after 120"
$processInfo.WorkingDirectory = $smokeRoot
$processInfo.UseShellExecute = $false
$processInfo.RedirectStandardOutput = $true
$processInfo.RedirectStandardError = $true
$processInfo.Environment["APPDATA"] = $smokeAppData

$process = [Diagnostics.Process]::Start($processInfo)
$stdoutTask = $process.StandardOutput.ReadToEndAsync()
$stderrTask = $process.StandardError.ReadToEndAsync()
if (-not $process.WaitForExit(90000)) {
	$process.Kill($true)
	throw "Exported game smoke test timed out after 90 seconds. Output folder: $smokeRoot"
}
$smokeOutput = $stdoutTask.Result + "`n" + $stderrTask.Result
$smokeOutput -split "`r?`n" | Where-Object { $_ -match "Godot Engine|WARNING:|ERROR:|SCRIPT ERROR:|Failed to load" } | ForEach-Object { Write-Output $_ }
if ($process.ExitCode -ne 0 -or $smokeOutput -match "ERROR:|SCRIPT ERROR:|Failed to load resource") {
	throw "Exported game smoke test failed with exit code $($process.ExitCode). Output folder: $smokeRoot"
}

Write-Output "Export and isolated headless smoke test passed."
Write-Output "Executable bytes: $((Get-Item -LiteralPath $outputPath).Length)"
Write-Output "Clean smoke folder: $smokeRoot"

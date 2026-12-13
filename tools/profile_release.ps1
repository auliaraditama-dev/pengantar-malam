param(
	[Parameter(Mandatory = $true)]
	[string]$GodotExecutable,
	[ValidateSet("main_menu", "warehouse", "village", "old_house", "ghost_chase", "escape")]
	[string[]]$Scenario = @("main_menu", "warehouse", "village", "old_house", "ghost_chase", "escape")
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
$env:APPDATA = Join-Path $repoRoot ".godot\godot_appdata"
Write-Output "Godot: $($versionOutput -join ' ')"
Write-Output "Renderer: project Compatibility (1280x720 project viewport; windowed run)"

foreach ($scenarioName in $Scenario) {
	$processInfo = [Diagnostics.ProcessStartInfo]::new()
	$processInfo.FileName = $godotPath
	$processInfo.WorkingDirectory = $repoRoot
	$processInfo.UseShellExecute = $false
	$processInfo.RedirectStandardOutput = $true
	$processInfo.RedirectStandardError = $true
	foreach ($argument in @("--path", $repoRoot, "--scene", "res://tools/profile_release.tscn", "--", "--scenario=$scenarioName")) {
		$processInfo.ArgumentList.Add($argument)
	}

	$process = [Diagnostics.Process]::Start($processInfo)
	$stdoutTask = $process.StandardOutput.ReadToEndAsync()
	$stderrTask = $process.StandardError.ReadToEndAsync()
	$timeout = [Diagnostics.Stopwatch]::StartNew()
	while (-not $process.WaitForExit(50)) {
		if ($timeout.Elapsed.TotalSeconds -gt 90) {
			$process.Kill($true)
			throw "Performance profile timed out: $scenarioName"
		}
	}
	$allOutput = $stdoutTask.Result + "`n" + $stderrTask.Result
	$allOutput -split "`r?`n" | Where-Object { $_ -match "OpenGL API|Vulkan API|P3_PROFILE_NOTE|ERROR:|SCRIPT ERROR:|Failed to load resource" } | ForEach-Object { Write-Output $_ }
	$profileLine = ($allOutput -split "`r?`n" | Where-Object { $_ -match "^P3_PROFILE\|" } | Select-Object -Last 1)
	if ($process.ExitCode -ne 0 -or [string]::IsNullOrWhiteSpace($profileLine) -or $allOutput -match "SCRIPT ERROR:|Parse Error:|Failed to load resource") {
		Write-Output $allOutput
		throw "Performance profile failed for $scenarioName (exit $($process.ExitCode))."
	}
	Write-Output $profileLine
}

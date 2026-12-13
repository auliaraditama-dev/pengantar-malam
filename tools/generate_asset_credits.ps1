$ErrorActionPreference = "Stop"
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\")).Path.TrimEnd([char]'\', [char]'/')
$lines = [System.Collections.Generic.List[string]]::new()
$lines.Add("# Asset credits and provenance register")
$lines.Add("")
$lines.Add("Audit snapshot: 13 December 2026. This register covers project assets, shaders, all GDScript source/test/tool files, and software dependencies visible in this checkout. `UNVERIFIED` means the repository does not establish the rights or origin; files are retained and require owner/source confirmation before release.")
$lines.Add("")
$lines.Add("## Inventory")
$lines.Add("")
$lines.Add("| Asset file | Category | Source | Author | License | Attribution | Modification | Status |")
$lines.Add("|---|---|---|---|---|---|---|---|")

function Add-AssetRow {
	param(
		[string]$Asset,
		[string]$Category,
		[string]$Source,
		[string]$Author,
		[string]$License,
		[string]$Attribution,
		[string]$Modification,
		[string]$Status
	)
	$values = @($Asset, $Category, $Source, $Author, $License, $Attribution, $Modification, $Status)
	$safeValues = @($values | ForEach-Object { ([string]$_).Replace("|", "/") })
	$lines.Add("| " + ($safeValues -join " | ") + " |")
}

$textureFiles = @(Get-ChildItem (Join-Path $repoRoot "assets\textures") -Recurse -File -Filter "*.png" | Sort-Object FullName)
foreach ($file in $textureFiles) {
	$relativePath = $file.FullName.Substring($repoRoot.Length + 1).Replace("\", "/")
	Add-AssetRow -Asset ('`' + $relativePath + '`') -Category "Texture" -Source 'Repo initial snapshot `48bcbc6`; external source not recorded.' -Author "UNVERIFIED; Git commit author does not establish creator." -License "UNVERIFIED; no asset license or project license is declared." -Attribution "Unknown; verify before distribution." -Modification "Original source absent; no source-to-export modification record." -Status "UNVERIFIED"
}

$audioFiles = @(Get-ChildItem (Join-Path $repoRoot "assets\audio") -Recurse -File | Where-Object { $_.Extension -in @(".ogg", ".wav") } | Sort-Object FullName)
foreach ($file in $audioFiles) {
	$relativePath = $file.FullName.Substring($repoRoot.Length + 1).Replace("\", "/")
	Add-AssetRow -Asset ('`' + $relativePath + '`') -Category "Audio / SFX / ambience" -Source 'Repo initial snapshot `48bcbc6`; source/recording URL not recorded.' -Author "UNVERIFIED; Git commit author does not establish creator." -License "UNVERIFIED; no per-file license or project license is declared." -Attribution "Unknown; verify before distribution." -Modification "Original project/source session is unavailable; no modification record." -Status "UNVERIFIED"
}

$shaderFiles = @(Get-ChildItem (Join-Path $repoRoot "shaders") -Recurse -File -Filter "*.gdshader" | Sort-Object FullName)
foreach ($file in $shaderFiles) {
	$relativePath = $file.FullName.Substring($repoRoot.Length + 1).Replace("\", "/")
	Add-AssetRow -Asset ('`' + $relativePath + '`') -Category "Shader code" -Source "Local repository; no upstream source is documented." -Author "UNVERIFIED; repository commit authorship is not asset-level proof." -License "UNVERIFIED; no project license/header found." -Attribution "No attribution record; verify origin." -Modification "Git history records project edits only; original source is unknown." -Status "UNVERIFIED"
}

$scriptFiles = @(Get-ChildItem (Join-Path $repoRoot "scripts"), (Join-Path $repoRoot "tests"), (Join-Path $repoRoot "tools") -Recurse -File -Filter "*.gd" | ForEach-Object { $_.FullName.Substring($repoRoot.Length + 1).Replace("\", "/") } | Sort-Object)
foreach ($relativePath in $scriptFiles) {
	$category = if ($relativePath.StartsWith("scripts/")) {
		"GDScript — game code"
	} elseif ($relativePath.StartsWith("tests/")) {
		"GDScript — automated tests"
	} else {
		"GDScript — development tool"
	}
	Add-AssetRow -Asset ('`' + $relativePath + '`') -Category $category -Source "Local project repository; upstream origins are not recorded." -Author "Git commit author(s) are visible, but original and individual authorship is unverified." -License "UNVERIFIED; repository has no declared project-code license." -Attribution "Not recorded; verify reused/generated portions." -Modification "Git history records repository changes, not any source before import." -Status "UNVERIFIED"
}

Add-AssetRow -Asset 'Godot Engine 4.7.2 Mono; 102 components and 19 license texts listed in `GODOT_COPYRIGHT.txt`' -Category "Engine and bundled third-party software" -Source '[Godot license compliance documentation](https://docs.godotengine.org/en/4.7/about/complying_with_licenses.html); notice generated from the exact local engine binary.' -Author 'Godot Engine contributors; component copyright owners enumerated in `GODOT_COPYRIGHT.txt`.' -License "Godot MIT; bundled component licenses enumerated in generated notice." -Attribution 'MIT notice and third-party copyright/license notices included in `GODOT_COPYRIGHT.txt`.' -Modification 'No engine source modifications; project uses Godot 4.7.2 Mono.' -Status "VERIFIED"
Add-AssetRow -Asset 'Optional candidate: `assets/models/environment/timber_framed_house_lod1.glb` (file not present)' -Category '3D model reference only; not shipped in this repository' -Source '[Timber-Framed House by tevy](https://tevy.dev/models/timber-frame-house)' -Author 'tevy is the source/publisher; the page does not identify an individual artist.' -License 'Page lists CC0 1.0 and LOD1 at 10,946 triangles; candidate metadata matches the code reference.' -Attribution 'CC0 does not require attribution; courtesy credit may identify the source.' -Modification 'N/A — no model file is present or modified.' -Status 'UNVERIFIED ASSET — source/license page is verified, but the asset itself is absent and creator identity is not established.'

$lines.Add("")
$lines.Add("## Audit findings")
$lines.Add("")
$lines.Add("- 8 texture PNGs (256 × 256) and 15 audio files are present. Their per-file sources, creators, and licenses are not documented; the initial Git commit establishes when the repository received them, not who created them or under what terms.")
$lines.Add("- 3 project shader files and $($scriptFiles.Count) GDScript files are inventoried. The project has no root `LICENSE`, source-file copyright headers, or asset-specific license records. Do not assume the project is MIT-licensed because Godot is MIT-licensed.")
$lines.Add("- No project model `.glb`, font (`.ttf`/`.otf`), C# source/project, `.dll`, GDExtension, plugin manifest, or third-party framework file was found. Empty `.gitkeep` folders are not assets. The generated Godot engine notice does list the engine-bundled JetBrains Mono font and all engine components.")
$lines.Add("- `*.import` files are Godot import settings, not provenance or license evidence. No third-party asset was removed during this audit.")
$lines.Add("- `GreyboxOldHouseBuilder.gd` points at the optional tevy model and its reported 10,946-triangle LOD1. The source page verifies CC0 1.0, but the GLB is absent, so this project does not currently ship/use that file.")
$lines.Add('- README wording that called the audio "original" was removed because the repository did not prove authorship.')
$lines.Add("")
$lines.Add("## Follow-up before release")
$lines.Add("")
$lines.Add("1. Ask the asset supplier/project owner for source URLs, author identities, licenses, and any attribution terms for each of the 23 texture/audio files; confirm the right to redistribute them in a commercial game if that is intended.")
$lines.Add("2. Decide and document a license for project-authored source code after confirming ownership.")
$lines.Add('3. Keep `GODOT_COPYRIGHT.txt` in Windows exports. Regenerate it after changing the Godot version with `tools/generate_godot_copyright.gd`.')
$lines.Add('4. Update each entry from `UNVERIFIED` only when supporting source/license evidence is available.')

$outputPath = Join-Path $repoRoot "ASSET_CREDITS.md"
$lines | Set-Content -LiteralPath $outputPath -Encoding utf8
Write-Output "ASSET_REGISTER_GENERATED|textures=$($textureFiles.Count)|audio=$($audioFiles.Count)|shaders=$($shaderFiles.Count)|scripts=$($scriptFiles.Count)|output=$outputPath"

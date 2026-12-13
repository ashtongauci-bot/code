<#
.SYNOPSIS
  Read-only inventory of the structural software and APIs installed on this machine.
  Phase 1 of the Revit -> Load Takedown -> ETABS / RAM / Inducta RCC app.

.DESCRIPTION
  Changes nothing. Needs no admin rights. Makes no network calls.
  It reads:
    - the Windows "installed programs" registry keys (Revit, ETABS, RAM, Inducta, pyRevit, Python, ...)
    - registered COM ProgIDs whose names look like ETABS / CSI / RAM / Bentley / Inducta
    - API DLLs, Python API folders, help files (.chm/.pdf) and sample/template files
      inside the install folders of those programs
    - Python launchers and pyRevit, if present
  It writes one JSON file (default: software_inventory.json next to this script) and prints a summary.

  The JSON contains install paths, which can include your Windows user name. Look it over
  before you send it to anyone.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\inventory_installed_software.ps1
  powershell -ExecutionPolicy Bypass -File .\inventory_installed_software.ps1 -OutFile C:\temp\inv.json
#>
[CmdletBinding()]
param(
    [string]$OutFile = (Join-Path $PSScriptRoot 'software_inventory.json')
)

$ErrorActionPreference = 'SilentlyContinue'

$nameFilter = 'Revit|ETABS|SAP2000|SAFE|CSI|Computers and Structures|RAM Concept|RAM Structural|RAM SS|RAM Elements|RAM Connection|Bentley|Inducta|RCC|SLB|Space ?Gass|pyRevit|Dynamo|Python|Navisworks|AutoCAD'

# ---------------------------------------------------------------- installed programs
$uninstallRoots = @(
    'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
)
$programs = foreach ($root in $uninstallRoots) {
    Get-ItemProperty $root | Where-Object { $_.DisplayName -match $nameFilter } | ForEach-Object {
        [pscustomobject]@{
            DisplayName     = $_.DisplayName
            DisplayVersion  = $_.DisplayVersion
            Publisher       = $_.Publisher
            InstallLocation = $_.InstallLocation
            InstallDate     = $_.InstallDate
            RegistryHive    = ($root -split ':')[0]
        }
    }
}
$programs = $programs | Sort-Object DisplayName, DisplayVersion -Unique

# ---------------------------------------------------------------- COM ProgIDs
# Lists names only. Does not create or start any COM object.
$comProgIds = Get-ChildItem 'Registry::HKEY_CLASSES_ROOT' |
    Where-Object { $_.PSChildName -match '^(CSI|ETABS|SAP2000|SAFE|RAM|Bentley|Inducta)' } |
    ForEach-Object {
        $clsid = (Get-ItemProperty (Join-Path $_.PSPath 'CLSID')).'(default)'
        [pscustomobject]@{ ProgId = $_.PSChildName; CLSID = $clsid }
    }

# ---------------------------------------------------------------- install folders to scan
$candidateRoots = New-Object System.Collections.Generic.List[string]
foreach ($p in $programs) {
    if ($p.InstallLocation -and (Test-Path $p.InstallLocation)) { $candidateRoots.Add($p.InstallLocation.TrimEnd('\')) }
}
$pf   = $env:ProgramFiles
$pf86 = ${env:ProgramFiles(x86)}
$globs = @(
    "$pf\Autodesk\Revit *",
    "$pf\Computers and Structures\*",
    "$pf\Bentley\*",
    "$pf\Bentley\Engineering\*",
    "$pf86\Bentley\*",
    "$pf\Inducta*", "$pf86\Inducta*", "C:\Inducta*",
    "$pf\pyRevit*", "$env:APPDATA\pyRevit*"
)
foreach ($g in $globs) {
    Get-Item $g | Where-Object { $_.PSIsContainer } | ForEach-Object { $candidateRoots.Add($_.FullName) }
}
$candidateRoots = $candidateRoots | Sort-Object -Unique

# Files of interest: API assemblies, type libraries, Python API packages, help and samples.
$interesting = '(?i)(api|dataaccess|interop|v1\.dll$|\.tlb$|\.chm$|\.pdf$|sample|example|template|import|export|\.xls[xm]?$|\.csv$|\.py$|\.pyd$|\.whl$)'
$skipDirs    = '(?i)\\(Lang|Language|Localization|locale|Fonts|Textures|Materials|RVT\d{4}\\Libraries|Libraries\\|Samples\\Families)\\'

function Get-InterestingFiles([string]$root, [int]$maxDepth = 4, [int]$maxFiles = 400) {
    $rootDepth = ($root -split '\\').Count
    Get-ChildItem -LiteralPath $root -Recurse -File |
        Where-Object {
            (($_.FullName -split '\\').Count - $rootDepth) -le $maxDepth -and
            $_.FullName -notmatch $skipDirs -and
            $_.Name -match $interesting
        } |
        Select-Object -First $maxFiles |
        ForEach-Object {
            [pscustomobject]@{
                Path        = $_.FullName
                SizeKB      = [math]::Round($_.Length / 1KB, 1)
                FileVersion = $_.VersionInfo.FileVersion
                Modified    = $_.LastWriteTime.ToString('s')
            }
        }
}

$installScans = foreach ($r in $candidateRoots) {
    [pscustomobject]@{ Root = $r; Files = @(Get-InterestingFiles $r) }
}

# ---------------------------------------------------------------- Revit add-in manifests
$revitAddins = foreach ($base in @("$env:APPDATA\Autodesk\Revit\Addins", "$env:ProgramData\Autodesk\Revit\Addins")) {
    Get-ChildItem $base -Recurse -Filter *.addin | ForEach-Object {
        [pscustomobject]@{ Manifest = $_.FullName; RevitYear = $_.Directory.Name }
    }
}

# ---------------------------------------------------------------- Python and pyRevit
$python = [ordered]@{}
$pyLauncher = Get-Command py.exe
if ($pyLauncher) { $python.py_launcher_list = (& py -0p 2>&1 | Out-String).Trim() }
$pyExe = Get-Command python.exe
if ($pyExe) {
    $python.python_on_path = $pyExe.Source
    $python.python_version = (& python --version 2>&1 | Out-String).Trim()
}
$pyrevitCmd = Get-Command pyrevit.exe
if ($pyrevitCmd) {
    $python.pyrevit_cli = $pyrevitCmd.Source
    $python.pyrevit_env = (& pyrevit env 2>&1 | Out-String).Trim()
}

# ---------------------------------------------------------------- write out
$result = [ordered]@{
    generated_at   = (Get-Date).ToString('s')
    script_version = '0.1'
    machine        = [ordered]@{
        os           = (Get-CimInstance Win32_OperatingSystem).Caption
        os_build     = [Environment]::OSVersion.Version.ToString()
        ps_version   = $PSVersionTable.PSVersion.ToString()
        is_64bit_os  = [Environment]::Is64BitOperatingSystem
    }
    installed_programs = @($programs)
    com_progids        = @($comProgIds)
    install_scans      = @($installScans)
    revit_addins       = @($revitAddins)
    python             = $python
}
$result | ConvertTo-Json -Depth 6 | Set-Content -Path $OutFile -Encoding UTF8

# ---------------------------------------------------------------- summary
Write-Host ''
Write-Host '=== Installed programs (filtered) ===' -ForegroundColor Cyan
$programs | Format-Table DisplayName, DisplayVersion, Publisher -AutoSize | Out-String -Width 200 | Write-Host
Write-Host '=== COM ProgIDs (names only) ===' -ForegroundColor Cyan
if ($comProgIds) { $comProgIds | Format-Table -AutoSize | Out-String -Width 200 | Write-Host } else { Write-Host '(none found)' }
Write-Host '=== API / help files found ===' -ForegroundColor Cyan
foreach ($s in $installScans) {
    $hits = $s.Files | Where-Object { $_.Path -match '(?i)(api|dataaccess|\.chm$|\.tlb$)' }
    if ($hits) { Write-Host $s.Root -ForegroundColor Yellow; $hits | ForEach-Object { Write-Host "   $($_.Path)" } }
}
Write-Host ''
Write-Host "Full inventory written to: $OutFile" -ForegroundColor Green
Write-Host 'It contains install paths (which may include your user name). Review before sharing.'

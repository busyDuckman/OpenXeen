# OpenXeen first-time setup for Windows. Run it with `just setup`.
#
# Asks where the original game files and a JDK are, then writes openxeen.env in the repo root.
# It only looks inside this repo for game files, and downloads nothing unless you pick the
# download option (which puts a JDK in .jdk/ inside the repo).

$ErrorActionPreference = 'Stop'

$Root       = Split-Path -Parent $PSScriptRoot
$ConfigPath = Join-Path $Root 'openxeen.env'
$JdkDir     = Join-Path $Root '.jdk'
$MinJava    = 17
$SkipDirs   = @('.git', '.jdk', '.maven', '.m2', '.mvn', '.idea', 'target', 'src', 'doco', 'lib', 'scripts', 'node_modules')

# ---------------------------------------------------------------- helpers

function Read-Answer([string]$Prompt, [string]$Default = '') {
    if ($Default) { Write-Host -NoNewline "$Prompt [$Default]: " } else { Write-Host -NoNewline "${Prompt}: " }
    $line = [Console]::In.ReadLine()
    if ($null -eq $line) { Write-Host ''; throw 'Setup cancelled.' }
    $line = $line.Trim().Trim('"').Trim("'")
    if ($line) { return $line }
    return $Default
}

function Confirm-Answer([string]$Prompt, [bool]$Default) {
    $hint = if ($Default) { 'Y/n' } else { 'y/N' }
    $answer = Read-Answer "$Prompt ($hint)"
    if (-not $answer) { return $Default }
    return $answer -match '^(y|yes)$'
}

# Absolute path for something the user typed; relative paths are taken from the repo root.
function Resolve-UserPath([string]$Path) {
    if (-not [IO.Path]::IsPathRooted($Path)) { $Path = Join-Path $Root $Path }
    return [IO.Path]::GetFullPath($Path)
}

# Path as stored in openxeen.env: relative if inside the repo, forward slashes.
function Format-ConfigPath([string]$Path) {
    $full = [IO.Path]::GetFullPath($Path).TrimEnd('\')
    $rootFull = [IO.Path]::GetFullPath($Root).TrimEnd('\') + '\'
    if ($full.StartsWith($rootFull, [StringComparison]::OrdinalIgnoreCase)) {
        $full = $full.Substring($rootFull.Length)
    }
    return $full -replace '\\', '/'
}

# Path as shown to the user: ./ in front of paths inside the repo.
function Format-DisplayPath([string]$Path) {
    $p = Format-ConfigPath $Path
    if ([IO.Path]::IsPathRooted($p)) { return $p }
    return "./$p"
}

function Read-Config {
    $cfg = @{}
    if (Test-Path -LiteralPath $ConfigPath) {
        foreach ($line in Get-Content -LiteralPath $ConfigPath) {
            if ($line -match "^\s*([A-Z_]+)\s*=\s*'?(.*?)'?\s*$") { $cfg[$Matches[1]] = $Matches[2] }
        }
    }
    return $cfg
}

# ---------------------------------------------------------------- game files

function Test-GameDir([string]$Dir) {
    if (-not (Test-Path -LiteralPath $Dir -PathType Container)) { return $false }
    $names = @(Get-ChildItem -LiteralPath $Dir -File -Force -ErrorAction SilentlyContinue |
               ForEach-Object { $_.Name.ToUpperInvariant() })
    $hasCc  = @($names | Where-Object { $_.EndsWith('.CC') }).Count -gt 0
    $hasCur = @($names | Where-Object { $_.EndsWith('.CUR') }).Count -gt 0
    return ($hasCc -and $hasCur) -or ($names -contains 'MM3.CC')
}

function Get-GameNames([string]$Dir) {
    $names = @(Get-ChildItem -LiteralPath $Dir -File -Force | ForEach-Object { $_.Name.ToUpperInvariant() })
    $games = @()
    if ($names -contains 'MM3.CC')  { $games += 'MM3' }
    if ($names -contains 'XEEN.CC') { $games += 'MM4' }
    if ($names -contains 'DARK.CC') { $games += 'MM5' }
    if ($games.Count -eq 0) { return 'unrecognised .cc files' }
    return $games -join ', '
}

# Searches the repo only (no links/junctions followed, build and tool folders skipped).
function Find-GameDirs {
    $found = @()
    $pending = New-Object System.Collections.Queue
    $pending.Enqueue(@($Root, 0))
    while ($pending.Count -gt 0) {
        $dir, $depth = $pending.Dequeue()
        if (Test-GameDir $dir) { $found += $dir }
        if ($depth -ge 4) { continue }
        Get-ChildItem -LiteralPath $dir -Directory -Force -ErrorAction SilentlyContinue |
            Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) -and ($SkipDirs -notcontains $_.Name) } |
            ForEach-Object { $pending.Enqueue(@($_.FullName, ($depth + 1))) }
    }
    return $found
}

function Read-GameDirPath {
    while ($true) {
        $answer = Read-Answer 'Path to the folder with the game files (blank to cancel)'
        if (-not $answer) { throw 'Setup cancelled.' }
        $dir = Resolve-UserPath $answer
        if (Test-GameDir $dir) { return $dir }
        Write-Host "  $dir has no .cc + .cur files (or MM3.CC). Try again." -ForegroundColor Yellow
    }
}

function Select-GameDir([string]$Current) {
    Write-Host ''
    Write-Host '== Game files ==' -ForegroundColor Cyan
    $candidates = @(Find-GameDirs)

    if ($candidates.Count -eq 0) {
        Write-Host 'No folder with .cc and .cur files was found in the repo.'
        Write-Host 'Copy your original game files (e.g. XEEN.CC, XEEN.CUR, DARK.CC, DARK.CUR) into mam_files/,'
        Write-Host 'or give the path to where they are.'
        return Read-GameDirPath
    }

    if ($candidates.Count -eq 1) {
        $dir = $candidates[0]
        if (Confirm-Answer "Use the M&M files found in $(Format-DisplayPath $dir) ($(Get-GameNames $dir))?" $true) { return $dir }
        return Read-GameDirPath
    }

    $default = 1
    for ($i = 0; $i -lt $candidates.Count; $i++) {
        $dir = $candidates[$i]
        if ($Current -and ((Format-ConfigPath $dir) -eq $Current)) { $default = $i + 1 }
        Write-Host "  [$($i + 1)] $(Format-DisplayPath $dir) ($(Get-GameNames $dir))"
    }
    while ($true) {
        $answer = Read-Answer "Choose 1-$($candidates.Count), or type a path" "$default"
        if ($answer -match '^\d+$' -and [int]$answer -ge 1 -and [int]$answer -le $candidates.Count) {
            return $candidates[[int]$answer - 1]
        }
        $dir = Resolve-UserPath $answer
        if (Test-GameDir $dir) { return $dir }
        Write-Host "  Not a choice or a game folder: $answer" -ForegroundColor Yellow
    }
}

# ---------------------------------------------------------------- JDK

# Runs java to find its home and major version. Returns $null if it is not a working java.
function Get-JavaInfo([string]$JavaExe) {
    if (-not $JavaExe -or -not (Test-Path -LiteralPath $JavaExe -PathType Leaf)) { return $null }
    $ErrorActionPreference = 'Continue'
    $out = & $JavaExe -XshowSettings:properties -version 2>&1 | ForEach-Object { "$_" }
    $javaHome = $out | Where-Object { $_ -match '^\s*java\.home = (.+)$' } | Select-Object -First 1
    $spec     = $out | Where-Object { $_ -match '^\s*java\.specification\.version = (.+)$' } | Select-Object -First 1
    $version  = $out | Where-Object { $_ -match '^\s*java\.version = (.+)$' } | Select-Object -First 1
    if (-not $javaHome -or -not $spec) { return $null }
    $javaHome = ($javaHome -replace '^\s*java\.home = ', '').Trim()
    $spec     = ($spec -replace '^\s*java\.specification\.version = ', '').Trim() -replace '^1\.', ''
    $version  = ($version -replace '^\s*java\.version = ', '').Trim()
    return @{ Home = $javaHome; Major = [int]($spec -split '\.')[0]; Version = $version }
}

function Get-JdkInfo([string]$JdkHome) {
    if (-not $JdkHome) { return $null }
    return Get-JavaInfo (Join-Path (Resolve-UserPath $JdkHome) 'bin\java.exe')
}

function Format-Java($Info) { return "$($Info.Home) (Java $($Info.Version))" }

function Read-JdkPath {
    while ($true) {
        $answer = Read-Answer 'Path to a JDK folder (blank to go back)'
        if (-not $answer) { return $null }
        $path = Resolve-UserPath $answer
        if ((Split-Path -Leaf $path) -ieq 'java.exe') { $path = Split-Path -Parent (Split-Path -Parent $path) }
        elseif ((Split-Path -Leaf $path) -ieq 'bin') { $path = Split-Path -Parent $path }
        $info = Get-JdkInfo $path
        if (-not $info) { Write-Host "  No working bin\java.exe under $path" -ForegroundColor Yellow; continue }
        if ($info.Major -lt $MinJava) { Write-Host "  That is Java $($info.Major); OpenXeen needs $MinJava or newer." -ForegroundColor Yellow; continue }
        return $info
    }
}

function Find-RepoJdk {
    if (-not (Test-Path -LiteralPath $JdkDir)) { return $null }
    foreach ($d in Get-ChildItem -LiteralPath $JdkDir -Directory | Sort-Object Name -Descending) {
        $info = Get-JdkInfo $d.FullName
        if ($info -and $info.Major -ge $MinJava) { return $info }
    }
    return $null
}

# Downloads Eclipse Temurin into .jdk/ in the repo, after asking. Checks the SHA-256.
function Get-TemurinJdk {
    $arch = switch ($env:PROCESSOR_ARCHITECTURE) {
        'AMD64' { 'x64' }
        'ARM64' { 'aarch64' }
        default { throw "No Temurin download for processor architecture $($env:PROCESSOR_ARCHITECTURE)." }
    }
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $api = "https://api.adoptium.net/v3/assets/latest/$MinJava/hotspot?os=windows&architecture=$arch&image_type=jdk&vendor=eclipse"
    $asset = @(Invoke-RestMethod -Uri $api -UseBasicParsing)[0]
    $pkg = $asset.binary.package
    $sizeMb = [math]::Round($pkg.size / 1MB)

    if (-not (Confirm-Answer "Download $($pkg.name) ($sizeMb MB) from adoptium.net into $JdkDir ?" $false)) { return $null }

    New-Item -ItemType Directory -Force -Path $JdkDir | Out-Null
    $archive = Join-Path $JdkDir $pkg.name
    Write-Host '  Downloading...'
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest -Uri $pkg.link -OutFile $archive -UseBasicParsing
    $hash = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash
    if ($hash -ne $pkg.checksum.ToUpperInvariant()) {
        Remove-Item -LiteralPath $archive
        throw 'The downloaded JDK failed its SHA-256 check; it has been discarded.'
    }
    Write-Host '  Unpacking...'
    Expand-Archive -LiteralPath $archive -DestinationPath $JdkDir -Force
    Remove-Item -LiteralPath $archive

    $info = Get-JdkInfo (Join-Path $JdkDir $asset.release_name)
    if (-not $info) { $info = Find-RepoJdk }
    if (-not $info) { throw "Unpacked the JDK but could not find bin\java.exe under $JdkDir." }
    return $info
}

function Select-Jdk([string]$Current) {
    Write-Host ''
    Write-Host "== JDK ($MinJava or newer) ==" -ForegroundColor Cyan

    $options = @()
    $currentInfo = Get-JdkInfo $Current
    if ($currentInfo -and $currentInfo.Major -ge $MinJava) {
        $options += @{ Label = "Keep the current one: $(Format-Java $currentInfo)"; Info = $currentInfo }
    }
    $repoInfo = Find-RepoJdk
    if ($repoInfo -and -not ($currentInfo -and $currentInfo.Home -eq $repoInfo.Home)) {
        $options += @{ Label = "Use the JDK already in .jdk: $(Format-Java $repoInfo)"; Info = $repoInfo }
    }
    $onPath = Get-Command java.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    $pathInfo = if ($onPath) { Get-JavaInfo $onPath.Source } else { $null }
    if (-not $pathInfo) {
        Write-Host '  (no java on PATH)'
    } elseif ($pathInfo.Major -lt $MinJava) {
        Write-Host "  (java on PATH is Java $($pathInfo.Version), too old)"
    } else {
        $options += @{ Label = "Use the java on PATH: $(Format-Java $pathInfo)"; Info = $pathInfo }
    }
    $options += @{ Label = 'Enter the path to a JDK'; Action = 'enter' }
    $options += @{ Label = "Download Eclipse Temurin $MinJava into .jdk/ in this repo"; Action = 'download' }

    for ($i = 0; $i -lt $options.Count; $i++) { Write-Host "  [$($i + 1)] $($options[$i].Label)" }

    while ($true) {
        $answer = Read-Answer "Choose 1-$($options.Count)" '1'
        if (-not ($answer -match '^\d+$') -or [int]$answer -lt 1 -or [int]$answer -gt $options.Count) { continue }
        $choice = $options[[int]$answer - 1]
        if ($choice.Info) { return $choice.Info }
        $info = if ($choice.Action -eq 'enter') { Read-JdkPath } else { Get-TemurinJdk }
        if ($info) { return $info }
    }
}

# ---------------------------------------------------------------- main

try {
    Write-Host 'OpenXeen setup. Settings are saved to openxeen.env (not tracked by git).'
    $cfg = Read-Config

    $gameDir = Select-GameDir $cfg['OPENXEEN_MAM_DIR']
    $jdk = Select-Jdk $cfg['OPENXEEN_JDK']

    $mamValue = Format-ConfigPath $gameDir
    $jdkValue = Format-ConfigPath $jdk.Home
    if (($mamValue + $jdkValue).Contains("'")) { throw "Paths containing ' are not supported." }

    $lines = @(
        '# OpenXeen local settings, written by `just setup`. Re-run `just setup` to change them.',
        "OPENXEEN_MAM_DIR='$mamValue'",
        "OPENXEEN_JDK='$jdkValue'"
    )
    [IO.File]::WriteAllLines($ConfigPath, $lines, (New-Object Text.UTF8Encoding $false))

    Write-Host ''
    Write-Host "Saved openxeen.env: game files = $mamValue, JDK = $jdkValue" -ForegroundColor Green
    Write-Host 'Building next. The first build downloads Maven into .maven/ and libraries into .m2/ (about 40 MB).'
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

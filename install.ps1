# Installs Zhu on Windows.
#
#   irm https://zhu.jeetizee.dev/install.ps1 | iex
#   & ([scriptblock]::Create((irm https://zhu.jeetizee.dev/install.ps1))) -Version v2027.01.01
#
# The checksum comes from this site and the archive from GitHub Releases, so a
# changed archive on GitHub alone is rejected. The two variables are for tests.
[CmdletBinding()]
param([string]$Version, [switch]$Check)
# A child scope: `iex` runs in the caller's scope, so settings must not leak.
& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    $architecture = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
    if ($env:OS -ne 'Windows_NT' -or $architecture -ne 'AMD64') { throw 'zhu install: requires x64 Windows.' }
    $site = if ($env:ZHU_SITE_URL) { $env:ZHU_SITE_URL } else { 'https://zhu.jeetizee.dev' }
    $downloads = if ($env:ZHU_DOWNLOAD_URL) { $env:ZHU_DOWNLOAD_URL } else { 'https://github.com/tizee/zhu-release/releases/download' }
    $bin = Join-Path $env:LOCALAPPDATA 'Programs\Zhu'
    $target = Join-Path $bin 'zhu.exe'
    $work = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
    $null = [IO.Directory]::CreateDirectory($work)
    $candidate = $null
    try {
        $list = Join-Path $work 'releases.txt'
        Invoke-WebRequest -UseBasicParsing -Uri "$site/releases.txt" -OutFile $list
        $row = [IO.File]::ReadAllLines($list) | ForEach-Object { , ($_ -split ' ') } |
            Where-Object { $_.Count -eq 4 -and (!$Version -or $_[0] -ceq $Version) } | Select-Object -First 1
        if (!$row) { throw "zhu install: $(if ($Version) { $Version } else { 'the first release' }) is not available." }
        if ($Check) { Write-Output "Available: $($row[0])"; return }

        Write-Output "Downloading Zhu $($row[0])"
        $archive = Join-Path $work 'zhu.zip'
        Invoke-WebRequest -UseBasicParsing -Uri "$downloads/$($row[0])/zhu-windows-x86_64.zip" -OutFile $archive
        if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $row[3]) {
            throw 'zhu install: checksum mismatch. Nothing was installed.'
        }
        $null = [IO.Directory]::CreateDirectory($bin)
        $candidate = Join-Path $bin ('.zhu-' + [guid]::NewGuid() + '.exe')
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $zip = [IO.Compression.ZipFile]::OpenRead($archive)
        try { [IO.Compression.ZipFileExtensions]::ExtractToFile($zip.GetEntry('zhu.exe'), $candidate) } finally { $zip.Dispose() }
        & $candidate --version
        if ($LASTEXITCODE -ne 0) { throw 'zhu install: the new version does not start. Nothing was installed.' }
        if ([IO.File]::Exists($target)) {
            # Windows cannot replace a running program.
            if (Get-Process -Name zhu -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $target }) {
                throw 'zhu install: Zhu is running. Close it, run "zhu host stop" and try again.'
            }
            [IO.File]::Replace($candidate, $target, "$candidate.old")
            [IO.File]::Delete("$candidate.old")
        } else { [IO.File]::Move($candidate, $target) }
        Write-Output "Installed $target"
        if (($env:Path -split ';') -notcontains $bin) { Write-Output "Add $bin to your user PATH, then open a new terminal." }
    } finally {
        if ($candidate -and [IO.File]::Exists($candidate)) { [IO.File]::Delete($candidate) }
        [IO.Directory]::Delete($work, $true)
    }
}

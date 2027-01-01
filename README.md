# Zhu 祝

A native coding agent for your terminal. Any model, your approval, local sessions.

[Website](https://zhu.jeetizee.dev) · [Docs](https://zhu.jeetizee.dev/docs/) · [Releases](https://github.com/tizee/zhu-release/releases) · [中文](README.zh-CN.md)

## Install

macOS (Apple Silicon) and Linux (x86_64, glibc 2.36+):

```sh
curl -fsSL https://zhu.jeetizee.dev/install.sh | sh
```

Windows (x64), in PowerShell:

```powershell
irm https://zhu.jeetizee.dev/install.ps1 | iex
```

Or give your coding agent this prompt. It reads [install.md](install.md) and picks a directory on your `PATH`:

```text
Install Zhu from https://zhu.jeetizee.dev/install.md
```

Run the same command to update. Then follow the [quick start](https://zhu.jeetizee.dev/docs/).

A specific version, also to roll back:

```sh
curl -fsSL https://zhu.jeetizee.dev/install.sh | sh -s -- --version v2027.01.01
```

```powershell
& ([scriptblock]::Create((irm https://zhu.jeetizee.dev/install.ps1))) -Version v2027.01.01
```

Another directory. Use the same one for each update:

```sh
curl -fsSL https://zhu.jeetizee.dev/install.sh | ZHU_INSTALL_DIR="$HOME/bin" sh
```

```powershell
$env:ZHU_INSTALL_DIR = 'D:\Tools'; irm https://zhu.jeetizee.dev/install.ps1 | iex
```

## Versions

Tags use the date and Git commit reported by `zhu --version`, prefixed with `v`.
The first release keeps its original tag `v2027.01.01`. When upgrading from it,
finish your sessions and stop the old host with `zhu host stop` before installing.
Follow the startup instructions to move settings to `~/.config/zhu` and data to
`~/.zhu`. Move project settings to `.agents/zhu/` and skills to `.agents/skills/`.

## Install by hand

Download the archive for your system and `SHA256SUMS` from a [release](https://github.com/tizee/zhu-release/releases), then check the archive:

```sh
shasum -a 256 --ignore-missing -c SHA256SUMS     # macOS
sha256sum --ignore-missing -c SHA256SUMS         # Linux
```

```powershell
Get-FileHash zhu-windows-x86_64.zip              # compare with SHA256SUMS
```

Extract `zhu` (or `zhu.exe`) into a directory on your `PATH`. These binaries have no Apple or Microsoft publisher signature, so a download in a browser can trigger a system warning.

## This repository

It holds the installers, the version list and the releases. The source code of Zhu is not public.

| File | Use |
|---|---|
| `install.sh`, `install.ps1` | The installers that the website serves |
| `install.md` | Install instructions for coding agents |
| `releases.txt` | Versions with the SHA-256 of each archive: macOS, Linux, Windows. The installers check against the copy on the website |
| `LICENSE` | Terms for the compiled programs |

Zhu is free to use, also at work. You may not modify, redistribute or sell it. It comes without support or warranty; see [LICENSE](LICENSE). Each archive includes the notices of its third-party components.

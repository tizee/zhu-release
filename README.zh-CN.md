# Zhu 祝

终端里的原生编程 agent。模型任选，操作由你批准，会话留在本机。

[官网](https://zhu.jeetizee.dev/zh/) · [文档](https://zhu.jeetizee.dev/zh/docs/) · [版本发布](https://github.com/tizee/zhu-release/releases) · [English](README.md)

## 安装

macOS（Apple Silicon）和 Linux（x86_64，glibc 2.36+）：

```sh
curl -fsSL https://zhu.jeetizee.dev/install.sh | sh
```

Windows（x64），在 PowerShell 中：

```powershell
irm https://zhu.jeetizee.dev/install.ps1 | iex
```

也可以把这句话发给你的编程 agent。它会阅读 [install.md](install.md)，并选一个已在 `PATH` 中的目录：

```text
按 https://zhu.jeetizee.dev/install.md 帮我安装 Zhu
```

再运行一次同样的命令即可更新。接下来请看[快速开始](https://zhu.jeetizee.dev/zh/docs/)。

安装指定版本，也可用来回滚：

```sh
curl -fsSL https://zhu.jeetizee.dev/install.sh | sh -s -- --version v2027.01.01
```

```powershell
& ([scriptblock]::Create((irm https://zhu.jeetizee.dev/install.ps1))) -Version v2027.01.01
```

安装到其他目录。以后更新时也要用同一个目录：

```sh
curl -fsSL https://zhu.jeetizee.dev/install.sh | ZHU_INSTALL_DIR="$HOME/bin" sh
```

```powershell
$env:ZHU_INSTALL_DIR = 'D:\Tools'; irm https://zhu.jeetizee.dev/install.ps1 | iex
```

## 版本

发布标签是 `v` 加上 `zhu --version` 显示的日期和 Git 提交号。
首版保留原标签 `v2027.01.01`。从首版升级时，先结束会话，执行 `zhu host stop`，再安装。
按启动提示将配置迁到 `~/.config/zhu`，数据迁到 `~/.zhu`。
项目配置放在 `.agents/zhu/`，技能放在 `.agents/skills/`。

## 手动安装

从[版本发布](https://github.com/tizee/zhu-release/releases)下载对应系统的压缩包和 `SHA256SUMS`，然后核对：

```sh
shasum -a 256 --ignore-missing -c SHA256SUMS     # macOS
sha256sum --ignore-missing -c SHA256SUMS         # Linux
```

```powershell
Get-FileHash zhu-windows-x86_64.zip              # 与 SHA256SUMS 对照
```

把 `zhu`（或 `zhu.exe`）解压到 `PATH` 中的目录。二进制文件没有 Apple 或 Microsoft 的发布者签名，用浏览器下载时系统可能会警告。

## 关于本仓库

这里存放安装脚本、版本列表和发布文件。Zhu 的源码不公开。

| 文件 | 用途 |
|---|---|
| `install.sh`、`install.ps1` | 官网提供的安装脚本 |
| `install.md` | 给编程 agent 的安装说明（英文） |
| `releases.txt` | 各版本及压缩包的 SHA-256，依次为 macOS、Linux、Windows。安装脚本以官网上的副本为准 |
| `LICENSE` | 程序的使用条款（英文） |

Zhu 可免费使用，包括用于工作。不得修改、转发或出售。不提供支持和担保，详见 [LICENSE](LICENSE)。每个压缩包都附带第三方组件的许可证。

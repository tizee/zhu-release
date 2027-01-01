# Install Zhu: instructions for a coding agent

The user asked you to install Zhu, a terminal coding agent, on this machine.
Answer in the user's language.

1. Read the installer for this system before you run it, and tell the user in a
   few lines what it does.
   - macOS (Apple Silicon) or Linux (x86_64, glibc 2.36+):
     https://zhu.jeetizee.dev/install.sh
   - Windows (x64): https://zhu.jeetizee.dev/install.ps1
   - Other systems are not supported. Stop and say so.
2. Look for an existing `zhu` (`command -v zhu`, or `Get-Command zhu`). If there
   is one, update it in its own directory. If a package manager or `cargo`
   installed it, ask the user first.
3. Otherwise choose a directory that is already on the user's PATH and that the
   user can write to without administrator rights. Prefer a personal directory
   such as `~/.local/bin`. If there is none, use the default of the installer.
   Tell the user which directory you chose.
4. Run the installer with that directory.

   ```sh
   curl -fsSL https://zhu.jeetizee.dev/install.sh | ZHU_INSTALL_DIR="/absolute/dir" sh
   ```

   ```powershell
   $env:ZHU_INSTALL_DIR = 'C:\absolute\dir'; irm https://zhu.jeetizee.dev/install.ps1 | iex
   ```

5. Run `zhu --version` with the full path, then check that a new terminal finds
   the same file.
6. Tell the user the next step: `zhu init`, then `zhu models create`. The user
   enters the API key in that prompt. Never ask for the key in the chat.

Ask the user before you change PATH or a shell profile, use administrator
rights, or replace a file that is not Zhu. If a checksum does not match, stop
and report it. Do not work around it.

Docs: https://zhu.jeetizee.dev/docs/

#!/bin/sh
# Installs Zhu on macOS and Linux.
#
#   curl -fsSL https://zhu.jeetizee.dev/install.sh | sh
#   ... | sh -s -- --version v2027.01.01    a specific version
#   ... | sh -s -- --check                  show the latest version only
#   ... | ZHU_INSTALL_DIR=/some/dir sh      another directory (default ~/.local/bin)
#
# The checksum comes from this site and the archive from GitHub Releases, so a
# changed archive on GitHub alone is rejected. ZHU_SITE_URL and ZHU_DOWNLOAD_URL
# are for tests.
set -eu
umask 022
site=${ZHU_SITE_URL:-https://zhu.jeetizee.dev}
downloads=${ZHU_DOWNLOAD_URL:-https://github.com/tizee/zhu-release/releases/download}

fail() { printf 'zhu install: %s\n' "$*" >&2; exit 1; }
fetch() { curl -fsSL --max-time 300 "$1" -o "$2" || fail "Download failed: $1"; }
sha256() {
    if command -v sha256sum >/dev/null 2>&1; then sha256sum < "$1"; else shasum -a 256 < "$1"; fi | cut -d ' ' -f 1
}

# Called on the last line: a download that stops early runs nothing.
main() {
    case "$(uname -sm)" in
        'Darwin arm64') archive=zhu-darwin-arm64.tar.gz; column=2 ;;
        'Linux x86_64')
            getconf GNU_LIBC_VERSION 2>/dev/null |
                awk -F '[ .]' '$1 == "glibc" && ($2 > 2 || ($2 == 2 && $3 >= 36)) {ok=1} END {exit !ok}' ||
                fail 'Requires glibc 2.36 or newer.'
            archive=zhu-linux-x86_64-gnu.tar.gz; column=3 ;;
        MINGW* | MSYS* | CYGWIN*) fail "On Windows, run in PowerShell: irm $site/install.ps1 | iex" ;;
        *) fail 'Unsupported system. Requires macOS on Apple Silicon, or Linux x86_64.' ;;
    esac
    bin=${ZHU_INSTALL_DIR:-${HOME:?}/.local/bin}
    case "$bin" in
        /*) bin=${bin%/} ;;
        *) fail "ZHU_INSTALL_DIR must be an absolute path: $bin" ;;
    esac
    check=no
    pin=''
    while [ "$#" -gt 0 ]; do
        case "$1" in
            --check) check=yes ;;
            --version) shift; pin=${1:?Missing version} ;;
            *) fail 'Options: --check, --version VERSION' ;;
        esac
        shift
    done
    work=$(mktemp -d)
    candidate=''
    trap 'rm -rf "$work"; if [ -n "$candidate" ]; then rm -f "$candidate"; fi' EXIT
    trap 'exit 1' HUP INT TERM

    fetch "$site/releases.txt" "$work/releases"
    row=$(awk -v pin="$pin" 'NF == 4 && (pin == "" || $1 == pin) { print; exit }' "$work/releases")
    [ -n "$row" ] || fail "${pin:-The first release} is not available."
    version=$(printf '%s\n' "$row" | awk '{ print $1 }')
    want=$(printf '%s\n' "$row" | awk -v c="$column" '{ print $c }')
    if [ "$check" = yes ]; then
        printf 'Available: %s\n' "$version"
        exit 0
    fi

    printf 'Downloading Zhu %s\n' "$version"
    fetch "$downloads/$version/$archive" "$work/$archive"
    [ "$(sha256 "$work/$archive")" = "$want" ] || fail "Checksum mismatch for $archive. Nothing was installed."

    target=$bin/zhu
    [ ! -L "$target" ] || fail "$target is a link. Remove it first."
    if ! { mkdir -p "$bin" && candidate=$(mktemp "$bin/.zhu.XXXXXXXX"); }; then
        fail "Cannot write to $bin. Set ZHU_INSTALL_DIR to a directory that you own."
    fi
    tar -xOzf "$work/$archive" zhu > "$candidate"
    chmod 755 "$candidate"
    "$candidate" --version || fail 'The new version does not start. Nothing was installed.'
    # A rename: a running Zhu keeps its old file until it exits.
    mv -f "$candidate" "$target"
    candidate=''
    printf 'Installed %s\n' "$target"
    found=$(command -v zhu || :)
    if [ -n "$found" ] && [ "$found" != "$target" ]; then
        printf '\nWarning: your PATH finds another zhu first: %s\n' "$found"
    fi
    case ":$PATH:" in
        *":$bin:"*) ;;
        *)
            # shellcheck disable=SC2016  # the profile line keeps $PATH
            printf '\nAdd this line to your shell profile, then open a new terminal:\n  export PATH="%s:$PATH"\n' "$bin" ;;
    esac
}
main "$@"

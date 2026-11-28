#!/usr/bin/env bash
# Bootstrap nvim/tmux/zsh setup on a fresh Linux box. Works without sudo:
# everything that can be is installed user-local under ~/.local.
# Idempotent: safe to re-run. Undo with ./uninstall.sh
#
#   NO_SUDO=1 ./install.sh     # skip the package-manager step even if sudo works
set -euo pipefail

# ---------- pinned versions ----------
NVIM_VERSION=v0.12.6
FZF_VERSION=0.75.0
RG_VERSION=16.0.0
FD_VERSION=v10.5.2
NERDFONT_VERSION=v3.5.1
CLANG_FORMAT_VERSION=23.1.5   # PyPI wheels (static binaries, no pip needed)
CLANG_TIDY_VERSION=23.1.4
CLANGD_VERSION=22.1.1

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="$HOME/.local/bin"
OPT="$HOME/.local/opt"
FONTS="$HOME/.local/share/fonts"
MANIFEST="$HOME/.local/share/dotfiles-manifest"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$BIN" "$OPT" "$FONTS" "$(dirname "$MANIFEST")" "$HOME/.config" "$HOME/.zsh/cache" "$HOME/.config/clangd"
touch "$MANIFEST"
export PATH="$BIN:$PATH"
INSTALLED=() SKIPPED=() WARNINGS=()
log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!! \033[0m %s\n' "$*"; WARNINGS+=("$*"); }
have() { command -v "$1" >/dev/null 2>&1; }
record() { grep -qxF "$1" "$MANIFEST" || echo "$1" >>"$MANIFEST"; }
# ver_ge A B : is version A >= B
ver_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -n1)" = "$2" ]; }
fetch() { curl -fsSL --retry 3 -o "$2" "$1"; }
unzip_to() { # unzip without requiring the unzip binary
  if have unzip; then unzip -qo "$1" -d "$2"; else python3 -m zipfile -e "$1" "$2"; fi
}
link_bin() { ln -sfn "$1" "$BIN/$2"; record "$BIN/$2"; }

# nvim data dirs that don't exist yet are ours to remove on uninstall
for d in "$HOME/.cache/nvim" "$HOME/.local/state/nvim" "$HOME/.local/share/nvim"; do
  [ -e "$d" ] || record "$d"
done

for t in git curl tar; do have "$t" || { echo "ERROR: '$t' is required" >&2; exit 1; }; done

case "$(uname -m)" in
  x86_64|amd64)  ARCH=x86_64; GOARCH=amd64 ;;
  aarch64|arm64) ARCH=aarch64; GOARCH=arm64 ;;
  *) echo "ERROR: unsupported arch $(uname -m)" >&2; exit 1 ;;
esac
NVIM_ARCH=$([ "$ARCH" = x86_64 ] && echo x86_64 || echo arm64)

# ---------- 1. system packages (only if sudo works) ----------
SUDO=""
if [ "${NO_SUDO:-0}" != 1 ]; then
  if [ "$(id -u)" = 0 ]; then SUDO=" "
  elif have sudo && sudo -n true 2>/dev/null; then SUDO="sudo"
  elif have sudo && [ -t 0 ]; then
    log "sudo may prompt for a password (Ctrl-C to skip system packages)"
    sudo -v && SUDO="sudo" || true
  fi
fi

if [ -n "$SUDO" ]; then
  log "Installing system packages"
  if have apt-get; then
    $SUDO apt-get update -qq || true
    for p in zsh tmux git curl unzip xclip wl-clipboard fontconfig build-essential python3; do
      $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "$p" >/dev/null || warn "apt: failed to install $p"
    done
  elif have dnf; then
    for p in zsh tmux git curl unzip xclip wl-clipboard fontconfig gcc make python3; do
      $SUDO dnf install -y -q "$p" || warn "dnf: failed to install $p"
    done
  elif have pacman; then
    $SUDO pacman -Sy --noconfirm --needed zsh tmux git curl unzip xclip wl-clipboard fontconfig base-devel python \
      || warn "pacman install had failures"
  else
    warn "No known package manager; skipping system packages"
  fi
else
  log "No sudo: skipping system packages (zsh/tmux/xclip must already exist)"
fi

# ---------- 2. user-local tools ----------
# nvim
cur=$(nvim --version 2>/dev/null | head -n1 | sed -n 's/^NVIM v\([0-9.]*\).*/\1/p' || true)
if [ -n "$cur" ] && ver_ge "$cur" 0.12.0; then SKIPPED+=("nvim $cur")
else
  log "Installing neovim $NVIM_VERSION"
  fetch "https://github.com/neovim/neovim/releases/download/$NVIM_VERSION/nvim-linux-$NVIM_ARCH.tar.gz" "$TMP/nvim.tgz"
  rm -rf "$OPT/nvim"; mkdir -p "$OPT/nvim"
  tar -xzf "$TMP/nvim.tgz" -C "$OPT/nvim" --strip-components=1
  record "$OPT/nvim"; link_bin "$OPT/nvim/bin/nvim" nvim
  INSTALLED+=("nvim $NVIM_VERSION")
fi

# fzf (need >= 0.48 for `fzf --zsh`)
cur=$(fzf --version 2>/dev/null | awk '{print $1}' || true)
if [ -n "$cur" ] && ver_ge "$cur" 0.48.0; then SKIPPED+=("fzf $cur")
else
  log "Installing fzf $FZF_VERSION"
  fetch "https://github.com/junegunn/fzf/releases/download/v$FZF_VERSION/fzf-$FZF_VERSION-linux_$GOARCH.tar.gz" "$TMP/fzf.tgz"
  tar -xzf "$TMP/fzf.tgz" -C "$BIN" fzf; record "$BIN/fzf"
  INSTALLED+=("fzf $FZF_VERSION")
fi

# ripgrep
if have rg; then SKIPPED+=("rg")
else
  log "Installing ripgrep $RG_VERSION"
  d="ripgrep-$RG_VERSION-$ARCH-unknown-linux-musl"
  fetch "https://github.com/BurntSushi/ripgrep/releases/download/$RG_VERSION/$d.tar.gz" "$TMP/rg.tgz"
  tar -xzf "$TMP/rg.tgz" -C "$TMP" && install -m755 "$TMP/$d/rg" "$BIN/rg"; record "$BIN/rg"
  INSTALLED+=("rg $RG_VERSION")
fi

# fd (Debian/Ubuntu ship it as fdfind)
if have fd; then SKIPPED+=("fd")
elif have fdfind; then link_bin "$(command -v fdfind)" fd; SKIPPED+=("fd (linked fdfind)")
else
  log "Installing fd $FD_VERSION"
  d="fd-$FD_VERSION-$ARCH-unknown-linux-musl"
  fetch "https://github.com/sharkdp/fd/releases/download/$FD_VERSION/$d.tar.gz" "$TMP/fd.tgz"
  tar -xzf "$TMP/fd.tgz" -C "$TMP" && install -m755 "$TMP/$d/fd" "$BIN/fd"; record "$BIN/fd"
  INSTALLED+=("fd $FD_VERSION")
fi

# clang tools from PyPI wheels: a wheel is just a zip holding a static binary
install_wheel_tool() { # <pypi-name> <version> <module> <binary>
  local name=$1 ver=$2 mod=$3 bin=$4
  if have "$bin"; then SKIPPED+=("$bin"); return; fi
  if ! have python3; then warn "python3 missing; cannot install $bin"; return; fi
  log "Installing $bin $ver"
  local url
  url=$(curl -fsSL "https://pypi.org/pypi/$name/$ver/json" | python3 -c '
import json,sys
arch=sys.argv[1]
for u in json.load(sys.stdin)["urls"]:
    f=u["filename"]
    if f.endswith(".whl") and "manylinux" in f and arch in f:
        print(u["url"]); break' "$ARCH") || true
  if [ -z "$url" ]; then warn "no $name wheel for $ARCH"; return; fi
  fetch "$url" "$TMP/$name.whl"
  rm -rf "$OPT/$name"; mkdir -p "$OPT/$name"
  unzip_to "$TMP/$name.whl" "$OPT/$name"
  chmod +x "$OPT/$name/$mod/data/bin/"*
  record "$OPT/$name"; link_bin "$OPT/$name/$mod/data/bin/$bin" "$bin"
  INSTALLED+=("$bin $ver")
}
install_wheel_tool clangd       "$CLANGD_VERSION"       clangd       clangd
install_wheel_tool clang-format "$CLANG_FORMAT_VERSION" clang_format clang-format
install_wheel_tool clang-tidy   "$CLANG_TIDY_VERSION"   clang_tidy   clang-tidy

# ---------- 3. Nerd Font ----------
if ls "$FONTS"/JetBrainsMonoNerdFont-*.ttf >/dev/null 2>&1; then SKIPPED+=("JetBrainsMono Nerd Font")
else
  log "Installing JetBrainsMono Nerd Font"
  fetch "https://github.com/ryanoasis/nerd-fonts/releases/download/$NERDFONT_VERSION/JetBrainsMono.zip" "$TMP/font.zip"
  mkdir -p "$TMP/font" && unzip_to "$TMP/font.zip" "$TMP/font"
  for f in "$TMP"/font/JetBrainsMonoNerdFont-*.ttf; do
    cp "$f" "$FONTS/"; record "$FONTS/$(basename "$f")"
  done
  INSTALLED+=("JetBrainsMono Nerd Font")
fi
if have fc-cache; then fc-cache -f "$FONTS" >/dev/null 2>&1 || true
else warn "fc-cache not found; the terminal may need a restart to see the font"; fi

# ---------- 4. symlink configs ----------
TS=$(date +%Y%m%d%H%M%S)
link_cfg() { # <src> <dest>
  local src=$1 dest=$2
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then return; fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mv "$dest" "$dest.bak.$TS"; log "Backed up $dest -> $dest.bak.$TS"
  fi
  ln -s "$src" "$dest"; log "Linked $dest -> $src"
}
link_cfg "$DOTFILES/nvim"           "$HOME/.config/nvim"
link_cfg "$DOTFILES/tmux/.tmux.conf" "$HOME/.tmux.conf"
link_cfg "$DOTFILES/zshrc"          "$HOME/.zshrc"
link_cfg "$DOTFILES/config.yaml"           "$HOME/.config/clangd/config.yaml"
link_cfg "$DOTFILES/clang-tidy"          "$HOME/.clang-tidy"
link_cfg "$DOTFILES/clang-format"          "$HOME/.clang-format"

# ---------- 5. plugins ----------
clone() { [ -d "$2/.git" ] || git clone -q --depth=1 "$1" "$2"; record "$2"; }
clone https://github.com/zsh-users/zsh-autosuggestions "$HOME/.zsh/zsh-autosuggestions"
clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"

if have tmux; then
  log "Installing tmux plugins"
  # install_plugins needs a running tmux server to read the plugin list
  tmux start-server \; source-file "$HOME/.tmux.conf" 2>/dev/null || true
  TMUX_PLUGIN_MANAGER_PATH="$HOME/.tmux/plugins/" "$HOME/.tmux/plugins/tpm/bin/install_plugins" >/dev/null \
    || warn "tpm install_plugins failed; press <prefix> I inside tmux"
  for p in tmux-yank tmux-sensible vim-tmux-navigator; do record "$HOME/.tmux/plugins/$p"; done
else
  warn "tmux not installed (needs sudo / package manager)"
fi

log "Installing neovim plugins (lazy.nvim restore from lazy-lock.json)"
nvim --headless "+Lazy! restore" +qa >"$TMP/lazy.log" 2>&1 || { cat "$TMP/lazy.log"; warn "Lazy restore reported errors"; }
record "$HOME/.local/share/nvim/lazy"

# ---------- 6. default shell ----------
if have zsh; then
  if [ "$(basename "${SHELL:-}")" != zsh ]; then
    if [ -t 0 ] && chsh -s "$(command -v zsh)" 2>/dev/null; then log "Default shell set to zsh (re-login to apply)"
    else warn "Could not chsh; run 'zsh' manually (tmux will use zsh automatically)"; fi
  fi
else
  warn "zsh not installed (needs sudo / package manager)"
fi

# ---------- 7. sanity checks ----------
if have tmux; then
  tv=$(tmux -V | sed 's/[^0-9.]//g')
  ver_ge "$tv" 3.2 || warn "tmux $tv < 3.2: terminal-features options will error"
fi
have xclip || have xsel || have wl-copy || warn "no xclip/xsel/wl-copy: system clipboard won't work from nvim/tmux"
have cc || warn "no C compiler: nvim-treesitter can't build parsers (aerial falls back to LSP)"

# ---------- summary ----------
echo
log "Installed: ${INSTALLED[*]:-nothing}"
log "Already present: ${SKIPPED[*]:-nothing}"
for w in "${WARNINGS[@]}"; do printf '\033[1;33m!! \033[0m %s\n' "$w"; done
cat <<EOF

Manual steps:
  1. Set your terminal font to "JetBrainsMono Nerd Font" (terminal preferences).
  2. Open a new terminal (or run: exec zsh), then start: tmux
EOF

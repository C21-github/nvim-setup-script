# dotfiles

nvim (0.12+), tmux and zsh setup.

## Install on a new machine

```sh
git clone https://github.com/C21-github/nvim-setup-script.git ~/dotfiles && ~/dotfiles/install.sh
```

Then:
1. Set the terminal font to **JetBrainsMono Nerd Font**.
2. Open a new terminal (or `exec zsh`) and run `tmux`.

The script is idempotent and doesn't need sudo. When sudo is available it uses
apt, dnf or pacman to install `zsh`, `tmux`, `xclip`, `wl-clipboard`,
`fontconfig` and a C compiler. Run `NO_SUDO=1 ./install.sh` to skip that step.

Everything else goes into `~/.local`, at the versions pinned at the top of `install.sh`:

| Tool | Why |
|---|---|
| neovim 0.12 | `ui2`, `nvim.undotree`, native autocomplete |
| fzf ≥ 0.48 | `source <(fzf --zsh)` |
| ripgrep, fd | snacks picker |
| clangd, clang-format, clang-tidy | C/C++ LSP + `<leader>cf` (taken from PyPI wheels; pip isn't needed) |
| JetBrainsMono Nerd Font | icons in the prompt, lualine and diagnostics |
| TPM, zsh-autosuggestions | tmux plugins, fish-like suggestions |

Existing `~/.zshrc`, `~/.tmux.conf` and `~/.config/nvim` are moved to `*.bak.<timestamp>`.

Without sudo, **zsh, tmux and a clipboard tool (xclip or wl-clipboard) must already be installed**.
The script warns you if any of them is missing.

## Uninstall

```sh
~/dotfiles/uninstall.sh
```

This restores the backed-up configs and removes everything the install script recorded in
`~/.local/share/dotfiles-manifest`.

## Known gaps
- neogit `graph_style = "kitty"` needs the Kitty "Flog Symbols" font. Without it, the git graph glyphs look odd.

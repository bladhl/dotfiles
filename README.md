# dotfiles

Personal dotfiles, managed with [GNU Stow](https://www.gnu.org/software/stow/) 2.4+.
Each top-level folder is a package that mirrors `$HOME`.

| Package | Contents | Use on |
|---|---|---|
| `zsh` | zsh with zinit and Powerlevel10k, the df-p10k-themes active theme | any machine |
| `git` | shared git settings (delta, aliases), no identity | any machine |
| `ghostty` | terminal | any machine |
| `nvim` | LazyVim config | any machine |
| `tmux` | tmux | any machine |
| `zathura` | PDF viewer | any machine |
| `omarchy` | Hyprland overrides (`custom.lua`), the `sysmon` bar module, the `evil.power` panel | Omarchy only |

Nothing here is secret or tied to one machine or job: the repo is public.

## New machine

```bash
git clone https://github.com/bladhl/dotfiles ~/dotfiles
sudo pacman -S --needed - < ~/dotfiles/packages.txt
sudo pacman -S --needed - < ~/dotfiles/packages-omarchy.txt   # Omarchy only
cd ~/dotfiles
stow -n -v zsh git ghostty nvim tmux zathura omarchy           # dry run: shows conflicts
stow --adopt zsh git ghostty nvim tmux zathura omarchy
git checkout .
chsh -s /usr/bin/zsh
```

- Run `stow` from this folder: `.stowrc` sets `--target=~` and `--no-folding`.
- `--adopt` moves files that already exist, such as Omarchy's defaults, into the repo and links them.
  `git checkout .` then puts the repo's version back. Check `git diff` before it if you want to keep
  something from the machine.
- Stow does not install programs. zinit and LazyVim download their own plugins on first start.
- The `zsh` package brings the active prompt theme. To switch themes, install
  [df-p10k-themes](https://github.com/bladhl/df-p10k-themes) too:

  ```bash
  git clone https://github.com/bladhl/df-p10k-themes ~/.local/src/df-p10k-themes
  make -C ~/.local/src/df-p10k-themes install
  ```
- Remove a package with `stow -D <package>`.

## Per-machine files

These are never committed. Put anything that belongs to one machine or one user here.

| File | Holds |
|---|---|
| `~/.zshrc.local` | Sourced at the end of `.zshrc`: Node version manager, PATH for tools installed only there |
| `~/.zprofile` | Login-shell setup for this machine |
| `~/.gitconfig` | Name and email. It overrides `~/.config/git/config` |

`~/.zshrc.local` examples:

```zsh
eval "$(fnm env --use-on-cd --shell zsh --version-file-strategy=recursive)"   # personal machine
eval "$(mise activate zsh)"                                                   # work user
```

Create `~/.gitconfig` before setting your identity. Without it, `git config --global` writes into
`~/.config/git/config`, which is this repo:

```bash
touch ~/.gitconfig
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

## Omarchy package

- `custom.lua` is loaded from `~/.config/hypr/hyprland.lua`, which Omarchy owns. After stowing, and
  after every `omarchy refresh hyprland`, check that it has this line before the toggles:

  ```lua
  require("hypr.custom")
  ```

- `~/.config/omarchy/shell.json` (bar layout, bar background, dock) is in the package. Changes made
  with `omarchy bar ...` or the shell's settings are written through the symlink into the repo
  (checked on 8 December 2026).
- `sysmon` reads the CPU temperature from the AMD `k10temp` driver. On Intel, change it to `coretemp`.

## Work user

A work user's copy is read-only: nothing is committed or pushed from it. Change things from the
personal user, push, then update the work user. Block pushes in its copy once:

```bash
cd ~/dotfiles && git remote set-url --push origin no-push
```

To update it:

```bash
cd ~/dotfiles && git pull
```

A new package or file also needs `stow --adopt <package>` and `git checkout .` after the pull.

## Day to day

Files in `$HOME` are symlinks into this repo: edit either side, then commit.

A new file, such as another nvim plugin spec, is not picked up by itself: with `--no-folding`, a file
created in `$HOME` stays outside the repo. Create it in the repo instead, or move it there, then link it:

```bash
mv ~/.config/nvim/lua/plugins/new.lua ~/dotfiles/nvim/.config/nvim/lua/plugins/
cd ~/dotfiles && stow -R nvim
```

`--no-folding` is on because Omarchy links `~/.config/nvim/lua/plugins/theme.lua` with a relative path.
If `~/.config/nvim` were one symlink into the repo, that link would point to the wrong place and theme
switching would break in nvim.
Installers that append to `~/.zshrc` write into the repo: move those lines to `~/.zshrc.local`.

## Old configs

The 2023 X11 and qtile setup is kept at the tag `archive/x11`:

```bash
git checkout archive/x11 -- qtile
```

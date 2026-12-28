#!/usr/bin/env bash
# Bootstrap / re-sync this machine from the dotfiles repo. Idempotent:
# safe to run repeatedly.
set -euo pipefail

DOTFILES="${DOTFILES:-$HOME/.dotfiles}"
cd "$DOTFILES"

# Stow packages. Each is a dir whose contents mirror $HOME.
PACKAGES=(zsh nvim tmux wezterm rex karabiner claude)

info() { printf '\033[1;34m==>\033[0m %s\n' "$1"; }

# 1. Homebrew + Brewfile ------------------------------------------------
if ! command -v brew >/dev/null 2>&1; then
  info "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi
# Pick profile: $DOTFILES_PROFILE, else the untracked per-machine file
# ~/.config/dotfiles/profile (contains "work" or "home"), else "home".
# Never derive it from a tracked hostname pattern: this repo is public.
PROFILE="${DOTFILES_PROFILE:-}"
PROFILE_FILE="$HOME/.config/dotfiles/profile"
if [[ -z "$PROFILE" && -r "$PROFILE_FILE" ]]; then
  PROFILE="$(tr -d '[:space:]' < "$PROFILE_FILE")"
fi
PROFILE="${PROFILE:-home}"
info "Syncing Homebrew packages (base + $PROFILE)..."
brew bundle --file=homebrew/Brewfile
[[ -f "homebrew/Brewfile.$PROFILE" ]] && brew bundle --file="homebrew/Brewfile.$PROFILE"

command -v stow >/dev/null 2>&1 || brew install stow

# 2. Remove stale symlinks from the old `stow .` layout -----------------
# Those linked whole package dirs (and junk like setup.sh) into ~/.config.
info "Cleaning legacy ~/.config symlinks..."
for link in "$HOME"/.config/*; do
  if [[ -L "$link" && "$(readlink "$link")" == *.dotfiles* ]]; then
    rm -f "$link"
  fi
done

# 2b. A ~/.config/nvim link to another config would send steps 3-4 into that
#     directory. Move the link aside; its target is left alone.
stamp="$(date +%Y%m%d%H%M%S)"
if [[ -L "$HOME/.config/nvim" ]]; then
  mv "$HOME/.config/nvim" "$HOME/.config/nvim.pre-stow.$stamp"
  info "Moved nvim link aside: ~/.config/nvim.pre-stow.$stamp"
fi

# 3. Pre-create real target dirs so stow links files, never folds a whole
#    dir into the repo (keeps room for machine-local data like TPM plugins).
mkdir -p "$HOME/.config/nvim" "$HOME/.config/tmux" "$HOME/.config/wezterm" "$HOME/.config/rex" \
         "$HOME/.config/karabiner" "$HOME/.claude"

# 3b. Enable repo git hooks (secret / work-name leak guard) -------------
git config core.hooksPath scripts/git-hooks

# Per-machine stow exclusions: untracked ~/.config/dotfiles/stow-ignore, one
# regex per line matched against the end of a path (e.g. settings\.json to
# keep a machine-specific ~/.claude/settings.json). Applied to both steps below.
STOW_IGNORE=()
IGNORE_RE='^$'
if [[ -r "$HOME/.config/dotfiles/stow-ignore" ]]; then
  while IFS= read -r re; do
    [[ -z "$re" || "$re" == \#* ]] && continue
    STOW_IGNORE+=("--ignore=$re"); IGNORE_RE="$IGNORE_RE|($re)\$"
  done < "$HOME/.config/dotfiles/stow-ignore"
fi

# 3c. Stow refuses to replace real files and then links nothing at all. Move
#     them aside first (apps like Karabiner swap symlinks for real files).
while IFS= read -r file; do
  target="$HOME/${file#*/}"
  [[ -e "$target" && ! -L "$target" && ! "$target" -ef "$file" ]] || continue
  if cmp -s "$target" "$file"; then
    rm -f "$target"
  else
    mv "$target" "$target.pre-stow.$stamp"
    info "Differs from repo, moved aside: $target.pre-stow.$stamp"
  fi
done < <(git ls-files -- "${PACKAGES[@]}" | grep -vE "$IGNORE_RE")

# 4. Stow everything (--restow re-links cleanly on every run) ------------
info "Stowing: ${PACKAGES[*]}"
stow --restow ${STOW_IGNORE[@]+"${STOW_IGNORE[@]}"} "${PACKAGES[@]}"

# 4a. Neovim plugins at the locked versions ------------------------------
# The first start installs missing plugins, then rewrites lazy-lock.json with
# whatever old checkouts are on disk. Put the lockfile back before restoring.
if command -v nvim >/dev/null 2>&1; then
  info "Restoring Neovim plugins from lazy-lock.json..."
  lock="nvim/.config/nvim/lazy-lock.json"
  saved="$(mktemp)"
  cp "$lock" "$saved"
  nvim --headless +qa </dev/null >/dev/null 2>&1 || true
  cat "$saved" > "$lock"
  nvim --headless "+Lazy! restore" +qa </dev/null >/dev/null 2>&1 \
    || info "Neovim plugin restore failed; open nvim and run :Lazy restore"
  cat "$saved" > "$lock"
  rm -f "$saved"
fi

# 4b. Rex app settings ---------------------------------------------------
# Keybindings live in rex/.config/rex/init.lua; the startup command is an
# app preference, not part of init.lua. New terminals open Claude Code in
# auto mode, with bypass mode available through Shift+Tab. Rex starts the
# command with a bare system PATH and no shell config, so wrap it in an
# interactive login zsh to get Homebrew and mise (node) on PATH, as in a
# normal terminal. A running Rex app keeps its loaded value: set it in
# Settings → Shell, or relaunch Rex.
if [[ -d /Applications/Rex.app ]]; then
  info "Setting Rex startup command..."
  defaults write com.superlogical.rex Workspace.terminalStartupCommand \
    "/bin/zsh -lic 'exec claude --permission-mode auto --allow-dangerously-skip-permissions'"
fi

# 5. macOS defaults (opt-in) --------------------------------------------
reply=""
if [[ -t 0 ]]; then
  read -rp "Apply macOS system defaults? (y/N) " reply || reply=""
fi
if [[ ${reply:-} =~ ^[Yy]$ ]]; then
  ./scripts/.macos
fi

info "Done. Start a fresh shell:  exec zsh"

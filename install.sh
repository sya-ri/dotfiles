#!/bin/sh
# Install dotfiles via GNU stow. Safe to re-run.

set -eu

cd "$(dirname "$0")"

append_line() {
  file=$1
  line=$2
  touch "$file"
  if ! grep -qFx "$line" "$file"; then
    printf '\n%s\n' "$line" >> "$file"
  fi
}

os=$(uname -s)
case "$os" in
  Darwin)
    if ! command -v brew >/dev/null 2>&1; then
      echo "Homebrew is required. Install it from https://brew.sh/ first." >&2
      exit 1
    fi
    echo "Installing Homebrew bundle..."
    brew bundle --file=Brewfile
    ;;
  Linux)
    if ! command -v apt-get >/dev/null 2>&1; then
      echo "Linux setup currently supports Ubuntu with apt-get." >&2
      exit 1
    fi
    echo "Installing Ubuntu packages..."
    sudo apt-get update
    sudo apt-get install -y ca-certificates curl git starship stow tmux zsh gh gnupg pinentry-curses cloc

    # Keep existing Docker installations (including Docker CE) intact.
    if ! command -v docker >/dev/null 2>&1; then
      sudo apt-get install -y docker.io docker-buildx docker-compose-v2
    fi

    export PATH="$HOME/.local/bin:$PATH"
    if ! command -v mise >/dev/null 2>&1; then
      installer=$(mktemp)
      trap 'rm -f "$installer"' EXIT
      curl -fsSL https://mise.run -o "$installer"
      sh "$installer"
      rm -f "$installer"
      trap - EXIT
    fi
    ;;
  *)
    echo "Unsupported operating system: $os" >&2
    exit 1
    ;;
esac

for package in starship tmux zsh; do
  echo "Stowing $package..."
  stow --no-folding --restow --target "$HOME" "$package"
done

if [ "$os" = Darwin ]; then
  echo "Linking docker-compose CLI plugin..."
  mkdir -p "$HOME/.docker/cli-plugins"
  ln -sfn "$(command -v docker-compose)" "$HOME/.docker/cli-plugins/docker-compose"

  echo "Starting colima if not running..."
  if ! colima status >/dev/null 2>&1; then
    colima start
  fi
else
  # Native Docker uses /var/run/docker.sock; do not override DOCKER_HOST.
  echo "Updating ~/.bashrc..."
  append_line "$HOME/.bashrc" 'eval "$(starship init bash)"'
  if [ -x "$HOME/.local/bin/mise" ]; then
    append_line "$HOME/.bashrc" 'eval "$(~/.local/bin/mise activate bash)"'
    append_line "$HOME/.zshrc" 'eval "$(~/.local/bin/mise activate zsh)"'
  else
    append_line "$HOME/.bashrc" 'eval "$(mise activate bash)"'
    append_line "$HOME/.zshrc" 'eval "$(mise activate zsh)"'
  fi
fi

echo "Updating ~/.zshrc..."
append_line "$HOME/.zshrc" '[ -r "$HOME/.config/dotfiles/zsh-init.zsh" ] && . "$HOME/.config/dotfiles/zsh-init.zsh"'

echo "Done."

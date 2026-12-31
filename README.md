# dotfiles

Personal dotfiles managed with [GNU stow](https://www.gnu.org/software/stow/).

## Setup

```sh
git clone https://github.com/sya-ri/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

Supported platforms:

- **macOS:** requires Homebrew. Installs the `Brewfile` bundle, links the Docker Compose plugin, and starts Colima if needed.
- **Ubuntu (26.04 LTS):** installs common tools via apt, installs native Docker with Compose and Buildx if Docker is not already installed, and installs mise if needed. Existing Docker installations are left intact. Bash and zsh get the prompt setup; the login shell is not changed. Log in again to apply the shell configuration.

On Ubuntu, install additional language runtimes with mise as needed. If you use agent-browser, install it with `npm install -g agent-browser` after Node.js is available. Use `sudo docker` unless you have configured Docker access for your user.

## Packages

### starship

- `~/.config/starship.toml` — [Starship](https://starship.rs) prompt config

### tmux

- `~/.tmux.conf` — tmux config with `C-a` prefix, mouse support, vi copy mode, true color, and current-directory pane splits. Copy mode uses `pbcopy` on macOS and the tmux buffer on Linux.

### zsh

- `~/.config/dotfiles/zsh-init.zsh` — shared zsh initialization loaded from `~/.zshrc`. Colima-specific environment variables are set only on macOS.

## Usage

```sh
stow <package>       # link files into $HOME
stow -D <package>    # unlink
stow -R <package>    # re-link
```

## Migrations

```sh
scripts/migrate-zshrc-to-loader.sh
```

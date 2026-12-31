# dotfiles zsh initialization.

eval "$(starship init zsh)"

if [ "$(uname -s)" = Darwin ]; then
  export DOCKER_HOST="unix://${HOME}/.colima/default/docker.sock"
  export TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE="/var/run/docker.sock"
fi

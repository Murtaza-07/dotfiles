# ======= Options =======
setopt interactive_comments
autoload -Uz colors && colors

# ======= Exports =======
typeset -U path
path=("$HOME/.cargo/bin" "$HOME/.local/bin" "$HOME/.npm-global/bin" $path)
export PATH
export TERMINAL=foot
export EDITOR=nvim

# ======= Load Files =======
() {
  local f
  for f in zinitrc aliases; do
    [[ -f "$HOME/.config/zsh/$f" ]] && source "$HOME/.config/zsh/$f"
  done
}

# ======= Aliases =======
alias ls='lsd'
alias ll='lsd -l'
alias la='lsd -la'
alias tree='lsd --tree'
alias cat='bat'

# ======= Pywal colors =======
[[ -f "$HOME/.cache/wal/sequences" ]] && \cat "$HOME/.cache/wal/sequences"

# ======= Warp VPN =======
warp-on() {
  echo "Starting Warp..."
  sudo systemctl start warp-svc && sleep 1
  warp-cli mode warp &>/dev/null
  warp-cli connect && sleep 1
  warp-cli status
}
warp-off() {
  echo "Disconnecting Warp..."
  warp-cli disconnect &>/dev/null
  sudo systemctl stop warp-svc
  pkill warp-taskbar
  echo "WARP dead."
}

# ======= Docker Shared Lifecycle =======
# Only stops the Docker engine itself, and only if none of the managed
# containers below are still running. Never touches another container.
docker-maybe-off() {
  if sudo docker ps --format '{{.Names}}' 2>/dev/null | grep -Eq '^(WinBoat|portainer|brandcollab-api|brandcollab-postgres)$'; then
    echo "Docker containers still running. Leaving Docker engine alive."
  else
    echo "No managed containers running. Shutting down Docker..."
    sudo systemctl stop docker docker.socket
    echo "Docker engine stopped."
  fi
}

# ======= WinBoat (Docker/RDP) =======
winon() {
  echo "Starting Docker..."
  sudo systemctl start docker
  echo "Booting Windows..."
  sudo docker start WinBoat &>/dev/null
  echo "Waiting for Windows..."
  sleep 8
  local port
  port=$(sudo docker port WinBoat 3389/tcp 2>/dev/null | grep -oP ':\K[0-9]+' | head -1)
  if [[ -z "$port" ]]; then
    echo "Error: RDP port not found."
    return 1
  fi
  echo "Connecting to Windows on :$port"
  xfreerdp3 /v:127.0.0.1:$port /u:murtaza +dynamic-resolution +floatbar +clipboard /cert:ignore /sec:nla:off /kbd:layout:0x00000409 /sound:sys:alsa
}
winoff() {
  # Silent no-op if WinBoat isn't actually running.
  if sudo docker inspect -f '{{.State.Running}}' WinBoat 2>/dev/null | grep -q '^true$'; then
    sudo docker stop WinBoat &>/dev/null
    echo "WinBoat stopped."
    docker-maybe-off
  fi
}

# ======= Portainer GUI Management =======
gui-on() {
  echo "Ensuring Docker is running..."
  sudo systemctl start docker
  echo "Launching Portainer GUI..."
  sudo docker start portainer &>/dev/null
  if sudo docker ps --format '{{.Names}}' | grep -q '^portainer$'; then
    echo "Portainer GUI ready at https://localhost:9443"
  else
    echo "Portainer failed to start."
    echo "Check with: sudo docker logs portainer"
    return 1
  fi
}
gui-off() {
  # Silent no-op if Portainer isn't actually running.
  if sudo docker ps --format '{{.Names}}' 2>/dev/null | grep -q '^portainer$'; then
    sudo docker stop portainer &>/dev/null
    echo "Portainer stopped."
    docker-maybe-off
  fi
}

# ======= OpenClaude workspace launcher =======
openclaude() {
  ( cd ~/openclaude-workspace || exit
    [[ -f .env ]] && { set -a; source .env; set +a; }
    command openclaude "$@" )
}

# ======= Geode =======
export GEODE_SDK="$HOME/.local/share/Geode/sdk"
export GEODE_BINDINGS_REPO_PATH="$HOME/.local/share/Geode/bindings"
export SPLAT_DIR="$HOME/.local/share/Geode/cross-tools/splat"

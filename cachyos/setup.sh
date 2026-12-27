#!/usr/bin/env bash
# Instala dependências, compila, testa e ativa o serviço no CachyOS/Arch.
set -euo pipefail
usage='Use: ./cachyos/setup.sh [/caminho/vpn.conf] [transmissao|completo]'
(( EUID != 0 )) || { echo "Execute como seu usuário, sem sudo. $usage" >&2; exit 1; }
command -v pacman >/dev/null || { echo 'Este script requer pacman (CachyOS/Arch).' >&2; exit 1; }
downloads=$(xdg-user-dir DOWNLOAD 2>/dev/null || true)
conf=${1:-${downloads:-$HOME/Downloads}/proton.conf}
mode=${2:-transmissao}
[[ $mode == transmissao || $mode == completo ]] || { echo "Modo inválido. $usage" >&2; exit 1; }
# Resolve before changing directory, so relative paths work.
conf=$(realpath -m -- "$conf")
cd -- "$(dirname -- "$0")/.."

# No -y here: refreshing the database without -u would be a partial upgrade.
sudo pacman -S --needed go wireguard-tools iproute2
# After a kernel update the running kernel's modules may be gone until reboot.
[[ -d /sys/module/wireguard ]] || modinfo wireguard >/dev/null 2>&1 || {
  echo 'Módulo WireGuard indisponível para o kernel em execução. Reinicie o computador e tente de novo.' >&2
  exit 1
}
./fedora/build.sh test
./fedora/build.sh

if ! sudo test -f "$conf"; then
  echo
  echo "Dependências e programa prontos, mas falta a configuração WireGuard: $conf" >&2
  echo 'Gere o arquivo conforme a etapa 2 do README e execute este script novamente.' >&2
  exit 1
fi
sudo ./fedora/install.sh "$conf" "$HOME" "$mode"

echo 'Aguardando a VPN responder...'
for _ in {1..15}; do
  handshake=$(sudo wg show dglb0 latest-handshakes 2>/dev/null | awk '{print $2}' || true)
  if [[ ${handshake:-0} != 0 ]]; then
    echo 'VPN conectada. Feche o Discord pela bandeja, abra de novo e reentre na chamada.'
    exit 0
  fi
  sleep 1
done
echo 'O serviço foi instalado, mas a VPN não respondeu. Veja: sudo journalctl -u discord-golive-bypass -n 80 --no-pager' >&2
exit 1

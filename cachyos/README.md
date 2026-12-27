# CachyOS

[Voltar ao tutorial](../README.md)

Transmissão confirmada pelo usuário no CachyOS (KDE Plasma, Wayland) com o pacote
`discord` do repositório, em dezembro de 2026. Também deve servir para outras distribuições com pacman e systemd, ainda não testadas.

## Instalar

1. Gere a configuração WireGuard conforme a [etapa 2 do tutorial](../README.md#2-gerar-o-arquivo-na-proton-vpn-gratuita)
   e salve como `proton.conf` na pasta Downloads.
2. Como seu usuário habitual, sem `sudo`:

```bash
sudo pacman -S --needed git
git clone https://github.com/Leonardov31/discord-golive-bypass-linux.git
cd discord-golive-bypass-linux
./cachyos/setup.sh
```

O script instala `go`, `wireguard-tools` e `iproute2`, testa, compila, instala o
serviço systemd e espera a VPN responder. Outro arquivo ou modo:

```bash
./cachyos/setup.sh /caminho/vpn.conf completo
```

Depois, feche o Discord pela bandeja, abra de novo e reentre na chamada.

## Atualizar

```bash
git pull --ff-only
./cachyos/setup.sh /etc/discord-golive-bypass/wireguard.conf
```

Acrescente `completo` ao final para manter esse modo; o padrão é `transmissao`.

## Particularidades

- **Pacote não encontrado (404):** a base do pacman está antiga. Atualize o sistema
  com `sudo pacman -Syu`; não use `pacman -Sy` isolado.
- **Módulo WireGuard indisponível:** acontece após atualizar o kernel sem reiniciar.
  Reinicie o computador.
- **ufw:** o túnel só faz conexões de saída, permitidas na política padrão do ufw.
  Não é preciso abrir portas.
- **fish:** os comandos deste tutorial funcionam no fish; os scripts usam bash.
- **`fedora/`:** o serviço, o instalador e o compilador dessa pasta são comuns às
  duas distribuições. Diagnóstico e remoção estão em [fedora/README.md](../fedora/README.md).

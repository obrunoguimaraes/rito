#!/usr/bin/env bash
# Instala a API do Rito numa VPS Ubuntu 22.04/24.04. O banco já existe (Neon, criado pela Vercel) e já está migrado.
# O painel fica na Vercel, que repassa /api para esta VPS.
#
# Uso (como root, com o .env desta pasta copiado para /root/rito.env antes):
#   API_DOMINIO=api.seuescritorio.com.br bash instalar.sh
set -euo pipefail
API_DOMINIO="${API_DOMINIO:-vps74430.publiccloud.com.br}"
[ -f /root/rito.env ] || { echo "Copie o .env para /root/rito.env antes (scp vps/.env root@IP:/root/rito.env)"; exit 1; }

# 1. Node.js 24, git e Caddy (HTTPS automático)
curl -fsSL https://deb.nodesource.com/setup_24.x | bash -
apt-get install -y nodejs git debian-keyring debian-archive-keyring apt-transport-https curl gnupg
if ! apt-get install -y caddy; then
  curl -1sLf https://dl.cloudsmith.io/public/caddy/stable/gpg.key | gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
  curl -1sLf https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt > /etc/apt/sources.list.d/caddy-stable.list
  apt-get update && apt-get install -y caddy
fi
# libera HTTP/HTTPS se o firewall estiver ligado
command -v ufw >/dev/null && ufw status | grep -q active && { ufw allow 80/tcp; ufw allow 443/tcp; } || true

# 2. Usuário só para o Rito e o código
id rito >/dev/null 2>&1 || useradd --system --create-home --home-dir /opt/rito --shell /usr/sbin/nologin rito
if [ -d /opt/rito/app ]; then sudo -u rito git -C /opt/rito/app pull
else sudo -u rito git clone https://github.com/obrunoguimaraes/rito.git /opt/rito/app; fi
cd /opt/rito/app/api
sudo -u rito npm ci --omit=dev
install -o rito -g rito -m 600 /root/rito.env /opt/rito/app/api/.env

# 3. API sempre ligada (sobe sozinha, roda migrações novas e o monitoramento)
cat > /etc/systemd/system/rito.service <<'UNIT'
[Unit]
Description=Rito API
After=network-online.target
Wants=network-online.target

[Service]
User=rito
WorkingDirectory=/opt/rito/app/api
ExecStart=/usr/bin/node --env-file-if-exists=.env server.js
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --now rito

# 4. HTTPS na frente da API (a Vercel chama https://API_DOMINIO/api/...)
# Preso ao IP público: nesta VPS o Tailscale ocupa a 443 da interface tailscale0.
IP_PUBLICO="${IP_PUBLICO:-$(curl -4 -fsS https://api.ipify.org)}"
cat > /etc/caddy/Caddyfile <<CADDY
${API_DOMINIO} {
	bind ${IP_PUBLICO}
	encode zstd gzip
	handle /api/* {
		reverse_proxy 127.0.0.1:3000
	}
	respond 404
}
http://${API_DOMINIO} {
	bind ${IP_PUBLICO}
	redir https://{host}{uri} permanent
}
CADDY
systemctl restart caddy

sleep 5
curl -fsS http://127.0.0.1:3000/api/saude && echo && echo "API no ar. Teste de fora: curl https://${API_DOMINIO}/api/saude"

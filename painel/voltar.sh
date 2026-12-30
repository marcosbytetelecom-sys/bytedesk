#!/bin/bash
# Desliga o painel e volta para o servidor ByteDesk anterior. Nao apaga nada.
[ "$(id -u)" = 0 ] || { echo "Rode como root."; exit 1; }
docker stack rm bytedesk-painel
for i in $(seq 60); do docker ps -q --filter name=bytedesk-painel_ | grep -q . || break; sleep 2; done
cd /opt/bytedesk && docker compose up -d && sleep 4 && docker compose ps --format '{{.Name}} {{.Status}}'
echo "Servidor anterior no ar. Os dados do painel continuam em /opt/bytedesk-painel."

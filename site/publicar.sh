#!/bin/bash
# Publica ou atualiza a pagina e o ByteDesk-Suporte-Rapido.exe na VPS.
# Uso, como root: publicar.sh v1.5.5-byte.2
set -euo pipefail
TAG=${1:?informe a versao, ex.: v1.5.5-byte.2}; R=marcosbytetelecom-sys/bytedesk; D=/opt/bytedesk-site
[[ $TAG =~ ^v[0-9A-Za-z.-]+$ ]] || { echo "versao invalida"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; mkdir -p "$D/publico"
for f in nginx.conf stack.yml publico/index.html publico/logo.png publico/icone.png publico/previa.png; do
  mkdir -p "$T/$(dirname $f)"; curl -fsSL "https://raw.githubusercontent.com/$R/main/site/$f" -o "$T/$f"; done
for f in ByteDesk-Suporte-Rapido.exe SHA256SUMS.txt; do curl -fsSL "https://github.com/$R/releases/download/$TAG/$f" -o "$T/$f"; done
(cd "$T" && grep ' \*\?ByteDesk-Suporte-Rapido.exe$' SHA256SUMS.txt | sha256sum -c -)
cp "$T/nginx.conf" "$T/stack.yml" "$D/"; cp "$T"/publico/* "$D/publico/"
install -m 644 "$T/ByteDesk-Suporte-Rapido.exe" "$D/publico/.novo" && mv "$D/publico/.novo" "$D/publico/ByteDesk-Suporte-Rapido.exe"
echo "$TAG" > "$D/VERSAO"; chmod -R a+rX "$D"
docker stack deploy -c "$D/stack.yml" bytedesk-site
# reinicia para o nginx ler o nginx.conf novo
docker service update --force -q bytedesk-site_web >/dev/null
echo PUBLICADO

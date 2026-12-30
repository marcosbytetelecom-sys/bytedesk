#!/bin/bash
# Atualiza o painel ByteDesk que ja esta no ar. Se algo falhar, volta sozinho para a versao anterior.
# Uso, como root: bash atualizar.sh <commit do repositorio>
set -uo pipefail
REF=${1:?informe o commit}; [[ $REF =~ ^[0-9a-f]{40}$ ]] || { echo "Informe o commit completo."; exit 1; }
[ "$(id -u)" = 0 ] || { echo "Rode como root."; exit 1; }
D=/opt/bytedesk-painel; S=bytedesk-painel_painel; HOST=desk.bytetelecom.cloud; umask 077
docker service inspect $S >/dev/null 2>&1 || { echo "O painel nao esta instalado."; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; chmod 755 "$T"
curl -fsSL "https://github.com/marcosbytetelecom-sys/bytedesk/archive/$REF.tar.gz" | tar xz -C "$T" --strip-components=2 "bytedesk-$REF/painel" || { echo "Nao consegui baixar. Nada foi alterado."; exit 1; }
chmod -R a+rX "$T"; I=$(grep -oP '^\s+image: \Kbytedesk-painel:\S+' "$T/stack.yml") || exit 1
echo "== Montando $I (o painel continua no ar)"
docker build -q -t "$I" "$T" || { echo "Nao consegui montar. Nada foi alterado."; exit 1; }
cp -a $D/stack.yml $D/stack.yml.anterior; cp "$T/stack.yml" "$T/voltar.sh" $D/
set -a; . $D/.env; set +a
publicar(){ docker stack deploy --detach=true --resolve-image changed -c $D/stack.yml bytedesk-painel >/dev/null; }
pronto(){ local W; for i in $(seq 50); do sleep 4
  [ "$(docker ps -q --filter name=${S}. --filter health=healthy --filter ancestor=$1 | wc -l)" -ge 1 ] || continue
  W=$(curl -sk --max-time 5 --resolve $HOST:443:127.0.0.1 https://$HOST/login) && grep -q 'name="username"' <<<"$W" && return 0; done; return 1; }
echo "== Trocando (o painel e as conexoes param por cerca de 1 minuto)"
publicar
if pronto "$I" && timeout 5 bash -c '</dev/tcp/127.0.0.1/21116' && timeout 5 bash -c '</dev/tcp/127.0.0.1/21117'; then
  echo "PAINEL ATUALIZADO: $I"; exit 0
fi
echo "== FALHOU. Voltando para a versao anterior"; docker service logs --tail 40 $S > /root/bytedesk-painel-falha.log 2>&1
cp -a $D/stack.yml.anterior $D/stack.yml; publicar
pronto "$(grep -oP '^\s+image: \K\S+' $D/stack.yml | head -1)" && echo "VERSAO ANTERIOR NO AR. Mande a foto desta tela." || echo "ATENCAO: o painel nao subiu. Rode: bash $D/voltar.sh"
exit 1

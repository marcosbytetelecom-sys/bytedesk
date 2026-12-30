#!/bin/bash
# Instala o painel do ByteDesk (CortenDesk) na VPS e troca o servidor atual pelo que vem com ele.
# Mantem a chave e os IDs. Se algo falhar, volta sozinho para o servidor atual.
# Uso, como root:  bash instalar.sh verificar   (so le, nao muda nada)
#                  bash instalar.sh instalar
set -uo pipefail
MODO=${1:-verificar}; AQUI=$(cd "$(dirname "$0")" && pwd)
ATUAL=/opt/bytedesk; D=/opt/bytedesk-painel; P=bytedesk-painel; HOST=desk.bytetelecom.cloud
ERROS=0; ok(){ echo "OK     $*"; }; aviso(){ echo "AVISO  $*"; }; erro(){ echo "ERRO   $*"; ERROS=$((ERROS+1)); }
[ "$(id -u)" = 0 ] || { echo "Rode como root."; exit 1; }
case $MODO in verificar|instalar) ;; *) echo "Use: verificar ou instalar"; exit 1;; esac

echo "== Verificacao"
[ "$(docker info --format '{{.Swarm.LocalNodeState}}' 2>/dev/null)" = active ] && ok "Docker Swarm ativo" || erro "Docker Swarm nao esta ativo"
docker network inspect network_public >/dev/null 2>&1 && ok "rede network_public" || erro "rede network_public nao existe"
[ -s $ATUAL/data/id_ed25519 ] && ok "chave do servidor atual" || erro "nao achei $ATUAL/data/id_ed25519"
CHAVE=$(cat $ATUAL/data/id_ed25519.pub 2>/dev/null)
for c in bytedesk-hbbs bytedesk-hbbr; do [ "$(docker inspect -f '{{.State.Running}}' $c 2>/dev/null)" = true ] && ok "$c rodando" || erro "$c nao esta rodando"; done
docker stack ls --format '{{.Name}}' | grep -qx $P && erro "o painel ja esta publicado (stack $P)"
[ -e $D/mysql ] && [ -n "$(ls -A $D/mysql 2>/dev/null)" ] && erro "ja existem dados em $D; confira antes de reinstalar"
MEM=$(free -m | awk '/^Mem/{print $7}'); [ "$MEM" -ge 1500 ] && ok "memoria disponivel: $MEM MB" || erro "memoria disponivel baixa: $MEM MB (minimo 1500)"
DISCO=$(df -Pm /opt | awk 'NR==2{print $4}'); [ "$DISCO" -ge 6000 ] && ok "disco livre: $DISCO MB" || erro "disco livre baixo: $DISCO MB (minimo 6000)"
T=$(docker service ls --format '{{.Name}} {{.Image}}' | grep -i traefik | head -1)
if [ -n "$T" ]; then ok "Traefik: $T"
  docker service inspect ${T%% *} --format '{{range .Endpoint.Ports}}{{.PublishedPort}}:{{.PublishMode}} {{end}}' | grep -q '443:host' && ok "Traefik enxerga o IP real de quem acessa" || aviso "Traefik pode nao enxergar o IP real (porta 443 em modo ingress): bloqueio por IP e registro de IP nao vao funcionar direito"
else aviso "nao achei o servico do Traefik"; fi
grep -q /opt/bytedesk-painel /usr/local/sbin/backup-byte.sh 2>/dev/null && ok "backup diario inclui o painel" || aviso "o backup diario ainda nao inclui $D"
[ $ERROS -gt 0 ] && { echo; echo "PAREI: $ERROS erro(s) acima. Nada foi alterado."; exit 1; }
[ "$MODO" = verificar ] && { echo; echo "TUDO CERTO PARA INSTALAR. Nada foi alterado."; exit 0; }

voltar(){ echo; echo "== FALHOU: $1"; echo "== Voltando para o servidor atual"
  docker service logs --tail 40 ${P}_painel > /root/bytedesk-painel-falha.log 2>&1
  docker stack rm $P >/dev/null 2>&1
  for i in $(seq 60); do docker ps -q --filter name=${P}_ | grep -q . || break; sleep 2; done
  [ -d $D/mysql ] && mv $D $D.falhou-$(date +%Y%m%d-%H%M%S)
  (cd $ATUAL && docker compose up -d); sleep 5
  [ "$(docker inspect -f '{{.State.Running}}' bytedesk-hbbs)" = true ] && echo "SERVIDOR ANTERIOR NO AR. Detalhes em /root/bytedesk-painel-falha.log" || echo "ATENCAO: o servidor anterior nao subiu. Rode: cd $ATUAL && docker compose up -d"
  exit 1; }

echo; echo "== Baixando as imagens (o servidor atual continua no ar)"
for i in $(grep -oP '^\s+image: \K\S+' $AQUI/stack.yml); do case $i in bytedesk-painel:*) docker build -q -t $i $AQUI || { echo "Nao consegui montar $i. Nada foi alterado."; exit 1; }; continue;; esac; docker image inspect $i >/dev/null 2>&1 || docker pull -q $i || { echo "Nao consegui baixar $i. Nada foi alterado."; exit 1; }; done
umask 077; mkdir -p $D/dados/rustdesk $D/mysql; chmod 755 $D/dados; cp $AQUI/stack.yml $AQUI/voltar.sh $D/
S=$(openssl rand -base64 48 | tr -dc 'A-HJ-NP-Za-km-z2-9' | head -c 24)
printf 'DB_PASSWORD=%s\nADMIN_USER=marcos\nADMIN_PASSWORD=%s\n' "$(openssl rand -hex 24)" "$S" > $D/.env
printf 'Endereco: https://%s\nUsuario:  marcos\nSenha:    %s\n\nGuarde no Cofre TI e apague este arquivo.\n' $HOST "$S" > $D/PRIMEIRO_ACESSO.txt

echo "== Trocando o servidor (as conexoes param por alguns minutos)"
(cd $ATUAL && docker compose stop) || voltar "nao parou o servidor atual"
cp -a $ATUAL/data/. $D/dados/rustdesk/ || voltar "nao copiou a chave e os IDs"
set -a; . $D/.env; set +a
docker stack deploy --detach=true -c $D/stack.yml $P || voltar "o Docker recusou o stack"
C=; for i in $(seq ${ESPERA:-60}); do C=$(docker ps -q --filter name=${P}_painel --filter health=healthy | head -1); [ -n "$C" ] && break; sleep 5; done
[ -n "$C" ] || voltar "o painel nao ficou pronto a tempo"

echo "== Conferindo"
[ "$(docker exec $C cat /data/rustdesk/id_ed25519.pub)" = "$CHAVE" ] && ok "mesma chave de antes" || voltar "a chave mudou"
for p in 21115 21116 21117; do timeout 5 bash -c "</dev/tcp/127.0.0.1/$p" 2>/dev/null && ok "porta $p" || voltar "porta $p nao responde"; done
W=; for i in $(seq 24); do W=$(curl -sk --max-time 5 --resolve $HOST:443:127.0.0.1 -o /dev/null -w '%{http_code}' https://$HOST/login); [ "$W" = 200 ] && break; sleep 5; done
[ "$W" = 200 ] && ok "tela de login" || voltar "a tela de login respondeu $W"
for u in /suporte /ByteDesk-Suporte-Rapido.exe; do W=$(curl -skI --max-time 5 --resolve $HOST:443:127.0.0.1 -o /dev/null -w '%{http_code}' https://$HOST$u); [ "$W" = 200 ] && ok "pagina $u" || aviso "pagina $u respondeu $W"; done
docker exec -e HOME=/tmp $C php artisan tinker --execute="App\\Models\\Setting::put('two_factor_required','1');" >/dev/null 2>&1
docker exec $C php artisan cortendesk:2fa-requirement status 2>/dev/null | grep -q 'all users: *yes' && ok "verificacao em duas etapas obrigatoria" || aviso "ATIVE A MAO: Configuracoes > Seguranca > exigir 2FA de todos"
echo; echo "PAINEL NO AR: https://$HOST"; echo "Usuario e senha:  cat $D/PRIMEIRO_ACESSO.txt"; echo "Para desfazer:    bash $D/voltar.sh"

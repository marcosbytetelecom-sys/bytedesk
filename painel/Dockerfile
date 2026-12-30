# CortenDesk oficial com a marca ByteDesk. So muda nome, logo e textos da tela.
ARG BASE=ghcr.io/marcpope/cortendesk:1.24.3
FROM ${BASE}
COPY marca/ /tmp/marca/
RUN php /tmp/marca/aplicar.php /app && rm -rf /tmp/marca

#!/usr/bin/env python3
"""Gera a configuracao embutida (custom_.txt) de cada versao do ByteDesk.
Nenhuma senha entra aqui: a chave abaixo e a chave PUBLICA do servidor."""
import base64, json, sys
SERVIDOR = "desk.bytetelecom.cloud"
PAINEL = "https://desk.bytetelecom.cloud"
CHAVE = "+sHl9U9+jZ7NNtAc88SvePwSguUVjtoiv1hhNZMia3o="
FIXO = {"custom-rendezvous-server": SERVIDOR, "relay-server": SERVIDOR, "key": CHAVE,
        "theme": "light", "allow-remote-config-modification": "N"}
# versoes que aparecem no painel; o Suporte Rapido fica de fora
COM_PAINEL = {"api-server": PAINEL}
PADRAO = {"lang": "pt-br"}
V = {
    # so executa, senha de uso unico
    "ByteDesk-Suporte-Rapido": ({"conn-type": "incoming", "disable-installation": "Y", "disable-settings": "Y",
                         "disable-account": "Y", "disable-ab": "Y"},
                        {"approve-mode": "password-click", "verification-method": "use-temporary-password"}),
    # instalado, somente senha fixa definida na instalacao
    "ByteDesk": ({"conn-type": "incoming", "disable-account": "Y", "disable-ab": "Y"},
                 {**COM_PAINEL, "approve-mode": "password", "verification-method": "use-permanent-password"}),
    # equipe da Byte: so inicia acesso, nao recebe; entra com o usuario do painel
    "ByteDeskTecnico": ({"conn-type": "outgoing"}, COM_PAINEL),
}
# nome que aparece na tela; o interno so pode ter letras, numeros e hifen
EXIBE = {"ByteDesk-Suporte-Rapido": "ByteDesk Suporte Rápido"}
def custom(nome):
    topo, fixo = V[nome]
    d = {"app-name": nome, **topo, "override-settings": {**FIXO, **fixo}, "default-settings": PADRAO}
    return base64.b64encode(json.dumps(d).encode()).decode()
if __name__ == "__main__":
    print(custom(sys.argv[1]), end="")

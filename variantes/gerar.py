#!/usr/bin/env python3
"""Gera a configuracao embutida (custom_.txt) de cada versao do Bytedesk.
Nenhuma senha entra aqui: a chave abaixo e a chave PUBLICA do servidor."""
import base64, json, sys
SERVIDOR = "desk.bytetelecom.cloud"
CHAVE = "+sHl9U9+jZ7NNtAc88SvePwSguUVjtoiv1hhNZMia3o="
FIXO = {"custom-rendezvous-server": SERVIDOR, "relay-server": SERVIDOR, "key": CHAVE,
        "theme": "light", "allow-remote-config-modification": "N"}
PADRAO = {"lang": "pt-br"}
V = {
    # so executa, senha de uso unico
    "BytedeskSuporte": ({"conn-type": "incoming", "disable-installation": "Y", "disable-settings": "Y",
                         "disable-account": "Y", "disable-ab": "Y"},
                        {"approve-mode": "password-click", "verification-method": "use-temporary-password"}),
    # instalado, somente senha fixa definida na instalacao
    "Bytedesk": ({"conn-type": "incoming", "disable-account": "Y", "disable-ab": "Y"},
                 {"approve-mode": "password", "verification-method": "use-permanent-password"}),
    # equipe da Byte: so inicia acesso, nao recebe
    "BytedeskTecnico": ({"conn-type": "outgoing", "disable-account": "Y"}, {}),
}
def custom(nome):
    topo, fixo = V[nome]
    d = {"app-name": nome, **topo, "override-settings": {**FIXO, **fixo}, "default-settings": PADRAO}
    return base64.b64encode(json.dumps(d).encode()).decode()
if __name__ == "__main__":
    print(custom(sys.argv[1]), end="")

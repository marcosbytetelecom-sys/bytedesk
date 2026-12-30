# ByteDesk

Acesso remoto da **Bytetelecom**, baseado no [RustDesk](https://github.com/rustdesk/rustdesk) 1.5.5.

| Versão | Uso | Instala? | Senha |
|---|---|---|---|
| **ByteDesk Suporte Rápido** | Atendimento avulso | Não, só executa | Uso único |
| **ByteDesk** | Servidores e micros escolhidos | Sim | Fixa, diferente em cada máquina |
| **ByteDeskTecnico** | Equipe da Byte | Sim | Não recebe acesso |

## Como é montado

O GitHub Actions baixa o código oficial do RustDesk, aplica `scripts/marca.py` (nome, logo, ícone, cor e servidor) e embute a configuração de `variantes/gerar.py`. Para gerar uma versão nova: **Actions > Montar Bytedesk (Windows) > Run workflow**.

A chave que aparece no código é a chave **pública** do servidor. Nenhuma senha ou chave privada deve ser colocada neste repositório.

## Instalar com senha fixa

Coloque `ByteDesk.exe` e `instalar-bytedesk.ps1` na mesma pasta, abra o PowerShell como administrador e rode:

```powershell
powershell -ExecutionPolicy Bypass -File .\instalar-bytedesk.ps1
```

## Licença

AGPL-3.0, a mesma do RustDesk (veja `LICENSE`). O código-fonte completo é este repositório somado ao [RustDesk 1.5.5](https://github.com/rustdesk/rustdesk/tree/1.5.5). `scripts/allowCustom.py` e `scripts/themeColors.py` vêm do projeto [rdgen](https://github.com/bryangerlach/rdgen) (GPL-3.0). RustDesk é marca de seus autores; o ByteDesk não é um produto oficial do RustDesk.

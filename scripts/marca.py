#!/usr/bin/env python3
"""Aplica a marca da Byte ao codigo do RustDesk 1.5.5. Falha se algum trecho nao existir."""
import base64, os, re, runpy, subprocess, sys
from pathlib import Path
from PIL import Image
R, NOME, AQUI = Path(sys.argv[1]).resolve(), sys.argv[2], Path(__file__).resolve().parent
sys.path.insert(0, str(AQUI.parent / "variantes"))
from gerar import SERVIDOR, CHAVE, V, EXIBE
assert NOME in V
TELA = EXIBE.get(NOME, NOME)
FONTE = "https://github.com/marcosbytetelecom-sys/bytedesk"
def troca(arq, *pares):
    p = R / arq; t = p.read_bytes().decode("utf-8")
    for a, b in pares:
        if "\r\n" in t: a, b = a.replace("\n", "\r\n"), b.replace("\n", "\r\n")
        if a not in t: sys.exit(f"ERRO: trecho nao encontrado em {arq}: {a}")
        t = t.replace(a, b)
    p.write_bytes(t.encode("utf-8"))
troca("libs/hbb_common/src/config.rs", ("rs-ny.rustdesk.com", SERVIDOR), ("OeVuKk5nlHiXp+APNn0Y3pC1Iwpwn44JGqrQCsWqmBw=", CHAVE))
for f in ("Cargo.toml", "libs/portable/Cargo.toml"):
    troca(f, ('ProductName = "RustDesk"', f'ProductName = "{TELA}"'), ('FileDescription = "RustDesk Remote Desktop"', f'FileDescription = "{TELA}"'),
          ('OriginalFilename = "rustdesk.exe"', f'OriginalFilename = "{NOME}.exe"'))
troca("flutter/windows/runner/Runner.rc", ('"RustDesk Remote Desktop"', f'"{TELA}"'), ('VALUE "ProductName", "RustDesk"', f'VALUE "ProductName", "{TELA}"'),
      ('VALUE "InternalName", "rustdesk"', f'VALUE "InternalName", "{NOME}"'), ('"rustdesk.exe"', f'"{NOME}.exe"'),
      ('"CompanyName", "Purslane Tech Pte. Ltd."', '"CompanyName", "Bytetelecom"'))
# textos: troca o nome, mas mantem o credito ao RustDesk
for p in (R / "src/lang").glob("*.rs"):
    L = p.read_bytes().decode("utf-8").split("\n")
    def linha(l):
        m = re.match(r'(\s*\("(?:[^"\\]|\\.)*",\s*)(.*)$', l)
        return m.group(1) + m.group(2).replace("RustDesk", TELA) if m and "powered_by_me" not in l else l
    p.write_bytes("\n".join(map(linha, L)).encode("utf-8"))
troca("flutter/lib/desktop/pages/desktop_setting_page.dart",
      ("Purslane Tech Pte. Ltd.\\n$license", f"Purslane Tech Pte. Ltd.\\n$license\\n{TELA}: versao modificada por Bytetelecom. Codigo-fonte (AGPL-3.0): {FONTE}"))
# nome mostrado na janela, na bandeja e nos textos
G = "crate::get_app_name()"
troca("src/common.rs", ("pub fn is_rustdesk() -> bool {", f'pub fn nome_na_tela() -> String {{\n    "{TELA}".to_owned()\n}}\n\n#[inline]\npub fn is_rustdesk() -> bool {{'))
troca("src/flutter.rs", (f"wide_string(&{G})", "wide_string(&crate::common::nome_na_tela())"))
troca("src/flutter_ffi.rs", ("-> String {\n    get_app_name()\n}", "-> String {\n    crate::common::nome_na_tela()\n}"), ("SyncReturn(get_app_name())", "SyncReturn(crate::common::nome_na_tela())"))
troca("src/lang.rs", (f"let app_name = {G};", "let app_name = crate::common::nome_na_tela();"))
troca("src/tray.rs", (f"                {G},", "                crate::common::nome_na_tela(),"))
troca("src/core_main.rs", (f"FLUTTER_RUNNER_WIN32_WINDOW_CLASS,\n            &{G},", "FLUTTER_RUNNER_WIN32_WINDOW_CLASS,\n            &crate::common::nome_na_tela(),"))
# icones e logo
ic = Image.open(AQUI.parent / "marca/icone.png").convert("RGBA")
g = lambda n: ic.resize((n, n), Image.LANCZOS)
g(512).save(R / "res/icon.png")
tam = [256, 128, 96, 64, 48, 40, 32, 24, 20, 16]
ic256 = g(256)
ic256.save(R / "res/icon.ico", sizes=[(n, n) for n in tam], append_images=[g(n) for n in tam[1:]])
ic256.save(R / "flutter/windows/runner/resources/app_icon.ico", sizes=[(n, n) for n in tam], append_images=[g(n) for n in tam[1:]])
g(32).save(R / "res/tray-icon.ico", sizes=[(32, 32)])
for n, f in ((32, "32x32"), (64, "64x64"), (128, "128x128"), (256, "128x128@2x")): g(n).save(R / f"res/{f}.png")
A = R / "flutter/assets"
g(48).save(A / "icon.png")
g(128).save("/tmp/_i.png" if os.name != "nt" else os.environ["TEMP"] + "/_i.png")
b = base64.b64encode(Path("/tmp/_i.png" if os.name != "nt" else os.environ["TEMP"] + "/_i.png").read_bytes()).decode()
(A / "icon.svg").write_text(f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 128 128"><image width="128" height="128" xlink:href="data:image/png;base64,{b}"/></svg>')
Image.open(AQUI.parent / "marca/logo.png").save(A / "logo.png")
subprocess.run([sys.executable, str(AQUI / "allowCustom.py")], cwd=R, check=True)
subprocess.run([sys.executable, str(AQUI / "themeColors.py")], cwd=R, check=True, env={**os.environ, "THEME_ACCENT": "#F97316", "PYTHONUTF8": "1"})
print("Marca aplicada:", NOME)

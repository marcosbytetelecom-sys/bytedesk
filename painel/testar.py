"""Teste automatico: abre o painel de teste, fotografa e falha se sobrar o nome antigo fora dos creditos."""
import re, sys, os
os.makedirs("fotos", exist_ok=True); RUIM = []
from playwright.sync_api import sync_playwright
U="http://127.0.0.1:8080"
with sync_playwright() as p:
    b=p.chromium.launch(args=["--no-proxy-server"]); c=b.new_context(viewport={"width":1280,"height":800},locale="pt-BR"); g=c.new_page()
    g.goto(U+"/login"); g.wait_for_timeout(800); print(g.title()); g.screenshot(path="fotos/p_login.png")
    m=b.new_context(viewport={"width":390,"height":844},locale="pt-BR").new_page(); m.goto(U+"/login"); m.wait_for_timeout(500); m.screenshot(path="fotos/p_cel.png")
    g.fill("#username","teste"); g.fill("#password","TesteLocal2026x"); g.click('form[action$="/login"] button[type=submit]'); g.wait_for_timeout(1500); print(g.url)
    for u in ("/","/devices","/users","/strategies","/settings","/diagnostics","/client-downloads","/logs/connections","/logs/logins","/account","/account/two-factor","/webclient","/address-books","/setup"):
        r=g.goto(U+u); g.wait_for_timeout(700); t=g.inner_text("body"); s=set(re.findall(r".{0,40}(?:Corten|Rust)Desk.{0,40}",t)); print(u,r.status,g.title(),s or "")
        if s or r.status >= 500: RUIM.append(u)
        if u in("/","/devices","/webclient"): g.screenshot(path="fotos/p_%s.png"%(u.strip("/") or "inicio"))
    g.goto(U+"/"); g.click(".rd-sidebar-version-num"); g.wait_for_timeout(700); g.screenshot(path="fotos/p_sobre.png"); b.close()
if RUIM: sys.exit("FALHOU em: " + ", ".join(RUIM))
print("TELAS_OK")

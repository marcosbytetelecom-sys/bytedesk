<?php
// Troca a marca nas telas do CortenDesk 1.24.3 para ByteDesk. Para tudo se algum trecho nao existir.
// Os creditos ao CortenDesk e ao RustDesk ficam na tela de entrada e na janela "Sobre" (AGPL-3.0).
[$_, $R] = $argv; $M = __DIR__; $N = 'ByteDesk'; $FONTE = 'https://github.com/marcosbytetelecom-sys/bytedesk';
function falha($m) { fwrite(STDERR, "ERRO: $m\n"); exit(1); }
function arquivos($d) { foreach (new RecursiveIteratorIterator(new RecursiveDirectoryIterator($d, FilesystemIterator::SKIP_DOTS)) as $f) if ($f->getExtension() === 'php') yield $f->getPathname(); }
function troca($arq, array $pares) { global $R; $t = file_get_contents("$R/$arq");
    foreach ($pares as $a => $b) { if (!str_contains($t, $a)) falha("trecho nao encontrado em $arq: $a"); $t = str_replace($a, $b, $t); } file_put_contents("$R/$arq", $t); }

// 1. logos, com nome de arquivo novo para o navegador nao reaproveitar os antigos
$png = base64_encode(file_get_contents("$M/icone.png")); $img = "$R/public/assets/images";
file_put_contents("$img/bytedesk-sm.svg", '<svg xmlns="http://www.w3.org/2000/svg" width="88" height="88" viewBox="0 0 88 88"><image x="4" y="4" width="80" height="80" href="data:image/png;base64,'.$png.'"/></svg>');
file_put_contents("$img/bytedesk-logo-light.svg", '<svg xmlns="http://www.w3.org/2000/svg" width="420" height="88" viewBox="0 0 420 88"><image x="2" y="10" width="68" height="68" href="data:image/png;base64,'.$png.'"/><text x="84" y="60" font-family="Helvetica, Arial, sans-serif" font-size="42" font-weight="700" fill="#ffffff">Byte<tspan fill="#f97316">Desk</tspan></text></svg>');
copy("$M/icone.png", "$R/public/rdclient/bytedesk.png") || falha('icone do cliente web');

// 2. telas
troca('resources/views/layouts/guest.blade.php', ['<p class="rd-auth-note"><a href="https://cortendesk.com/">{{ __(\'nav.auth_footer\', [\'year\' => now()->year]) }}</a></p>' => '']);
troca('resources/views/auth/login.blade.php', ["            @endunless\n\n            {{-- A quiet link" => <<<HTML
            @endunless

            <p class="rd-auth-note text-center mt-3 mb-0" style="font-size:.75rem;line-height:1.5">
                Baseado em <a href="https://github.com/marcpope/cortendesk" target="_blank" rel="noopener">CortenDesk</a>
                e <a href="https://github.com/rustdesk/rustdesk" target="_blank" rel="noopener">RustDesk</a>, softwares livres (AGPL-3.0).
                <a href="$FONTE" target="_blank" rel="noopener">Código-fonte</a>
            </p>

            {{-- A quiet link
HTML]);
$p = "$R/resources/views/layouts/partials/sidebar.blade.php"; $t = file_get_contents($p);
$t = preg_replace('~\s*<a href="https://cortendesk\.com/sponsor".*?</a>~s', '', $t, 1, $n); if ($n !== 1) falha('link de apoio no menu'); file_put_contents($p, $t);
foreach (arquivos("$R/resources/views") as $f) { $o = $t = file_get_contents($f);
    $t = str_replace(['assets/images/cortendesk-sm.svg', 'assets/images/cortendesk-logo-light.svg', 'Corten<span>Desk</span>', '/rdclient/logo.png'],
        ['assets/images/bytedesk-sm.svg', 'assets/images/bytedesk-logo-light.svg', 'Byte<span>Desk</span>', '/rdclient/bytedesk.png'], $t);
    if (!str_ends_with($f, 'auth/login.blade.php')) $t = str_replace(['CortenDesk', 'RustDesk'], $N, $t);
    else $t = str_replace('alt="CortenDesk"', "alt=\"$N\"", $t);
    if ($t !== $o) file_put_contents($f, $t); }

// 3. textos de todos os idiomas; o aviso de autoria da janela "Sobre" continua com o nome do autor original
foreach (arquivos("$R/lang") as $f) { $antes = include $f; $l = explode("\n", file_get_contents($f));
    foreach ($l as &$x) if (!str_contains($x, "'about_copyright'")) $x = preg_replace_callback('~(=>\s*)(.*)$~u', fn ($m) => $m[1].str_replace(['CortenDesk', 'RustDesk'], $N, $m[2]), $x);
    unset($x); file_put_contents("$f.novo", implode("\n", $l)); $depois = include "$f.novo";
    if (array_keys($antes) !== array_keys($depois)) falha("chaves mudaram em $f"); rename("$f.novo", $f); }

// 4. nomes que vem do codigo
troca('app/Support/TwoFactor.php', ["ISSUER = 'CortenDesk'" => "ISSUER = '$N'"]);
troca('app/Http/Controllers/WebClientPageController.php', ["'CortenDesk'" => "'$N'"]);
troca('app/Services/AppriseNotifications.php', ["'CortenDesk notification test'" => "'$N notification test'"]);
troca('app/Services/Backups/BackupService.php', ['not a CortenDesk backup' => "not a $N backup", 'Upgrade CortenDesk first' => "Upgrade $N first", 'made with CortenDesk ' => "made with $N "]);
troca('app/Livewire/StrategyList.php', ['RustDesk' => $N]);
troca('app/Http/Controllers/Api/ClientAuthController.php', ['A RustDesk client' => "A $N client"]);
troca('public/rdclient/app.js', ['Corten<span>Desk</span>' => 'Byte<span>Desk</span>', '/rdclient/logo.png' => '/rdclient/bytedesk.png', 'CortenDesk' => $N]);
troca('public/rdclient/manifest.webmanifest', ['CortenDesk' => $N, '/rdclient/logo.png' => '/rdclient/bytedesk.png']);

// 5. confere: nenhum nome antigo fora dos creditos
$sobra = [];
foreach (["$R/resources/views", "$R/lang"] as $d) foreach (arquivos($d) as $f) foreach (file($f) as $i => $l)
    if (preg_match('/CortenDesk|RustDesk|Corten</', $l) && !str_contains($l, "'about_copyright'") && !str_ends_with($f, 'auth/login.blade.php')) $sobra[] = "$f:".($i + 1);
if ($sobra) falha("nome antigo em:\n".implode("\n", $sobra));
echo "MARCA_OK\n";

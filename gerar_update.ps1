param(
  [Parameter(Mandatory=$true)][string]$Version,
  [string]$Notes = "Actualización del Launcher Durkhar.",
  [string]$Password = "",
  [switch]$IncluirAurasFundos
)
$ErrorActionPreference = "Stop"
$repo = $PSScriptRoot
$src = "C:\Users\sites2\Documents\Nova pasta\Launcher Durkhar"
$pakTool = "C:\Users\sites2\Documents\Nova pasta\DurkharPakTool\DurkharPakTool.ps1"
if (-not (Test-Path $pakTool)) {
  throw "DurkharPakTool.ps1 nao encontrado em: $pakTool"
}

# O exe precisa dizer a mesma versao do pacote; senao o launcher pede para atualizar em todo inicio.
$exeVer = (Get-Item "$src\Naruto Online.exe").VersionInfo.FileVersion
if ($exeVer -ne "$Version.0") {
  throw "O 'Naruto Online.exe' esta na versao $exeVer, mas o pacote e $Version. Ajuste o AssemblyFileVersion do exe para $Version.0, recompile e tente de novo."
}

$tmp = Join-Path $env:TEMP ("durkhar_pkg_" + [Guid]::NewGuid().ToString("N"))
$stageOv = Join-Path $env:TEMP ("durkhar_ov_" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path "$tmp\CustomOverrides", "$stageOv\natal" | Out-Null

Copy-Item "$src\Naruto Online.exe" "$tmp\Naruto Online.exe" -Force
# O atualizador vai como .new.exe: o ActualizarLauncher.exe em uso nao pode ser sobrescrito;
# o novo se promove sozinho (e pede UAC quando o launcher esta em Program Files).
Copy-Item "$src\ActualizarLauncher.exe" "$tmp\ActualizarLauncher.new.exe" -Force

# Base: o pak atual da pasta do launcher (tudo que ja estava la). Soltos e Publicar entram por cima.
if (Test-Path "$src\CustomOverrides\durkhar.pak") {
  if ($Password -ne "") {
    & powershell -NoProfile -ExecutionPolicy Bypass -File $pakTool -Mode unpack -Pak "$src\CustomOverrides\durkhar.pak" -ExtractDir $stageOv -Password $Password | Out-Null
  } else {
    & powershell -NoProfile -ExecutionPolicy Bypass -File $pakTool -Mode unpack -Pak "$src\CustomOverrides\durkhar.pak" -ExtractDir $stageOv | Out-Null
  }
}
# A DLL de extras (dia/noite, CEF, replays) acompanha o exe novo
Copy-Item "$src\DurkharDayNightExt.dll" "$tmp\DurkharDayNightExt.dll" -Force
# A DLL de extras usa a de gravacao automatica de replays: tem que ir junto, senao o menu Extras da erro
if (Test-Path "$src\DurkharAutoReplay.dll") { Copy-Item "$src\DurkharAutoReplay.dll" "$tmp\DurkharAutoReplay.dll" -Force } else { throw "DurkharAutoReplay.dll nao encontrado em $src" }
# O novo painel de contas (tela cheia) vive nesta DLL: o exe novo a carrega ao abrir o painel; sem ela o painel nao abre
if (Test-Path "$src\DurkharHub.dll") { Copy-Item "$src\DurkharHub.dll" "$tmp\DurkharHub.dll" -Force } else { throw "DurkharHub.dll nao encontrado em $src" }
# Versao instalada (o launcher compara com a do GitHub)
[IO.File]::WriteAllText("$tmp\launcher_version.txt", $Version, (New-Object System.Text.UTF8Encoding($false)))
# Coleta apenas os arquivos PUBLICOS da atualizacao para empacotar no durkhar.pak criptografado:
Copy-Item "$src\CustomOverrides\ninjaplugin.swf" "$stageOv\ninjaplugin.swf" -Force -ErrorAction SilentlyContinue
Copy-Item "$src\CustomOverrides\DurkharPanel.swf" "$stageOv\DurkharPanel.swf" -Force -ErrorAction SilentlyContinue
Copy-Item "$src\CustomOverrides\secretrollplugin.swf" "$stageOv\secretrollplugin.swf" -Force -ErrorAction SilentlyContinue
Copy-Item "$src\CustomOverrides\19001001_outdoor.swf" "$stageOv\19001001_outdoor.swf" -Force -ErrorAction SilentlyContinue
# Efeitos (aura do Madara etc.): vai a copia FIXA "de todos" que fica no repositorio (publico\),
# nao a da pasta do launcher. Assim as mudancas pessoais da vila da chuva nao vao para os jogadores.
Copy-Item "$repo\publico\NinjaOutdoorEffectInfos.xml" "$stageOv\NinjaOutdoorEffectInfos.xml" -Force
# Ciclo dia/tarde/noite pela hora do servidor + sombras dos personagens
Copy-Item "$src\CustomOverrides\mapplugin.swf" "$stageOv\mapplugin.swf" -Force -ErrorAction SilentlyContinue
# Modo inverno (Extras): mesmo mapa com neve no chao, nevando e luzes de Natal
Copy-Item "$src\CustomOverrides\mapplugin_winter.swf" "$stageOv\mapplugin_winter.swf" -Force -ErrorAction SilentlyContinue
# Sem ciclo dia/tarde/noite (opcao do menu Extras)
Copy-Item "$src\CustomOverrides\mapplugin_notime.swf" "$stageOv\mapplugin_notime.swf" -Force -ErrorAction SilentlyContinue
Copy-Item "$src\CustomOverrides\mapplugin_winter_notime.swf" "$stageOv\mapplugin_winter_notime.swf" -Force -ErrorAction SilentlyContinue
# Modo inverno: ninjas de Natal em Konoha Sur (so carregados com o modo inverno ligado)
Copy-Item "$src\CustomOverrides\natal\*" "$stageOv\natal\" -Force -ErrorAction SilentlyContinue
# Titulo 999999 com a arte original do jogo
Copy-Item "$src\CustomOverrides\999999.swf" "$stageOv\999999.swf" -Force -ErrorAction SilentlyContinue
# Plugin de eventos: melhorias + eventos novos do servidor + AUTO no Entrenamiento de Ninjutsu
Copy-Item "$src\CustomOverrides\OperatingActivityPlugin.swf" "$stageOv\OperatingActivityPlugin.swf" -Force -ErrorAction SilentlyContinue
# Minijogo do Atrapa Tangyuan (evento 800191) com o botao AUTO
Copy-Item "$src\CustomOverrides\800191.swf" "$stageOv\800191.swf" -Force -ErrorAction SilentlyContinue
# Titulo 400012 com arte personalizada
Copy-Item "$src\CustomOverrides\400012.swf" "$stageOv\400012.swf" -Force -ErrorAction SilentlyContinue
# Batalha: botao de velocidade com a cor original, replays e correcao das dicas
Copy-Item "$src\CustomOverrides\battleplugin.swf" "$stageOv\battleplugin.swf" -Force -ErrorAction SilentlyContinue
# Ilusao Ilimitada: aviso de tentativas esgotadas em espanhol
Copy-Item "$src\CustomOverrides\InfiniteIdolPlugin.swf" "$stageOv\InfiniteIdolPlugin.swf" -Force -ErrorAction SilentlyContinue
# Plugins com os nomes internos padronizados + dungeonplugin/rsmodelplugin refatorados + homeplugin em espanhol
foreach ($p in @("cardpackageplugin.swf","ninjaaidplugin.swf","tabardplugin.swf","equipmentplugin.swf","guildplugin.swf","homeplugin.swf","ActivityPlugin.swf","pluginactivity.swf","dungeonplugin.swf","rsmodelplugin.swf")) {
  Copy-Item "$src\CustomOverrides\$p" "$stageOv\$p" -Force -ErrorAction SilentlyContinue
}

# Versoes novas testadas na pasta Exclusivo: ficam em CustomOverrides\Publicar e substituem as anteriores no pak
if (Test-Path "$src\CustomOverrides\Publicar") {
  Get-ChildItem "$src\CustomOverrides\Publicar" -File | ForEach-Object { Copy-Item $_.FullName "$stageOv\$($_.Name)" -Force }
}

# Empacota todos os overrides publicos no pacote unico criptografado (pede a senha se nao for passada)
Write-Host ("Pak vai levar: " + ((Get-ChildItem $stageOv -Recurse -File | ForEach-Object { $_.Name }) -join ", "))
$outPak = "$tmp\CustomOverrides\durkhar.pak"
if ($Password -ne "") {
  & powershell -NoProfile -ExecutionPolicy Bypass -File $pakTool -Mode pack -SourceDir $stageOv -OutPak $outPak -Password $Password
} else {
  & powershell -NoProfile -ExecutionPolicy Bypass -File $pakTool -Mode pack -SourceDir $stageOv -OutPak $outPak
}
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $outPak)) {
  Remove-Item -Recurse -Force $stageOv, $tmp -ErrorAction SilentlyContinue
  throw "Falha ao gerar durkhar.pak criptografado."
}
Remove-Item -Recurse -Force $stageOv

# Opcoes de batalha (Extras): modelos sem aura e fundos aleatorios. Pesam ~35 MB, por isso so entram com -IncluirAurasFundos.
if ($IncluirAurasFundos) {
  foreach ($sub in @("auras", "fundos")) {
    $from = Join-Path $src "CustomOverrides\Exclusivo\$sub"
    if (Test-Path $from) {
      $to = Join-Path $tmp "CustomOverrides\Exclusivo\$sub"
      New-Item -ItemType Directory -Force -Path $to | Out-Null
      Copy-Item "$from\*" $to -Force
    }
  }
}

# Arquivos pequenos de Exclusivo que sempre acompanham o pacote: animacao leve do Madara no mapa e o stub da opcao de saltar esotericas.
foreach ($sub in @("mapa_ligero", "esot_skip")) {
  $from = Join-Path $src "CustomOverrides\Exclusivo\$sub"
  if (Test-Path $from) {
    $to = Join-Path $tmp "CustomOverrides\Exclusivo\$sub"
    New-Item -ItemType Directory -Force -Path $to | Out-Null
    Copy-Item "$from\*" $to -Force
  }
}

$zipPath = Join-Path $repo "update.zip"
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::CreateFromDirectory($tmp, $zipPath, [System.IO.Compression.CompressionLevel]::Optimal, $false)
Remove-Item -Recurse -Force $tmp
$sha = (Get-FileHash $zipPath -Algorithm SHA256).Hash.ToLower()
$obj = [ordered]@{
  version = $Version
  notes = $Notes
  zipUrl = "https://raw.githubusercontent.com/DouglasGiordani/LauncherDurkhar-Updates/main/update.zip"
  sha256 = $sha
}
[IO.File]::WriteAllText((Join-Path $repo "version.json"), ($obj | ConvertTo-Json), (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Pronto! Versao $Version empacotada em update.zip com durkhar.pak criptografado (SHA256=$sha). Agora faca Commit e Push no GitHub Desktop."

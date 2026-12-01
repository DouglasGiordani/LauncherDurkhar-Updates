param(
  [Parameter(Mandatory=$true)][string]$Version,
  [string]$Notes = "Actualización del Launcher Durkhar."
)
$repo = $PSScriptRoot
$src = "C:\Users\sites2\Documents\Nova pasta\Launcher Durkhar"
$tmp = Join-Path $env:TEMP ("durkhar_pkg_" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path "$tmp\CustomOverrides" | Out-Null
Copy-Item "$src\Naruto Online.exe" "$tmp\Naruto Online.exe" -Force
# O atualizador vai como .new.exe: o ActualizarLauncher.exe em uso nao pode ser sobrescrito;
# o novo se promove sozinho (e pede UAC quando o launcher esta em Program Files).
Copy-Item "$src\ActualizarLauncher.exe" "$tmp\ActualizarLauncher.new.exe" -Force
Copy-Item "$src\CustomOverrides\ninjaplugin.swf" "$tmp\CustomOverrides\ninjaplugin.swf" -Force
Copy-Item "$src\CustomOverrides\battleplugin_opt.swf" "$tmp\CustomOverrides\battleplugin_opt.swf" -Force
Copy-Item "$src\CustomOverrides\DurkharPanel.swf" "$tmp\CustomOverrides\DurkharPanel.swf" -Force
Copy-Item "$src\CustomOverrides\secretrollplugin.swf" "$tmp\CustomOverrides\secretrollplugin.swf" -Force
Copy-Item "$src\CustomOverrides\19001001_outdoor.swf" "$tmp\CustomOverrides\19001001_outdoor.swf" -Force
# Efeitos (aura do Madara etc.): vai a copia FIXA "de todos" que fica no repositorio (publico\),
# nao a da pasta do launcher. Assim as mudancas pessoais da vila da chuva nao vao para os jogadores.
Copy-Item "$repo\publico\NinjaOutdoorEffectInfos.xml" "$tmp\CustomOverrides\NinjaOutdoorEffectInfos.xml" -Force
# Ciclo dia/tarde/noite pela hora do servidor + sombras dos personagens
Copy-Item "$src\CustomOverrides\mapplugin.swf" "$tmp\CustomOverrides\mapplugin.swf" -Force
# Modo inverno (Extras): mesmo mapa com neve no chao, nevando e luzes de Natal
Copy-Item "$src\CustomOverrides\mapplugin_winter.swf" "$tmp\CustomOverrides\mapplugin_winter.swf" -Force
# Modo inverno: ninjas de Natal em Konoha Sur (so carregados com o modo inverno ligado)
New-Item -ItemType Directory -Force -Path "$tmp\CustomOverrides\natal" | Out-Null
Copy-Item "$src\CustomOverrides\natal\*" "$tmp\CustomOverrides\natal\" -Force
# Optimiz: modelos de ninjas no mapa com animacoes otimizadas (so usados com a otimizacao ativada)
New-Item -ItemType Directory -Force -Path "$tmp\CustomOverrides\Optimiz" | Out-Null
Copy-Item "$src\CustomOverrides\Optimiz\*" "$tmp\CustomOverrides\Optimiz\" -Force
# Titulo 999999 com a arte original do jogo (substitui uma versao antiga personalizada)
Copy-Item "$src\CustomOverrides\999999.swf" "$tmp\CustomOverrides\999999.swf" -Force
# Plugin de eventos: melhorias + eventos novos do servidor + AUTO no Entrenamiento de Ninjutsu
Copy-Item "$src\CustomOverrides\OperatingActivityPlugin.swf" "$tmp\CustomOverrides\OperatingActivityPlugin.swf" -Force
# Minijogo do Atrapa Tangyuan (evento 800191) com o botao AUTO
Copy-Item "$src\CustomOverrides\800191.swf" "$tmp\CustomOverrides\800191.swf" -Force
# Titulo 400012 com arte personalizada
Copy-Item "$src\CustomOverrides\400012.swf" "$tmp\CustomOverrides\400012.swf" -Force
# Batalha: botao de velocidade com a cor original, replays e correcao das dicas
Copy-Item "$src\CustomOverrides\battleplugin.swf" "$tmp\CustomOverrides\battleplugin.swf" -Force
# Ilusao Ilimitada: aviso de tentativas esgotadas em espanhol
Copy-Item "$src\CustomOverrides\InfiniteIdolPlugin.swf" "$tmp\CustomOverrides\InfiniteIdolPlugin.swf" -Force
# Plugins com os nomes internos padronizados (precisam ir juntos com o painel e o ninjaplugin)
foreach ($p in @("cardpackageplugin.swf","ninjaaidplugin.swf","tabardplugin.swf","equipmentplugin.swf","guildplugin.swf","homeplugin.swf","ActivityPlugin.swf","pluginactivity.swf")) {
  Copy-Item "$src\CustomOverrides\$p" "$tmp\CustomOverrides\$p" -Force
}
# Optimiz ligado: golpes e transformacoes mais leves (so sao usados com a otimizacao ativada)
foreach ($p in @("Banzhongyanzhizhan_aoyi2.swf","Banzhongyanzhizhan_beidong.swf","Banzhongyanzhizhan_pugong1.swf","Banzhongyanzhizhan_pugong2.swf",
  "Banzhongyanzhizhan_shanbi.swf","Banzhongyanzhizhan_zhuida1.swf","Banzhongyanzhizhan_zhuida2.swf",
  "YuzhibobanZhongyanzhizhan_Haohuomieshi.swf","YuzhibobanZhongyanzhizhan_Haohuomieshi_BUFF.swf",
  "YuzhibobanZhongyanzhizhan_Wanhtongxielunyan.swf","YuzhibobanZhongyanzhizhan_Wanhtongxielunyan_bao.swf",
  "YuzhibobanZhongyanzhizhan_Wanhtongxielunyan_shouji.swf","YuzhibobanZhongyanzhizhan_yingfenshen_bao.swf",
  "Zhujianzhongyanhuashujiejianglin_jin.swf","ZLYmaozhenqianben.swf","PeienTDchufa1_dibaotianxing1.swf","xuzuobanbati.swf",
  "11003351.swf","11011751.swf")) {
  Copy-Item "$src\CustomOverrides\$p" "$tmp\CustomOverrides\$p" -Force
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
Write-Host "Pronto! Versao $Version empacotada em update.zip (SHA256=$sha). Agora faca Commit e Push no GitHub Desktop."
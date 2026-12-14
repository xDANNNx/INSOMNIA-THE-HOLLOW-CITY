$ErrorActionPreference = "Stop"
$Root = Join-Path $PSScriptRoot "..\game\godot\fonts"
New-Item -ItemType Directory -Force -Path $Root | Out-Null
$Base = "https://raw.githubusercontent.com/google/fonts/main/ofl"
$Files = @(
  @{ Path="notosans/NotoSans[wdth,wght].ttf"; Name="NotoSans.ttf" },
  @{ Path="notosansmono/NotoSansMono[wdth,wght].ttf"; Name="NotoSansMono.ttf" },
  @{ Path="notosansarabic/NotoSansArabic[wdth,wght].ttf"; Name="NotoSansArabic.ttf" },
  @{ Path="notosanssc/NotoSansSC[wght].ttf"; Name="NotoSansSC.ttf" },
  @{ Path="notosansjp/NotoSansJP[wght].ttf"; Name="NotoSansJP.ttf" },
  @{ Path="notosanskr/NotoSansKR[wght].ttf"; Name="NotoSansKR.ttf" }
)
foreach ($Item in $Files) {
  $Destination = Join-Path $Root $Item.Name
  $EncodedPath = $Item.Path.Replace("[", "%5B").Replace("]", "%5D")
  $Url = "$Base/$EncodedPath"
  Write-Host "Downloading $($Item.Name)..."
  Invoke-WebRequest -Uri $Url -OutFile $Destination
  if ((Get-Item $Destination).Length -lt 10000) { throw "Font download looks incomplete: $($Item.Name)" }
}
$LicenseUrl = "https://raw.githubusercontent.com/google/fonts/main/ofl/notosans/OFL.txt"
Invoke-WebRequest -Uri $LicenseUrl -OutFile (Join-Path $Root "OFL.txt")
Write-Host "Font files downloaded to $Root"
Write-Host "Review OFL.txt and keep the license with redistributed font files."

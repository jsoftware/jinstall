param([Parameter(Mandatory=$true)][ValidateSet('0','1')][string]$Architecture)
$ErrorActionPreference = 'Stop'

$ver = (Get-Content -Path revision.txt -Raw).Trim()
$t = $ver.Split('.')
$rnum = $t[0] + '.' + $t[1]
$rver = $rnum + '.' + $t[2].Split('-')[0].Trim()
$rel = 'j' + $rnum
$arm64 = ''
$rwin = 'win64'
if ($Architecture -eq '1') {
  $arm64 = '-arm64'
  $rwin = 'winarm64'
}

Copy-Item -Path aio\* -Destination . -Recurse -Force
$ini = 'install.nsi'
((Get-Content -Path $ini -Raw) -replace 'VVV',$rwin -replace 'XXX',$rnum -replace 'YYY',$rver) | Set-Content -Path $ini

if ($Architecture -eq '0') {
  $pfn = 'c:\program files (x86)\nsis\'
  Copy-Item CPUFeatures.dll ($pfn + 'plugins\x86-unicode')
  Copy-Item CPUFeatures.nsh ($pfn + 'include')
}

function Expand-Zip($Archive, $Destination) {
  & 7z x -y $Archive "-o$Destination"
  if ($LASTEXITCODE -ne 0) { throw "7z failed: $Archive" }
}

New-Item -ItemType Directory -Force temp | Out-Null
Expand-Zip "$rwin.zip" 'temp\base'
Move-Item "temp\base\$rel\*" 'resources\x64'

$url = 'https://www.jsoftware.com/download/' + $rel
foreach ($variant in @('full','slim')) {
  $suffix = if ($variant -eq 'slim') { '-slim' } else { '' }
  $jqt = "jqt-win$arm64$suffix.zip"
  $qtl = "qt610-win$arm64$suffix.zip"
  $dest = "resources\qt-$variant"
  New-Item -ItemType Directory -Force $dest | Out-Null
  Invoke-WebRequest -UseBasicParsing "$url/qtide/$jqt" -OutFile "temp\$jqt"
  Invoke-WebRequest -UseBasicParsing "$url/qtlib/$qtl" -OutFile "temp\$qtl"
  Expand-Zip "temp\$jqt" $dest
  Expand-Zip "temp\$qtl" $dest
  foreach ($file in @('qt.exp','qt.lib')) {
    $path = Join-Path $dest $file
    if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path }
  }
  if (!(Test-Path -LiteralPath "$dest\jqt.exe")) { throw "Missing jqt.exe in $dest" }
}

$files = foreach ($variant in @('full','slim')) {
  $root = (Resolve-Path "resources\qt-$variant").Path
  Get-ChildItem -LiteralPath $root -File -Recurse | ForEach-Object {
    $_.FullName.Substring($root.Length + 1)
  }
}
$lines = @('!macro RemoveQtFiles')
foreach ($file in ($files | Sort-Object -Unique)) {
  $path = '$INSTDIR\bin\' + $file.Replace('$','$$')
  $lines += '    ${If} ${FileExists} "' + $path + '"'
  $lines += '      ClearErrors'
  $lines += '      Delete "' + $path + '"'
  $lines += '      ${If} ${Errors}'
  $lines += '        MessageBox MB_ICONSTOP "Cannot replace Qt files. Close J and try again." /SD IDOK'
  $lines += '        SetErrorLevel 1'
  $lines += '        Abort'
  $lines += '      ${EndIf}'
  $lines += '    ${EndIf}'
}
$lines += '!macroend'
$lines | Set-Content -Path qt-remove.nsh -Encoding utf8

if ($Architecture -eq '0') {
  New-Item -ItemType Directory -Force resources\je | Out-Null
  $url = "https://www.jsoftware.com/download/jengine/$rel/windows/j64"
  Invoke-WebRequest -UseBasicParsing "$url/javx2.dll" -OutFile 'resources\je\javx2.dll'
}

$lapack = 'https://www.jsoftware.com/download/lapackbin/windows'
$cpu = if ($Architecture -eq '0') { 'x64' } else { 'arm64' }
New-Item -ItemType Directory -Force resources\lapack | Out-Null
Invoke-WebRequest -UseBasicParsing "$lapack/$cpu/libopenblas.dll" -OutFile 'resources\lapack\libopenblas.dll'
if ($Architecture -eq '0') {
  Invoke-WebRequest -UseBasicParsing "$lapack/x64/libopenblas-avx2.dll" -OutFile 'resources\lapack\libopenblas-avx2.dll'
}

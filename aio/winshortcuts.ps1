$ErrorActionPreference = 'Stop'
$root = $env:JINSTALL_ROOT
$release = $env:JINSTALL_RELEASE
$qt = $env:JINSTALL_QT
$bin = Join-Path $root 'bin'
$icons = Join-Path $bin 'icons'
$ws = New-Object -ComObject WScript.Shell

function New-JShortcut($Folder, $Name, $Target, $Arguments, $Icon) {
  if (!(Test-Path -LiteralPath $Target -PathType Leaf)) {
    throw "Shortcut target not found: $Target"
  }
  $link = $ws.CreateShortcut((Join-Path $Folder "$Name$release.lnk"))
  $link.TargetPath = $Target
  $link.Arguments = $Arguments
  $link.WorkingDirectory = $env:JINSTALL_WORKDIR
  $link.IconLocation = (Join-Path $icons $Icon) + ',0'
  $link.Save()
}

foreach ($folder in @($env:JINSTALL_DESKTOP, $env:JINSTALL_MENU)) {
  if ([string]::IsNullOrWhiteSpace($folder)) { throw 'Missing shortcut folder' }
  New-Item -ItemType Directory -Path $folder -Force | Out-Null
  New-JShortcut $folder 'JConsole ' (Join-Path $bin 'jconsole.exe') '' 'jgray.ico'
  New-JShortcut $folder 'JHS ' (Join-Path $bin 'jconsole.exe') '~addons/ide/jhs/config/jhs.cfg' 'jblue.ico'
  New-JShortcut $folder 'JBreak ' (Join-Path $bin 'jbreak.bat') '' 'jyellow.ico'
  if ($qt -ne 'none') {
    New-JShortcut $folder 'JQt ' (Join-Path $bin 'jqt.exe') '' 'jgreen.ico'
  }
}
Write-Output 'JINSTALL_SHORTCUTS_OK'

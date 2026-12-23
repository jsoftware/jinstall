wininstall=: 3 : 0
try.
  addons=. getenv 'JINSTALL_ADDONS'
  shorts=. getenv 'JINSTALL_SHORTCUTS'
  assert. (<addons) e. ;:'all none'
  assert. (<shorts) e. ;:'true false'
  if. addons -: 'all' do.
    echo 'Installing Addons...'
    install 'all'
  end.
  if. shorts -: 'true' do.
    echo 'Installing shortcuts...'
    load 'task'
    exe=. (getenv 'SystemRoot'), '\System32\WindowsPowerShell\v1.0\powershell.exe'
    cmd=. '"',exe,'" -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "', (jpath '~bin/winshortcuts.ps1'),'"'
    result=. spawn_jtask_ cmd
    echo result
    assert. 1 e. 'JINSTALL_SHORTCUTS_OK' E. result
  end.
  echo 'Installation complete'
  exit 0
catch.
  echo 13!:12''
  exit 1
end.
)
wininstall''

# substition examples:
# 3V "win64" or "winarm64"
# 3X 9.4
# 3Y 9.4.1

Name "JXXX"
SetCompressor /SOLID lzma
Unicode True

# General Symbol Definitions
!define REGKEY "SOFTWARE\$(^Name)"
!define VERSION YYY
!define COMPANY Jsoftware
!define URL http://www.jsoftware.com

# MultiUser Symbol Definitions
!define MULTIUSER_EXECUTIONLEVEL Highest
!define MULTIUSER_MUI
!define MULTIUSER_INSTALLMODE_DEFAULT_REGISTRY_KEY "${REGKEY}"
!define MULTIUSER_INSTALLMODE_DEFAULT_REGISTRY_VALUENAME MultiUserInstallMode
!define MULTIUSER_INSTALLMODE_COMMANDLINE
!define MULTIUSER_INSTALLMODE_INSTDIR "$(^Name)"
!define MULTIUSER_INSTALLMODE_INSTDIR_REGISTRY_KEY "${REGKEY}"
!define MULTIUSER_INSTALLMODE_INSTDIR_REGISTRY_VALUE "Path"
!define MULTIUSER_USE_PROGRAMFILES64

# MUI Symbol Definitions
!define MUI_ICON "resources\inst.ico"
!define MUI_UNICON "resources\uninst.ico"
!define MUI_HEADERIMAGE_BITMAP "resources\sm.bmp"
!define MUI_WELCOMEFINISHPAGE_BITMAP "resources\lg.bmp"
!define MUI_FINISHPAGE_NOAUTOCLOSE
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_BITMAP_NOSTRETCH
!define MUI_HEADERIMAGE_RIGHT
!define MUI_UNFINISHPAGE_NOAUTOCLOSE

# Included files
!include MultiUser.nsh
!include Sections.nsh
!include MUI2.nsh
!include x64.nsh
!include LogicLib.nsh
!include nsDialogs.nsh
!include FileFunc.nsh
!if "VVV" S== "win64"
!include CPUFeatures.nsh
!endif
!include qt-remove.nsh

# Variables
Var StartMenuGroup
Var QtChoice
Var AddonChoice
Var ShortcutChoice
Var PathControl
Var QtControl
Var AddonControl
Var ShortcutControl

# Installer pages
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE resources\x64\license.txt
!insertmacro MULTIUSER_PAGE_INSTALLMODE
Page custom OptionsPage OptionsLeave
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

# Installer languages
!insertmacro MUI_LANGUAGE English

# Installer attributes
Outfile jXXX_VVV.exe
InstallDir "$(^Name)"
CRCCheck on
XPStyle on
ShowInstDetails show
VIProductVersion "${VERSION}.0"
VIAddVersionKey ProductName "$(^Name)"
VIAddVersionKey ProductVersion "${VERSION}"
VIAddVersionKey CompanyName "${COMPANY}"
VIAddVersionKey CompanyWebsite "${URL}"
VIAddVersionKey FileVersion "${VERSION}"
VIAddVersionKey FileDescription ""
VIAddVersionKey LegalCopyright ""
InstallDirRegKey HKLM "${REGKEY}" Path
ShowUninstDetails show

# Installer sections
Section -Main SEC0000
    SetRegView 64
    Call ValidateInstallPath
    !insertmacro RemoveQtFiles
    SetOutPath $INSTDIR
    SetOverwrite on
    File /r resources\x64\*
    SetOutPath $INSTDIR\bin
!if "VVV" S== "win64"
    ${If} ${CPUSupports} "AVX2"
      File /oname=j.dll resources\je\javx2.dll
      File /oname=libopenblas.dll resources\lapack\libopenblas-avx2.dll
    ${Else}
      File resources\lapack\libopenblas.dll
    ${EndIf}
!else
    File resources\lapack\libopenblas.dll
!endif
    ${If} $QtChoice == "full"
      File /r resources\qt-full\*
    ${ElseIf} $QtChoice == "slim"
      File /r resources\qt-slim\*
    ${EndIf}
    File wininstall.ijs
    File winshortcuts.ps1
    WriteRegStr SHCTX "${REGKEY}\Components" Main 1
SectionEnd

Section -post SEC0001
    SetRegView 64
    ExecWait '"$INSTDIR\jreg.cmd"'
    StrCpy $StartMenuGroup "$(^Name)"
    WriteRegStr SHCTX "${REGKEY}" Path $INSTDIR
    WriteRegStr SHCTX "${REGKEY}" StartMenuGroup $StartMenuGroup
    SetOutPath $INSTDIR
    WriteUninstaller $INSTDIR\uninstall.exe
    WriteRegStr SHCTX "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$(^Name)" DisplayName "$(^Name)"
    WriteRegStr SHCTX "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$(^Name)" DisplayVersion "${VERSION}"
    WriteRegStr SHCTX "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$(^Name)" Publisher "${COMPANY}"
    WriteRegStr SHCTX "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$(^Name)" URLInfoAbout "${URL}"
    WriteRegStr SHCTX "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$(^Name)" DisplayIcon $INSTDIR\uninstall.exe
    WriteRegStr SHCTX "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$(^Name)" UninstallString '"$INSTDIR\uninstall.exe" /$MultiUser.InstallMode'
    WriteRegDWORD SHCTX "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$(^Name)" NoModify 1
    WriteRegDWORD SHCTX "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$(^Name)" NoRepair 1
SectionEnd

!macro SetInstallEnv name value
    System::Call 'kernel32::SetEnvironmentVariableW(w "${name}", w "${value}") i.r0'
    ${If} $0 == 0
      MessageBox MB_ICONSTOP "Could not set ${name}." /SD IDOK
      SetErrorLevel 1
      Abort
    ${EndIf}
!macroend

!macro RemoveShortcuts
    Delete "$DESKTOP\JXXX.lnk"
    Delete "$DESKTOP\JConsoleXXX.lnk"
    Delete "$DESKTOP\JHSXXX.lnk"
    Delete "$DESKTOP\JBreakXXX.lnk"
    ${If} $StartMenuGroup != ""
      Delete "$SMPROGRAMS\$StartMenuGroup\JXXX.lnk"
      Delete "$SMPROGRAMS\$StartMenuGroup\JConsoleXXX.lnk"
      Delete "$SMPROGRAMS\$StartMenuGroup\JHSXXX.lnk"
      Delete "$SMPROGRAMS\$StartMenuGroup\JBreakXXX.lnk"
      RmDir "$SMPROGRAMS\$StartMenuGroup"
    ${EndIf}
!macroend

Section -configure
    SetOutPath $INSTDIR\bin
    !insertmacro RemoveShortcuts
    !insertmacro SetInstallEnv JINSTALL_ROOT $INSTDIR
    !insertmacro SetInstallEnv JINSTALL_QT $QtChoice
    !insertmacro SetInstallEnv JINSTALL_ADDONS $AddonChoice
    !insertmacro SetInstallEnv JINSTALL_SHORTCUTS $ShortcutChoice
    !insertmacro SetInstallEnv JINSTALL_DESKTOP $DESKTOP
    !insertmacro SetInstallEnv JINSTALL_MENU $SMPROGRAMS\$StartMenuGroup
    !insertmacro SetInstallEnv JINSTALL_RELEASE XXX
    !insertmacro SetInstallEnv JINSTALL_WORKDIR $PROFILE
    DetailPrint "Configuring J (addons: $AddonChoice, shortcuts: $ShortcutChoice)..."
    nsExec::ExecToLog `"$INSTDIR\bin\jconsole.exe" -js "load jpath '~bin/wininstall.ijs'"`
    Pop $0
    ${If} $0 != "0"
      MessageBox MB_ICONEXCLAMATION "J configuration failed ($0). The base installation can be uninstalled or setup can be run again." /SD IDOK
      SetErrorLevel 1
      Abort
    ${EndIf}
SectionEnd

# Uninstaller sections
Section un.Main UNSEC0000
    SetRegView 64
    ExecWait '"$INSTDIR\junreg.cmd"'
    Delete /REBOOTOK $INSTDIR\jconsole.cmd
    Delete /REBOOTOK $INSTDIR\jqt.cmd
    Delete /REBOOTOK $INSTDIR\jreg.cmd
    Delete /REBOOTOK $INSTDIR\junreg.cmd
    Delete /REBOOTOK $INSTDIR\readme.txt
    Delete /REBOOTOK $INSTDIR\updatejqt.cmd
    Delete /REBOOTOK $INSTDIR\updateje.cmd
    Delete /REBOOTOK $INSTDIR\license.txt
    RmDir /R /REBOOTOK $INSTDIR\addons
    RmDir /R /REBOOTOK $INSTDIR\bin
    RmDir /R /REBOOTOK $INSTDIR\system
    RmDir /R /REBOOTOK $INSTDIR\tools
    !insertmacro RemoveShortcuts
    DeleteRegValue SHCTX "${REGKEY}\Components" Main
    DeleteRegKey SHCTX "SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$(^Name)"
    Delete /REBOOTOK $INSTDIR\uninstall.exe
    DeleteRegValue SHCTX "${REGKEY}" StartMenuGroup
    DeleteRegValue SHCTX "${REGKEY}" Path
    DeleteRegKey /IfEmpty SHCTX "${REGKEY}\Components"
    DeleteRegKey /IfEmpty SHCTX "${REGKEY}"
    RmDir /REBOOTOK $INSTDIR
SectionEnd

# Installer functions
Function .onInit
    InitPluginsDir
    SetRegView 64
    !insertmacro MULTIUSER_INIT
    StrCpy $QtChoice "full"
    StrCpy $AddonChoice "all"
    StrCpy $ShortcutChoice "true"
    ${IfNot} ${Runningx64}
      MessageBox MB_OK "JXXX must be installed on 64-bit Windows. Will abort."
      Abort ; causes installer to quit.
    ${EndIf}
FunctionEnd
Function OptionsPage
    !insertmacro MUI_HEADER_TEXT "Installation options" "Choose the installation folder, Qt, addons and shortcuts."
    nsDialogs::Create 1018
    Pop $0
    ${If} $0 == error
      Abort
    ${EndIf}

    ${NSD_CreateLabel} 0 0 100% 12u "Installation folder:"
    Pop $0
    ${NSD_CreateText} 0 14u 75% 13u "$INSTDIR"
    Pop $PathControl
    ${NSD_CreateBrowseButton} 77% 14u 23% 14u "Browse..."
    Pop $0
    ${NSD_OnClick} $0 BrowsePath

    ${NSD_CreateLabel} 0 37u 100% 12u "Qt IDE and libraries:"
    Pop $0
    ${NSD_CreateDropList} 0 50u 100% 60u ""
    Pop $QtControl
    ${NSD_CB_AddString} $QtControl "full"
    ${NSD_CB_AddString} $QtControl "slim"
    ${NSD_CB_AddString} $QtControl "none"
    ${NSD_CB_SelectString} $QtControl $QtChoice
    ${NSD_CreateLabel} 0 67u 100% 12u "None installs the console and JHS without Qt."
    Pop $0

    ${NSD_CreateCheckbox} 0 88u 100% 12u "Install all addons (requires Internet access)"
    Pop $AddonControl
    ${If} $AddonChoice == "all"
      ${NSD_Check} $AddonControl
    ${EndIf}
    ${NSD_CreateCheckbox} 0 108u 100% 12u "Create Desktop and Start Menu shortcuts"
    Pop $ShortcutControl
    ${If} $ShortcutChoice == "true"
      ${NSD_Check} $ShortcutControl
    ${EndIf}
    nsDialogs::Show
FunctionEnd

Function BrowsePath
    Pop $0 ; HWND passed by nsDialogs
    ${NSD_GetText} $PathControl $0
    nsDialogs::SelectFolderDialog "Choose the J installation folder" "$0"
    Pop $0
    ${If} $0 != error
      ${NSD_SetText} $PathControl $0
    ${EndIf}
FunctionEnd

Function OptionsLeave
    ${NSD_GetText} $PathControl $INSTDIR
    Call ValidateInstallPath
    ${NSD_GetText} $QtControl $QtChoice
    ${NSD_GetState} $AddonControl $0
    StrCpy $AddonChoice "none"
    ${If} $0 == ${BST_CHECKED}
      StrCpy $AddonChoice "all"
    ${EndIf}
    ${NSD_GetState} $ShortcutControl $0
    StrCpy $ShortcutChoice "false"
    ${If} $0 == ${BST_CHECKED}
      StrCpy $ShortcutChoice "true"
    ${EndIf}
FunctionEnd

Function ValidateInstallPath
    ${GetRoot} "$INSTDIR" $0
    ${If} $0 == ""
      MessageBox MB_ICONSTOP "Choose an absolute installation folder." /SD IDOK
      Abort
    ${EndIf}
    StrCpy $1 $INSTDIR
    System::Call 'kernel32::GetFullPathNameW(w r1, i ${NSIS_MAX_STRLEN}, w .r2, p 0) i.r3'
    ${If} $3 == 0
    ${OrIf} $3 >= ${NSIS_MAX_STRLEN}
      MessageBox MB_ICONSTOP "The installation folder is invalid." /SD IDOK
      Abort
    ${EndIf}
    StrCpy $INSTDIR $2
    ${GetRoot} "$INSTDIR" $0
    ${If} $INSTDIR == $0
    ${OrIf} $INSTDIR == "$0\"
      MessageBox MB_ICONSTOP "Choose a subfolder, not a drive or share root." /SD IDOK
      Abort
    ${EndIf}
FunctionEnd

# Uninstaller functions
Function un.onInit
    SetRegView 64
    !insertmacro MULTIUSER_UNINIT
    StrCpy $StartMenuGroup "$(^Name)"
FunctionEnd

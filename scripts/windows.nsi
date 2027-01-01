Unicode true
Name "RaceItUp"
OutFile "..\dist\RaceItUp-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\RaceItUp"
RequestExecutionLevel user
SetCompressor /SOLID zlib
!define MUI_ICON "..\branding\icons\RaceItUp.ico"
!define MUI_UNICON "${MUI_ICON}"
!include "MUI2.nsh"
!include "FileFunc.nsh"
!include "StrFunc.nsh"
${StrRep}
Var updatePid
!define MUI_FINISHPAGE_RUN "$INSTDIR\RaceItUp.exe"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!define APPKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\RaceItUp"
Var stage
Var restoreFailed
; Keep the old file on the same volume until the full set is committed.
; A file still present in the stage was never promoted.
!macro Replace NAME DEST
  ClearErrors
  ${If} ${FileExists} "${DEST}"
    Rename "${DEST}" "$stage\${NAME}.old"
    IfErrors rollback
  ${EndIf}
  Rename "$stage\${NAME}" "${DEST}"
  IfErrors rollback
!macroend
!macro Restore NAME DEST
  ClearErrors
  ${Unless} ${FileExists} "$stage\${NAME}"
    Delete "${DEST}"
    ${If} ${Errors}
      StrCpy $restoreFailed 1
    ${EndIf}
  ${EndUnless}
  ${If} ${FileExists} "$stage\${NAME}.old"
    ClearErrors
    Rename "$stage\${NAME}.old" "${DEST}"
    ${If} ${Errors}
      StrCpy $restoreFailed 1
    ${EndIf}
  ${EndIf}
!macroend

; Snapshot only the four strings owned by this installer.
!macro Register KEY VALUE
  Var /GLOBAL old${KEY}
  Var /GLOBAL had${KEY}
  ClearErrors
  ReadRegStr $old${KEY} HKCU "${APPKEY}" "${KEY}"
  ${If} ${Errors}
    StrCpy $0 0
  ${Else}
    StrCpy $0 1
  ${EndIf}
  ClearErrors
  WriteRegStr HKCU "${APPKEY}" "${KEY}" '${VALUE}'
  IfErrors rollback
  StrCpy $had${KEY} $0
!macroend
!macro RestoreKey KEY
  ${If} $had${KEY} != ""
    ClearErrors
    ${If} $had${KEY} == 1
      WriteRegStr HKCU "${APPKEY}" "${KEY}" "$old${KEY}"
    ${Else}
      DeleteRegValue HKCU "${APPKEY}" "${KEY}"
    ${EndIf}
    ${If} ${Errors}
      StrCpy $restoreFailed 1
    ${EndIf}
  ${EndIf}
!macroend

Section
  ClearErrors
  SetOutPath "$INSTDIR"
  IfErrors failure
  ${GetParameters} $0
  ; Godot quotes the whole /UPDATEPID=123 argument. GetOptions skips quoted switches.
  ${StrRep} $0 $0 '"' ''
  ${GetOptions} $0 "/UPDATEPID=" $updatePid
  StrCmp $updatePid "" installFiles
  StrCpy $0 $updatePid
  System::Call 'kernel32::OpenProcess(i 0x100000, i 0, i r0) p.r1'
  StrCmp $1 0 waitFailure
  ClearErrors
  FileOpen $2 "$INSTDIR\Data\Update\result.txt" w
  IfErrors waitFailure
  FileWrite $2 "ready"
  FileClose $2
  System::Call 'kernel32::WaitForSingleObject(p r1, i 60000) i.r3'
  System::Call 'kernel32::CloseHandle(p r1)'
  StrCmp $3 0 installFiles waitFailure
  waitFailure:
  Abort
  installFiles:
  ; Extract and close every payload before replacing anything in use.
  ClearErrors
  GetTempFileName $stage "$INSTDIR"
  IfErrors failure
  Delete "$stage"
  IfErrors failure
  CreateDirectory "$stage"
  IfErrors failure
  SetOutPath "$stage"
  IfErrors discardStage
  SetOverwrite on
  SetDetailsPrint none
  File /oname=RaceItUp.new "..\dist\windows\RaceItUp.exe"
  File "${MUI_ICON}"
  File "..\dist\windows\fmod.dll"
  File "..\dist\windows\fmodstudio.dll"
  File "..\dist\windows\libGodotFmod.windows.template_release.x86_64.dll"
  SetDetailsPrint both
  IfErrors discardStage
  WriteUninstaller "$stage\Uninstall.exe"
  IfErrors discardStage
  SetOutPath "$INSTDIR"
  CreateShortcut "$stage\RaceItUp.lnk" "$INSTDIR\RaceItUp.exe" "" "$INSTDIR\RaceItUp.ico"
  IfErrors discardStage
  !insertmacro Replace RaceItUp.new "$INSTDIR\RaceItUp.exe"
  !insertmacro Replace RaceItUp.ico "$INSTDIR\RaceItUp.ico"
  !insertmacro Replace fmod.dll "$INSTDIR\fmod.dll"
  !insertmacro Replace fmodstudio.dll "$INSTDIR\fmodstudio.dll"
  !insertmacro Replace libGodotFmod.windows.template_release.x86_64.dll "$INSTDIR\libGodotFmod.windows.template_release.x86_64.dll"
  !insertmacro Replace Uninstall.exe "$INSTDIR\Uninstall.exe"
  !insertmacro Register DisplayIcon "$INSTDIR\RaceItUp.ico"
  !insertmacro Register DisplayName "RaceItUp"
  !insertmacro Register DisplayVersion "0.11.0"
  !insertmacro Register UninstallString '"$INSTDIR\Uninstall.exe"'
  !insertmacro Replace RaceItUp.lnk "$SMPROGRAMS\RaceItUp.lnk"
  RMDir /r "$stage"
  StrCmp $updatePid "" done
  Delete "$INSTDIR\Data\Update\result.txt"
  Exec '"$INSTDIR\RaceItUp.exe"'
  Goto done
  rollback:
  !insertmacro RestoreKey UninstallString
  !insertmacro RestoreKey DisplayVersion
  !insertmacro RestoreKey DisplayName
  !insertmacro RestoreKey DisplayIcon
  DeleteRegKey /ifempty HKCU "${APPKEY}"
  !insertmacro Restore RaceItUp.lnk "$SMPROGRAMS\RaceItUp.lnk"
  !insertmacro Restore Uninstall.exe "$INSTDIR\Uninstall.exe"
  !insertmacro Restore libGodotFmod.windows.template_release.x86_64.dll "$INSTDIR\libGodotFmod.windows.template_release.x86_64.dll"
  !insertmacro Restore fmodstudio.dll "$INSTDIR\fmodstudio.dll"
  !insertmacro Restore fmod.dll "$INSTDIR\fmod.dll"
  !insertmacro Restore RaceItUp.ico "$INSTDIR\RaceItUp.ico"
  !insertmacro Restore RaceItUp.new "$INSTDIR\RaceItUp.exe"
  StrCmp $restoreFailed 1 incomplete
  discardStage:
  SetOutPath "$INSTDIR"
  RMDir /r "$stage"
  Goto failure
  incomplete:
  MessageBox MB_ICONSTOP "Restore incomplete. Close RaceItUp and retry. Backup files remain in $stage." /SD IDOK
  Abort
  failure:
  StrCmp $updatePid "" showError
  IfFileExists "$INSTDIR\RaceItUp.exe" 0 showError
  Exec '"$INSTDIR\RaceItUp.exe"'
  showError:
  MessageBox MB_ICONSTOP "Setup could not install RaceItUp. Close the game and check available space." /SD IDOK
  Abort
  done:
SectionEnd
Section "Uninstall"
  Delete "$INSTDIR\RaceItUp.ico"
  Delete "$INSTDIR\fmod.dll"
  Delete "$INSTDIR\fmodstudio.dll"
  Delete "$INSTDIR\libGodotFmod.windows.template_release.x86_64.dll"
  Delete "$SMPROGRAMS\RaceItUp.lnk"
  Delete "$INSTDIR\RaceItUp.exe"
  Delete "$INSTDIR\Uninstall.exe"
  DeleteRegKey HKCU "${APPKEY}"
  RMDir "$INSTDIR"
  MessageBox MB_YESNO|MB_DEFBUTTON2 "Also remove local cars, stamps, and records?" /SD IDNO IDNO keep
  Delete "$INSTDIR\Data\Posters\poster-??.jpg"
  RMDir "$INSTDIR\Data\Posters"
  Delete "$INSTDIR\Data\Sound\*.wav"
  RMDir "$INSTDIR\Data\Sound"
  Delete "$INSTDIR\Data\profile.json"
  Delete "$INSTDIR\Data\profile.json.bak"
  Delete "$INSTDIR\Data\profile.json.tmp"
  Delete "$INSTDIR\Data\Update\RaceItUp-Setup.exe"
  Delete "$INSTDIR\Data\Update\result.txt"
  RMDir "$INSTDIR\Data\Update"
  RMDir "$INSTDIR\Data"
  RMDir "$INSTDIR"
  Delete "$APPDATA\Godot\app_userdata\RaceItUp\profile.json"
  Delete "$APPDATA\Godot\app_userdata\RaceItUp\profile.json.bak"
  keep:
SectionEnd

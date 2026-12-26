Unicode true
SetCompressor zlib
RequestExecutionLevel user
!include MUI2.nsh
Name "Facef"
OutFile "${SAIDA}"
InstallDir "$LOCALAPPDATA\Programs\Facef"
BrandingText "Facef - versao ${VERSAO}"
!define MUI_ICON "${ICONE}"
!define MUI_UNICON "${ICONE}"
!define MUI_FINISHPAGE_RUN "$INSTDIR\Facef.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Jogar agora"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "PortugueseBR"
!define DES "Software\Microsoft\Windows\CurrentVersion\Uninstall\Facef"
Section
  SetOutPath "$INSTDIR\jogo"
  File "${ORIGEM}/windows/FacefJogo.exe"
  File "${ORIGEM}/windows/FacefJogo.pck"
  File "${ORIGEM}/windows/FacefJogo.zfim"
  File /oname=blocos.json "${ORIGEM}/windows_local.json"
  SetOutPath "$INSTDIR"
  File "${BASE}/Facef.pck"
  File /oname=facef.ico "${ICONE}"
  ; o motor e o mesmo: copia em vez de guardar duas vezes no instalador
  CopyFiles /SILENT "$INSTDIR\jogo\FacefJogo.exe" "$INSTDIR\Facef.exe"
  CreateShortcut "$DESKTOP\Facef.lnk" "$INSTDIR\Facef.exe" "" "$INSTDIR\facef.ico"
  CreateShortcut "$SMPROGRAMS\Facef.lnk" "$INSTDIR\Facef.exe" "" "$INSTDIR\facef.ico"
  WriteUninstaller "$INSTDIR\Desinstalar.exe"
  WriteRegStr HKCU "${DES}" "DisplayName" "Facef"
  WriteRegStr HKCU "${DES}" "DisplayIcon" "$INSTDIR\facef.ico"
  WriteRegStr HKCU "${DES}" "UninstallString" '"$INSTDIR\Desinstalar.exe"'
  WriteRegDWORD HKCU "${DES}" "NoModify" 1
SectionEnd
Section "Uninstall"
  Delete "$INSTDIR\jogo\FacefJogo.exe"
  Delete "$INSTDIR\jogo\FacefJogo.pck"
  Delete "$INSTDIR\jogo\FacefJogo.exe.novo"
  Delete "$INSTDIR\jogo\FacefJogo.pck.novo"
  Delete "$INSTDIR\jogo\blocos.json"
  Delete "$INSTDIR\jogo\FacefJogo.zfim"
  Delete "$INSTDIR\Facef.pck.novo"
  RMDir "$INSTDIR\jogo"
  Delete "$INSTDIR\Facef.exe"
  Delete "$INSTDIR\Facef.pck"
  Delete "$INSTDIR\facef.ico"
  Delete "$INSTDIR\Desinstalar.exe"
  RMDir "$INSTDIR"
  Delete "$DESKTOP\Facef.lnk"
  Delete "$SMPROGRAMS\Facef.lnk"
  DeleteRegKey HKCU "${DES}"
SectionEnd

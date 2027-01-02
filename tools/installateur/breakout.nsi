; L'installateur de Breakout : pose le jeu, un raccourci avec le logo sur le bureau et dans le menu Démarrer, et de quoi le désinstaller.
; makensis -DVERSION=22 -DEXE=/chemin/Breakout.exe -DPCK=/chemin/Breakout.pck -DDLL=… -DSORTIE=/chemin/Breakout-Installation.exe tools/installateur/breakout.nsi
Unicode true
!include "MUI2.nsh"
!include "FileFunc.nsh"
SetCompressor lzma      ; sans /SOLID : chaque fichier à part, sinon NSIS refuse plus de 2 Go en tout
SetCompressorDictSize 64
Name "Breakout"
OutFile "${SORTIE}"
InstallDir "$LOCALAPPDATA\Programs\Breakout"
InstallDirRegKey HKCU "Software\Breakout" "Dossier"
RequestExecutionLevel user          ; dans le dossier du joueur : pas besoin d'être administrateur
BrandingText "Breakout : Grand Banditisme"
VIProductVersion "${VERSION}.0.0.0"
VIAddVersionKey /LANG=1036 "ProductName" "Breakout"
VIAddVersionKey /LANG=1036 "FileDescription" "Installation de Breakout : Grand Banditisme"
VIAddVersionKey /LANG=1036 "FileVersion" "${VERSION}"
VIAddVersionKey /LANG=1036 "LegalCopyright" "Breakout"
!define MUI_ICON "icone.ico"
!define MUI_UNICON "icone.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "cote.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "cote.bmp"
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_BITMAP "haut.bmp"
!define MUI_BGCOLOR "000000"
!define MUI_TEXTCOLOR "EDE4D0"
!define MUI_WELCOMEPAGE_TITLE "Breakout : Grand Banditisme"
!define MUI_WELCOMEPAGE_TEXT "Tu sors de prison. Il te reste 300 euros et une vieille Twingo.$\r$\n$\r$\nCet assistant installe le jeu et pose son icône sur ton bureau.$\r$\n$\r$\nTes parties déjà commencées sont gardées."
!define MUI_FINISHPAGE_TITLE "C'est installé"
!define MUI_FINISHPAGE_TEXT "L'icône de Breakout est sur ton bureau.$\r$\n$\r$\nPour jouer à plusieurs, tes amis doivent installer la même version."
!define MUI_FINISHPAGE_RUN "$INSTDIR\Breakout.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Lancer Breakout"
!define MUI_ABORTWARNING
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "French"
!define DESINST "Software\Microsoft\Windows\CurrentVersion\Uninstall\Breakout"
Section "Breakout"
  SetOutPath "$INSTDIR"
  File "/oname=Breakout.exe" "${EXE}"
  File "/oname=Breakout.pck" "${PCK}"      ; tout le contenu du jeu ; un fichier ne doit jamais dépasser 2 Go
  File "${DLL}"
  File "/oname=Breakout.ico" "icone.ico"
  File "/oname=Lisez-moi.txt" "../../telechargement/LISEZ-MOI.txt"
  WriteUninstaller "$INSTDIR\Desinstaller.exe"
  CreateShortcut "$DESKTOP\Breakout.lnk" "$INSTDIR\Breakout.exe" "" "$INSTDIR\Breakout.ico" 0
  CreateDirectory "$SMPROGRAMS\Breakout"
  CreateShortcut "$SMPROGRAMS\Breakout\Breakout.lnk" "$INSTDIR\Breakout.exe" "" "$INSTDIR\Breakout.ico" 0
  CreateShortcut "$SMPROGRAMS\Breakout\Désinstaller Breakout.lnk" "$INSTDIR\Desinstaller.exe"
  WriteRegStr HKCU "Software\Breakout" "Dossier" "$INSTDIR"
  WriteRegStr HKCU "${DESINST}" "DisplayName" "Breakout : Grand Banditisme"
  WriteRegStr HKCU "${DESINST}" "DisplayIcon" "$INSTDIR\Breakout.ico"
  WriteRegStr HKCU "${DESINST}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${DESINST}" "Publisher" "Breakout"
  WriteRegStr HKCU "${DESINST}" "UninstallString" '"$INSTDIR\Desinstaller.exe"'
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  IntFmt $0 "0x%08X" $0
  WriteRegDWORD HKCU "${DESINST}" "EstimatedSize" "$0"
  WriteRegDWORD HKCU "${DESINST}" "NoModify" 1
  WriteRegDWORD HKCU "${DESINST}" "NoRepair" 1
SectionEnd
Section "Uninstall"   ; les parties enregistrées restent en place
  Delete "$DESKTOP\Breakout.lnk"
  Delete "$SMPROGRAMS\Breakout\Breakout.lnk"
  Delete "$SMPROGRAMS\Breakout\Désinstaller Breakout.lnk"
  RMDir "$SMPROGRAMS\Breakout"
  Delete "$INSTDIR\Breakout.exe"
  Delete "$INSTDIR\Breakout.pck"
  Delete "$INSTDIR\libeffekseer.x86_64.dll"
  Delete "$INSTDIR\Breakout.ico"
  Delete "$INSTDIR\Lisez-moi.txt"
  Delete "$INSTDIR\Desinstaller.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "${DESINST}"
  DeleteRegKey HKCU "Software\Breakout"
SectionEnd

; The Windows download for buddi, installed for the current user without administrator
; rights. Build with scripts/build-windows.ps1.

Unicode true
!include "MUI2.nsh"
!include "FileFunc.nsh"
!include "LogicLib.nsh"

!ifndef VERSION
  !error "Pass /DVERSION=x.y.z"
!endif
!ifndef BINARIES
  !error "Pass /DBINARIES=<folder holding buddi.exe>"
!endif
!ifndef OUTPUT
  !error "Pass /DOUTPUT=<installer to write>"
!endif

!define UNINSTALL "Software\Microsoft\Windows\CurrentVersion\Uninstall\buddi"
!define RUN "Software\Microsoft\Windows\CurrentVersion\Run"
!define APPROVED "Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run"
!define PUBLISHER "novusian"

Name "buddi"
OutFile "${OUTPUT}"
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\Programs\buddi"
InstallDirRegKey HKCU "${UNINSTALL}" "InstallLocation"
SetCompressor /SOLID lzma
ManifestDPIAware true

VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "buddi"
VIAddVersionKey "FileDescription" "buddi Setup"
VIAddVersionKey "CompanyName" "${PUBLISHER}"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" "© 2026 ${PUBLISHER}. All rights reserved."

!define MUI_ICON "..\..\assets\windows\buddi.ico"
!define MUI_UNICON "..\..\assets\windows\buddi.ico"
!define MUI_FINISHPAGE_RUN "$INSTDIR\buddi.exe"
!define MUI_FINISHPAGE_RUN_PARAMETERS "--show"
!define MUI_FINISHPAGE_RUN_TEXT "Open buddi"

!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

; A program can stay locked for a moment after it has closed: Windows on Arm holds on to
; one while preparing it for next time. These wait for up to half a minute.
!macro WaitUntilFree FILE
  ${If} ${FileExists} "${FILE}"
    ${For} $R0 1 60
      ClearErrors
      FileOpen $R1 "${FILE}" a
      ${IfNot} ${Errors}
        FileClose $R1
        ${ExitFor}
      ${EndIf}
      Sleep 500
    ${Next}
  ${EndIf}
!macroend

!macro Remove FILE
  ${For} $R0 1 60
    ClearErrors
    Delete "${FILE}"
    ${IfNot} ${Errors}
      ${ExitFor}
    ${EndIf}
    Sleep 500
  ${Next}
!macroend

; Asks a running copy to close before its file is replaced or removed.
!macro CloseBuddi
  IfFileExists "$INSTDIR\buddi.exe" 0 +2
    ExecWait '"$INSTDIR\buddi.exe" --quit'
!macroend

Section "buddi"
  !insertmacro CloseBuddi
  SetOutPath "$INSTDIR"
  !insertmacro WaitUntilFree "$INSTDIR\buddi.exe"
  File "${BINARIES}\buddi.exe"
  File "..\..\THIRD_PARTY_NOTICES.md"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortcut "$SMPROGRAMS\buddi.lnk" "$INSTDIR\buddi.exe" "--show"

  WriteRegStr HKCU "${UNINSTALL}" "DisplayName" "buddi"
  WriteRegStr HKCU "${UNINSTALL}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINSTALL}" "Publisher" "${PUBLISHER}"
  WriteRegStr HKCU "${UNINSTALL}" "DisplayIcon" "$INSTDIR\buddi.exe"
  WriteRegStr HKCU "${UNINSTALL}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "${UNINSTALL}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
  WriteRegDWORD HKCU "${UNINSTALL}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTALL}" "NoRepair" 1
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  WriteRegDWORD HKCU "${UNINSTALL}" "EstimatedSize" $0

  ; Puts the icon in the tray, also after an update.
  Exec '"$INSTDIR\buddi.exe" --login'
SectionEnd

; Removes the program. Notes, history and settings in %APPDATA%\buddi are kept.
Section "Uninstall"
  !insertmacro CloseBuddi
  !insertmacro Remove "$INSTDIR\buddi.exe"
  Delete "$INSTDIR\THIRD_PARTY_NOTICES.md"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  Delete "$SMPROGRAMS\buddi.lnk"
  DeleteRegValue HKCU "${RUN}" "buddi"
  DeleteRegValue HKCU "${APPROVED}" "buddi"
  DeleteRegKey HKCU "${UNINSTALL}"
SectionEnd

; E80 Toolchain Installer Script
; Copyright (C) 2026 Panos Stokas <panos.stokas@hotmail.com>

!define APP_VERSION "5.5"

; Main Settings
Unicode True
!include "MUI2.nsh"
!include "FileFunc.nsh"
!define APP_VERSION_FILE "${APP_VERSION}.0.0" ; NSIS will drop the extra zeros if the app version includes more digits
!searchreplace APP_VERSION_NAME "${APP_VERSION}" "." "_"
!define OUT_FILE "E80_Toolchain_Setup_v${APP_VERSION_NAME}.exe"
Name "E80 Toolchain ${APP_VERSION}"
OutFile "${OUT_FILE}"
SetCompressor /SOLID lzma ; improved compression
InstallDir "$%HOMEDRIVE%\E80Toolchain" ; preferred installation folder
InstallDirRegKey HKCU "Software\E80Toolchain" "" ; get the installation folder from registry (if it exists)
RequestExecutionLevel user ; user privileges (No UAC prompt)
AllowSkipFiles off ; don't ignore files that can't be written

; Interface Settings
!define MUI_ICON "e80icon.ico"
!define MUI_UNICON "e80icon.ico"
!define MUI_WELCOMEPAGE_TITLE "Welcome to the E80 Toolchain ${APP_VERSION} Setup"
!define MUI_WELCOMEPAGE_TEXT "This portable installation includes all requirements for writing and simulating E80 Assembly programs, and for modifying the CPU itself.$\r$\n$\r$\nIt also includes presets and compilation scripts for three FPGA boards, as described in the User's Guide.$\r$\n$\r$\nClick Next to continue."
!define MUI_DIRECTORYPAGE_TEXT_TOP "If you intend to use FPGA tools or ModelSim, do not include spaces or non-ASCII characters in the installation path."

; Pages
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_COMPONENTS
!define MUI_PAGE_CUSTOMFUNCTION_LEAVE CheckFolder
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!define MUI_UNCONFIRMPAGE_TEXT_TOP "This will remove all files from the installation, including your own programs and changes to the VHDL files."
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

; PE Version Information (must appear after MUI_LANGUAGE so LANG_ENGLISH is defined)
VIProductVersion "${APP_VERSION_FILE}"
VIFileVersion "${APP_VERSION_FILE}"
VIAddVersionKey /LANG=${LANG_ENGLISH} "ProductName" "E80 Toolchain"
VIAddVersionKey /LANG=${LANG_ENGLISH} "CompanyName" "Panos Stokas"
VIAddVersionKey /LANG=${LANG_ENGLISH} "LegalCopyright" "Copyright (C) 2026 Panos Stokas"
VIAddVersionKey /LANG=${LANG_ENGLISH} "FileDescription" "E80 Toolchain Installer"
VIAddVersionKey /LANG=${LANG_ENGLISH} "FileVersion" "${APP_VERSION}"
VIAddVersionKey /LANG=${LANG_ENGLISH} "ProductVersion" "${APP_VERSION}"
VIAddVersionKey /LANG=${LANG_ENGLISH} "OriginalFilename" "${OUT_FILE}"

; Check if we can use the selected folder when the user clicks Install
Function CheckFolder
	SetOutPath "$TEMP" ; fixes handles (haven't seen this anywhere else but works for me)
	; Attempt to create the folder and temporarily rename it
	CreateDirectory "$INSTDIR"
	ClearErrors
	Rename "$INSTDIR" "$INSTDIR.test"
	Rename "$INSTDIR.test" "$INSTDIR"
	IfErrors 0 Done
		MessageBox MB_OK|MB_ICONEXCLAMATION "The installer can't use this folder. Close any programs that may be using it (eg. Explorer windows or the Sc1 editor) and try again, or choose another folder."
		Abort ; stay on the folder page
	Done:
FunctionEnd

; Installer Sections
Section "Portable requirements" SecCore
	SectionIn RO

	; Copy files (SetOutPath = where to copy, File = what to copy)
	SetOutPath "$INSTDIR\GHDL"
	File /r "..\GHDL\*.*"

	SetOutPath "$INSTDIR\VHDL"
	; Clean the VHDL folder from old versions (FA8.vhd etc) which can break the GateMate synthesis batch
	RMDir /r "$INSTDIR\VHDL"
	File /r "..\VHDL\*.*"

	SetOutPath "$INSTDIR\ModelSim"
	File /r "..\ModelSim\*.*"

	SetOutPath "$INSTDIR\Assembler"
	File "..\Assembler\E80ASM.exe"
	File "..\Assembler\template.vhd"

	SetOutPath "$INSTDIR\Boards"
	File /r "..\Boards\*.*"

	SetOutPath "$INSTDIR\Images"
	File /r "..\Images\*.*"

	SetOutPath "$INSTDIR"
	File "..\Assembler\*.e80asm"
	File "..\LICENSE"
	File "..\README.md"
	File "*.txt"
	File "*.properties"
	File "*.lua"
	File "*.ico"
	File /r "ExtrasIgnore\*.*"

	WriteRegStr HKCU "Software\E80Toolchain" "" $INSTDIR ; store installation path
	; Create the Uninstaller
	WriteUninstaller "$INSTDIR\Uninstall.exe"
	!define REG_UNINSTALL "Software\Microsoft\Windows\CurrentVersion\Uninstall\E80Toolchain"
	WriteRegStr HKCU "${REG_UNINSTALL}" "DisplayName" "E80 Toolchain"
	WriteRegStr HKCU "${REG_UNINSTALL}" "UninstallString" "$\"$INSTDIR\uninstall.exe$\""
	WriteRegStr HKCU "${REG_UNINSTALL}" "QuietUninstallString" "$\"$INSTDIR\uninstall.exe$\" /S"
	WriteRegStr HKCU "${REG_UNINSTALL}" "InstallLocation" "$INSTDIR"
	WriteRegStr HKCU "${REG_UNINSTALL}" "DisplayIcon" "$INSTDIR\e80icon.ico"
	WriteRegStr HKCU "${REG_UNINSTALL}" "Publisher" "Panos Stokas"
	WriteRegStr HKCU "${REG_UNINSTALL}" "DisplayVersion" "${APP_VERSION}"
	WriteRegDWORD HKCU "${REG_UNINSTALL}" "NoModify" 1
	WriteRegDWORD HKCU "${REG_UNINSTALL}" "NoRepair" 1

	; Show the total size of the installed files in Programs and Features (or whatever name Microsoft chooses for the installed programs list)
	SectionGetSize ${SecCore} $0
	WriteRegDWORD HKCU "${REG_UNINSTALL}" "EstimatedSize" "$0"

	; Start Menu Shortcuts
	CreateDirectory "$SMPROGRAMS\E80 Toolchain"
	CreateShortcut "$SMPROGRAMS\E80 Toolchain\E80 Editor.lnk" "$INSTDIR\Sc1.exe" "" "$INSTDIR\e80icon.ico"
	CreateShortcut "$SMPROGRAMS\E80 Toolchain\E80 GateMate Synthesis Batch.lnk" "$INSTDIR\Boards\Yosys_GateMateA1\synth.bat" "" "$INSTDIR\e80icon.ico"
	CreateShortcut "$SMPROGRAMS\E80 Toolchain\E80 Toolchain Uninstall.lnk" "$INSTDIR\Uninstall.exe"
SectionEnd

; .e80asm files association
Section "Register .e80asm files" SecAssoc
	WriteRegStr HKCU "Software\Classes\E80ASMfile" "" "E80 Assembly File"
	WriteRegStr HKCU "Software\Classes\E80ASMfile\DefaultIcon" "" "$INSTDIR\e80icon.ico"
	WriteRegStr HKCU "Software\Classes\E80ASMfile\shell\open\command" "" "$\"$INSTDIR\Sc1.exe$\" $\"%1$\""
	WriteRegStr HKCU "Software\Classes\.e80asm" "" "E80ASMfile"
	${RefreshShellIcons} ; refresh Icons without adding the annoying Internet Explorer link on Accessories
SectionEnd

; ModelSim layout option (registry entries)
Section /o "Layout for ModelSim" SecModelSim
	; E80 Layout
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "LayoutV5%2EE80" "vertical {{{{{.main_pane.wave {-height 527 -minsize 50 -width 1254} 527 na {}} {-height 527 -minsize 50 -width 1254} 1254 na tabbed} {-height 527 -minsize 50 -stretch always -width 1254} 527 na paned {{.main_pane.library {-height 148 -minsize 50 -width 276} 148 na {} .main_pane.project {-height 148 -minsize 50 -width 241} 171 na {}} {-height 171 -minsize 50 -stretch always -width 241} 241 na tabbed {.main_pane.objects {-height 171 -minsize 50 -width 328} 171 na {}} {-height 171 -minsize 50 -stretch always -width 328} 575 na paned {.main_pane.transcript {-height 171 -minsize 50 -width 673} 171 na {}} {-height 171 -minsize 50 -width 673} 1254 na tabbed} {-height 171 -minsize 50 -width 1254} 704 na paned} {-height 704 -minsize 50 -width 1254} 1254 na paned} {-height 704 -minsize 200 -width 1254} 704 na paned}"
	; Enable E80 Layout everywhere (reduces cluttering and subsequent simulation waiting time)
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "LayoutForDefault" "E80"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "LayoutForLoad" "E80"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "LayoutForLoadCov" "E80"
	; Show only the toolbars that are useful for E80
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_standard_hidden" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_standard_forced" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_standard_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_compile_x" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_compile_y" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_compile_hidden" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_compile_forced" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_compile_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_simulate_x" "2"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_simulate_y" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_simulate_hidden" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_simulate_forced" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_simulate_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_step_hidden" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_step_forced" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_step_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_profile_hidden" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_profile_forced" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_profile_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_coverage_hidden" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_coverage_forced" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_coverage_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_layout_hidden" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_layout_forced" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_layout_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_changeColumn_hidden" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_changeColumn_forced" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_changeColumn_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_bookmarks_hidden" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_bookmarks_forced" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_bookmarks_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_mode_hidden" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_mode_forced" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_mode_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_cursor_x" "10"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_cursor_y" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_cursor_hidden" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_cursor_forced" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_cursor_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_edit_hidden" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_edit_forced" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_edit_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_hidden" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_forced" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_compare_hidden" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_compare_forced" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_compare_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_zoom_x" "14"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_zoom_y" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_zoom_hidden" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_zoom_forced" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_zoom_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_expand_time_hidden" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_expand_time_forced" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_wave_expand_time_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_objectfilter_hidden" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_objectfilter_forced" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_objectfilter_expelled" "0"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_process_hidden" "1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_process_forced" "-1"
	WriteRegStr HKCU "SOFTWARE\Model Technology Incorporated\ModelSim" "Main_db_process_expelled" "0"
SectionEnd

; Option descriptions
!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
	!insertmacro MUI_DESCRIPTION_TEXT ${SecCore} "Sc1 editor$\r$\nE80 Assembler$\r$\nGHDL$\r$\nGTKWave$\r$\nFPGA settings$\r$\nIntegration scripts"
	!insertmacro MUI_DESCRIPTION_TEXT ${SecAssoc} "Associate .e80asm files with Sc1 for the current user."
	!insertmacro MUI_DESCRIPTION_TEXT ${SecModelSim} "Create and enable a custom E80 layout on ModelSim. You can use ModelSim's Layout menu to reset and delete the custom layout."
!insertmacro MUI_FUNCTION_DESCRIPTION_END

; Uninstaller actions
Section "Uninstall"
	RMDir /r "$INSTDIR\GHDL"
	RMDir /r "$INSTDIR\VHDL"
	RMDir /r "$INSTDIR\ModelSim"
	RMDir /r "$INSTDIR\Assembler"
	RMDir /r "$INSTDIR\Boards"
	RMDir /r "$INSTDIR\Images"
	Delete "$INSTDIR\*.*"
	RMDir "$INSTDIR" ; don't force delete the installation folder itself, the user might have installed the OSS CAD Suite
	RMDir /r "$SMPROGRAMS\E80 Toolchain"
	Delete "$PROFILE\SciTE.session" ; Sc1 window position & size
	DeleteRegKey HKCU "Software\E80Toolchain"
	DeleteRegKey HKCU "Software\Classes\E80ASMfile"
	DeleteRegKey HKCU "Software\Classes\.e80asm"
	DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\E80Toolchain"
	${RefreshShellIcons}
SectionEnd
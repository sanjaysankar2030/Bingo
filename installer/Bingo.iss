#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif
#ifndef ImageDir
  #define ImageDir "..\..\target\windows-package\image\Bingo"
#endif
#ifndef OutputDir
  #define OutputDir "..\..\target\windows-package\installer"
#endif
#ifndef SourceRoot
  #define SourceRoot "..\.."
#endif

[Setup]
AppId={{D865D4A0-2457-4F69-A47C-4827D89C4C48}
AppName=Bingo
AppVersion={#AppVersion}
AppPublisher=Bingo
DefaultDirName={localappdata}\Programs\Bingo
DefaultGroupName=Bingo
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64os
ArchitecturesInstallIn64BitMode=x64os
OutputDir={#OutputDir}
OutputBaseFilename=Bingo-Setup-{#AppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayName=Bingo
CloseApplications=force
RestartApplications=no

[Types]
Name: "full"; Description: "Bingo and selected components"
Name: "custom"; Description: "Custom installation"; Flags: iscustom

[Components]
Name: "psmux"; Description: "Install psmux terminal multiplexer"; Types: full custom; Flags: fixed
Name: "pi"; Description: "Install Pi coding agent"; Types: custom
Name: "codex"; Description: "Install OpenAI Codex CLI"; Types: custom
Name: "agy"; Description: "Install Google Antigravity CLI"; Types: custom
Name: "opencode"; Description: "Install OpenCode CLI"; Types: custom

[Files]
Source: "{#ImageDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#SourceRoot}\scripts\install-tool.ps1"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Icons]
Name: "{autoprograms}\Bingo"; Filename: "{app}\Bingo.exe"; WorkingDir: "{userdocs}"
Name: "{autodesktop}\Bingo"; Filename: "{app}\Bingo.exe"; WorkingDir: "{userdocs}"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: unchecked

[Run]
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{tmp}\install-tool.ps1"" psmux"; Components: psmux; Flags: runhidden waituntilterminated runascurrentuser
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{tmp}\install-tool.ps1"" pi"; Components: pi; Flags: runhidden waituntilterminated runascurrentuser
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{tmp}\install-tool.ps1"" codex"; Components: codex; Flags: runhidden waituntilterminated runascurrentuser
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{tmp}\install-tool.ps1"" agy"; Components: agy; Flags: runhidden waituntilterminated runascurrentuser
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{tmp}\install-tool.ps1"" opencode"; Components: opencode; Flags: runhidden waituntilterminated runascurrentuser
Filename: "{app}\Bingo.exe"; Parameters: "install"; Flags: runhidden waituntilterminated runascurrentuser

[UninstallRun]
Filename: "{app}\Bingo.exe"; Parameters: "uninstall"; Flags: runhidden waituntilterminated runascurrentuser; RunOnceId: "RemoveBingoPsmuxIntegration"

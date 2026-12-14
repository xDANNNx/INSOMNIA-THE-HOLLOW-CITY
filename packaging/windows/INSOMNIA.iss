#define MyAppName "INSOMNIA: THE HOLLOW CITY"
#define MyAppVersion "0.1.0"
#define MyAppPublisher "INSOMNIA Project"
#define MyAppExeName "INSOMNIA.exe"

[Setup]
AppId={{B5B7B9F2-4D91-4A6A-A95D-1A50A0000001}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={localappdata}\Programs\INSOMNIA The Hollow City
DefaultGroupName=INSOMNIA The Hollow City
DisableProgramGroupPage=yes
OutputDir=..\..\installer-output
OutputBaseFilename=INSOMNIA-Setup-x64
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
PrivilegesRequired=lowest
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no

[Files]
Source: "..\..\game\godot\build\INSOMNIA.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\game\godot\build\INSOMNIA.pck"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: unchecked

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName}"; Flags: postinstall nowait skipifsilent

; Pons WiFi Transfer installer (Inno Setup 6).
;
; Per-user install without administrator rights. Uninstalling removes the
; settings too; received files stay where they were saved. A silent
; install opens Pons; a silent upgrade, only if it was running before.
;
; Built by build.ps1, which passes /DBuildDir=<folder with Pons.exe>.

#define AppVersion "1.1.1"
#define AppName "Pons WiFi Transfer"

#ifndef BuildDir
  #define BuildDir "..\build\app"
#endif

[Setup]
AppId={{D1AD7145-15DD-4945-A370-4209F4D8A656}
AppName={#AppName}
AppVerName={#AppName} {#AppVersion}
AppVersion={#AppVersion}
AppPublisher=VitomDev
AppPublisherURL=https://github.com/VitomDev/Pons-WiFi-Transfer
AppSupportURL=https://github.com/VitomDev/Pons-WiFi-Transfer/issues
AppCopyright=Copyright (c) 2026 VitomDev
VersionInfoVersion={#AppVersion}
VersionInfoCompany=VitomDev
VersionInfoDescription={#AppName} - Share files between your PC and other devices Setup
DefaultDirName={localappdata}\Programs\{#AppName}
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableReadyPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
OutputBaseFilename=PonsSetup
SetupIconFile=..\assets\pons.ico
UninstallDisplayIcon={app}\Pons.exe
UninstallDisplayName={#AppName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
LicenseFile=..\LICENSE
; Pons is closed by the code below, through its own window.
CloseApplications=no

[Messages]
; Shown above the license on the wizard's license page.
LicenseLabel3=Pons is free and open source. If you paid for it, you were scammed: the official download is only at github.com/VitomDev. Please read the license below and accept it to continue.

[Files]
Source: "{#BuildDir}\Pons.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\THIRD-PARTY-NOTICES.md"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\Pons.exe"

[Run]
Filename: "{app}\Pons.exe"; Description: "Launch {#AppName}"; Flags: nowait postinstall skipifsilent
; Silent (Vitool Box): a first install opens Pons, an upgrade brings back one
; that was running.
Filename: "{app}\Pons.exe"; Flags: nowait; Check: WizardSilent and (WasRunning or not IsUpgrade)

[Code]
var
  PonsWasRunning: Boolean;
  PonsWasInstalled: Boolean;

// Pons stops its server and exits when its window gets WM_CLOSE.
procedure CloseRunningPons;
var
  Window: HWND;
  Attempts: Integer;
begin
  Window := FindWindowByClassName('PonsWiFiTransferWindow');
  if Window = 0 then Exit;
  PonsWasRunning := True;
  PostMessage(Window, 16 { WM_CLOSE }, 0, 0);
  Attempts := 0;
  while (FindWindowByClassName('PonsWiFiTransferWindow') <> 0) and (Attempts < 50) do
  begin
    Sleep(100);
    Attempts := Attempts + 1;
  end;
  Sleep(300);
end;

function WasRunning: Boolean;
begin
  Result := PonsWasRunning;
end;

function IsUpgrade: Boolean;
begin
  Result := PonsWasInstalled;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  // Looked up before this install writes it. SetupSetting gives the AppId as
  // written above, with its doubled brace; ExpandConstant makes it one.
  PonsWasInstalled := RegKeyExists(HKCU, ExpandConstant('Software\Microsoft\Windows\CurrentVersion\Uninstall\{#SetupSetting("AppId")}_is1'));
  CloseRunningPons;
  Result := '';
end;

function InitializeUninstall: Boolean;
begin
  CloseRunningPons;
  Result := True;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
    RegDeleteKeyIncludingSubkeys(HKCU, 'Software\{#AppName}');
end;

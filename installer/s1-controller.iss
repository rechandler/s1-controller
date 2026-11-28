; Inno Setup script for S-1 Controller.
; Build: iscc /DAppVersion=1.0.0 installer\s1-controller.iss  (output goes to dist\)

#ifndef AppVersion
  #define AppVersion "0.0.0-dev"
#endif

[Setup]
AppId={{6F1C2B7E-5A41-4C2D-9E3B-51C0A1D2E3F4}
AppName=S-1 Controller
AppVersion={#AppVersion}
AppVerName=S-1 Controller {#AppVersion}
AppPublisher=rechandler
AppPublisherURL=https://github.com/rechandler/s1-controller
AppSupportURL=https://github.com/rechandler/s1-controller/issues
DefaultDirName={localappdata}\Programs\S-1 Controller
DisableProgramGroupPage=yes
DisableDirPage=auto
PrivilegesRequired=lowest
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\dist
OutputBaseFilename=S1-Controller-Setup-{#AppVersion}
SetupIconFile=..\assets\icon.ico
UninstallDisplayIcon={app}\assets\icon.ico
UninstallDisplayName=S-1 Controller
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Shortcuts:"

[Files]
Source: "..\index.html"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\S1 Controller.cmd"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\assets\*"; DestDir: "{app}\assets"; Flags: ignoreversion

[Icons]
; With Edge or Chrome: open the app in its own window (no tabs, no address bar).
Name: "{autoprograms}\S-1 Controller"; Filename: "{code:BrowserExe}"; Parameters: "{code:BrowserArgs}"; IconFilename: "{app}\assets\icon.ico"; Comment: "Control the Roland S-1 over USB MIDI"; Check: HasBrowser
Name: "{autodesktop}\S-1 Controller"; Filename: "{code:BrowserExe}"; Parameters: "{code:BrowserArgs}"; IconFilename: "{app}\assets\icon.ico"; Comment: "Control the Roland S-1 over USB MIDI"; Tasks: desktopicon; Check: HasBrowser
; Fallback: the launcher script finds a browser at run time.
Name: "{autoprograms}\S-1 Controller"; Filename: "{app}\S1 Controller.cmd"; WorkingDir: "{app}"; IconFilename: "{app}\assets\icon.ico"; Flags: runminimized; Check: not HasBrowser
Name: "{autodesktop}\S-1 Controller"; Filename: "{app}\S1 Controller.cmd"; WorkingDir: "{app}"; IconFilename: "{app}\assets\icon.ico"; Flags: runminimized; Tasks: desktopicon; Check: not HasBrowser

[Run]
Filename: "{code:BrowserExe}"; Parameters: "{code:BrowserArgs}"; Description: "Start S-1 Controller"; Flags: postinstall nowait skipifsilent; Check: HasBrowser

[Code]
var
  BrowserPath: string;
  BrowserSearched: Boolean;

function TryAppPath(const Exe: string): Boolean;
var
  P: string;
begin
  Result := False;
  if RegQueryStringValue(HKCU, 'SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\' + Exe, '', P) and FileExists(P) then
    Result := True
  else if RegQueryStringValue(HKLM, 'SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\' + Exe, '', P) and FileExists(P) then
    Result := True;
  if Result then
    BrowserPath := P;
end;

function TryFile(const P: string): Boolean;
begin
  Result := FileExists(P);
  if Result then
    BrowserPath := P;
end;

function FindBrowser(): string;
begin
  if not BrowserSearched then
  begin
    BrowserSearched := True;
    BrowserPath := '';
    if not TryAppPath('msedge.exe') then
      if not TryFile(ExpandConstant('{commonpf32}\Microsoft\Edge\Application\msedge.exe')) then
        if not TryFile(ExpandConstant('{commonpf}\Microsoft\Edge\Application\msedge.exe')) then
          if not TryAppPath('chrome.exe') then
            if not TryFile(ExpandConstant('{commonpf}\Google\Chrome\Application\chrome.exe')) then
              if not TryFile(ExpandConstant('{commonpf32}\Google\Chrome\Application\chrome.exe')) then
                TryFile(ExpandConstant('{localappdata}\Google\Chrome\Application\chrome.exe'));
  end;
  Result := BrowserPath;
end;

function HasBrowser(): Boolean;
begin
  Result := FindBrowser() <> '';
end;

function BrowserExe(Param: string): string;
begin
  Result := FindBrowser();
end;

function BrowserArgs(Param: string): string;
var
  U: string;
begin
  U := ExpandConstant('{app}\index.html');
  StringChangeEx(U, '\', '/', True);
  StringChangeEx(U, ' ', '%20', True);
  Result := '--app="file:///' + U + '"';
end;

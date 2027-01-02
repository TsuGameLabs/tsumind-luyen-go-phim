; Bộ cài Windows theo người dùng của Luyện Gõ Phím (INSTALL_LOCATIONS.md mục 1-3; APP_INTEGRITY.md 2.7).
; Chương trình: %LOCALAPPDATA%\Programs\TsuMIND\LuyenGoPhim. Tiến độ ở %APPDATA%\TsuMIND\LuyenGoPhim do app tạo
; (CompanyName/ProductName trong app/windows/runner/Runner.rc): bộ cài và bộ gỡ KHÔNG đụng tới.
; Dựng: ISCC /DAppVersion=1.2.0 /DSourceDir=<thư mục Release> /DOutDir=<thư mục ra> packaging\windows\luyen-go-phim.iss
; Kiểm: pwsh packaging\windows\kiem-bo-cai.ps1 (chạy ở .github/workflows/windows.yml)
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\app\build\windows\x64\runner\Release"
#endif
#ifndef OutDir
  #define OutDir "..\..\out"
#endif

[Setup]
; Không đổi AppId: bản sau tìm bản trước bằng mã này.
AppId={{40F041F7-01FF-47D6-A12E-0B2C76970ACD}
AppName=Luyện Gõ Phím
AppVersion={#AppVersion}
AppVerName=Luyện Gõ Phím {#AppVersion}
AppPublisher=TsuMIND
AppPublisherURL=https://game.tsumind.com/luyen-go-phim/
VersionInfoVersion={#AppVersion}
VersionInfoCompany=TsuMIND
VersionInfoProductName=Luyện Gõ Phím
VersionInfoDescription=Bộ cài Luyện Gõ Phím
VersionInfoCopyright=Copyright (C) 2026 TsuMIND
PrivilegesRequired=lowest
DefaultDirName={userpf}\TsuMIND\LuyenGoPhim
DisableDirPage=yes
DefaultGroupName=TsuMIND
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
OutputDir={#OutDir}
OutputBaseFilename=tsumind-luyen-go-phim_{#AppVersion}_windows-x64-setup
SetupIconFile=..\..\app\windows\runner\resources\app_icon.ico
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
; Ảnh sinh bằng sinh-anh-bo-cai.py; không dùng ảnh hộp đĩa mặc định của Inno Setup.
WizardImageFile=anh\lon-164x314.bmp,anh\lon-269x515.bmp
WizardSmallImageFile=anh\nho-58x58.bmp,anh\nho-97x97.bmp,anh\nho-124x124.bmp
; Chỉ có một lựa chọn nên không cần màn "Sẵn sàng cài đặt".
DisableReadyPage=yes
UninstallDisplayName=Luyện Gõ Phím
UninstallDisplayIcon={app}\LuyenGoPhim.exe
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "vietnamese"; MessagesFile: "Vietnamese.isl"

[Tasks]
Name: "bieutuong"; Description: "Tạo biểu tượng ngoài màn hình"; Flags: unchecked

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion createallsubdirs

[Icons]
Name: "{autoprograms}\TsuMIND\Luyện Gõ Phím"; Filename: "{app}\LuyenGoPhim.exe"
Name: "{autodesktop}\Luyện Gõ Phím"; Filename: "{app}\LuyenGoPhim.exe"; Tasks: bieutuong

[Run]
Filename: "{app}\LuyenGoPhim.exe"; Description: "Mở Luyện Gõ Phím"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; Chỉ bộ cài tải về để cập nhật; tiến độ người chơi giữ nguyên.
Type: filesandordirs; Name: "{localappdata}\TsuMIND\LuyenGoPhim\Cache"
Type: dirifempty; Name: "{localappdata}\TsuMIND\LuyenGoPhim"
Type: dirifempty; Name: "{localappdata}\TsuMIND"
Type: dirifempty; Name: "{app}"
Type: dirifempty; Name: "{userpf}\TsuMIND"

[Code]
const
  { Khớp kMutexName trong app/windows/runner/main.cpp. }
  TenMutex = 'TsuMIND.LuyenGoPhim';
  ChoToiDaMs = 15000;

{ App tự cập nhật chạy bộ cài với /CAPNHAT=1 rồi thoát (goi/tsumind_game_kit may_cai_windows.dart). }
function LaCapNhat: Boolean;
begin
  Result := ExpandConstant('{param:CAPNHAT|0}') = '1';
end;

function ChoAppThoat: Boolean;
var
  DaCho: Integer;
begin
  DaCho := 0;
  while CheckForMutexes(TenMutex) and (DaCho < ChoToiDaMs) do
  begin
    Sleep(200);
    DaCho := DaCho + 200;
  end;
  Result := not CheckForMutexes(TenMutex);
end;

{ Quá hạn chờ thì vẫn đi tiếp: CloseApplications của Inno đóng app nếu nó còn giữ tệp. }
function InitializeSetup: Boolean;
begin
  if LaCapNhat then
    ChoAppThoat;
  Result := True;
end;

{ Chỗ DUY NHẤT mở lại app sau khi cập nhật, cả khi cài xong lẫn khi lỗi: lỗi thì mở bản cũ để người chơi thấy nút Thử lại.
  Mở thừa cũng vô hại vì app chỉ cho một cửa sổ. }
procedure DeinitializeSetup;
var
  Ma: Integer;
  Tep: String;
begin
  if not LaCapNhat then
    Exit;
  Tep := ExpandConstant('{userpf}\TsuMIND\LuyenGoPhim\LuyenGoPhim.exe');
  if FileExists(Tep) then
    Exec(Tep, '', ExtractFileDir(Tep), SW_SHOWNORMAL, ewNoWait, Ma);
end;

function InitializeUninstall: Boolean;
begin
  Result := True;
  while Result and CheckForMutexes(TenMutex) do
    if UninstallSilent then
      Result := ChoAppThoat
    else
      Result := MsgBox('Luyện Gõ Phím đang mở. Đóng cửa sổ game rồi bấm OK để gỡ.', mbInformation, MB_OKCANCEL) = IDOK;
end;

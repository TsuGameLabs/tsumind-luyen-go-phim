# Kiểm bộ cài Luyện Gõ Phím trên Windows thật: cài im lặng, mở app, tự cập nhật, gỡ (APP_INTEGRITY.md 2.7, INSTALL_LOCATIONS.md).
# CHỈ chạy trên máy CI hoặc máy ảo: script cài và gỡ app của người dùng hiện tại.
# Dùng: pwsh packaging/windows/kiem-bo-cai.ps1 -BoCai <tệp setup.exe> -PhienBan 1.2.0 [-Anh <thư mục ảnh chụp>]
param(
  [Parameter(Mandatory)] [string] $BoCai,
  [Parameter(Mandatory)] [string] $PhienBan,
  [string] $Anh = ''
)
$ErrorActionPreference = 'Stop'
$ten = 'Luyện Gõ Phím'
$app = Join-Path $env:LOCALAPPDATA 'Programs\TsuMIND\LuyenGoPhim'
$exe = Join-Path $app 'LuyenGoPhim.exe'
$duLieu = Join-Path $env:APPDATA 'TsuMIND\LuyenGoPhim'
$cache = Join-Path $env:LOCALAPPDATA 'TsuMIND\LuyenGoPhim\Cache'
$loiTat = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\TsuMIND\$ten.lnk"
$khoa = 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{40F041F7-01FF-47D6-A12E-0B2C76970ACD}_is1'
$imLang = '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART'

function Dat([bool] $dung, [string] $viec) {
  if (-not $dung) { throw "KHÔNG ĐẠT: $viec" }
  Write-Host "đạt: $viec"
}
function ChoToi([scriptblock] $dieuKien, [int] $giay) {
  $han = (Get-Date).AddSeconds($giay)
  while ((Get-Date) -lt $han) {
    if (& $dieuKien) { return $true }
    Start-Sleep -Milliseconds 300
  }
  return [bool](& $dieuKien)
}
function TienTrinh { @(Get-Process -Name LuyenGoPhim -ErrorAction SilentlyContinue) }
function CoCuaSo { @(TienTrinh | Where-Object { $_.MainWindowTitle -eq $ten }).Count -eq 1 }
function ChayBoCai([string[]] $thamSo) {
  $p = Start-Process -FilePath $BoCai -ArgumentList $thamSo -PassThru
  if (-not $p.WaitForExit(120000)) { $p.Kill(); throw 'KHÔNG ĐẠT: bộ cài chạy quá 2 phút (có thể đang chờ một hộp thoại)' }
  Dat ($p.ExitCode -eq 0) "bộ cài kết thúc với mã 0 (nhận $($p.ExitCode))"
}
function Chup([string] $tenAnh) {
  if (-not $Anh) { return }
  try {
    Add-Type -AssemblyName System.Windows.Forms, System.Drawing
    New-Item -ItemType Directory -Force $Anh | Out-Null
    $k = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $b = [System.Drawing.Bitmap]::new($k.Width, $k.Height)
    $g = [System.Drawing.Graphics]::FromImage($b)
    $g.CopyFromScreen($k.Location, [System.Drawing.Point]::Empty, $k.Size)
    $b.Save((Join-Path $Anh "$tenAnh.png"))
    $g.Dispose(); $b.Dispose()
  } catch { Write-Host "::warning::Không chụp được màn hình: $_" }
}

$BoCai = (Resolve-Path $BoCai).Path
Dat (-not (Test-Path $app) -and (TienTrinh).Count -eq 0) 'máy sạch, chưa có app'
Dat ((Get-Item $BoCai).Name -eq "tsumind-luyen-go-phim_${PhienBan}_windows-x64-setup.exe") 'tên tệp cài đặt đúng chuẩn'

# 1. Cài im lặng, không hộp thoại, không cần quyền quản trị.
ChayBoCai $imLang
Dat ((TienTrinh).Count -eq 0) 'cài im lặng bằng tay không tự mở app'
Dat (Test-Path $exe) "chương trình nằm ở $app"
foreach ($t in 'flutter_windows.dll', 'data\app.so', 'data\icudtl.dat', 'data\flutter_assets\assets\logo.png', 'vcruntime140.dll', 'vcruntime140_1.dll', 'msvcp140.dll') {
  Dat (Test-Path (Join-Path $app $t)) "có $t"
}
Dat (Test-Path -LiteralPath $loiTat) 'lối tắt Start Menu trong nhóm TsuMIND'
$dk = Get-ItemProperty "HKCU:\$khoa"
Dat ($dk.DisplayVersion -eq $PhienBan -and $dk.Publisher -eq 'TsuMIND' -and $dk.DisplayName -eq $ten) 'mục gỡ cài ở HKCU đúng tên, phiên bản, nhà phát hành'
Dat (-not (Test-Path "HKLM:\$khoa")) 'không ghi HKLM'
$v = (Get-Item $exe).VersionInfo
Dat ($v.CompanyName -eq 'TsuMIND' -and $v.ProductName -eq 'LuyenGoPhim' -and $v.FileDescription -eq $ten) 'siêu dữ liệu exe: TsuMIND, LuyenGoPhim, tên có dấu'
Dat ("$($v.FileMajorPart).$($v.FileMinorPart).$($v.FileBuildPart)" -eq $PhienBan) "FileVersion của exe là $PhienBan"
$noiDung = [System.Text.Encoding]::ASCII.GetString([System.IO.File]::ReadAllBytes($exe))
Dat ($noiDung.Contains("asInvoker") -and -not $noiDung.Contains('requireAdministrator')) 'manifest asInvoker'

# 2. Mở app: một cửa sổ, đúng tiêu đề, còn sống, tạo đúng thư mục dữ liệu.
Start-Process $exe
Dat (ChoToi { CoCuaSo } 60) "app hiện cửa sổ '$ten'"
Start-Sleep 8
Dat (CoCuaSo) 'app vẫn chạy sau 8 giây'
Chup '1-man-chinh'
# Chỉ dùng bàn phím: Enter vào bài, Enter qua hướng dẫn, gõ thử, rời cửa sổ rồi quay lại vẫn gõ tiếp được. Xem ở ảnh chụp.
$sh = New-Object -ComObject WScript.Shell
function Go([string] $phim) { $sh.SendKeys($phim); Start-Sleep -Milliseconds 900 }
Go '{ENTER}'
Chup '2-huong-dan'
1..5 | ForEach-Object { Go '{ENTER}' }
Go 'abc'
Chup '3-dang-go'
Add-Type -Namespace Tsu -Name CuaSo -MemberDefinition '[DllImport("user32.dll")] public static extern bool ShowWindow(System.IntPtr h, int n);'
$h = (TienTrinh)[0].MainWindowHandle
[void] [Tsu.CuaSo]::ShowWindow($h, 6)
Start-Sleep 2
Start-Process $exe
Start-Sleep 3
Dat ((TienTrinh).Count -eq 1) 'mở lần hai không ra cửa sổ thứ hai'
Chup '4-mo-lan-hai'
Go '{ENTER}'
Go 'de'
Chup '5-quay-lai-go-tiep'
New-Item -ItemType Directory -Force $duLieu, $cache | Out-Null
Set-Content (Join-Path $duLieu 'dau-kiem.txt') 'giữ lại'
Set-Content (Join-Path $cache 'cu-setup.exe') 'rác'

# 3. Tự cập nhật: bộ cài chạy khi app còn mở, app thoát sau đó, bộ cài chờ rồi mở lại đúng một lần.
$cu = (TienTrinh)[0]
$p = Start-Process -FilePath $BoCai -ArgumentList ($imLang + '/CAPNHAT=1') -PassThru
Start-Sleep 3
Dat (-not $p.HasExited -and -not $cu.HasExited) 'bộ cài chờ app thoát, không tự đóng ngang'
Stop-Process -Id $cu.Id
Dat ($p.WaitForExit(120000)) 'cập nhật im lặng xong, không hộp thoại'
Dat ($p.ExitCode -eq 0) 'cập nhật kết thúc với mã 0'
Dat (ChoToi { CoCuaSo } 60) 'app tự mở lại sau khi cập nhật'
Start-Sleep 5
$moi = TienTrinh
Dat ($moi.Count -eq 1 -and $moi[0].Id -ne $cu.Id) 'mở lại đúng một lần'
Dat (Test-Path (Join-Path $duLieu 'dau-kiem.txt')) 'cập nhật giữ dữ liệu người chơi'
Chup '6-sau-cap-nhat'

# 4. Đóng cửa sổ như người dùng rồi gỡ: sạch chương trình, giữ tiến độ.
[void] $moi[0].CloseMainWindow()
Dat (ChoToi { (TienTrinh).Count -eq 0 } 20) 'đóng cửa sổ thì app thoát hẳn'
Start-Process (Join-Path $app 'unins000.exe') -ArgumentList $imLang -Wait
Dat (ChoToi { -not (Test-Path $app) } 60) 'gỡ sạch thư mục chương trình'
Dat (-not (Test-Path -LiteralPath $loiTat) -and -not (Test-Path "HKCU:\$khoa")) 'gỡ lối tắt và mục gỡ cài'
Dat (-not (Test-Path $cache)) 'gỡ dọn Cache'
Dat (Test-Path (Join-Path $duLieu 'dau-kiem.txt')) 'gỡ giữ dữ liệu người chơi'
Remove-Item (Join-Path $duLieu 'dau-kiem.txt')
Write-Host 'Bộ cài đạt.'

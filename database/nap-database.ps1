[CmdletBinding()]
param([switch]$Demo)

$ErrorActionPreference = 'Stop'
$instanceName = 'MSSQLLocalDB'
$instanceAddress = '(localdb)\MSSQLLocalDB'
$databaseName = 'CommissionNaSmith'

try {
    $sqlLocalDb = Get-Command SqlLocalDB.exe -CommandType Application -ErrorAction SilentlyContinue
    if (-not $sqlLocalDb) {
        throw 'Thiếu SqlLocalDB.exe. Cài SQL Server Express LocalDB và thêm công cụ vào PATH.'
    }

    $sqlCmd = Get-Command sqlcmd.exe -CommandType Application -ErrorAction SilentlyContinue
    if (-not $sqlCmd) {
        throw 'Thiếu sqlcmd.exe. Cài SQL Server Command Line Utilities và thêm công cụ vào PATH.'
    }

    $sqlFiles = @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.sql' -File | Sort-Object Name)
    if ($sqlFiles.Count -eq 0 -or $sqlFiles[0].Name -ne '001_database.sql') {
        throw 'Không tìm thấy file khởi tạo 001_database.sql ở đầu thư mục database.'
    }

    if ($Demo) {
        $demoPath = Join-Path $PSScriptRoot 'demo'
        $demoFiles = @()
        if (Test-Path -LiteralPath $demoPath -PathType Container) {
            $demoFiles = @(Get-ChildItem -LiteralPath $demoPath -Filter '*.sql' -File | Sort-Object Name)
        }

        if ($demoFiles.Count -eq 0) {
            Write-Host 'Giai đoạn này chưa có dữ liệu demo.'
        }

        $sqlFiles += $demoFiles
    }

    & $sqlLocalDb.Source start $instanceName
    if ($LASTEXITCODE -ne 0) {
        throw "Không khởi động được LocalDB $instanceName (mã $LASTEXITCODE)."
    }

    $sqlArguments = @('-S', $instanceAddress, '-E', '-b', '-I', '-f', '65001', '-l', '15')
    $targetDatabase = 'master'
    foreach ($sqlFile in $sqlFiles) {
        Write-Host "Đang chạy $($sqlFile.Name)"
        & $sqlCmd.Source @sqlArguments -d $targetDatabase -i $sqlFile.FullName
        if ($LASTEXITCODE -ne 0) {
            throw "Nạp thất bại tại $($sqlFile.Name) (mã $LASTEXITCODE)."
        }

        $targetDatabase = $databaseName
    }

    $catalogCounts = @'
SET NOCOUNT ON;
SELECT (SELECT COUNT_BIG(*) FROM dbo.DANH_MUC) AS [SoDanhMuc],
       (SELECT COUNT_BIG(*) FROM dbo.GOI_COMMISSION) AS [SoGoi],
       (SELECT COUNT_BIG(*) FROM dbo.ANH_PORTFOLIO) AS [SoAnh],
       (SELECT COUNT_BIG(*) FROM dbo.DON_COMMISSION) AS [SoDon],
       (SELECT COUNT_BIG(*) FROM dbo.DIEU_KHOAN) AS [SoPhienBanDieuKhoan],
       (SELECT COUNT_BIG(*) FROM dbo.DANH_GIA) AS [SoDanhGia],
       (SELECT COUNT_BIG(*) FROM dbo.LIEN_HE) AS [SoLienHe];
'@
    & $sqlCmd.Source @sqlArguments -d $databaseName -Q $catalogCounts
    if ($LASTEXITCODE -ne 0) {
        throw "Không xác minh được kết nối tới $databaseName (mã $LASTEXITCODE)."
    }

    Write-Host "Đã nạp database $databaseName."
}
catch {
    Write-Error -Message $_.Exception.Message -ErrorAction Continue
    exit 1
}

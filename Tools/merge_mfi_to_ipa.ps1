param(
    [Parameter(Mandatory = $true)]
    [string]$BurgerPlayIpa,

    [string]$SourceIpa = "c:\Users\CHANCHUNHEI\OneDrive\桌面\投屏软件\CarWithin-1.3.0-unsigned.ipa",

    [string]$OutputIpa = ""
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression.FileSystem

if (-not (Test-Path -LiteralPath $BurgerPlayIpa)) {
    throw "找不到下载的 BurgerPlay IPA：$BurgerPlayIpa"
}
if (-not (Test-Path -LiteralPath $SourceIpa)) {
    throw "找不到来源 IPA：$SourceIpa"
}

if ([string]::IsNullOrWhiteSpace($OutputIpa)) {
    $dir = Split-Path -Parent (Resolve-Path -LiteralPath $BurgerPlayIpa)
    $base = [System.IO.Path]::GetFileNameWithoutExtension($BurgerPlayIpa)
    $OutputIpa = Join-Path $dir "$base-ready.ipa"
}

$identityFiles = @("certificate.p7b", "leaf.cer", "private.x963")
$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("burgerplay-mfi-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

try {
    # 1. 从原 IPA 提取 MFi 身份文件
    $srcZip = [System.IO.Compression.ZipFile]::OpenRead((Resolve-Path -LiteralPath $SourceIpa).Path)
    try {
        foreach ($name in $identityFiles) {
            $entry = $srcZip.Entries | Where-Object { $_.FullName -like "Payload/*.app/$name" } | Select-Object -First 1
            if ($null -eq $entry) {
                throw "来源 IPA 中缺少 $name"
            }
            $dest = Join-Path $tempDir $name
            [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $dest, $true)
        }
    } finally {
        $srcZip.Dispose()
    }

    # 2. 复制 BurgerPlay IPA 并写入身份文件（保持未签名状态，等待签名工具装机）
    Copy-Item -LiteralPath $BurgerPlayIpa -Destination $OutputIpa -Force
    $outZip = [System.IO.Compression.ZipFile]::Open($OutputIpa, [System.IO.Compression.ZipArchiveMode]::Update)
    try {
        $appEntry = $outZip.Entries | Where-Object { $_.FullName -match '^Payload/[^/]+\.app/' } | Select-Object -First 1
        if ($null -eq $appEntry) {
            throw "目标 IPA 中未找到 Payload/*.app/"
        }
        $appPrefix = ($appEntry.FullName -replace '^(Payload/[^/]+\.app/).*$', '$1')
        foreach ($name in $identityFiles) {
            $targetPath = "$appPrefix$name"
            $existing = $outZip.GetEntry($targetPath)
            if ($null -ne $existing) { $existing.Delete() }
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($outZip, (Join-Path $tempDir $name), $targetPath, [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
        }
    } finally {
        $outZip.Dispose()
    }

    Write-Host "打包完成！已生成带 MFi 身份资源的未签名安装包：" -ForegroundColor Green
    Write-Host "  $OutputIpa" -ForegroundColor Cyan
    Write-Host "现在可以直接用 Sideloadly / AltStore / SideStore / 爱思助手 / 巨魔 签名安装。"
} finally {
    if (Test-Path -LiteralPath $tempDir) {
        Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

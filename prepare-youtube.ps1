param([string]$Destination = $PSScriptRoot, [switch]$IncludeLicenses)
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$taskRoot = [IO.Path]::GetFullPath($Destination)
New-Item -ItemType Directory -Path $taskRoot -Force | Out-Null
function Get-VerifiedFile([string]$Url, [string]$Path, [string]$Sha256) {
    if ((Test-Path -LiteralPath $Path) -and (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant() -eq $Sha256) {
        Write-Output ('已有校验通过的文件：' + [IO.Path]::GetFileName($Path))
        return
    }
    $taskDownload = $Path + '.download'
    Write-Output ('正在从官方 GitHub 下载：' + [IO.Path]::GetFileName($Path))
    Invoke-WebRequest -UseBasicParsing -Uri $Url -OutFile $taskDownload -TimeoutSec 300
    if ((Get-FileHash -LiteralPath $taskDownload -Algorithm SHA256).Hash.ToLowerInvariant() -ne $Sha256) { throw 'SHA256 校验不一致，未安装下载的文件。' }
    Move-Item -LiteralPath $taskDownload -Destination $Path -Force
}
Get-VerifiedFile 'https://github.com/yt-dlp/yt-dlp/releases/download/2026.11.23/yt-dlp.exe' (Join-Path $taskRoot 'yt-dlp.exe') '622ed48023cac1daa52a3bf3a6ac38f03514de214b5f0fa069389fd0f6d17e5c'
$taskZip = Join-Path $taskRoot 'deno-runtime.zip'
Get-VerifiedFile 'https://github.com/denoland/deno/releases/download/v2.9.7/deno-x86_64-pc-windows-msvc.zip' $taskZip 'a0c3101b4158d1dfb7d6a78a7bf0f3de80c96bb423c152beec8beb22786f2238'
$taskExtract = Join-Path $taskRoot 'deno-runtime-extracted'
Expand-Archive -LiteralPath $taskZip -DestinationPath $taskExtract -Force
Copy-Item -LiteralPath (Join-Path $taskExtract 'deno.exe') -Destination (Join-Path $taskRoot 'deno.exe') -Force
Remove-Item -LiteralPath (Join-Path $taskExtract 'deno.exe')
Remove-Item -LiteralPath $taskExtract
Remove-Item -LiteralPath $taskZip
& (Join-Path $taskRoot 'yt-dlp.exe') --version
if ($LASTEXITCODE -ne 0) { throw 'yt-dlp 无法启动' }
& (Join-Path $taskRoot 'deno.exe') --version
if ($LASTEXITCODE -ne 0) { throw 'Deno 无法启动' }
if ($IncludeLicenses) {
    Get-VerifiedFile 'https://raw.githubusercontent.com/yt-dlp/yt-dlp/6f73a8d1664a58cdef8c25f01ffb5ab9cf730408/THIRD_PARTY_LICENSES.txt' (Join-Path $taskRoot 'yt-dlp-LICENSE.txt') '510233b06ab5222b087d3384ac82ee3f369fde9991fb71e08175d88b72383584'
    Get-VerifiedFile 'https://raw.githubusercontent.com/denoland/deno/v2.9.7/LICENSE.md' (Join-Path $taskRoot 'Deno-LICENSE.md') 'f62497fffecc0852960c8d3e6934b9db86d16396e9b604072e923892cae3a588'
}
Write-Output 'YouTube 组件准备完成，重新打开下载助手即可。FFmpeg / FFprobe 仍按 README 准备。'

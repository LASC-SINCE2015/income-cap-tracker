<#
.SYNOPSIS
  APK の署名の鍵を作り、GitHub の Secrets に登録する（最初に一度だけ）。

.DESCRIPTION
  - パスワードはランダムに作り、画面には出さない。
  - 鍵（upload-keystore.jks）とパスワードのメモ（signing-key.txt）を -OutDir に置く。
    ここはリポジトリの外の安全な場所にすること。なくすと同じアプリとして更新できなくなる。
  - gh（GitHub CLI）があってログイン済みなら、Secrets に 4 つ登録する。
    なければ、登録に使う値をファイルに書き出すので、GitHub の画面で登録してから消す。
  - Java の keytool が必要。見つからないときは何もせずに止まる。

.EXAMPLE
  ./tools/create_signing_key.ps1 -OutDir "D:\Secret\income-cap-tracker"
#>
param(
  [Parameter(Mandatory = $true)][string]$OutDir,
  [string]$Repo = "LASC-SINCE2015/income-cap-tracker",
  [string]$Alias = "upload"
)

$ErrorActionPreference = "Stop"

# keytool を探す（PATH → JAVA_HOME）
$keytool = (Get-Command keytool -ErrorAction SilentlyContinue).Source
if (-not $keytool -and $env:JAVA_HOME) {
  $candidate = Join-Path $env:JAVA_HOME "bin\keytool.exe"
  if (Test-Path $candidate) { $keytool = $candidate }
}
if (-not $keytool) {
  Write-Error "keytool が見つかりません。Java（JDK）を用意して、PATH か JAVA_HOME を設定してから実行してください。"
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$jks = Join-Path $OutDir "upload-keystore.jks"
$memo = Join-Path $OutDir "signing-key.txt"
if (Test-Path $jks) {
  Write-Error "$jks は既にあります。鍵を作り直すと更新できなくなるので、止めました。"
}

# ランダムなパスワード（英数字 32 文字）
$chars = [char[]]"ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789"
$bytes = New-Object byte[] 32
[System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
$password = -join ($bytes | ForEach-Object { $chars[$_ % $chars.Length] })

# 鍵を作る（PKCS12 なので、鍵ストアと鍵のパスワードは同じ）
& $keytool -genkeypair -keystore $jks -storetype PKCS12 -alias $Alias `
  -keyalg RSA -keysize 2048 -validity 10000 `
  -dname "CN=income-cap-tracker" -storepass $password -keypass $password -noprompt | Out-Null
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $jks)) { Write-Error "鍵を作れませんでした。" }

@(
  "income-cap-tracker の APK 署名の鍵（なくさないこと・人に見せないこと）"
  "作成日: $(Get-Date -Format 'yyyy-MM-dd')"
  "鍵のファイル: upload-keystore.jks"
  "alias: $Alias"
  "パスワード（鍵ストア・鍵とも同じ）: $password"
) | Set-Content -Path $memo -Encoding UTF8

$base64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($jks))
$secrets = [ordered]@{
  ANDROID_KEYSTORE_BASE64   = $base64
  ANDROID_KEYSTORE_PASSWORD = $password
  ANDROID_KEY_ALIAS         = $Alias
  ANDROID_KEY_PASSWORD      = $password
}

$gh = (Get-Command gh -ErrorAction SilentlyContinue).Source
$ghReady = $false
if ($gh) {
  & $gh auth status *> $null
  $ghReady = ($LASTEXITCODE -eq 0)
}

if ($ghReady) {
  foreach ($name in $secrets.Keys) {
    & $gh secret set $name --repo $Repo --body $secrets[$name] | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Error "$name を登録できませんでした。" }
    Write-Host "登録しました: $name"
  }
  Write-Host ""
  Write-Host "完了しました。鍵とパスワードのメモは $OutDir にあります。"
} else {
  $values = Join-Path $OutDir "github-secrets-TO-DELETE.txt"
  $secrets.GetEnumerator() | ForEach-Object { "[$($_.Key)]`r`n$($_.Value)`r`n" } |
    Set-Content -Path $values -Encoding UTF8
  Write-Host "鍵を作りました。gh が使えないので、Secrets は登録していません。"
  Write-Host "GitHub のリポジトリの Settings → Secrets and variables → Actions で、"
  Write-Host "$values に書いた 4 つを登録し、登録したらこのファイルを消してください。"
}

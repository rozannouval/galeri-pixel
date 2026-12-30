$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$env:ANDROID_HOME = 'C:\Users\Administrator\AppData\Local\Android\Sdk'
$env:ANDROID_NDK_HOME = "$env:ANDROID_HOME\ndk\27.2.12479018"
$env:Path = "C:\src\flutter\bin;$env:ANDROID_HOME\platform-tools;$env:USERPROFILE\.cargo\bin;C:\msys64\ucrt64\bin;$env:Path"

Write-Output "=== 1. Bundle Web Dashboard (M3 Expressive) ==="
Push-Location 'web'
if (-not (Test-Path 'node_modules\.bin\esbuild.cmd')) { & npm ci }
& 'node_modules\.bin\esbuild.cmd' web.jsx --bundle --minify --loader:.css=text --loader:.png=dataurl --legal-comments=inline --outfile=assets/app.js
if ($LASTEXITCODE -ne 0) { throw "esbuild failed" }
$lics = @('node_modules\react\LICENSE','node_modules\react-dom\LICENSE','node_modules\scheduler\LICENSE','node_modules\lucide-react\LICENSE')
($lics | ForEach-Object { Get-Content $_ -Raw }) -join "`n" | Set-Content -Path 'assets\Web-LICENSE.txt' -Encoding UTF8
Pop-Location
Copy-Item 'web\assets\*' 'android\app\src\main\assets\' -Force

Write-Output "=== 2. Compile Rust Core for Android ABIs ==="
& powershell -ExecutionPolicy Bypass -File '.\native.ps1'
if ($LASTEXITCODE -ne 0) { throw "native.ps1 failed" }

Write-Output "=== 3. Flutter Analyze & Test ==="
& flutter analyze
if ($LASTEXITCODE -ne 0) { throw "flutter analyze failed" }
& flutter test
if ($LASTEXITCODE -ne 0) { throw "flutter test failed" }

Write-Output "=== 4. Build Signed Release APK ==="
& flutter build apk --release
if ($LASTEXITCODE -ne 0) { throw "flutter build apk failed" }

$apk = 'build\app\outputs\flutter-apk\app-release.apk'
$dest = 'Gapix-3.7.0.apk'
Copy-Item $apk $dest -Force
Write-Output "APK ready: $dest"
Get-FileHash $dest -Algorithm SHA256

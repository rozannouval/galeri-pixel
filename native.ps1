$ErrorActionPreference = 'Stop'

$ndk = $env:ANDROID_NDK_HOME
if (-not $ndk) {
  $ndk = 'C:\Users\Administrator\AppData\Local\Android\Sdk\ndk\27.2.12479018'
}
$bin = Join-Path $ndk 'toolchains\llvm\prebuilt\windows-x86_64\bin'
if (-not (Test-Path $bin)) {
  throw "NDK LLVM bin directory not found: $bin"
}

$env:Path = "$env:USERPROFILE\.cargo\bin;C:\msys64\ucrt64\bin;$env:Path"
$cargo = Join-Path $env:USERPROFILE '.cargo\bin\cargo.exe'
if (-not (Test-Path $cargo)) { $cargo = 'cargo' }

$targets = @(
  @{ Target = 'aarch64-linux-android'; Abi = 'arm64-v8a'; Clang = 'aarch64-linux-android29-clang.cmd' },
  @{ Target = 'x86_64-linux-android'; Abi = 'x86_64'; Clang = 'x86_64-linux-android29-clang.cmd' },
  @{ Target = 'armv7-linux-androideabi'; Abi = 'armeabi-v7a'; Clang = 'armv7a-linux-androideabi29-clang.cmd' }
)

$outRoot = Join-Path $PSScriptRoot 'android\app\src\main\jniLibs'
$manifest = Join-Path $PSScriptRoot 'core\Cargo.toml'

foreach ($t in $targets) {
  $linkerEnv = 'CARGO_TARGET_' + ($t.Target.ToUpper() -replace '-', '_') + '_LINKER'
  $linkerPath = Join-Path $bin $t.Clang
  if (-not (Test-Path $linkerPath)) { throw "Linker not found: $linkerPath" }

  Write-Output "Building libgapix.so for $($t.Target) ($($t.Abi))..."
  Set-Item -Path "env:$linkerEnv" -Value $linkerPath
  $env:RUSTFLAGS = '-C link-arg=-Wl,-z,max-page-size=16384'

  & $cargo build --locked --manifest-path $manifest --release --target $t.Target -j 4
  if ($LASTEXITCODE -ne 0) { throw "Cargo build failed for $($t.Target)" }

  $destDir = Join-Path $outRoot $t.Abi
  New-Item -ItemType Directory -Force -Path $destDir | Out-Null
  $srcSo = Join-Path $PSScriptRoot "core\target\$($t.Target)\release\libgapix.so"
  Copy-Item -Path $srcSo -Destination (Join-Path $destDir 'libgapix.so') -Force
  Write-Output "Copied -> $destDir\libgapix.so"
}

Write-Output "NATIVE_BUILD_OK"
Get-ChildItem -Recurse $outRoot -Filter 'libgapix.so' | Select-Object FullName, Length

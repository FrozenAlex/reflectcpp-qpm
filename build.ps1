git submodule update --init --recursive

if (Test-Path "ndkpath.txt") {
    $ndkPath = (Get-Content "ndkpath.txt" -TotalCount 1).Trim()
    if ($ndkPath) {
        $env:ANDROID_NDK_HOME = $ndkPath
    }
}
if (-not $env:ANDROID_NDK_HOME) {
    Write-Error "ANDROID_NDK_HOME is not set and ndkpath.txt was not found."
    exit 1
}

& cmake -B build -G Ninja -DCMAKE_CXX_STANDARD=20 -DCMAKE_BUILD_TYPE=RelWithDebInfo `
    -DREFLECTCPP_BUILD_SHARED=ON -DREFLECTCPP_JSON=ON -DREFLECTCPP_TOML=ON -DREFLECTCPP_XML=ON -DREFLECTCPP_YAML=ON -DREFLECTCPP_MSGPACK=ON `
    -DVCPKG_INSTALL_OPTIONS="--allow-unsupported" -DVCPKG_TARGET_TRIPLET=arm64-android -DVCPKG_CHAINLOAD_TOOLCHAIN_FILE="$env:ANDROID_NDK_HOME/build/cmake/android.toolchain.cmake" `
    -DANDROID_ABI=arm64-v8a
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

& cmake --build build
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Move-Item -Force -Path build/libreflectcpp.so -Destination build/debug_libreflectcpp.so

& cmake -B build -G Ninja -DCMAKE_CXX_STANDARD=20 -DCMAKE_BUILD_TYPE=Release `
    -DREFLECTCPP_BUILD_SHARED=ON -DREFLECTCPP_JSON=ON -DREFLECTCPP_TOML=ON -DREFLECTCPP_XML=ON -DREFLECTCPP_YAML=ON -DREFLECTCPP_MSGPACK=ON `
    -DVCPKG_INSTALL_OPTIONS="--allow-unsupported" -DVCPKG_TARGET_TRIPLET=arm64-android -DVCPKG_CHAINLOAD_TOOLCHAIN_FILE="$env:ANDROID_NDK_HOME/build/cmake/android.toolchain.cmake" `
    -DANDROID_ABI=arm64-v8a
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

& cmake --build build
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
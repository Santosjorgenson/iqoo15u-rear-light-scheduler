param(
    [Parameter(Mandatory)]
    [string]$AndroidSdk,
    [Parameter(Mandatory)]
    [string]$Jdk,
    [string]$BuildToolsVersion = '35.0.1'
)

$ErrorActionPreference = 'Stop'
$androidJar = Join-Path $AndroidSdk 'platforms/android-35/android.jar'
$tools = Join-Path $AndroidSdk "build-tools/$BuildToolsVersion"
$javaBin = Join-Path $Jdk 'bin'
$build = Join-Path $PSScriptRoot 'build'
$classes = Join-Path $build 'classes'
$dex = Join-Path $build 'dex'
$unsigned = Join-Path $build 'unsigned-unaligned.apk'
$apk = Join-Path $build 'RearLightWatchdog-unsigned.apk'

foreach ($file in @($androidJar, "$tools/d8.bat", "$tools/aapt2.exe",
        "$tools/zipalign.exe", "$javaBin/javac.exe", "$javaBin/jar.exe")) {
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        throw "Required Android or JDK file missing: $file"
    }
}

New-Item -ItemType Directory -Force -Path $classes, $dex | Out-Null
$previousJavaHome = $env:JAVA_HOME
try {
    $env:JAVA_HOME = (Resolve-Path -LiteralPath $Jdk).Path

    & "$javaBin/javac.exe" -encoding UTF-8 --release 11 -classpath $androidJar -d $classes "$PSScriptRoot/Watchdog.java"
    if ($LASTEXITCODE) { throw "javac failed ($LASTEXITCODE)" }

    $classFiles = (Get-ChildItem -LiteralPath $classes -Filter '*.class' -Recurse).FullName
    & "$tools/d8.bat" --min-api 31 --lib $androidJar --output $dex @classFiles
    if ($LASTEXITCODE) { throw "d8 failed ($LASTEXITCODE)" }

    & "$tools/aapt2.exe" link -I $androidJar --manifest "$PSScriptRoot/AndroidManifest.xml" -o $unsigned
    if ($LASTEXITCODE) { throw "aapt2 failed ($LASTEXITCODE)" }

    & "$javaBin/jar.exe" uf $unsigned -C $dex classes.dex
    if ($LASTEXITCODE) { throw "jar failed ($LASTEXITCODE)" }

    & "$tools/zipalign.exe" -f 4 $unsigned $apk
    if ($LASTEXITCODE) { throw "zipalign failed ($LASTEXITCODE)" }

    Write-Output $apk
} finally {
    $env:JAVA_HOME = $previousJavaHome
}

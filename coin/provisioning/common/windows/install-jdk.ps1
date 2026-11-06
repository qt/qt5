# Copyright (C) 2021 The Qt Company Ltd.
# SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only

. "$PSScriptRoot\helpers.ps1"

# This script installs Azul Zulu JDK 21
$version_major = "21"
$version = "21.0.13.0.3"
$zuluVersion = "21.54.109"

$cpu_arch = Get-CpuArchitecture
switch ($cpu_arch) {
    arm64 {
        $arch = "aarch64"
        $extension = "zip"
        $sha256 = "eaee2608a7f21022a463a7e6090838cb4e85ee030354631d02b345bc7d1ef8ba"
        $installdir = "C:\Program Files\Zulu\zulu${zuluVersion}-ca-jdk${version}-win_${arch}"
        Break
    }
    x64 {
        $arch = "x64"
        $extension = "msi"
        $sha256 = "03e4a852cf11e76abd4f988f1b06d47d956eed83e46f25adf082576dbeb2f6d7"
        $installdir = "C:\Program Files\Java\jdk-$version_major"
        Break
    }
    default {
        throw "Unknown architecture $cpu_arch"
    }
}

$package = "zulu${zuluVersion}-ca-jdk${version}-win_${arch}.${extension}"
$url_official = "https://cdn.azul.com/zulu/bin/$package"
$url_cache = "\\ci-files01-hki.ci.qt.io\provisioning\windows\$package"
$javaPackage = "C:\Windows\Temp\$package"

Write-Host "Fetching Azul Zulu JDK $version"
$ProgressPreference = 'SilentlyContinue'
Download $url_official $url_cache $javaPackage
Verify-Checksum $javaPackage $sha256

if ($extension -eq "zip") {
    Extract-7Zip $javaPackage "C:\Program Files\Zulu"
} else {
    Run-Executable "msiexec" "/quiet /i `"$javaPackage`" ADDLOCAL=ZuluInstallation INSTALLDIR=`"$installdir`""
}
if (!(Test-Path "$installdir\bin\java.exe")) {
    throw "Java executable not found in $installdir"
}
Remove "$javaPackage"

Set-EnvironmentVariable "JAVA_HOME" "$installdir"
Prepend-Path "$installdir\bin"

Write-Output "Azul Zulu JDK = $version $arch" >> ~\versions.txt

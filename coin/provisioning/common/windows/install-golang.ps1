# Copyright (C) 2024 The Qt Company Ltd.
# SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only

. "$PSScriptRoot\helpers.ps1"

$version = "1.26.10"

$cpu_arch = Get-CpuArchitecture
switch ($cpu_arch) {
    x64 {
        $arch = "amd64"
        $sha256 = "baf134644006fc229c7a119ca6248eaccab8472f10d718bdde71ad1de2fb0109"
        break
    }
    x86 {
        $arch = "386"
        $sha256 = "6c561b2294ea004abe0975f485254678275cd62dbf5a705793b77ca39cbf5218"
        break
    }
    arm64 {
        $arch = "arm64"
        $sha256 = "1a308d6c19e7ea4a60dfec1713e3adced48d05f7406fe49f3415862d30aafc6e"
        break
    }
    default {
        throw "Unknown architecture $cpu_arch"
    }
}

$goPackage = "C:\Windows\Temp\Go-" + $version + $arch + ".msi"
$url_cache = "https://ci-files01-hki.ci.qt.io/input/go/windows/go" + $version + ".windows-" + $arch + ".msi"
$url_official = "https://go.dev/dl/go" + $version + ".windows-" + $arch + ".msi"

Write-Host "Fetching Go $version..."
Download $url_official $url_cache $goPackage
Verify-Checksum $goPackage $sha256
Write-Host "Installing Go $version..."
Run-Executable "msiexec" "/quiet /i $goPackage"
Write-Output "Go = $version" >> ~\versions.txt

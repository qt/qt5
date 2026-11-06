#!/usr/bin/env bash
# Copyright (C) 2024 The Qt Company Ltd.
# SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only

# This script installs JDK

set -ex

source "${BASH_SOURCE%/*}/../unix/DownloadURL.sh"

echo "Installing Java Development Kit"

version=21.0.13.0.3
targetFile=zulu21.54.109-ca-jdk${version}-macosx_aarch64.dmg
expectedHash="6d1dc7c9e81c9cb253d9d83355b861d82c578b7665d5e59ed0f7c1ed23f7244e"
urlCache="https://ci-files01-hki.ci.qt.io/input/mac/$targetFile"
urlOfficial="https://cdn.azul.com/zulu/bin/$targetFile"

DownloadURL "$urlCache" "$urlOfficial" "$expectedHash" "/tmp/$targetFile"
sudo hdiutil attach "$targetFile"

echo Installing JDK
cd /Volumes/Azul\ Zulu\ JDK\ 21.54+109 && sudo installer -pkg Double-Click\ to\ Install\ Azul\ Zulu\ JDK\ 21.pkg -target /

echo "Unmounting $targetFile"
sudo hdiutil unmount /Volumes/Azul\ Zulu\ JDK\ 21.54+109 -force

echo "JDK Version = ${version}" >> ~/versions.txt

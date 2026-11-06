#!/usr/bin/env bash
# Copyright (C) 2025 The Qt Company Ltd.
# SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only

set -ex
os="$1"
# shellcheck source=./DownloadURL.sh
source "${BASH_SOURCE%/*}/DownloadURL.sh"
# shellcheck source=./SetEnvVar.sh
source "${BASH_SOURCE%/*}/SetEnvVar.sh"

# This script will install go 1.26.10
version="1.26.10"

if [[ "$os" == "linux" ]]; then
    uname_m="$(uname -m)"
    case "$uname_m" in
        x86_64|amd64)
            sha256="ccfe7ae822d2c2f41f4fe7c956199967a4dac22d0ee0d2b2bfdb440aab3b20c5"
            pkgname="go$version.linux-amd64.tar.gz"
            dirname="go$version.linux-amd64"
            ;;
        arm64|aarch64)
            sha256="3f4227ce7b206a513e794f1393adb473a07b46e94d18bd15d1c684bbb7319797"
            pkgname="go$version.linux-arm64.tar.gz"
            dirname="go$version.linux-arm64"
            ;;
        *) fatal "Unknown architecture in uname: $uname_m" ;;
    esac
elif [ "$os" == "macos" ]; then
    uname_m="$(uname -m)"
    case "$uname_m" in
        x86_64|amd64)
            sha256="e820ab780c273ae4a340b79d0f3c4313b74ee029aa3874792145d44b9f4f91da"
            pkgname="go$version.darwin-amd64.tar.gz"
            dirname="go$version.darwin-amd64"
            ;;
        arm64|aarch64)
            sha256="0b5183492292ada170f9b561a834863808dd02edba599e4ad0e89899330020b3"
            pkgname="go$version.darwin-arm64.tar.gz"
            dirname="go$version.darwin-arm64"
            ;;
        *) fatal "Unknown architecture in uname: $uname_m" ;;
    esac
fi

internalUrl="http://ci-files01-hki.ci.qt.io/input/qtopenapi/go/$pkgname"
externalUrl="https://go.dev/dl/$pkgname"

targetFile="$HOME/$pkgname"
DownloadURL "$internalUrl" "$externalUrl" "$sha256" "$targetFile"
echo "Installing Go"
tar -xzf "$targetFile" -C "$HOME"
rm "$targetFile"

sudo mkdir -p "/opt/golang/"
installPrefix="/opt/golang/$dirname"
sudo mv "$HOME/go" "$installPrefix"

SetEnvVar "PATH" "$installPrefix/bin:$PATH"
echo "Go = $version" >> ~/versions.txt

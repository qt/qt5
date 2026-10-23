#!/usr/bin/env bash
# Copyright (C) 2026 The Qt Company Ltd.
# SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only

set -ex

pythonVersion="3.13.18"
pythonSha256="abb0102e6d4ae027509bcb82327d9dd85515b44a3ba8ad538cfc5e9847029f68"
pythonArchive="Python-${pythonVersion}.tar.xz"
pythonBuildDir="$(mktemp -d)"
trap 'sudo rm -rf -- "$pythonBuildDir"' EXIT

source "${BASH_SOURCE%/*}/../unix/DownloadURL.sh"
DownloadURL \
    "http://ci-files01-hki.ci.qt.io/input/python/${pythonArchive}" \
    "https://www.python.org/ftp/python/${pythonVersion}/${pythonArchive}" \
    "$pythonSha256" "$pythonBuildDir/$pythonArchive"

tar -xf "$pythonBuildDir/$pythonArchive" -C "$pythonBuildDir"
(
    cd "$pythonBuildDir/Python-${pythonVersion}"
    ./configure --prefix=/usr/local --with-ensurepip=install
    make -j"$(nproc)"
    sudo make altinstall
)

/usr/local/bin/python3.13 --version

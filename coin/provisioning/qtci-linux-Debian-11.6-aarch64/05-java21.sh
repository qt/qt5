#!/usr/bin/env bash
# Copyright (C) 2026 The Qt Company Ltd.
# SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only


# This same script is used to provision java version 21 to linux Debian 11.6 aarch64

set -e

BASEDIR=$(dirname "$0")

source "$BASEDIR/../common/unix/SetEnvVar.sh"
source "$BASEDIR/../common/unix/DownloadURL.sh"



version="21.0.13.0.3"
package="zulu21.54.109-ca-jdk${version}-linux_aarch64.tar.gz"
url="https://cdn.azul.com/zulu/bin/$package"
url_cached="https://ci-files01-hki.ci.qt.io/input/java/$package"
sha256="eb6b89b23b9eb5661b29a4e8c09e8e91952cbdfa87045d36e9078e37388c2dc3"

tar_package="/tmp/java21.tar.gz"
destination="/usr/lib/jvm"
mkdir -p "$destination"

DownloadURL "$url_cached" "$url" "$sha256" "$tar_package"
sudo tar -xzf "$tar_package" -C "$destination"
rm "$tar_package"
sudo ln -snf "$destination/zulu21.54.109-ca-jdk${version}-linux_aarch64" "$destination/default"
JAVA21_HOME="$destination/default"
SetEnvVar "JAVA_HOME" "$JAVA21_HOME"
SetEnvVar "PATH" "$JAVA21_HOME/bin:$PATH"

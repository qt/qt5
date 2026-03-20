#!/usr/bin/env bash
#Copyright (C) 2026 The Qt Company Ltd
#SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only

set -ex

BASEDIR=$(dirname "$0")
source "$BASEDIR/../common/unix/install-rust.sh"

installPrefix="/opt/rust"

buildFolder="$HOME/rust_build"
# we need to build rust ourselves as no release binaries come with multiple targets
target="x86_64-unknown-linux-gnu"
# building as pretend nightly because Chromium uses nightly features by default
channel="nightly"

InstallRust $buildFolder $installPrefix $target $channel "3da9bc5ea6defec8f40990efa8b3db251561b4e6669db002e86320fbc41d56f9"

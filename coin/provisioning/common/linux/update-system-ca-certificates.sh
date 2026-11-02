#!/usr/bin/env bash
# Copyright (C) 2026 The Qt Company Ltd.
# SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only

set -ex

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. /etc/os-release

case "${ID:-}" in
    debian|ubuntu)
        # shellcheck source=apt_wait_loop.sh
        . "$script_dir/apt_wait_loop.sh"
        waitLoop
        sudo apt-get update
        waitLoop
        sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y \
            --only-upgrade --no-install-recommends ca-certificates
        dpkg-query -W -f='Installed ca-certificates version: ${Version}\n' ca-certificates
        ;;
    rhel)
        sudo dnf makecache --refresh
        sudo dnf upgrade -y ca-certificates
        rpm -q ca-certificates
        ;;
    sles|opensuse-leap)
        sudo zypper --non-interactive refresh
        sudo zypper --non-interactive update --no-recommends \
            ca-certificates ca-certificates-mozilla
        rpm -q ca-certificates ca-certificates-mozilla
        ;;
    *)
        echo "Unsupported Linux distribution for system CA update: ${ID:-unknown}" >&2
        exit 1
        ;;
esac

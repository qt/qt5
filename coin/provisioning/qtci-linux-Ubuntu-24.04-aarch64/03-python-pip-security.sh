#!/usr/bin/env bash
# Copyright (C) 2026 The Qt Company Ltd.
# SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only

set -ex

sudo apt-get -y install python3-certifi
source "${BASH_SOURCE%/*}/../common/unix/python-pip-security-check.sh"
EnsurePythonPipSecurityUpdates user python3 --break-system-packages
EnsurePythonPipSecurityUpdates user /usr/local/bin/python3.13

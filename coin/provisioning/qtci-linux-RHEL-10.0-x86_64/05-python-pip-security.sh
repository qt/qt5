#!/usr/bin/env bash
# Copyright (C) 2026 The Qt Company Ltd.
# SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only

set -ex

source "${BASH_SOURCE%/*}/../common/unix/python-pip-security-check.sh"
EnsurePythonPipSecurityUpdates system python3
EnsurePythonPipSecurityUpdates venv /home/qt/sbom/venv/bin/python

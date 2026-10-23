#!/usr/bin/env bash
# Copyright (C) 2026 The Qt Company Ltd.
# SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only

set -ex

bash "${BASH_SOURCE%/*}/../common/linux/install-python3.sh"

python="/usr/local/bin/python3.13"
"$python" --version
"$python" -m pip config --user set global.index https://ci-files01-hki.ci.qt.io/input/python_module_cache
"$python" -m pip config --user set global.extra-index-url https://pypi.org/simple/
"$python" -m pip install --user -r "${BASH_SOURCE%/*}/../common/shared/requirements.txt"

source "${BASH_SOURCE%/*}/../common/unix/SetEnvVar.sh"

# Provisioning during installation says:
# 'The script sbom2doc is installed in '/home/qt/.local/bin' which is not on PATH.'
# hence the explicit assignment to SBOM_PYTHON_APPS_PATH.
SetEnvVar "SBOM_PYTHON_APPS_PATH" "/home/qt/.local/bin"

SetEnvVar "SBOM_PYTHON_INTERP_PATH" "$python"

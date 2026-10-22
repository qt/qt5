#!/usr/bin/env bash
# Copyright (C) 2026 The Qt Company Ltd.
# SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only

set -ex

bash "${BASH_SOURCE%/*}/../common/linux/install-python3.sh"

python="/usr/local/bin/python3.13"
sudo "$python" -m ensurepip --upgrade
sudo "$python" -m pip install --upgrade pip
# Conan's installer calls pip3 directly.
sudo ln -sfn /usr/local/bin/pip3.13 /usr/local/bin/pip3
sudo "$python" -m pip config --global set global.index https://ci-files01-hki.ci.qt.io/input/python_module_cache
sudo "$python" -m pip config --global set global.extra-index-url https://pypi.org/simple/

sudo "$python" -m pip install virtualenv wheel html5lib
sudo "$python" -m pip install -r "${BASH_SOURCE%/*}/../common/shared/requirements.txt"

source "${BASH_SOURCE%/*}/../common/unix/SetEnvVar.sh"
SetEnvVar "SBOM_PYTHON_APPS_PATH" "/usr/local/bin"
SetEnvVar "SBOM_PYTHON_INTERP_PATH" "$python"
sudo ln -s "$python" /usr/local/bin/python3

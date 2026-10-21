#!/usr/bin/env bash
# Copyright (C) 2026 The Qt Company Ltd.
# SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only

# Upgrade pip and certifi to versions that distrust the compromised CA chain.
# pip_install_mode is "system", "user", or "venv".
function ConfigurePythonPipRepositories {
    local pip_install_mode="$1"
    local python="$2"

    "$python" -m pip config --user set global.index https://ci-files01-hki.ci.qt.io/input/python_module_cache
    "$python" -m pip config --user set global.extra-index-url https://pypi.org/simple/
    if [[ "$pip_install_mode" == "system" ]]; then
        sudo "$python" -m pip config --global set global.index https://ci-files01-hki.ci.qt.io/input/python_module_cache
        sudo "$python" -m pip config --global set global.extra-index-url https://pypi.org/simple/
    fi
}

function InstallPythonPipSecurityUpdates {
    local pip_install_mode="$1"
    local python="$2"
    shift 2
    local pip_wheel_name="pip-26.2.2-py3-none-any.whl"
    local pip_wheel_url="https://files.pythonhosted.org/packages/3f/06/3e4420302363fbb71be3c7f35ce042f54bfca330e3e66b3a2e3c4cca579f/$pip_wheel_name"
    local pip_wheel_cache_url="https://ci-files01-hki.ci.qt.io/input/python_module_cache/$pip_wheel_name"
    local pip_wheel_sha256="fd7f4dfa8190e014013b9f08f3e973f4e4c26ffd179a204895533a7254813a70"
    local minimum_pip_version="26.2.2"
    local minimum_certifi_version="2026.10.19"
    local temp_dir
    local -a pip_python=("$python")

    case "$pip_install_mode" in
        system|user|venv) ;;
        *)
            echo "Unknown pip installation mode: $pip_install_mode" >&2
            return 1
            ;;
    esac

    if [[ "$pip_install_mode" == "system" ]]; then
            pip_python=(sudo "$python")
    fi

    source "${BASH_SOURCE%/*}/DownloadURL.sh"
    temp_dir="$(mktemp -d)"
    (
            trap 'rm -f "$temp_dir/$pip_wheel_name"; rmdir "$temp_dir"' EXIT
            local pip_version_status
            local install_pip_wheel=false

            if ! pip_version_status="$("${pip_python[@]}" -c '
import sys
import pip
from pip._vendor.packaging.version import Version
installed = Version(pip.__version__)
minimum = Version(sys.argv[1])
print(("outdated:" if installed < minimum else "current:") + str(installed))
' "$minimum_pip_version")"; then
                echo "Could not determine the installed pip version for $python." >&2
                exit 1
            fi

            case "$pip_version_status" in
                current:*)
                    echo "Installed pip ${pip_version_status#current:} meets minimum $minimum_pip_version."
                    ;;
                outdated:*)
                    echo "Installed pip ${pip_version_status#outdated:} is older than $minimum_pip_version; upgrading."
                    install_pip_wheel=true
                    DownloadURL "$pip_wheel_cache_url" "$pip_wheel_url" "$pip_wheel_sha256" "$temp_dir/$pip_wheel_name"
                    ;;
                *)
                    echo "Unexpected pip version check result: $pip_version_status" >&2
                    exit 1
                    ;;
            esac

            ConfigurePythonPipRepositories "$pip_install_mode" "$python"
            if [[ "$pip_install_mode" == "system" ]]; then
                if [[ "$install_pip_wheel" == "true" ]]; then
                    sudo "$python" -m pip install "$@" --no-index --no-deps "$temp_dir/$pip_wheel_name"
                fi
                sudo "$python" -m pip install "$@" --upgrade "certifi>=$minimum_certifi_version"
                sudo "$python" -c 'import sys; import pip; from pip._vendor.packaging.version import Version; sys.exit(Version(pip.__version__) < Version(sys.argv[1]))' "$minimum_pip_version"
                sudo "$python" -c 'import sys; import certifi; from pip._vendor.packaging.version import Version; sys.exit(Version(certifi.__version__) < Version(sys.argv[1]))' "$minimum_certifi_version"
            elif [[ "$pip_install_mode" == "user" ]]; then
                if [[ "$install_pip_wheel" == "true" ]]; then
                    "$python" -m pip install --user "$@" --no-index --no-deps "$temp_dir/$pip_wheel_name"
                fi
                "$python" -m pip install --user "$@" --upgrade "certifi>=$minimum_certifi_version"
                "$python" -c 'import sys; import pip; from pip._vendor.packaging.version import Version; sys.exit(Version(pip.__version__) < Version(sys.argv[1]))' "$minimum_pip_version"
                "$python" -c 'import sys; import certifi; from pip._vendor.packaging.version import Version; sys.exit(Version(certifi.__version__) < Version(sys.argv[1]))' "$minimum_certifi_version"
            else
                if [[ "$install_pip_wheel" == "true" ]]; then
                    "$python" -m pip install "$@" --no-index --no-deps "$temp_dir/$pip_wheel_name"
                fi
                "$python" -m pip install "$@" --upgrade "certifi>=$minimum_certifi_version"
                "$python" -c 'import sys; import pip; from pip._vendor.packaging.version import Version; sys.exit(Version(pip.__version__) < Version(sys.argv[1]))' "$minimum_pip_version"
                "$python" -c 'import sys; import certifi; from pip._vendor.packaging.version import Version; sys.exit(Version(certifi.__version__) < Version(sys.argv[1]))' "$minimum_certifi_version"
            fi
    )
}

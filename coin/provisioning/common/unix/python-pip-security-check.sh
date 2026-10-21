#!/usr/bin/env bash
# Copyright (C) 2026 The Qt Company Ltd.
# SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only

source "${BASH_SOURCE%/*}/python-pip-security.sh"

function EnsurePythonPipSecurityUpdates {
    local pip_install_mode="$1"
    local python="$2"
    shift 2
    local minimum_pip_version="26.2.2"
    local minimum_certifi_version="2026.10.19"
    local version_check_status=0
    local -a version_check_python=("$python")

    case "$pip_install_mode" in
        system) version_check_python=(sudo "$python") ;;
        user|venv) ;;
        *)
            echo "Unknown pip installation mode: $pip_install_mode" >&2
            return 1
            ;;
    esac

    if "${version_check_python[@]}" -c '
import sys

try:
    import pip
    from pip._vendor.packaging.version import Version
    pip_version = Version(pip.__version__)
except (ImportError, AttributeError, ValueError) as error:
    print(f"Could not determine installed pip version: {error}", file=sys.stderr)
    sys.exit(2)

try:
    import certifi
except ImportError:
    print("certifi is not installed.")
    sys.exit(1)

try:
    certifi_version = Version(certifi.__version__)
except (AttributeError, ValueError) as error:
    print(f"Could not determine installed certifi version: {error}", file=sys.stderr)
    sys.exit(2)

print(f"Installed pip={pip_version}, certifi={certifi_version}")
sys.exit(0 if pip_version >= Version(sys.argv[1]) and certifi_version >= Version(sys.argv[2]) else 1)
' "$minimum_pip_version" "$minimum_certifi_version"; then
        ConfigurePythonPipRepositories "$pip_install_mode" "$python"
        echo "Installed pip and certifi meet the security minimums; keeping distro-provided packages."
        return 0
    else
        version_check_status=$?
    fi

    if [[ "$version_check_status" -ne 1 ]]; then
        echo "Failed to check installed pip and certifi versions for $python." >&2
        return "$version_check_status"
    fi

    echo "Installed pip or certifi is below the security minimum; applying Python package updates."
    InstallPythonPipSecurityUpdates "$pip_install_mode" "$python" "$@"
}

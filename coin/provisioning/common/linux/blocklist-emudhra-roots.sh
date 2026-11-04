#!/usr/bin/env bash
# Copyright (C) 2026 The Qt Company Ltd.
# SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only

set -ex

if [[ -d /etc/pki/ca-trust/source/blocklist ]]; then
    blocklist_dir=/etc/pki/ca-trust/source/blocklist
elif [[ -d /etc/pki/ca-trust/source/blacklist ]]; then
    blocklist_dir=/etc/pki/ca-trust/source/blacklist
else
    echo "RHEL CA trust blocklist directory not found" >&2
    exit 1
fi

command -v trust >/dev/null
command -v update-ca-trust >/dev/null

trusted_cas="$(sudo trust list --filter=ca-anchors)"
blocklisted_cas="$(sudo trust list --filter=blocklist)"

blocklist_root() {
    local label="$1"
    local object="$2"
    local filename="$3"

    if grep -Fq "label: $label" <<< "$blocklisted_cas"; then
        echo "$label is already distrusted"
    elif grep -Fq "label: $label" <<< "$trusted_cas"; then
        sudo trust extract --overwrite --format=pem-bundle \
            --filter="pkcs11:object=$object;type=cert" \
            "$blocklist_dir/$filename"
    else
        echo "$label is not a system trust anchor"
    fi
}

blocklist_root "AAA Certificate Services" \
    "Comodo%20AAA%20Services%20root" "Comodo_AAA_Services_root.pem"
blocklist_root "emSign ECC Root CA - G3" \
    "emSign%20ECC%20Root%20CA%20-%20G3" "emSign_ECC_Root_CA_-_G3.pem"
sudo update-ca-trust

blocklisted_cas="$(sudo trust list --filter=blocklist)"
trusted_cas="$(sudo trust list --filter=ca-anchors)"
for label in "AAA Certificate Services" "emSign ECC Root CA - G3"; do
    if grep -Fq "label: $label" <<< "$trusted_cas" \
            && ! grep -Fq "label: $label" <<< "$blocklisted_cas"; then
        echo "$label remains trusted after update-ca-trust" >&2
        exit 1
    fi
done

#!/usr/bin/env bash
set -euo pipefail

# Ref: https://bitwarden.com/help/biometrics/#tab-linux-2vCWb5iFg4OqKS0B2xXpqW

# "/usr/local/share/polkit-1/actions" for Silverblue, because "/usr/share/polkit-1/actions/" is read-only
POLICY_DIR="/usr/local/share/polkit-1/actions"
POLICY_FILE="${POLICY_DIR}/com.bitwarden.Bitwarden.policy"
POLICY_URL="https://raw.githubusercontent.com/bitwarden/clients/main/apps/desktop/resources/com.bitwarden.desktop.policy"

if [[ $EUID -ne 0 ]]; then
  echo "Run with sudo: sudo $0" >&2
  exit 1
fi

mkdir -p "$POLICY_DIR"
curl -fsSL "$POLICY_URL" -o "$POLICY_FILE"

chown root:root "$POLICY_FILE"
chmod 644 "$POLICY_FILE"
chcon system_u:object_r:usr_t:s0 "$POLICY_FILE"

systemctl restart polkit

if pkaction | grep -qi "com.bitwarden.Bitwarden.unlock"; then
  echo "Done. Polkit action registered."
else
  echo "Warning: Policy installed, but pkaction did not detect it." >&2
  exit 1
fi

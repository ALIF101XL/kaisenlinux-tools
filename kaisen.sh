#!/usr/bin/env bash
# Tambah repo & tools Kaisen Linux (Sysadmin, Network, Technicians)
set -euo pipefail

KAISEN_SUITE="kaisen-rolling"
KAISEN_LIST="/etc/apt/sources.list.d/kaisen.list"
KAISEN_PIN="/etc/apt/preferences.d/99kaisen"

[[ $EUID -ne 0 ]] && { echo "Gunakan sudo atau root"; exit 1; }

# === Repo ===
if [[ ! -f "$KAISEN_LIST" ]]; then
  cat > "$KAISEN_LIST" <<EOF
deb https://deb.kaisenlinux.org ${KAISEN_SUITE} main contrib non-free non-free-firmware
EOF
  echo "[+] Kaisen repo ditambahkan"
fi

# === Key ===
if ! apt-key list 2>/dev/null | grep -qi kaisen; then
  curl -fsSL https://deb.kaisenlinux.org/kaisen-key.gpg -o /etc/apt/trusted.gpg.d/kaisen-archive-keyring.gpg
  echo "[+] Imported Kaisen key"
fi

# === Pinning ===
mkdir -p /etc/apt/preferences.d
cat > "$KAISEN_PIN" <<EOF
Package: *
Pin: release a=${KAISEN_SUITE}
Pin-Priority: 1
EOF

# === Menu tools ===
declare -A TOOLS=(
  [1]="kaisen-sysadmin-tools"
  [2]="kaisen-network-tools"
  [3]="kaisen-technicians-tools"
)

apt update -y
echo "Pilih grup tools Kaisen:"
for i in "${!TOOLS[@]}"; do printf "%2d) %s\n" "$i" "${TOOLS[$i]}"; done
read -rp "Pilihan (pisahkan koma): " CHOICE

IFS=', ' read -r -a sel <<< "$CHOICE"
for c in "${sel[@]}"; do
  pkg="${TOOLS[$c]}"
  [[ -n "$pkg" ]] && apt install -y -t "$KAISEN_SUITE" "$pkg"
done

echo "✅ Instalasi Kaisen selesai."

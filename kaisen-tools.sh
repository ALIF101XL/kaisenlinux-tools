#!/usr/bin/env bash
# Interaktif: pilih kategori & subkategori tools Kaisen Linux
# Gunakan dengan hati-hati — gunakan VM jika bukan di sistem Kaisen asli

set -euo pipefail

KAISEN_SUITE="kaisen-rolling"
APT_TARGET="-t ${KAISEN_SUITE}"
NO_RECOMMENDS="--no-install-recommends"

# ==========================================================
#  KATEGORI & SUBKATEGORI KAISEN LINUX
# ==========================================================

declare -A MAIN
MAIN=(
  [1]="kaisen-sysadmin-tools"
  [2]="kaisen-network-tools"
  [3]="kaisen-technicians-tools"
)

declare -A SUB_1  # Sysadmin tools
SUB_1=(
  [1]="kaisen-sysadmin-uncategorized"
  [2]="kaisen-remote-administration"
  [3]="kaisen-backup-tools"
  [4]="kaisen-ftp-clients"
  [5]="kaisen-dhcp-tools"
  [6]="kaisen-dns-tools"
  [7]="kaisen-tls-tools"
  [8]="kaisen-apparmor"
  [9]="kaisen-databases-tools"
  [10]="kaisen-firewalling"
  [11]="kaisen-microsoft-tools"
  [12]="kaisen-virtualization-tools"
)

declare -A SUB_2  # Network tools
SUB_2=(
  [1]="kaisen-network-uncategorized"
  [2]="kaisen-ethernet-tools"
  [3]="kaisen-gns3"
  [4]="kaisen-layer4-tools"
  [5]="kaisen-layer3-tools"
  [6]="kaisen-layer2-tools"
  [7]="kaisen-network-monitoring"
  [8]="kaisen-pcap-tools"
  [9]="kaisen-portconsole-tools"
  [10]="kaisen-network-scanners"
  [11]="kaisen-vpn-tools"
  [12]="kaisen-wifi-tools"
)

declare -A SUB_3  # Technicians tools
SUB_3=(
  [1]="kaisen-cloning"
  [2]="kaisen-data-protection"
  [3]="kaisen-data-recovery"
  [4]="kaisen-disks-analysis"
  [5]="kaisen-duplicates-files"
  [6]="kaisen-hardware"
  [7]="kaisen-partitioning-erase"
  [8]="kaisen-password-tools"
  [9]="kaisen-pst-tools"
  [10]="kaisen-temperature-analysis"
  [11]="kaisen-usb-boot"
  [12]="kaisen-various-analysis"
  [13]="kaisen-virus-analysis"
)

# ==========================================================
#  FUNGSI TAMPILAN
# ==========================================================

show_main_menu() {
  cat <<EOF
==========================================================
   KAISEN LINUX TOOL INSTALLER
   Pilih kategori utama (pisahkan koma untuk banyak) 1,2,3
==========================================================
 1) Sysadmin tools
 2) Network tools
 3) Technicians tools
 0) Keluar
----------------------------------------------------------
EOF
}

show_sub_menu() {
  local group="$1"
  declare -n submenu="SUB_${group}"

  echo "----------------------------------------------------------"
  echo "Pilih subkategori dari: ${MAIN[$group]}"
  for i in "${!submenu[@]}"; do
    printf " %2s) %s\n" "$i" "${submenu[$i]}"
  done
  echo "  0) Kembali"
  echo "----------------------------------------------------------"
}

# ==========================================================
#  LOGIKA UTAMA
# ==========================================================

main() {
  sudo apt update

  while true; do
    show_main_menu
    read -rp $'Pilih kategori utama> ' MAIN_CHOICE

    [[ -z "$MAIN_CHOICE" ]] && continue
    [[ "$MAIN_CHOICE" == "0" ]] && { echo "Keluar."; exit 0; }

    if [[ -z "${MAIN[$MAIN_CHOICE]:-}" ]]; then
      echo "Pilihan tidak valid."
      continue
    fi

    # Tambahkan kategori utama ke daftar instalasi
    INSTALL_LIST=("${MAIN[$MAIN_CHOICE]}")

    # Tampilkan subkategori
    show_sub_menu "$MAIN_CHOICE"
    read -rp $'Pilih subkategori (contoh: 1,3,5 atau kosong untuk skip)> ' SUBSEL
    if [[ -n "$SUBSEL" ]]; then
      IFS=', ' read -r -a SUB_ARR <<< "$SUBSEL"
      declare -n submenu="SUB_${MAIN_CHOICE}"
      for s in "${SUB_ARR[@]}"; do
        s=$(echo "$s" | tr -d '[:space:]')
        [[ "$s" == "0" ]] && continue
        [[ -n "${submenu[$s]:-}" ]] && INSTALL_LIST+=("${submenu[$s]}")
      done
    fi

    echo "----------------------------------------------------------"
    echo "Paket yang akan diinstall dari ${KAISEN_SUITE}:"
    for pkg in "${INSTALL_LIST[@]}"; do echo " - $pkg"; done
    echo "----------------------------------------------------------"

    read -rp $'Lanjutkan instalasi? (y/N): ' CONFIRM
    [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]] && continue

    for pkg in "${INSTALL_LIST[@]}"; do
      echo "Installing ${pkg} ..."
      sudo apt install ${APT_TARGET} ${NO_RECOMMENDS} -y "${pkg}" || {
        echo "⚠️  Gagal menginstall ${pkg}. Lanjut ke berikutnya."
      }
    done

    echo "✅ Selesai instalasi kategori ${MAIN[$MAIN_CHOICE]}"
  done
}

main "$@"

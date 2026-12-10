#!/usr/bin/env bash
set -euo pipefail

TARGET_USER="arivera"
TARGET_GROUP="arivera"
USER_HOME="/home/${TARGET_USER}"

# 1. Create user 'arivera' if they do not already exist
if ! id -u "$TARGET_USER" >/dev/null 2>&1; then
    useradd -m -s /bin/bash "$TARGET_USER"
    echo "Created user '$TARGET_USER' with home directory '$USER_HOME'."
else
    echo "User '$TARGET_USER' already exists."
fi

# 2. Create required directories
mkdir -p \
    "${USER_HOME}/Documents/Projects/Meridian" \
    "${USER_HOME}/Documents/Personal" \
    "${USER_HOME}/Desktop" \
    "${USER_HOME}/Downloads" \
    "${USER_HOME}/.cache/staging" \
    "${USER_HOME}/.config/browser" \
    "${USER_HOME}/.local/share/app_logs" \
    "/mnt/usb_backup" \
    "/var/backups"

# Helper to create an empty file and set both mtime and atime
make_backdated_file() {
    local filepath="$1"
    local timestamp="$2"
    : > "$filepath"
    touch -d "$timestamp" "$filepath"
}

# 3. Create the 15 artifacts with February 2025 timestamps (none deleted yet)

# #1 Active: restricted pricing sheet
make_backdated_file \
    "${USER_HOME}/Documents/Projects/Meridian/Meridian_Tower_Bid_v4.xlsx" \
    "2025-02-11 16:42:10"

# #2 Active: structural blueprint / CAD file
make_backdated_file \
    "${USER_HOME}/Documents/Projects/Meridian/Meridian_Structural_Specs.cad" \
    "2025-02-12 11:18:05"

# #3 Will be deleted later: internal billing rates
make_backdated_file \
    "${USER_HOME}/.cache/staging/Client_Rate_Card_2026.pdf" \
    "2025-02-13 21:04:33"

# #4 Will be deleted later: staged project bundle archive (empty stub)
make_backdated_file \
    "${USER_HOME}/.cache/staging/meridian_bundle.tar.gz" \
    "2025-02-13 21:15:49"

# #5 Active: copy of staged bundle on simulated USB mount
make_backdated_file \
    "/mnt/usb_backup/meridian_bundle.tar.gz" \
    "2025-02-13 21:22:14"

# #6 Will be deleted later: staging manifest on Desktop
make_backdated_file \
    "${USER_HOME}/Desktop/staging_manifest.txt" \
    "2025-02-13 21:01:12"

# #7 Active: shell history file
make_backdated_file \
    "${USER_HOME}/.bash_history" \
    "2025-02-14 08:50:00"

# #8 Will be deleted later: draft notes file
make_backdated_file \
    "${USER_HOME}/Documents/Personal/exfil_notes.md" \
    "2025-02-12 22:10:27"

# #9 Active: competitor offer letter in Downloads
make_backdated_file \
    "${USER_HOME}/Downloads/Vanguard_Offer_Letter.pdf" \
    "2025-02-10 14:05:19"

# #10 Active: browser history export
make_backdated_file \
    "${USER_HOME}/.config/browser/Browser_History_Export.json" \
    "2025-02-13 21:30:02"

# #11 Active: recent documents application log
make_backdated_file \
    "${USER_HOME}/.local/share/app_logs/Recent_Docs_Log.txt" \
    "2025-02-13 21:28:44"

# #12 Active: zip archive populated with realistic empty files inside folders
STAGING_TMP_DIR="$(mktemp -d)"
mkdir -p \
    "${STAGING_TMP_DIR}/cad_drawings/elevations" \
    "${STAGING_TMP_DIR}/estimates/q1" \
    "${STAGING_TMP_DIR}/vendor_quotes"

make_backdated_file "${STAGING_TMP_DIR}/cad_drawings/elevations/north_facade.dwg" "2025-02-05 02:00:00"
make_backdated_file "${STAGING_TMP_DIR}/cad_drawings/elevations/south_facade.dwg" "2025-02-05 02:00:00"
make_backdated_file "${STAGING_TMP_DIR}/estimates/q1/steel_tonnage.csv" "2025-02-05 02:01:00"
make_backdated_file "${STAGING_TMP_DIR}/vendor_quotes/concrete_supplier.pdf" "2025-02-05 02:01:30"

ZIP_PATH="/var/backups/IT_Nightly_Backup_20261205.zip"
rm -f "$ZIP_PATH"
(
    cd "$STAGING_TMP_DIR"
    zip -r -q "$ZIP_PATH" .
)
touch -d "2025-02-05 02:05:00" "$ZIP_PATH"
rm -rf "$STAGING_TMP_DIR"

# #13 Active: public building code reference
make_backdated_file \
    "${USER_HOME}/Downloads/IBC_2024_Code_Summary.pdf" \
    "2025-02-11 09:33:51"

# #14 Active: personal household budget
make_backdated_file \
    "${USER_HOME}/Documents/Personal/Home_Budget_2026.ods" \
    "2025-02-10 19:14:08"

# #15 Will be deleted later: temporary file artifact
make_backdated_file \
    "/tmp/wipe_test_temp.dat" \
    "2025-02-13 21:40:00"

# 4. Fix ownership for arivera's files and directories
chown -R "${TARGET_USER}:${TARGET_GROUP}" "$USER_HOME"
chown "${TARGET_USER}:${TARGET_GROUP}" "/mnt/usb_backup/meridian_bundle.tar.gz"

echo "All 15 artifacts created with February 2025 timestamps (no files deleted yet)."

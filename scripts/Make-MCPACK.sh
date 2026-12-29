#!/usr/bin/env bash
[ -n "${BASH_VERSION}" ] && set +H
cd "$(dirname "${0}")" || exit

# Variables.
VARIABLES_FILE_NAME="Variables.conf"
VARIABLES_FILE="../configs/${VARIABLES_FILE_NAME}"

# Configs.
if [ -f "${VARIABLES_FILE}" ]; then
	while IFS='=' read -r key value || [[ -n "${key}" ]]; do
		[[ "${key}" =~ ^(mcpack|Make_MCPACK|UUIDs_Generator|Sync_Fork)_Version$ ]] || continue
		printf -v "${key}" '%s' "${value%$'\r'}"
	done < "${VARIABLES_FILE}"
else
	echo "[WARNING]: File not found at '${VARIABLES_FILE}'!" && echo -e "Check if there is that file or download it from the repository!\n"
fi

echo -e "Make-MCPACK v${Make_MCPACK_Version}\n"
echo "Available folders:"

folders=()
for d in ../*/; do
	name="$(basename "${d}")"
	case "${name,,}" in mcpack|example|scripts|configs) continue ;; esac
	folders+=("${name}")
	echo "[${#folders[@]}] ${name}"
done

if [ ${#folders[@]} -eq 0 ]; then
	echo -e "No pack folders found to compress!\n"
	read -r -s -p "Press [Enter] to continue..."; exit 1
fi

echo
read -r -p "Enter the number of the folder to pack: " Choice
[[ "${Choice}" =~ ^[0-9]+$ ]] && Choice=$((10#${Choice}))
if ! [[ "${Choice}" =~ ^[0-9]+$ ]] || [ "${Choice}" -lt 1 ] || [ "${Choice}" -gt ${#folders[@]} ]; then
	echo -e "\nInvalid selection! Please run the script again."
	read -r -s -p "Press [Enter] to continue..."; exit 1
fi
TargetName="${folders[$((Choice-1))]}"
Target="../${TargetName}"

if [ ! -f "${Target}/manifest.json" ]; then
	echo -e "\nError: \"manifest.json\" not found inside \"${TargetName}\"!"
	exit 1
fi
echo -e "\nReading \"manifest.json...\""

# Extract 'Name' and 'Version' from "manifest.json."
read -r PackName PackVersion < <(python3 - "${Target}/manifest.json" <<'PY'
import json, re, sys
h = json.load(open(sys.argv[1], encoding="utf-8-sig"))["header"]
def clean(s):
    return re.sub(r'[\x00-\x1f\x7f-\x9f\s\\/:*?"<>|]', "_", s).lstrip(".")
print(clean(h["name"]), clean(".".join(map(str, h["version"]))))
PY
)

PackVersion="${PackVersion%$'\r'}"

if [ -z "${PackName}" ] || [ -z "${PackVersion}" ]; then
	echo "Error: could not read 'name'/'version' from \"manifest.json\"!"
	exit 1
fi

mkdir -p ../mcpack
FinalName="${PackName}_${PackVersion}.mcpack"
OutputFile="$(cd ../mcpack && pwd)/${FinalName}"

echo -e "\nPacking \"${TargetName}\" into \"mcpack/${FinalName}\"..."
rm -f "${OutputFile}"

# Zip the folder.
if ! python3 - "${Target}" "${OutputFile}" <<'PY'
import os, sys, zipfile
src, out = sys.argv[1], sys.argv[2]
tmp = out + ".tmp"
try:
    with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED, strict_timestamps=False) as z:
        for root, dirs, files in os.walk(src):
            dirs[:] = [d for d in dirs if d not in (".git", "__MACOSX")]
            for f in files:
                if f in (".DS_Store", "Thumbs.db", "desktop.ini"):
                    continue
                p = os.path.join(root, f)
                if os.path.islink(p):
                    print("Skipping symlink:", repr(p), file=sys.stderr)
                    continue
    os.replace(tmp, out)
finally:
    if os.path.exists(tmp):
        os.remove(tmp)
PY
then
	echo -e "\nError: Failed to create the package."
	read -r -s -p "Press [Enter] to continue..."; exit 1
fi

echo -e "\nSuccess! Created: \"mcpack/${FinalName}\""

# End.
echo -e "\nDone!"
read -r -s -p "Press [Enter] to continue..."; exit 0

#!/usr/bin/env bash
[ -n "${BASH_VERSION}" ] && set +H
cd "$(dirname "${0}")" || exit

# Variables.
VARIABLES_FILE_NAME="Variables.conf"
VARIABLES_FILE="../configs/${VARIABLES_FILE_NAME}"

# Configs.
if [ -f "${VARIABLES_FILE}" ]; then
	while IFS='=' read -r key value; do
		[[ "${key}" =~ ^#.* ]] || [[ -z "${key}" ]] && continue
		clean_value="${value%$'\r'}"
		export "${key}=${clean_value}"
	done < "${VARIABLES_FILE}"
else
	echo "[WARNING]: File not found at '${VARIABLES_FILE}'!" && echo -e "Check if there is that file or download it from the repository!\n"
fi

echo -e "Make-MCPACK ${Make_MCPACK_Version}\n"
echo "Available folders:"

folders=()
for d in ../*/; do
	name="$(basename "${d}")"
	case "${name,,}" in mcpack|example|scripts|configs) continue ;; esac
	folders+=("${name}")
	echo "[${#folders[@]}] ${name}"
done

if [ ${#folders[@]} -eq 0 ]; then
	echo "No pack folders found to compress!"
	exit 1
fi

echo
read -r -p "Enter the number of the folder to pack: " Choice
if ! [[ "${Choice}" =~ ^[0-9]+$ ]] || [ "${Choice}" -lt 1 ] || [ "${Choice}" -gt ${#folders[@]} ]; then
	echo -e "\nInvalid selection! Please run the script again."
	exit 1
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
import json, sys
h = json.load(open(sys.argv[1], encoding="utf-8-sig"))["header"]
print(h["name"].replace(" ", "_"), ".".join(map(str, h["version"])))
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
python3 - "${Target}" "${OutputFile}" <<'PY'
import os, sys, zipfile
src, out = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for root, _, files in os.walk(src):
        for f in files:
            p = os.path.join(root, f)
            z.write(p, os.path.relpath(p, src).replace(os.sep, "/"))
PY

if [ -f "${OutputFile}" ]; then
	echo -e "\nSuccess! Created: \"mcpack/${FinalName}\""
else
	echo -e "\nError: Failed to create the package."
	exit 1
fi

# End.
echo -e "\nDone!"
read -r -s -p "Press [Enter] to continue..." && exit 0

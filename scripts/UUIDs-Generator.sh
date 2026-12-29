#!/usr/bin/env bash
[ -n "${BASH_VERSION}" ] && set +H
cd "$(dirname "${0}")" || exit

# Variables.
VARIABLES_FILE_NAME="Variables.conf"
VARIABLES_FILE="../configs/${VARIABLES_FILE_NAME}"
TARGET_FILE_NAME="UUIDs-Generated.md"
TARGET_FILE="../configs/${TARGET_FILE_NAME}"

# Configs.
if [ -f "${VARIABLES_FILE}" ]; then
	while IFS='=' read -r key value || [[ -n "${key}" ]]; do
		value="${value%$'\r'}"
		case "${key}" in
			mcpack_Version|Make_MCPACK_Version|UUIDs_Generator_Version|Sync_Fork_Version) ;;
			*) continue ;;
		esac
		[[ "${value}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || continue
		printf -v "${key}" '%s' "${value}"
	done < "${VARIABLES_FILE}"
else
	echo "[WARNING]: File not found at '${VARIABLES_FILE}'!" && echo -e "Check if there is that file or download it from the repository!\n"
fi

echo -e "UUIDs-Generator v${UUIDs_Generator_Version}\n"

# Confirmation.
read -r -p "Run this script? (y/N) " Confirmation
case "${Confirmation}" in
	[Yy]) ;;
	*)
		echo -e "\nOperation cancelled by user.\n"
		read -r -s -p "Press [Enter] to continue..."
		exit 0
		;;
esac
echo

mkdir -p "../configs"

# Generate a lowercase UUID.
new_uuid() {
	if command -v uuidgen >/dev/null 2>&1; then
		uuidgen | tr '[:upper:]' '[:lower:]'
	elif [ -r /proc/sys/kernel/random/uuid ]; then
		cat /proc/sys/kernel/random/uuid
	elif command -v python3 >/dev/null 2>&1; then
		python3 -c 'import uuid; print(uuid.uuid4())'
	else
		echo "Error: no UUID generator found ('uuidgen', '/proc', or 'python3')." >&2
		return 1
	fi
}

# Generate UUIDs and save in file (LF line endings, no BOM).
echo "Generating UUIDs. Please wait..."
HeaderUUID="$(new_uuid)" || exit 1
ModulesUUID="$(new_uuid)" || exit 1

{
	echo "## $(date '+%Y-%m-%d %H:%M:%S')"
	echo
	echo "Header UUID:"
	echo "${HeaderUUID}"
	echo
	echo "Modules UUID:"
	echo "${ModulesUUID}"
	echo
} >> "${TARGET_FILE}" || { echo "Error: could not write '${TARGET_FILE}'." >&2; exit 1; }

# End.
echo -e "\nUUIDs saved in the parent directory in '${TARGET_FILE}'"
echo -e "\nDone!"
read -r -s -p "Press [Enter] to continue..."; exit 0

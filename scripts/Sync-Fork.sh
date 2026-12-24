#!/usr/bin/env bash
[ -n "${BASH_VERSION}" ] && set +H
cd "$(dirname "${0}")" || exit

# Variables.
VARIABLES_FILE_NAME="Variables.conf"
VARIABLES_FILE="../configs/${VARIABLES_FILE_NAME}"

# Configs.
if [ -f "${VARIABLES_FILE}" ]; then
	while IFS='=' read -r key value || [[ -n "${key}" ]]; do
		[[ "${key}" =~ ^#.* ]] || [[ -z "${key}" ]] && continue
		clean_value="${value%$'\r'}"
		export "${key}=${clean_value}"
	done < "${VARIABLES_FILE}"
else
	echo "Warning: File not found at '${VARIABLES_FILE}'!" && echo -e "Check if there is that file or download it from the repository!\n"
fi

echo -e "Sync-Fork v${Sync_Fork_Version}\n"

# Confirmation.
while true; do
	read -r -e -p "Run this script? (Y/N) " confirmation || { echo; exit 1; }
	case "${confirmation}" in
		[Yy]* ) echo; break ;;
		[Nn]* ) echo -e "\nOperation cancelled by user.\n"; read -r -s -p "Press [Enter] to continue..."; exit 0 ;;
		* ) echo -e "Please answer Y or n.\n" ;;
	esac
done

sync_fork() {
	local root
	root=$(git rev-parse --show-toplevel) && cd "${root}" || return 1

	if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
		echo "Error: uncommitted changes. Commit or stash them first."
		return 1
	fi

	CURRENT_BRANCH=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD)
	echo "Current branch detected: ${CURRENT_BRANCH}"

	echo -e "\nFetching latest updates from all remotes..."
	git fetch --all || return 1
	git rev-parse -q --verify upstream/main >/dev/null || { echo "Error: 'upstream/main' not found."; return 1; }

	echo -e "\nUpdating local 'main' from origin/main..."
	if git show-ref -q --verify refs/heads/main; then
		git checkout main || return 1
	else
		git checkout -b main --track origin/main || return 1
	fi
	git merge --ff-only origin/main || return 1

	merge_flags=()
	if [ -n "$(git config --get user.signingkey)" ]; then
		merge_flags+=("--signoff" "-S")
	fi

	echo -e "\nMerging upstream changes (upstream wins conflicting lines)..."
	if ! git -c merge.ours.driver=true merge upstream/main -X theirs --allow-unrelated-histories --no-edit "${merge_flags[@]}"; then
		git merge --abort 2>/dev/null
		echo "Error: merge failed. Run 'git merge upstream/main' and resolve it by hand."
		return 1
	fi

	echo -e "\nPushing updated main branch to the fork (origin)..."
	git push origin main
}

CURRENT_BRANCH=""
sync_fork
status=$?

if [ -n "${CURRENT_BRANCH}" ]; then
	echo -e "\nReturning back to the original branch: ${CURRENT_BRANCH}..."
	git checkout "${CURRENT_BRANCH}" || status=1
fi

if [ "${status}" -eq 0 ]; then
	echo -e "\nSuccess! Fork synced!\n"
else
	echo -e "\nSync failed. See the messages above.\n"
fi
read -r -s -p "Press [Enter] to continue..."
exit "${status}"

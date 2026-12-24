#!/usr/bin/env bash
# Check that every path changed by a pull request has an approving review from
# an owner of that path in .github/CODEOWNERS, and that the approver is not the
# pull request author.
#
# Intended to run in CI from a checkout of the base branch, with:
#   GH_TOKEN   - token for repository API calls (GITHUB_TOKEN is enough)
#   ORG_TOKEN  - token with read:org for organization team membership calls
#   REPO_SLUG  - owner/repo
#   ORG_LOGIN  - organization login (defaults to the owner in REPO_SLUG)
#   PR_NUMBER  - pull request number
#   PR_AUTHOR  - pull request author login (looked up if unset)
set -uo pipefail

: "${GH_TOKEN:?GH_TOKEN must be set}"
: "${ORG_TOKEN:?ORG_TOKEN must be set (repository secret with read:org)}"
: "${REPO_SLUG:?REPO_SLUG must be set}"
: "${PR_NUMBER:?PR_NUMBER must be set}"
ORG_LOGIN="${ORG_LOGIN:-${REPO_SLUG%%/*}}"
CODEOWNERS_PATH="${CODEOWNERS_PATH:-.github/CODEOWNERS}"

if [ ! -f "$CODEOWNERS_PATH" ]; then
  echo "::error::CODEOWNERS not found at $CODEOWNERS_PATH"
  exit 2
fi

if [ -z "${PR_AUTHOR:-}" ]; then
  PR_AUTHOR="$(GH_TOKEN="$GH_TOKEN" gh api "repos/${REPO_SLUG}/pulls/${PR_NUMBER}" --jq .user.login 2>/dev/null)"
  if [ -z "$PR_AUTHOR" ]; then
    echo "::error::Could not read author of pull request #${PR_NUMBER} from the repository API"
    exit 2
  fi
fi

# Parse CODEOWNERS into parallel arrays. Lines are "pattern owner [owner...]".
patterns=()
owners=()
while IFS= read -r raw || [ -n "$raw" ]; do
  line="${raw%%#*}"
  line="$(printf '%s' "$line" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  [ -z "$line" ] && continue
  read -r pat rest <<< "$line"
  [ -n "${pat:-}" ] || continue
  patterns+=("$pat")
  owners+=("${rest:-}")
done < "$CODEOWNERS_PATH"

pattern_matches() {
  local pat="$1" path="$2"
  pat="${pat#/}"
  if [ "$pat" = "*" ] || [ "$pat" = "**" ]; then
    return 0
  fi
  case "$pat" in
    */) [[ "$path" == "${pat}"* ]] ;;
    *) [[ "$path" == $pat ]] ;;
  esac
}

# Changed files in the pull request.
ERR_FILE="$(mktemp)"
trap 'rm -f "$ERR_FILE"' EXIT
if ! changed_files_raw="$(GH_TOKEN="$GH_TOKEN" gh api --paginate \
  "repos/${REPO_SLUG}/pulls/${PR_NUMBER}/files?per_page=100" --jq '.[].filename' 2>"$ERR_FILE")"; then
  echo "::error::Could not list changed files for pull request #${PR_NUMBER}: $(cat "$ERR_FILE")"
  exit 2
fi
changed_files="$(printf '%s\n' "$changed_files_raw" | tr -d '\r' | sed '/^$/d')"

# Resolve the owning owner(s) for each changed file. Last matching pattern wins.
required=""
while IFS= read -r file; do
  [ -z "$file" ] && continue
  owner_line=""
  for i in "${!patterns[@]}"; do
    if pattern_matches "${patterns[$i]}" "$file"; then
      owner_line="${owners[$i]}"
    fi
  done
  [ -z "$owner_line" ] && continue
  for owner in $owner_line; do
    case "$owner" in
      @*) required+="${owner#@}"$'\n' ;;
    esac
  done
done <<< "$changed_files"
required="$(printf '%s' "$required" | sed '/^$/d' | sort -u)"

if [ -z "$required" ]; then
  echo "No CODEOWNERS match for the changed paths of pull request #${PR_NUMBER}."
  exit 0
fi

# Approving reviews: the latest review state per user must be APPROVED.
if ! reviews_raw="$(GH_TOKEN="$GH_TOKEN" gh api --paginate \
  "repos/${REPO_SLUG}/pulls/${PR_NUMBER}/reviews?per_page=100" 2>"$ERR_FILE")"; then
  echo "::error::Could not list reviews for pull request #${PR_NUMBER}: $(cat "$ERR_FILE")"
  exit 2
fi
approvers="$(printf '%s' "$reviews_raw" \
  | jq -sr 'add // [] | map(select(.user.login != null)) | group_by(.user.login) | map(last) | .[] | select(.state == "APPROVED") | .user.login' \
  | tr -d '\r' | sed '/^$/d')"
valid_approvers="$(printf '%s\n' "$approvers" | grep -vxF -- "$PR_AUTHOR" || true)"

missing=""
while IFS= read -r owner; do
  [ -z "$owner" ] && continue
  satisfied=0
  case "$owner" in
    */*)
      org="${owner%%/*}"
      team="${owner#*/}"
      members_raw="$(GH_TOKEN="$ORG_TOKEN" gh api --paginate \
        "orgs/${org}/teams/${team}/members?per_page=100" --jq '.[].login' 2>"$ERR_FILE")"
      rc=$?
      if [ "$rc" -ne 0 ]; then
        echo "::error::Could not read members of team ${org}/${team} with ORG_TOKEN: $(cat "$ERR_FILE")"
        exit 2
      fi
      members="$(printf '%s\n' "$members_raw" | tr -d '\r' | sed '/^$/d')"
      while IFS= read -r approver; do
        [ -z "$approver" ] && continue
        if printf '%s\n' "$members" | grep -qxF -- "$approver"; then
          satisfied=1
          break
        fi
      done <<< "$valid_approvers"
      ;;
    *)
      if printf '%s\n' "$valid_approvers" | grep -qxF -- "$owner"; then
        satisfied=1
      fi
      ;;
  esac
  if [ "$satisfied" -ne 1 ]; then
    missing+="${owner}"$'\n'
  fi
done <<< "$required"

if [ -n "$(printf '%s' "$missing" | sed '/^$/d')" ]; then
  echo "::error::codeowner-approval failed for pull request #${PR_NUMBER} by ${PR_AUTHOR}"
  echo "No approving review (from someone other than the author) by the owner of the changed paths:"
  printf '  - %s\n' $missing
  exit 1
fi

echo "Code owner approval satisfied for pull request #${PR_NUMBER}."
exit 0

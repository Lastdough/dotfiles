#!/usr/bin/env bash
# Check that the live config files on this machine match the copies in this repo.
# Works on any Linux distro, Termux and Git Bash. The Windows version is sync-check.ps1.
#
#   ./sync-check.sh               check this machine
#   ./sync-check.sh -d            ...and show a diff for each file that differs
#   ./sync-check.sh -u            ...and write the result into SYNC.md
#   ./sync-check.sh -p pve        use a profile instead of auto-detecting it
#
# The repo ↔ live mapping is in sync.tsv. Exit code: 0 = all in sync, 1 = something differs.

set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST="$REPO/sync.tsv"
STATUS_FILE="$REPO/SYNC.md"
PROFILES="fedora pve 204 termux windows"

profile="${DOTFILES_PROFILE:-}"
show_diff=0
update=0

usage() { sed -n '2,10s/^# \{0,1\}//p' "$0"; exit "${1:-0}"; }

while [ $# -gt 0 ]; do
    case "$1" in
        -p|--profile) profile="${2:-}"; shift ;;
        -d|--diff)    show_diff=1 ;;
        -u|--update)  update=1 ;;
        -h|--help)    usage 0 ;;
        *) echo "unknown option: $1" >&2; usage 2 ;;
    esac
    shift
done

# --- which machine is this? -------------------------------------------------
detect_profile() {
    if [ -n "${TERMUX_VERSION:-}" ] || [ -d /data/data/com.termux ]; then echo termux; return; fi
    if [ "${OS:-}" = "Windows_NT" ]; then echo windows; return; fi
    if [ -d /etc/pve ]; then echo pve; return; fi
    local id=""
    [ -r /etc/os-release ] && id="$(. /etc/os-release && echo "${ID:-}")"
    if [ "$id" = fedora ]; then echo fedora; return; fi
    case "$(hostname 2>/dev/null || cat /etc/hostname 2>/dev/null)" in
        *204*) echo 204; return ;;
    esac
    echo ""
}

[ -z "$profile" ] && profile="$(detect_profile)"
if [ -z "$profile" ]; then
    echo "Can't tell which machine this is. Run with -p <profile> or set DOTFILES_PROFILE." >&2
    echo "Profiles: $PROFILES" >&2
    exit 2
fi
case " $PROFILES " in *" $profile "*) ;; *)
    echo "Unknown profile '$profile'. Profiles: $PROFILES" >&2; exit 2 ;;
esac

# --- helpers ----------------------------------------------------------------
if [ -t 1 ]; then G=$'\e[32m'; Y=$'\e[33m'; R=$'\e[31m'; D=$'\e[2m'; N=$'\e[0m'; else G= Y= R= D= N=; fi

expand_path() {
    local p="$1" docs localapp roaming
    docs="${USERPROFILE:-$HOME}/Documents"
    localapp="${LOCALAPPDATA:-$HOME/AppData/Local}"
    roaming="${APPDATA:-$HOME/.config}"
    if command -v cygpath >/dev/null 2>&1; then
        docs="$(cygpath -u "$docs")"; localapp="$(cygpath -u "$localapp")"
        roaming="$(cygpath -u "$roaming")"
    fi
    p="${p/#\~/$HOME}"
    p="${p//\{DOCUMENTS\}/$docs}"
    p="${p//\{LOCALAPPDATA\}/$localapp}"
    p="${p//\{APPDATA\}/$roaming}"
    printf '%s' "$p"
}

# Compare ignoring CRLF vs LF and a UTF-8 BOM: Git may check files out with
# different line endings than the live copy, and that doesn't change the config.
normalized() { sed -e '1s/^\xEF\xBB\xBF//' -e 's/\r$//' "$1"; }
same_content() { cmp -s <(normalized "$1") <(normalized "$2"); }

mtime() { stat -c %Y "$1" 2>/dev/null || date -r "$1" +%s 2>/dev/null || echo 0; }

ok=0; bad=0
rows=()   # "status<TAB>repo<TAB>live" for SYNC.md

check_file() {   # repo-relative path, absolute repo path, live path
    local rel="$1" r="$2" l="$3" status note=""
    if [ ! -e "$r" ] && [ ! -e "$l" ]; then return; fi
    if [ ! -e "$l" ]; then
        status="missing live"; note="not installed on this machine"
    elif [ ! -e "$r" ]; then
        status="missing repo"; note="live file isn't in the repo yet"
    elif same_content "$r" "$l"; then
        status="ok"
    else
        status="differs"
        if [ "$(mtime "$l")" -gt "$(mtime "$r")" ]; then note="live is newer"; else note="repo is newer"; fi
    fi

    local shown_live="${l/#$HOME/\~}"
    case "$status" in
        ok) ok=$((ok + 1)); printf '  %sok%s           %s\n' "$G" "$N" "$rel" ;;
        differs) bad=$((bad + 1)); printf '  %sdiffers%s      %s  %s(%s)%s\n' "$Y" "$N" "$rel" "$D" "$note" "$N" ;;
        *) bad=$((bad + 1)); printf '  %s%-12s%s %s  %s(%s)%s\n' "$R" "$status" "$N" "$rel" "$D" "$note" "$N" ;;
    esac
    [ "$status" = ok ] || [ -z "$note" ] || status="$status ($note)"
    rows+=("$status"$'\t'"$rel"$'\t'"$shown_live")

    if [ "$show_diff" = 1 ] && [ -e "$r" ] && [ -e "$l" ] && [ "${status%% *}" = differs ]; then
        git --no-pager diff --no-index --color=auto -- "$r" "$l" | sed 's/^/      /'
    fi
}

# --- main -------------------------------------------------------------------
echo "Profile: $profile    Repo: $REPO"
echo "${D}(left = repo, right = live)${N}"

while IFS=$'\t' read -r profiles rel live || [ -n "${profiles:-}" ]; do
    profiles="${profiles%$'\r'}"; rel="${rel%$'\r'}"; live="${live%$'\r'}"
    case "$profiles" in ''|'#'*) continue ;; esac
    case ",$profiles," in *",$profile,"*) ;; *) continue ;; esac

    live_abs="$(expand_path "$live")"
    if [ "${rel%/}" != "$rel" ]; then
        # Folder: check every file found on either side.
        while IFS= read -r f; do
            check_file "$rel$f" "$REPO/$rel$f" "$live_abs$f"
        done < <( { [ -d "$REPO/$rel" ] && (cd "$REPO/$rel" && find . -type f | sed 's|^\./||')
                    [ -d "$live_abs" ] && (cd "$live_abs" && find . -type f | sed 's|^\./||'); } | sort -u)
    else
        check_file "$rel" "$REPO/$rel" "$live_abs"
    fi
done < "$MANIFEST"

echo
if [ "$bad" -eq 0 ]; then
    echo "${G}All $ok files in sync.${N}"
else
    echo "${Y}$bad of $((ok + bad)) files out of sync.${N} Run with -d to see the diffs."
fi

# --- write this machine's section in SYNC.md --------------------------------
if [ "$update" = 1 ]; then
    start="<!-- sync:$profile:start -->"; end="<!-- sync:$profile:end -->"
    section="$(mktemp)"
    {
        echo "$start"
        echo "### $profile"
        echo
        echo "Checked $(date '+%Y-%m-%d %H:%M') on \`$(hostname 2>/dev/null || echo "$profile")\`: $ok in sync, $bad out of sync."
        echo
        echo "| Status | Repo | Live |"
        echo "| --- | --- | --- |"
        for row in "${rows[@]}"; do
            IFS=$'\t' read -r s r l <<<"$row"
            case "$s" in ok) s="✅ in sync" ;; differs*) s="⚠️ $s" ;; *) s="❌ $s" ;; esac
            echo "| $s | \`$r\` | \`$l\` |"
        done
        echo "$end"
    } > "$section"

    if grep -qF "$start" "$STATUS_FILE" 2>/dev/null; then
        awk -v s="$start" -v e="$end" -v f="$section" '
            $0 == s { while ((getline line < f) > 0) print line; skip = 1; next }
            $0 == e { skip = 0; next }
            !skip' "$STATUS_FILE" > "$STATUS_FILE.tmp" && mv "$STATUS_FILE.tmp" "$STATUS_FILE"
    else
        { echo; cat "$section"; } >> "$STATUS_FILE"
    fi
    rm -f "$section"
    echo "Updated $(basename "$STATUS_FILE") (section: $profile)."
fi

[ "$bad" -eq 0 ]

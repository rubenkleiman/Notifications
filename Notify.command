
#!/bin/bash
#
# Double-click this file to start notify_edit.py in a Terminal window.
#
# notify_edit.py is looked for in the folders listed in SEARCH_DIRS below, in
# order. The first folder that contains it is used.
#
# First time only:
#   chmod +x start_notify_edit.command
#   xattr -d com.apple.quarantine start_notify_edit.command   (only if macOS blocks it)

SCRIPT="notify_edit.py"
ARGS=()          # extra options for the script, e.g. ARGS=(--debug)

HERE="$(cd "$(dirname "$0")" && pwd)"      # the folder that contains this launcher

# Folders to search, in order. Keep the quotes; "~" means your home folder.
# Remove the "$HERE" line if the launcher's own folder should not be searched.
SEARCH_DIRS=(
    "~/Documents/dev/programs/Notifications"
    "$HERE"
)

printf '\033]0;notify_edit\007'          # Terminal window title


pause() {
    echo
    read -n 1 -s -r -p "Press any key to close this window..."
    echo
}

FOUND=""
for dir in "${SEARCH_DIRS[@]}"; do
    case "$dir" in
        "~")   dir="$HOME" ;;
        "~/"*) dir="$HOME/${dir#\~/}" ;;
    esac
    if [ -f "$dir/$SCRIPT" ]; then
        FOUND="$dir"
        break
    fi
done

if [ -z "$FOUND" ]; then
    echo "Cannot find $SCRIPT. Folders searched:"
    for dir in "${SEARCH_DIRS[@]}"; do
        echo "  $dir"
    done
    echo
    echo "Edit SEARCH_DIRS at the top of this file to add the folder that contains it."
    pause
    exit 1
fi

cd "$FOUND" || { echo "Cannot open the folder $FOUND"; pause; exit 1; }

PYTHON="$(command -v python3)"
if [ -z "$PYTHON" ]; then
    echo "python3 was not found. Install it, or run: xcode-select --install"
    pause
    exit 1
fi

if pgrep -f "[p]ython.*notify_edit.py" > /dev/null; then
    echo "notify_edit.py is already running."
    echo "A second copy would edit every notification twice."
    echo "Stop the other one first (Ctrl+C in its window), then double-click this file again."
    pause
    exit 1
fi

echo "Starting $SCRIPT from $FOUND"
echo "Using $PYTHON. Press Ctrl+C to stop."
echo

"$PYTHON" "$SCRIPT" "${ARGS[@]}" "$@"
status=$?

echo
echo "$SCRIPT stopped (exit code $status)."
pause
#!/bin/bash

# macos-eject-external-drives
# Safely unmounts all external physical disks on macOS
# Intended to be called from Automator or the command line

DISKUTIL="/usr/sbin/diskutil"
OSASCRIPT="/usr/bin/osascript"
LOGFILE="$HOME/Library/Logs/eject-external-drives.log"

echo "===============================" >> "$LOGFILE"
echo "$(date) - Script started (triggered by: ${1:-unknown})" >> "$LOGFILE"
echo "Working directory: $(pwd)" >> "$LOGFILE"

# Detect all external physical disks
EXTERNAL_DISKS=$($DISKUTIL list external | awk '/^\/dev\/disk/ {print $1}')

if [ -z "$EXTERNAL_DISKS" ]; then
    echo "No external disks detected." >> "$LOGFILE"
    "$OSASCRIPT" -e 'display notification "No external drives found." with title "Eject External Drives"'
    echo "$(date) - Script finished" >> "$LOGFILE"
    exit 0
fi

for DISK in $EXTERNAL_DISKS; do
    echo "Found external disk: $DISK" >> "$LOGFILE"

    if $DISKUTIL unmountDisk "$DISK" >/dev/null 2>&1; then
        echo "Successfully unmounted: $DISK" >> "$LOGFILE"
    else
        echo "Normal unmount failed for: $DISK" >> "$LOGFILE"

        if $DISKUTIL unmountDisk force "$DISK" >/dev/null 2>&1; then
            echo "Force-unmounted: $DISK" >> "$LOGFILE"
        else
            echo "Failed to unmount: $DISK" >> "$LOGFILE"
        fi
    fi
done

"$OSASCRIPT" -e 'display notification "External drives ejected." with title "Eject External Drives"'

echo "$(date) - Script finished" >> "$LOGFILE"
echo "===============================" >> "$LOGFILE"

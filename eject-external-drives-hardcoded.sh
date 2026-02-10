#!/bin/bash

DISKUTIL="/usr/sbin/diskutil"
OSASCRIPT="/usr/bin/osascript"
PHYSICAL_DISK="/dev/disk2"

LOG="Script started\n\n"
NOTIFICATION_TITLE="Eject External Drives"
NOTIFICATION_MESSAGE=""

# Check if the disk exists
if $DISKUTIL info "$PHYSICAL_DISK" >/dev/null 2>&1; then
    LOG+="Found physical disk: $PHYSICAL_DISK\n"

    # Attempt safe unmount first
    if $DISKUTIL unmountDisk "$PHYSICAL_DISK" >/dev/null 2>&1; then
        LOG+="Unmounted disk: $PHYSICAL_DISK\n"
        NOTIFICATION_MESSAGE="External drive unmounted successfully."
    else
        LOG+="Normal unmount failed for $PHYSICAL_DISK, trying force-unmount...\n"
        if $DISKUTIL unmountDisk force "$PHYSICAL_DISK" >/dev/null 2>&1; then
            LOG+="Force-unmounted disk: $PHYSICAL_DISK\n"
            NOTIFICATION_MESSAGE="External drive force-unmounted successfully."
        else
            LOG+="Failed to unmount disk: $PHYSICAL_DISK\n"
            NOTIFICATION_MESSAGE="Failed to unmount external drive."
        fi
    fi
else
    LOG+="Physical disk $PHYSICAL_DISK not found\n"
    NOTIFICATION_MESSAGE="External drive not found."
fi

LOG+="\nScript finished"

# Display desktop notification
"$OSASCRIPT" -e "display notification \"$NOTIFICATION_MESSAGE\" with title \"$NOTIFICATION_TITLE\""

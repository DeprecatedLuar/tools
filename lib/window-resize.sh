#!/bin/bash
# Library for relative window operations using xdotool
# Usage: source this file and call resize_window or move_window
# Directions: h/left, j/down, k/up, l/right

resize_window() {
    local direction="$1"
    local step="${2:-50}"

    # Get current window geometry
    local wid=$(xdotool getactivewindow)
    eval $(xdotool getactivewindow getwindowgeometry --shell)

    # Calculate new dimensions
    local new_width=$WIDTH
    local new_height=$HEIGHT

    case "$direction" in
        h) new_width=$((WIDTH - step)) ;;
        l) new_width=$((WIDTH + step)) ;;
        j) new_height=$((HEIGHT - step)) ;;
        k) new_height=$((HEIGHT + step)) ;;
        *) echo "Invalid direction: $direction (use h/j/k/l)" >&2; return 1 ;;
    esac

    # Ensure minimum size
    [[ $new_width -lt 100 ]] && new_width=100
    [[ $new_height -lt 100 ]] && new_height=100

    # Apply new size
    xdotool windowsize "$wid" "$new_width" "$new_height"
}

move_window() {
    local direction="$1"
    local step="${2:-50}"

    # Calculate relative movement
    local x=0
    local y=0

    case "$direction" in
        h|left)  x=-$step ;;
        l|right) x=$step ;;
        j|down)  y=$step ;;
        k|up)    y=-$step ;;
        *) echo "Invalid direction: $direction (use h/j/k/l)" >&2; return 1 ;;
    esac

    # Get window ID and current position
    local wid=$(xdotool getactivewindow)
    eval $(xdotool getwindowgeometry --shell $wid)

    # Get window frame extents to account for decorations
    local frame_extents=$(xprop -id $WINDOW _NET_FRAME_EXTENTS 2>/dev/null | grep -o '[0-9]\+' | head -4)
    if [[ -n "$frame_extents" ]]; then
        local -a extents=($frame_extents)
        local frame_left=${extents[0]:-0}
        local frame_top=${extents[2]:-0}

        # Adjust for frame extents (subtract twice as per xdotool bug workaround)
        X=$((X - 2 * frame_left))
        Y=$((Y - 2 * frame_top))
    fi

    # Calculate new position with relative movement
    local new_x=$((X + x))
    local new_y=$((Y + y))

    # Move window
    xdotool windowmove $wid $new_x $new_y
}

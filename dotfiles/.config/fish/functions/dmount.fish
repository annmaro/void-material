function dmount --description "Select and mount an unmounted partition with fzf and udisksctl"
    set -l selection (lsblk -rpo "NAME,SIZE,TYPE,FSTYPE,LABEL,MOUNTPOINT" | \
        awk '$3=="part" && $4!="swap" && $6=="" {print $1, "(" $2, $4, ($5 ? $5 : "no-label") ")"}' | \
        fzf --header="Select partition to mount" --prompt="Mount > " --height=40% --reverse)

    if test -z "$selection"
        echo "No partition selected."
        return 0
    end

    set -l target_device (string split ' ' -- $selection)[1]
    echo "Mounting $target_device..."

    # Run udisksctl, capturing stdout and stderr
    set -l out (udisksctl mount -b "$target_device" 2>&1)
    set -l status_code $status

    echo $out

    if test $status_code -eq 0
        # Extract path and strip trailing dot added by udisksctl
        set -l mount_path (string replace -r '.* at (.*?)\.?$' '$1' -- $out)

        notify-send -u normal -i drive-harddisk "Drive Mounted" "$target_device\n→ $mount_path"

        if test -d "$mount_path"
            cd "$mount_path"
            if command -q rovr
                echo "Opening rovr in: $mount_path"
                rovr "$mount_path"
            end
        end
    else
        notify-send -u critical -i dialog-error "Mount Failed" "$out"
    end
end

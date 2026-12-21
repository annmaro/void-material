function dumount --description "Select and unmount a mounted partition with fzf and udisksctl"
    set -l selection (lsblk -rpo "NAME,SIZE,TYPE,MOUNTPOINT,LABEL" | \
        awk '$3=="part" && $4!="" && $4!="/" && $4!="/boot" {print $1, "(" $2, $4, ($5 ? $5 : "") ")"}' | \
        fzf --header="Select partition to unmount" --prompt="Unmount > " --height=40% --reverse)

    if test -z "$selection"
        echo "No partition selected."
        return 0
    end

    set -l target_device (string split ' ' -- $selection)[1]
    echo "Unmounting $target_device..."
    udisksctl unmount -b "$target_device"
end

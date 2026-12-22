function agesec --description "Decrypt, encrypt, or edit .age dotfiles secrets"
    set -l key_file ~/.config/age/keys.txt
    set -l target_dir ~/.config

    if not test -f $key_file
        echo "Error: Age key file not found at $key_file"
        return 1
    end

    switch "$argv[1]"
        case unlock decrypt d
            # Find all .age files in ~/.config (or a passed directory) and decrypt them
            set -l search_dir (test -n "$argv[2]"; and echo $argv[2]; or echo $target_dir)
            for f in (find $search_dir -name "*.age" 2>/dev/null)
                set -l out (string replace -r "\.age\$" "" $f)
                if age -d -i $key_file $f > $out
                    chmod 600 $out
                    echo "Unlocked: $out"
                else
                    echo "Failed: $f"
                end
            end

        case lock encrypt e
            # Encrypt a specific plaintext file into <file>.age
            if test -z "$argv[2]" -o not -f "$argv[2]"
                echo "Usage: agesec lock <path/to/plaintext-file>"
                return 1
            end
            set -l pub (age-keygen -y $key_file)
            set -l out "$argv[2].age"
            if test -L "$out"
                set out (realpath "$out")
            end
            age -r $pub -o "$out" "$argv[2]"
            and echo "Encrypted: $out"

        case edit
            # Decrypt to a temp file in /dev/shm (RAM), open in Neovim, and re-encrypt
            if test -z "$argv[2]" -o not -f "$argv[2]"
                echo "Usage: agesec edit <path/to/file.age>"
                return 1
            end
            set -l target (realpath "$argv[2]")
            set -l tmp (mktemp /dev/shm/agesec.XXXXXX)
            if age -d -i $key_file "$target" > $tmp
                nvim $tmp
                set -l pub (age-keygen -y $key_file)
                age -r $pub -o "$target" $tmp
                and echo "Updated: $target"
            end
            rm -f $tmp

        case "*"
            echo "Usage:"
            echo "  agesec unlock [dir]   Decrypt all .age files (defaults to ~/.config)"
            echo "  agesec lock <file>    Encrypt <file> to <file>.age"
            echo "  agesec edit <file.age> Edit an encrypted file directly in Neovim (via RAM)"
    end
end

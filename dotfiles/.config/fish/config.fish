if status is-interactive
    # Keybindings
    bind \ca beginning-of-line
    bind \ce end-of-line

    # FZF & Fish colors (Gruvbox Material, matching nixri)
    set -gx FZF_DEFAULT_OPTS "--color=bg+:#504945,bg:#292828,spinner:#d8a657,hl:#ea6962 --color=fg:#ddc7a1,header:#7daea3,info:#d3869b,pointer:#d8a657"
    set -g fish_color_autosuggestion green
    set -g fish_color_param white
    set -g fish_color_option white
    set -g fish_color_valid_path white --underline

    # Abbreviations (adapted from nixri modules/home/dev/shells.nix)
    abbr -a cls clear
    abbr -a l 'eza -lh --icons=auto'
    abbr -a ls 'eza -1 --icons=auto'
    abbr -a ll 'eza -lha --icons=auto --sort=name --group-directories-first'
    abbr -a tree 'eza --icons=auto --tree'
    abbr -a cp 'cp -iv'
    abbr -a mv 'mv -iv'
    abbr -a rm 'rm -vI'
    abbr -a mkd 'mkdir -pv'
    abbr -a grep 'grep --color=always'
    abbr -a nf fastfetch
    abbr -a tp trash-put
    abbr -a tpr trash-restore
    abbr -a dots 'cd /home/annmaro/void-material'
    abbr -a projects 'cd /home/annmaro/Projects/'

    # MangoWC helpers
    abbr -a list-windows "mmsg get all-clients | jq '.clients[] | {\"id\": .id, \"app\": (.appid // \"Unknown\"), \"title\": .title}'"
    abbr -a list-monitors "mmsg get all-monitors | jq '.monitors[] | {\"name\": .name, \"active\": .active, \"layout\": .layout_symbol}'"
    abbr -a list-layers "mmsg get all-layers | jq '.layers[] | {\"name\": .name, \"layer\": .layer, \"monitor\": .monitor}'"
    
    # Void helpers 
    abbr -a update-apps 'sudo xbps-install -Su && uv tool upgrade --all && update-helium && flatpak update'
    abbr -a xs 'sudo xbps-install -S'
    abbr -a xql 'xbps-query -l | grep -i'
    abbr -a xq  'xbps-query'
    abbr -a xr  'sudo xbps-remove'

    # Optional integrations (matching nixri modules/home/dev/terminal.nix)
    if command -q starship
        starship init fish | source
    end

    if command -q zoxide
        zoxide init fish | source
    end
end


# Added by Antigravity CLI installer
set -gx PATH "/home/annmaro/.local/bin" $PATH

# Qt6 tools (qmllint)
set -gx PATH "/usr/lib/qt6/bin" $PATH

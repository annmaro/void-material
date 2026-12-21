function update-helium --description "Download and update Helium Browser AppImage"
    set -l dest "$HOME/.local/bin/helium"
    set -l repo "imputnet/helium-linux"
    set -l api_url "https://api.github.com/repos/$repo/releases/latest"

    echo "==> Checking latest release from $repo..."
    set -l dl_url (curl -fsSL "$api_url" \
        | grep -oE '"browser_download_url":\s*"[^"]*x86_64\.AppImage"' \
        | head -n1 \
        | cut -d'"' -f4)

    if test -z "$dl_url"
        echo "Error: Could not find an x86_64 AppImage in the latest release." >&2
        return 1
    end

    echo "==> Downloading: "(basename "$dl_url")
    set -l tmp (mktemp)

    if curl -fL --progress-bar "$dl_url" -o "$tmp"
        chmod +x "$tmp"
        mv -f "$tmp" "$dest"
        echo "==> Updated $dest successfully!"
    else
        rm -f "$tmp"
        echo "Error: Download failed." >&2
        return 1
    end
end

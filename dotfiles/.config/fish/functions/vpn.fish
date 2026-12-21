function vpn --description "Toggle or check Proton VPN (WireGuard)"
    set -l iface proton

    switch "$argv[1]"
        case up on
            sudo wg-quick up $iface
        case down off
            sudo wg-quick down $iface
        case status s
            sudo wg show $iface
        case ip
            curl -s https://ip.me
        case ""
            if ip link show $iface >/dev/null 2>&1
                sudo wg-quick down $iface
                echo "Proton VPN disconnected."
            else
                sudo wg-quick up $iface
                echo "Proton VPN connected."
            end
        case "*"
            echo "Usage: vpn [up|down|status|ip]"
    end
end

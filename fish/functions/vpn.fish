function vpn
    if ip link show proton >/dev/null 2>&1
        echo "Bringing Proton VPN down..."
        sudo wg-quick down proton
        if not ip link show proton >/dev/null 2>&1
            echo "Status: Disconnected (Direct network active)"
        else
            echo "Status: Error shutting down interface"
        end
    else
        echo "Bringing Proton VPN up..."
        sudo wg-quick up proton
        if ip link show proton >/dev/null 2>&1
            set -l country (curl -s --max-time 2 https://www.cloudflare.com/cdn-cgi/trace | string match -r 'loc=(.*)' | string split '=')[2]
            if test -n "$country"
                echo "Status: Connected (WireGuard active -> $country)"
            else
                echo "Status: Connected (WireGuard active)"
            end
        else
            echo "Status: Error establishing connection"
        end
    end
end

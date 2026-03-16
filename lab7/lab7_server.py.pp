import subprocess


def test_slapd():
    print("===TEST for slapd status===")
    result = subprocess.run(["systemctl", "status", "slapd.service"], capture_output = True, text = True)
    
    if "Active: active (running)" in result.stdout:
        print("PASSED slapd is running")
    else:
        print("FAILED slapd is NOT running")



def is_firewall_active():
    result = subprocess.run(['systemctl', 'is-active', 'nftables'], stdout=subprocess.PIPE, text=True)
    if result.stdout.strip() == "active":
        print("PASSED: firewall is active")
    else:
        print("FAILED: firewall is NOT active")


def is_firewall_enabled():
    result = subprocess.run(['systemctl', 'is-enabled', 'nftables'], stdout=subprocess.PIPE, text=True)

    if result.stdout.strip() == "enabled":
        print("PASSED: firewall is enabled")
    else:
        print("FAILED: firewall is NOT enabled")


def test_open_port():
    with open("/etc/nftables.conf", "r") as file:
        nftables_conf = file.read()

        if ("udp dport 389 accept") in nftables_conf:
            if ("tcp dport 389 accept") in nftables_conf:
                print("Firewall config is correct")
        else:
            print("Firewall config is NOT correct")

    


def main():
    test_slapd()
    is_firewall_active()
    is_firewall_active()
    test_open_port()


if __name__ == "__main__":
    main()

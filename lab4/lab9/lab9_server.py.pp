import subprocess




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




def test_slapd():
    print("===TEST for slapd status===")
    result = subprocess.run(["systemctl", "status", "slapd.service"], capture_output = True, text = True)
    
    if "Active: active (running)" in result.stdout:
        print("PASSED slapd is running")
    else:
        print("FAILED slapd is NOT running")



def test_port():

    with open("/etc/nftables.conf") as file:
        nftables_conf = file.read()

    if ("udp dport 2049 accept") in nftables_conf:
        if ("tcp dport 2049 accept") in nftables_conf:
            print("Firewall config is correct")
    else:
        print("Firewall config is NOT correct")




def check_export():

    print("=====EXPORT TEST=====")
    with open("/etc/exports", "r") as file:
        exports = file.read()
   
    if("/usr/local 10.0.0.3(rw,sync,no_subtree_check)") in exports:
        if("/home1 10.0.0.3(rw,sync,no_subtree_check,root_squash)") in exports:
            if("/home2 10.0.0.3(rw,sync,no_subtree_check,root_squash)") in exports:
                if("/usr/local 10.0.0.4(rw,sync,no_subtree_check)") in exports:
                    if("/home1 10.0.0.4(rw,sync,no_subtree_check,root_squash)") in exports:
                        if("/home2 10.0.0.4(rw,sync,no_subtree_check,root_squash)") in exports:
                            print("PASSED: Exports is correctly setup with correct rights")
    else:
        print("FAILED: Exports is NOT correctly setup")






def main():
    test_slapd()
    is_firewall_active()
    is_firewall_enabled()
    test_port()
    check_export()

    


if __name__ == "__main__":
    main()
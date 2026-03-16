import subprocess
import re


def test_ip_config(machine_name):
    result = subprocess.run(['ip', 'addr', 'show'], stdout=subprocess.PIPE, text=True, check=True)
    ip_output = result.stdout.strip()

    # Förväntade IPs för varje maskin
    expected_ips = {
        "gw": "10.0.0.1/24",
        "server": "10.0.0.2/24",
        "client-1": "10.0.0.3/24",
        "client-2": "10.0.0.4/24",
    }

    # Filtrera efter `inet` och rätt IP
    expected_ip = expected_ips.get(machine_name)
    match = re.search(rf"inet {re.escape(expected_ip)} brd", ip_output)


    if match:
        return True
    else:
        return False


def test_route_config(machine_name):
    result = subprocess.run(['ip', 'route', 'show'], stdout=subprocess.PIPE, text=True, check=True)
    route_output = result.stdout.strip()

    # Förväntade routar för varje maskin
    expected_routes = {
        "gw": "default via 10.0.2.2 dev ens3",
        "server": "default via 10.0.0.1 dev ens3",
        "client-1": "default via 10.0.0.1 dev ens3",
        "client-2": "default via 10.0.0.1 dev ens3",
    }

    expected_route = expected_routes.get(machine_name)

    # Kontrollera om förväntad route finns i utdata
    if expected_route in route_output:
        return True
    else:
        return False

def can_reach_router(target_ip):
    result = subprocess.run(['ping', '-c','1', target_ip], stdout=subprocess.PIPE, text=True)

    if result.returncode == 0:
        return True
    else:
        return False


def is_ip_forwarding_enabled():
    result = subprocess.run(['cat', '/proc/sys/net/ipv4/ip_forward'], stdout=subprocess.PIPE, text=True)

    if result.stdout.strip() == "1":
        return True
    else:
        return False


def is_masquerading_setup():
    result = subprocess.run(['nft', 'list', 'ruleset'], stdout=subprocess.PIPE, text=True)
    ruleset = result.stdout.strip()

    if 'oif "ens3" masquerade' in ruleset:
        return True
    else:
        return False


def general_firewall_test(machine_name):
    try:
        with open('/etc/nftables.conf', 'r') as file:
            content = file.read()

            if machine_name == "router":

                # Kontrollera om etablerade och relaterade anslutningar tillåts
                if 'ct state established, related accept' not in content:
                    print("Test failed: Established and related connections are not allowed")
                    return False
                
                if 'drop' not in content:
                    print("Test failed: drop policy is missing on router")
                    return False
            
            elif machine_name in ["server", "client1", "client2"]:

                # Kontrollera om etablerade och relaterade anslutningar tillåts
                if 'ct state established, related accept' not in content:
                    print("Test failed: Established and related connections are not allowed")
                    return False

                # Kontrollera om ICMP-trafik tillåts
                if 'ip protocol icmp accept' not in content:
                    print("Test failed: ICMP traffic is not allowed")
                    return False
                
                # Kontrollera om SSH-trafik tillåts
                if 'tcp dport 22 accept' not in content:
                    print("Test failed: SSH traffic is not allowed")
                    return False
                
                # Kontrollera om loopback-trafik tillåts
                if 'iif lo accept' not in content:
                    print("Test failed: Loopback traffic is not allowed")
                    return False

                if 'drop' not in content:
                    print("Test failed: drop policy is missing on router")
                    return False
            
        print("Test passed: Firewall configuration is correct")
        return True

    except FileNotFoundError:
        print("File not found")
        return False


def is_firewall_active():
    result = subprocess.run(['systemctl', 'is-active', 'nftables'], stdout=subprocess.PIPE, text=True)
    return result.stdout.strip() == "active"


def is_firewall_enabled():
    result = subprocess.run(['systemctl', 'is-enabled', 'nftables'], stdout=subprocess.PIPE, text=True)
    return result.stdout.strip() == "enabled"




def main():
    
    
    result = subprocess.run(['cat', '/etc/hostname'], stdout=subprocess.PIPE, text=True)

    machine_name = result.stdout.strip()

    print(f"Testar maskin: {machine_name}")


    if test_ip_config(machine_name):
        print("Test passed: ip configuration is correct")
    else:
        print("Test failed: ip configuration is not correct")


    if test_route_config(machine_name):
        print("Test passed: route configuration is correct")
    else:
        print("Test failed: route configuration is not correct")


    if machine_name == "router":
        if can_reach_router("10.0.2.2"):
            print("Test passed: router can reach 10.0.2.2")
        else:
            print("Test failed: router can not reach 10.0.2.2")
        
        if can_reach_router("8.8.8.8"):
            print("Test passed: Inet is reachable")
        else:
            print("Test failed: Inet is not reacheable")
        

        if is_ip_forwarding_enabled():
            print("Test passed: ip forwarding is enabled")
        else:
            print("Test failed: ip forwarding is not enabled")
        

        if is_masquerading_setup():
            print("Test passed: Masquerading is setup")
        else:
            print("Test failed: Masquerading is not setup")

    if is_firewall_active():
        print("Test passed: Firewall is active")
    else:
        print("Test failed: Firewall is not active")
    
    if is_firewall_enabled():
        print("Test passed: Firewall is enabled")
    else:
        print("Test failed: Firewall is not enabled")



    general_firewall_test(machine_name)


if __name__ == "__main__":
    main()
        


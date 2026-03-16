import subprocess
import re


#Testar forward slagningar
def test_forward():

    Forward_expected = {
    "server.gruppnamn.example.com": "10.0.0.2",
    "client-1.gruppnamn.example.com": "10.0.0.3",
    "client-2.gruppnamn.example.com": "10.0.0.4"
    }
    
    print("===Forward lookup===")

    for hostname, expected_ip in Forward_expected.items():
        print(f"Testing forward lookup for {hostname}")

        result = subprocess.run(["dig", "@10.0.0.1", hostname, "+short"], capture_output=True, text=True)
        
        output = result.stdout.strip()

        if output == expected_ip:
            print(f"SUCCESS: {hostname} -> {output}" )
        else:
            print(f"FAIL: {hostname} -> {output}, expected {expected_ip}")


#Testar reverse slagningar  
def test_reverse():

    Reverse_expected = {
    "10.0.0.2": "server.gruppnamn.example.com",
    "10.0.0.3": "client-1.gruppnamn.example.com",
    "10.0.0.4": "client-2.gruppnamn.example.com"
    }

    print("===Reverse lookup===")

    for ip, expected_hostname in Reverse_expected.items():
        print(f"Testing reverse lookup for {ip}")
        result = subprocess.run(["dig", "@10.0.0.1", "-x", ip, "+short"], capture_output=True, text=True)

        output = result.stdout.strip()
        output = output.rstrip(".")

        if output == expected_hostname:
            print(f"SUCCESS: {ip} -> {output}")
        else:
            print(f"FAIL: {ip} returned {output}, expected {expected_hostname}")


#Testar om bind9 är aktiv
def test_named():
    print("===Testing if bind9 is running===")

    result = subprocess.run(["systemctl", "is-active", "bind9"], capture_output=True, text=True)

    if result.stdout.strip() == "active":
        print("SUCCESS: Bind9 is running")
    else:
        print("FAIL: BIND9 is inactive")

    print("===Testing if bind 9 is enabled")

    result2 = subprocess.run(["systemctl", "is-enabled", "named.service"], capture_output=True, text=True)

    if result2.stdout.strip() == "enabled":
        print("Bind9 is enabled")
    else:
        print("Bind9 is NOT enabled")


#Testar konfigurationen av zonfiler
def test_zone_files():
    print("===Testing zone files===")
    zone1_file = "/etc/bind/db.gruppnamn.example.com"
    zone2_file = "/etc/bind/db.10.0.0"
    zone_cmd = "named-checkzone"

    print("===Zone file db.gruppnamn.example.com===")

    result = subprocess.run(["named-checkzone", "gruppnamn.example.com", "/etc/bind/db.gruppnamn.example.com"], capture_output=True, text=True)

    if result.returncode == 0:
        print("SUCCESS: db.gruppnamn.example.com is correct!")
    else:
        print("FAILED: db.gruppnamn.example.com is NOT correct")

    print("===Zone file db.10.0.0===")

    result2 = subprocess.run(["named-checkzone", "0.0.10.in-addr.arpa", "/etc/bind/db.10.0.0"], capture_output=True, text=True)


    if result2.returncode == 0:
        print("SUCCESS: db.10.0.0 is correct")
    else: 
        print("FAILED: db.10.0.0 is NOT correct")





def test_conf_file():
    
    print("===Testing config===")

    result = subprocess.run(["named-checkconf"], capture_output=True, text=True)

    if result.returncode == 0:
        print("Config is correct")
    else:
        print("Config is NOT correct")
   


def test_recursion():
    print("====TEST for recursion config====")

    with open("/etc/bind/named.conf.options", "r") as file:
        content = file.read()
        
        if re.search(r"recursion yes;", content):
            if re.search(r"allow-recursion", content):
                print("PASSED: recursion is setup")
        else:
            print("FAILED: recursion is NOT setup")


def test_dns_query():

    
    clients = {
        "server": "10.0.0.2",
        "client-1": "10.0.0.3",
        "client-2": "10.0.0.4"
    }

    for client_name, client_ip in CLIENTS.items():
        
            command = f"ssh root@{client_ip} dig @10.0.0.1 google.com"
            result = subprocess.run(command, shell=True, capture_output=True, text=True)

            server_match = re.search(r";; SERVER: 10.0.0.1#53(10.0.0.1) ", result.stdout)

            if server_match:
                print("PASSED: correct server")
            else:
                print("FAILED:")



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

def test_port():

    print("====TEST for port dns====")

    with open("/etc/nftables.conf", "r") as file:
        content = file.read()

    udp_dport_match = re.search(r"udp.*dport.*53.*accept", content)
    tcp_dport_match = re.search(r"tcp.*dport.*53.*accept", content)
    udp_sport_match = re.search(r"udp.*sport.*53.*accept", content)
    tcp_sport_match = re.search(r"tcp.*sport.*53.*accept", content)

    if udp_dport_match and tcp_dport_match and udp_sport_match and tcp_sport_match:
        print("PASSED: DNS ports are correctly configured")
    else:
        print("FAILED: DNS ports are NOT correctly configured")
        if not udp_dport_match:
            print("Missing: UDP dport 53 configuration")
        if not tcp_dport_match:
            print("Missing: TCP dport 53 configuration")
        if not udp_sport_match:
            print("Missing: UDP sport 53 configuration")
        if not tcp_sport_match:
            print("Missing: TCP sport 53 configuration")



def main():
    print("=======TESTS=======")
    print("\n")
    test_forward()
    print("\n")
    test_reverse()
    print("\n")
    test_named()
    print("\n")
    test_zone_files()
    print("\n")
    test_conf_file()
    print("\n")
    is_firewall_active()
    print("\n")
    is_firewall_enabled()
    print("\n")
    test_recursion()
    print("\n")
    test_port()
    print("=======TESTS COMPLETED=======")



if __name__ == "__main__":
    main()





import subprocess
import unittest


def get_ntpq_output():
    result = subprocess.run(["ntpq", "-p"], capture_output=True, text=True)
    return result.stdout


def parse_ntpq_output(output):
    lines = output.strip().split("\n")
    data_lines = lines[2:]  
    servers = []
    for line in data_lines:
        columns = line.split()

        if len(columns) < 10:
            remote = columns[0].lstrip('*+-#o')
            stratum = int(columns[2])
            delay = float(columns[7])
            offset = float(columns[8])
            jitter = float(columns[9])
      
        servers.append({
            "remote": remote,
            "stratum": stratum,
            "delay": delay,
            "offset": offset,
            "jitter": jitter
        })

    return servers



class TestNtpqValues(unittest.TestCase):
    
    def setUp(self):
        ntpq_raw = get_ntpq_output()
        self.servers = parse_ntpq_output(ntpq_raw)

    def test_stratum_range(self):
        for server in self.servers:
            self.assertGreaterEqual(server["stratum"], 1, f"Stratum för {server['remote']} är för lågt")
            self.assertLessEqual(server["stratum"], 15, f"Stratum för {server['remote']} är för högt")

    def test_delay_reasonable(self):
        for server in self.servers:
            self.assertLess(server["delay"], 100.0, f"Delay för {server['remote']} är för hög")

    def test_offset_reasonable(self):
        for server in self.servers:
            self.assertLessEqual(abs(server["offset"]), 0.5, f"Offset för {server['remote']} ligger utanför ±0.5 s")

    def test_jitter_reasonable(self):
        for server in self.servers:
            self.assertLess(server["jitter"], 1.0, f"Jitter för {server['remote']} är för hög")


def test_ntp_enabled():
    print("===TEST if ntp is enabled===")
    result = subprocess.run(["systemctl", "is-enabled", "ntp"],capture_output=True, text=True)

    enabled = result.stdout.strip()

    if (enabled == "enabled"):
        print("PASSED: ntp is enabled")
    else:
        print("FAILED: ntp is NOT enabled")


def test_ntp_status():
    print("===TEST for ntp status")
    result = subprocess.run(["systemctl", "is-active", "ntp"],capture_output=True, text=True)

    is_active = result.stdout.strip()

    if (is_active == "active"):
        print("PASSED: ntp is active")
    else:
        print("FAILED: ntp is NOT active")


def test_ntp_config():
    print("===TEST ntp config===")

    with open("/etc/ntp.conf") as file:

        ntp = file.read()


        if ("server se.pool.ntp.org iburst") in ntp:
            if("restrict 10.0.0.0 mask 255.255.255.0 nomodify notrap") in ntp:
                print("PASSED: Ntp config is setup")
        else:
            print("FAILED: ntp config is NOT setup")

    
def test_nft_config():
    print("===TEST nft config===")

    with open("/etc/nftables.conf", "r") as file:

        nftables = file.read()

        if("udp dport 123 accept") in nftables:
            print("PASSED: Nft config is setup")
        else:
            print("FAILED: Nft config is NOT setup")

            
def main():
    test_nft_config()
    test_ntp_config()
    test_ntp_status()
    test_ntp_enabled()


if __name__ == "__main__":
    main()
    unittest.main()
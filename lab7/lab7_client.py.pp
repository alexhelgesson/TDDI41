import subprocess



def test_nslcd():
    print("===TEST for nslcd status===")
    result = subprocess.run(["systemctl", "status", "nslcd.service"], capture_output = True, text = True)
    
    if "Active: active (running)" in result.stdout:
        print("PASSED: nslcd is running")
    else:
        print("FAILED: nslcd is NOT running")


def test_nsswitch_config():

    with open('/etc/nsswitch.conf', 'r') as file:
        lines = file.readlines()
        expected = {
            "passwd": "passwd:         files systemd ldap",
            "group": "group:          files systemd ldap",
            "shadow": "shadow:         files ldap"
        }
        for key, expected_line in expected.items():
            if not any(expected_line in line for line in lines):
                print(f"FAILED: configuration is missing or incorrect in /etc/nsswitch.conf")
                return
    print("PASSED: NSS configuration is correct.")

  

def test_ldap_connection():
    print("===TEST for ldap connection===")

    result = subprocess.run(
            ['ldapsearch', '-x', '-H', 'ldap://10.0.0.2', '-b', "dc=example,dc=com", '(cn=users)'],
            capture_output=True,
            text=True)

    if "result: 0 Success" in result.stdout:
        print("LDAP-anslutningen fungerar. Kunde göra en slagning i LDAP-katalogen.")
    else:
        print("LDAP-anslutningen misslyckades.")


def main():
    test_nslcd()
    test_nsswitch_config()
    test_ldap_connection()

if __name__ == "__main__":
    main()

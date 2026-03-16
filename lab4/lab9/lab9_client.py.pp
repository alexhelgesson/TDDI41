import subprocess

def check_master():
    print("=====TEST Auto master")
    
    result = subprocess.run(['systemctl', 'status', 'autofs'], capture_output=True, text=True, check=True)
    logs = result.stdout.splitlines()

    for line in logs:
        if "master map ldap://10.0.0.2/ou=auto.master,ou=automount,ou=admin,dc=example,dc=com" in line:
            print("PASSED: Ldap is using Auto master")
            return
        
    print("FAILED: Ldap is not using auto master")


def status_autofs():
    print("====TEST for autofs status")

    result = subprocess.run(["systemctl", "is-active", "autofs"], stdout=subprocess.PIPE, text=True)

    if result.stdout.strip() == "active":
        print("PASSED: autofs is active")
    else:
        print("FAILED: autofs is NOT active")


def check_mount():
    print("=====TESTS for mount=====")

    with open("/etc/fstab", "r") as file:
        mount = file.read()

        if "10.0.0.2:/usr/local   /mnt/nfs_local   nfs4   rw,soft   0  0" in mount:
            print("PASSED: /usr/local is mounted at start")
        else:
            print("FAILED: /usr/local NOT mounted at start")

def main():
    status_autofs()
    check_mount()
    check_master()

if __name__ == "__main__":
    main()
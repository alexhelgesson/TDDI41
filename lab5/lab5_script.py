import subprocess
import os

def run_command(command):
    """Kör ett kommando i terminalen och returnera status."""
    try:
        subprocess.run(command, check=True)
        print(f"Lyckades: {' '.join(command)}")
    except subprocess.CalledProcessError as e:
        print(f"Misslyckades: {' '.join(command)}")
        print(e)

def configure_network(hostname):
    """Konfigurera nätverket beroende på vilken maskin det är."""
    print(f"Konfigurerar nätverket för {hostname}...")

    if hostname == "router":
        # Rensa gammal IP och tilldela ny
        run_command(["ip", "addr", "flush", "dev", "ens4"])
        run_command(["ip", "addr", "add", "10.0.0.1/24", "dev", "ens4"])
        run_command(["ip", "link", "set", "ens4", "up"])
        run_command(["sysctl", "-w", "net.ipv4.ip_forward=1"])
        run_command(["iptables", "-t", "nat", "-A", "POSTROUTING", "-o", "ens3", "-j", "MASQUERADE"])
        run_command(["iptables", "-A", "FORWARD", "-s", "10.0.0.0/24", "-d", "10.0.0.0/24", "-j", "ACCEPT"])
        run_command(["iptables", "-A", "FORWARD", "-j", "DROP"])
        print("Router konfigurerad.")

    elif hostname in ["server", "client1", "client2"]:
        # Rensa gammal IP och tilldela ny
        run_command(["ip", "addr", "flush", "dev", "ens3"])

        if hostname == "server":
            ip_address = "10.0.0.2/24"
        elif hostname == "client1":
            ip_address = "10.0.0.3/24"
        elif hostname == "client2":
            ip_address = "10.0.0.4/24"

        print(f"Tilldelar IP {ip_address} till ens3...")
        run_command(["ip", "addr", "add", ip_address, "dev", "ens3"])
        run_command(["ip", "link", "set", "ens3", "up"])
        run_command(["ip", "route", "add", "default", "via", "10.0.0.1"])
        print(f"{hostname.capitalize()} konfigurerad.")

    else:
        print("Okänt hostname, ingen nätverkskonfiguration utförd.")


def configure_firewall(hostname):
    """Sätt upp brandväggsregler beroende på vilken maskin det är."""
    if hostname == "router":
        # Routerns brandvägg: Tillåt intern trafik, blockera annat
        run_command(["iptables", "-A", "FORWARD", "-s", "10.0.0.0/24", "-d", "10.0.0.0/24", "-j", "ACCEPT"])
        run_command(["iptables", "-A", "FORWARD", "-j", "DROP"])  # Blockera allt annat

    elif hostname == "server":
        # Servern: Tillåt endast trafik från nätverket
        run_command(["iptables", "-A", "INPUT", "-s", "10.0.0.0/24", "-j", "ACCEPT"])
        run_command(["iptables", "-A", "INPUT", "-j", "DROP"])

    elif hostname == "client1" or hostname == "client2":
        # Klienter: Tillåt endast trafik från routern
        run_command(["iptables", "-A", "INPUT", "-s", "10.0.0.1", "-j", "ACCEPT"])
        run_command(["iptables", "-A", "INPUT", "-j", "DROP"])

def verify_ping(ip_address):
    """Testa om en IP-adress kan nås med ping."""
    try:
        subprocess.run(["ping", "-c", "3", ip_address], check=True)
        print(f"Ping till {ip_address} lyckades.")
    except subprocess.CalledProcessError:
        print(f"Ping till {ip_address} misslyckades.")

def verify_network():
    """Verifiera nätverket genom att pinga alla maskiner."""
    ip_addresses = ["10.0.0.1", "10.0.0.2", "10.0.0.3", "10.0.0.4"]
    for ip in ip_addresses:
        verify_ping(ip)

def main():
    """Huvudfunktion för att konfigurera och testa nätverket."""
    # Läs värdnamnet för att veta vilken maskin vi är på
    hostname = os.uname().nodename.lower()

    print(f"Startar nätverkskonfiguration för: {hostname}")

    # Steg 1: Konfigurera nätverket
    configure_network(hostname)

    # Steg 2: Sätt upp brandväggsregler
    configure_firewall(hostname)

    # Steg 3: Testa nätverket
    print("Verifierar nätverket...")
    verify_network()

if __name__ == "__main__":
    main()

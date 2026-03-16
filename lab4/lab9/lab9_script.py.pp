import sys
import subprocess
import random
import string
import re
import unidecode
import os
import random

def clean_chars(name):
    
    name = re.sub(r"[\'\"()]", "", name)
    return name


def generate_username(full_name):
    clean_name = clean_chars(unidecode.unidecode(full_name))
    name_parts = clean_name.split()

    if len(name_parts) == 1:
        first_name = name_parts[0]
        last_name = ''
    elif len(name_parts) >= 2:
        first_name = name_parts[0]
        last_name = name_parts[-1]
    else:
        print(f"Inget giltigt namn kunde användas")
        return None

    first_part = first_name[:3]
    last_part = last_name[:3] if len(last_name) > 0 else 'abc'
    random_value = random.randint(100, 999)
    result = first_part + last_part + str(random_value)

    if len(result) > 256:
        print("Användarnamnet var för långt")
        return None

    if not re.match(r'^[a-zA-Z0-9_-]*$', result):
        print("Användarnamnet innehåller otillåtna tecken")
        return None

    if result.startswith('-'):
        print("Användarnamnet får inte börja med -")
        return None

    if result.isdigit():
        print("Användarnamnet får inte bara innehålla siffror")
        return None

    return result

def generate_password(length=4):
    return str(random.randint(1000, 9999))


def get_userid(username):
    result = subprocess.run(['getent', 'passwd', username], capture_output=True, text=True, check=True)
    uid = result.stdout.split(":")[2]
    
    return uid.strip()


def create_home_path(username):
    base_dirs = ["/home1", "/home2"]
    random_base = random.choice(base_dirs)
    home_path = f"{random_base}/{username}"

    return home_path


def set_permissions(username, home_directory):
    home_path = create_home_path(username)
    subprocess.run(['chown', '-R', f'{username}:{username}', home_directory], check=True)
    subprocess.run(['chmod', '700', home_directory], check=True)


def create_local_user(username, password, home_directory):
    subprocess.run(['useradd', '-d', home_directory, '-m', '-s', '/bin/bash', username], check=True)
    process = subprocess.Popen(['chpasswd'], stdin=subprocess.PIPE)
    process.communicate(f"{username}:{password}".encode())
    set_permissions(username, home_directory)


def create_ldap_user(username, password, home_directory):
    uid = get_userid(username)
    subprocess.run(['ldapadduser', username, 'group3', uid], check=True)
    process = subprocess.Popen(
    ['ldapsetpasswd', username],
    stdin=subprocess.PIPE,
    stdout=subprocess.PIPE,
    stderr=subprocess.PIPE,
    text=True
    )

    stdout, stderr = process.communicate(password + "\n")

    automount_ldif = f"""dn: cn={username},ou=auto.home,ou=automount,ou=admin,dc=example,dc=com
objectClass: top
objectClass: automount
cn: {username}
automountInformation: -fstype=nfs4,rw,hard,nodev,exec,nosuid,rsize=8192,wsize=8192 10.0.0.2:{home_directory}
"""
    subprocess.run(
                ['ldapadd', '-x', '-D', 'cn=admin,dc=example,dc=com', '-w', 'admin1234'],
                input=automount_ldif,
                text=True,
                check=True
            )


def users_from_file(filename):
    if not os.path.exists(filename):
        print(f"Filen {filename} finns inte")
        return

    with open(filename, 'r') as file:
        for line in file:
            full_name = line.strip()
            if full_name:
                username = generate_username(full_name)
                if username:
                    password = generate_password()
                    home_directory = create_home_path(username)
                    create_local_user(username, password, home_directory)
                    create_ldap_user(username, password, home_directory)

if len(sys.argv) < 2:
    print("Ange filnamnet också")
    sys.exit(1)

filename = sys.argv[1]
users_from_file(filename)
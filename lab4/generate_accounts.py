import sys
import subprocess
import random
import string
import re
import unidecode
import os


#Ta bort alla otillåtna tecken från namnet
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

    
    
    #Skapa användarnamn enligt kriterier
    first_part = first_name[:3]

    if len(last_name) <= 0:
        last_part = 'abc'
    else:
        last_part = last_name[:3]

    random_value = random.randint(100,999)
    random_value_str=str(random_value)
    result = first_part + last_part + random_value_str

    if len(result) > 256:
        print("Användarnanet var för långt")
        return None

    if not re.match(r'^[a-zA-Z0-9_-]*$',result):
        print("Användarnamnet innehåller otillåtna tecken")
        return None

    if result.startswith('-'):
        print("Användarnamnet får inte börja med -")
        return None

    if result.isdigit():
        print("Användarnamnet får inte bara innehålla siffror")
        return None
    
    return result



def generate_password(length = 4):

    password = random.randint(1000,9999)

    return password



def create_user(username, password):

    try:
        #skapa användare med useradd och hemkatalog
        subprocess.run(['useradd', '-m', '-s', '/bin/bash', '-d', f'/custom/home/{username}', username])

        #pipe för att sätta lösenordet på ett säkert sätt

        process = subprocess.Popen(['chpasswd'], stdin = subprocess.PIPE)
        process.communicate (f"{username}:{password}".encode())

        print(f"Användere {username} skapades med lösenordet {password}")

    except:
        print("Användare kunde inte skapas")







def users_from_file(filename):

    if not os.path.exists(filename):
        print(f"filen{filename} finns inte")
        return

    with open(filename, 'r') as file:

        for line in file:
            full_name = line.strip()

            if full_name:
                username = generate_username(full_name)

                if username:
                    password = generate_password()
                    create_user(username,password)



if len(sys.argv) < 2:
    print("Ange filnamnet också")
    sys.exit(1)

filename = sys.argv[1]
users_from_file(filename)




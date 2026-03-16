

file = open('/etc/passwd' , 'r')
lines = file.readlines()
users = [line.split(':')[0] for line in lines]


#Verifiera att användaren root existerar
def test_user():

    assert 'root' in users

    

def get_user_shell(username):

    with open('/etc/passwd', 'r')as passwd_file:
        for line in passwd_file:
            fields = line.strip().split(':')
            if fields[0] == username:
                return fields[-1] #returnera användarens skal
    return None

#Verifera att användaren games inte har ett giltigt skal
def test_shell():

    username = "games"

    shell = get_user_shell(username)

    no_shells = ['/usr/sbin/nologin', '/bin/false']

    assert shell in no_shells, f"Användaren {username} har ett giltigt skal: {shell}"
    



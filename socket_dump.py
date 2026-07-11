import socket

host="192.168.0.1"

token=open("final/login.txt").read().split("<token>")[1].split("</token>")[0]
auth=open("final/auth.txt").read().strip()

req=f"""GET /cgi/xml_action.cgi?method=get&module=duster&file=wan HTTP/1.1
Host: {host}
Authorization: {auth}
Cookie: token={token}
X-Requested-With: XMLHttpRequest
Referer: http://{host}/
Accept: application/xml,text/xml,*/*

"""

s=socket.socket()
s.connect((host,80))
s.send(req.replace("\n","\r\n").encode())

data=b""

while True:
    x=s.recv(4096)
    if not x:
        break
    data+=x

open("socket_wan.raw","wb").write(data)

print("received",len(data),"bytes")

head,_,body=data.partition(b"\r\n\r\n")

print(head.decode(errors="ignore"))
print("BODY",len(body))

open("socket_body.bin","wb").write(body)

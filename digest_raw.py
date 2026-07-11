import socket

ip="192.168.0.1"

s=socket.socket()
s.connect((ip,80))

req="""GET /cgi/xml_action.cgi?method=get&module=duster&file=sysinfo HTTP/1.1
Host: 192.168.0.1
Connection: close

"""

s.send(req.replace("\n","\r\n").encode())

data=b""

while True:
    x=s.recv(4096)
    if not x:
        break
    data+=x

print(data.hex())
print()
print(data.decode(errors="ignore"))


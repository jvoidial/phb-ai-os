import hashlib,random,time

username="admin"
realm="Highwmg"
password="admin"
nonce="718337c309eacc5dc1d2558936225417"

method="GET"
uri="/cgi/xml_action.cgi"
qop="auth"
nc="00000001"

cnonce=hashlib.md5(str(random.random()).encode()).hexdigest()[:16]

HA1=hashlib.md5(f"{username}:{realm}:{password}".encode()).hexdigest()
HA2=hashlib.md5(f"{method}:{uri}".encode()).hexdigest()

resp=hashlib.md5(
f"{HA1}:{nonce}:{nc}:{cnonce}:{qop}:{HA2}".encode()
).hexdigest()

print(
f'Digest username="{username}", realm="{realm}", nonce="{nonce}", uri="{uri}", response="{resp}", qop={qop}, nc={nc}, cnonce="{cnonce}"'
)

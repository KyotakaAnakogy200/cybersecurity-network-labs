#!/usr/bin/env python3
# LAB05 - serveur DNS minimal de demonstration (dnsmasq absent, VM sans Internet)
# Repond aux requetes A sur 192.168.56.20:1053/udp, journalise chaque requete.
import socket, struct, datetime
IP, PORT = "192.168.56.20", 1053
ZONE = {"tp-lab.test.": "192.168.56.20"}
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.bind((IP, PORT))
print("dns-demo: ecoute sur %s:%d/udp" % (IP, PORT), flush=True)
while True:
    data, cli = s.recvfrom(512)
    tid, flags = struct.unpack("!HH", data[:4])
    i, labels = 12, []
    while data[i]:
        n = data[i]
        labels.append(data[i + 1:i + 1 + n].decode())
        i += n + 1
    qname = ".".join(labels) + "."
    qtype, qclass = struct.unpack("!HH", data[i + 1:i + 5])
    question = data[12:i + 5]
    ip = ZONE.get(qname.lower()) if qtype == 1 else None
    rflags = 0x8400 | (flags & 0x0100) | (0 if ip else 3)
    hdr = struct.pack("!HHHHHH", tid, rflags, 1, 1 if ip else 0, 0, 0)
    ans = b""
    if ip:
        ans = b"\xc0\x0c" + struct.pack("!HHIH", 1, 1, 60, 4) + socket.inet_aton(ip)
    s.sendto(hdr + question + ans, cli)
    t = datetime.datetime.now().strftime("%H:%M:%S")
    print("%s query[A] %s from %s:%d id=0x%04x -> %s" % (t, qname, cli[0], cli[1], tid, ip or "NXDOMAIN"), flush=True)

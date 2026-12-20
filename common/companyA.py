#!/usr/bin/env python3
# gen.py -- build the CompanyA pen-test example: synthetic per-machine,
# hash-only files for 3 sites.  Every plaintext is drawn from the book's
# words.dic; privileged/domain accounts apply a password-policy mangle to a
# base word.  No real data of any kind is used.  Reuse across machines is
# deliberate, so the later correlation example has something to find.
#
# Output is GENERATED: regenerate with ./make-data.sh, never put it in RCS.
#
# Needs: passlib (pip install passlib).  Hashes are verified against mdxfind
# where mdxfind supports the type (NTLM, DCC2, MD5CRYPT, SHA512CRYPT).
import os, sys, hashlib, subprocess, random
from passlib.hash import nthash, msdcc2, sha512_crypt, md5_crypt

ROOT = os.getcwd()                    # writes into, and reads words.dic from, the current directory
WORDS = [w.strip() for w in open(os.path.join(ROOT, "words.dic"), encoding="utf-8") if w.strip()]
DOMAIN = "companya.example"       # RFC 2606 reserved TLD; never a real domain
NETBIOS = "CORP"
SUFFIX = ["2024!", "2025!", "#1", "1!", "2023#"]

truth = {}          # hashline -> plaintext (for the test harness; not a hash file)
roster = []         # (site, machine, type, account, plaintext_or_None)

def w(i):           # a word from the list, by index, wrapped
    return WORDS[i % len(WORDS)]

def salt_hex(tag, n):
    return hashlib.sha256(tag.encode()).hexdigest()[:n]

def salt_bytes(tag, n):
    return hashlib.sha256(("ml:" + tag).encode()).digest()[:n]

def mangle(base, k):                       # password-policy form
    return base.capitalize() + SUFFIX[k % len(SUFFIX)]

# --- hash constructors, all deterministic given the account tag -------------
def h_nt(pw):
    return nthash.hash(pw)

def h_random_nt(tag):                       # machine/krbtgt: uncrackable noise
    return hashlib.new("md4", salt_bytes(tag, 16)).hexdigest()

def h_dcc2(pw, user):
    return "$DCC2$10240#%s#%s" % (user, msdcc2.hash(pw, user=user))

def h_s512(pw, tag):
    return sha512_crypt.using(rounds=5000, salt=salt_hex(tag, 16)).hash(pw)

def h_md5c(pw, tag):
    return md5_crypt.using(salt=salt_hex(tag, 8)).hash(pw)

def h_md5c_fixed(pw, fixedsalt):            # IoT firmware: identical salt
    return md5_crypt.using(salt=fixedsalt).hash(pw)

def h_mac(pw, tag, iters=34218):            # macOS ShadowHashData, hashcat 7100
    s = salt_bytes(tag, 32)
    dk = hashlib.pbkdf2_hmac("sha512", pw.encode(), s, iters, 128)
    return "$ml$%d$%s$%s" % (iters, s.hex(), dk.hex())

def emit(site, machine, ext, lines):
    d = os.path.join(ROOT, site)
    os.makedirs(d, exist_ok=True)
    p = os.path.join(d, "%s.%s" % (machine, ext))
    with open(p, "w") as f:
        for ln in lines:
            f.write(ln + "\n")
    return p

def record(site, machine, typ, account, plain, hashline):
    roster.append((site, machine, typ, account, plain if plain else ""))
    if plain is not None:
        truth[hashline] = plain

# --- employees --------------------------------------------------------------
# 36 synthetic employees.  first-initial.last usernames; names are labels only.
LAST = ["rivera","okonkwo","garcia","tanaka","lindqvist","okafor","novak","mensah",
        "haddad","pereira","sorensen","kowalski","nguyen","abebe","fischer","romano",
        "delacroix","yilmaz","bauer","costa","moreau","jansen","popov","silva",
        "andersson","khan","dubois","vargas","schmidt","olsen","ferrari","walsh",
        "ibrahim","larsen","moretti","park"]
FIRST = "ajmcdtbrklnsphgvwfioeyuzq"

emps = []
for i, last in enumerate(LAST):
    user = "%s.%s" % (FIRST[i % len(FIRST)], last)
    base = w(i * 37 + 11)                 # a base word from words.dic
    adpw = mangle(base, i)                # AD password (policy complexity)
    # a few legacy users have a weaker, different mail password (not SSO)
    sso = (i % 7 != 3)
    mailpw = adpw if sso else base
    remote = (i % 5 == 0)                 # some remote (VPN) employees
    emps.append(dict(user=user, base=base, adpw=adpw, mailpw=mailpw,
                     remote=remote, sso=sso))

# key named accounts with deliberate reuse
by_user = {e["user"]: e for e in emps}
GARCIA = "m.garcia"                       # domain admin
OKONKWO = "j.okonkwo"                     # help-desk, local admin on workstations
by_user[GARCIA].update(base="siemens", adpw="Siemens#2024", mailpw="Siemens#2024")
by_user[OKONKWO].update(base="quincy", adpw="Quincy#2024", mailpw="Quincy#2024")
ADMIN_REUSE = "Siemens#2024"              # garcia reuses this as Unix root everywhere
LOCAL_ADMIN = "password"                  # shared local Administrator, fleet-wide
IOT_DEFAULT = "turbos"                    # vendor default on all IoT devices

# service accounts (in the directory; svc_* are Kerberoastable)
services = [("svc_sql", "Lobo#1"), ("svc_backup", "Medicine#1"), ("svc_web", "Blade#1")]

# ---------------------------------------------------------------------------
# SITE 1 -- corporate HQ, CORP domain
# ---------------------------------------------------------------------------
# DC01: directory extract, hash-only (one NT hash per line): every domain
# account, the service accounts, krbtgt, and the machine accounts.
nt_lines = []
# domain built-ins
nt_lines.append(h_nt(LOCAL_ADMIN)); record("site1","DC01","ntlm","CORP\\Administrator",LOCAL_ADMIN,nt_lines[-1])
nt_lines.append("31d6cfe0d16ae931b73c59d7e0c089c0"); record("site1","DC01","ntlm","CORP\\Guest (disabled)",None,nt_lines[-1])
nt_lines.append(h_random_nt("krbtgt")); record("site1","DC01","ntlm","krbtgt",None,nt_lines[-1])
for u, pw in services:
    nt_lines.append(h_nt(pw)); record("site1","DC01","ntlm",u,pw,nt_lines[-1])
for e in emps:
    nt_lines.append(h_nt(e["adpw"])); record("site1","DC01","ntlm",e["user"],e["adpw"],nt_lines[-1])
# machine accounts (uncrackable noise): DC + every windows workstation
win_ws = ["WS1-%02d" % n for n in range(1,9)] + ["WS2-%02d" % n for n in range(1,4)] + ["WS3-%02d" % n for n in range(1,4)]
for m in ["DC01"] + win_ws:
    nt_lines.append(h_random_nt("machine:"+m)); record("site1","DC01","ntlm",m+"$",None,nt_lines[-1])
emit("site1","DC01","ntlm", nt_lines)

# MAIL01: Linux mail server -- every employee has a mailbox ($6$ sha512crypt)
mail = []
for tag, pw in [("root","Siemens#2024"), ("postfix", w(3))]:
    hl=h_s512(pw,"MAIL01:"+tag); mail.append(hl); record("site1","MAIL01","sha512crypt",tag,pw,hl)
for e in emps:
    hl=h_s512(e["mailpw"], "MAIL01:"+e["user"]); mail.append(hl); record("site1","MAIL01","sha512crypt",e["user"],e["mailpw"],hl)
emit("site1","MAIL01","sha512crypt", mail)

# VPN01 and DNS01: appliance local accounts ($6$)
for mach, accts in [("VPN01",[("root","Siemens#2024"),("vpnadmin",w(51))]),
                    ("DNS01",[("root","Siemens#2024"),("named",w(97))])]:
    lines=[]
    for tag,pw in accts:
        hl=h_s512(pw, mach+":"+tag); lines.append(hl); record("site1",mach,"sha512crypt",tag,pw,hl)
    emit("site1",mach,"sha512crypt",lines)

# Windows workstations WS1-01..08: local SAM (NT) + cached domain creds (DCC2)
# primary users: first 8 employees; okonkwo + garcia cached as admins everywhere
cached_admins = [(OKONKWO, by_user[OKONKWO]["adpw"]), (GARCIA, by_user[GARCIA]["adpw"])]
for n in range(1,9):
    m = "WS1-%02d" % n
    prim = emps[(n-1) % len(emps)]
    sam=[]
    hl=h_nt(LOCAL_ADMIN); sam.append(hl); record("site1",m,"ntlm","Administrator (local)",LOCAL_ADMIN,hl)
    emit("site1",m,"ntlm",sam)
    dcc=[]
    for u,pw in [(prim["user"],prim["adpw"])] + cached_admins:
        hl=h_dcc2(pw,u); dcc.append(hl); record("site1",m,"dcc2",u,pw,hl)
    emit("site1",m,"dcc2",dcc)

# Mac workstations MAC1-01..04: local account PBKDF2-SHA512 (hashcat 7100)
mac_users = [GARCIA, "a.rivera" if "a.rivera" in by_user else emps[0]["user"], emps[9]["user"], emps[14]["user"]]
mac_users = [GARCIA, emps[0]["user"], emps[9]["user"], emps[14]["user"]]
for n, u in enumerate(mac_users, 1):
    m = "MAC1-%02d" % n
    e = by_user[u]
    hl=h_mac(e["adpw"], m+":"+u); record("site1",m,"pbkdf2sha512",u,e["adpw"],hl)
    emit("site1",m,"pbkdf2sha512",[hl])

# ---------------------------------------------------------------------------
# SITE 2 -- production facility
# ---------------------------------------------------------------------------
# INV01: Unix inventory server ($6$).  root reused by garcia; app + operators.
inv=[]
for tag,pw in [("root",ADMIN_REUSE),("oracle",w(211)),("invop",w(233)),("receiving",w(255))]:
    hl=h_s512(pw,"INV01:"+tag); inv.append(hl); record("site2","INV01","sha512crypt",tag,pw,hl)
emit("site2","INV01","sha512crypt",inv)
# 3 Windows workstations
for n in range(1,4):
    m="WS2-%02d"%n; prim=emps[(7+n)%len(emps)]
    hl=h_nt(LOCAL_ADMIN); record("site2",m,"ntlm","Administrator (local)",LOCAL_ADMIN,hl); emit("site2",m,"ntlm",[hl])
    dcc=[]
    for u,pw in [(prim["user"],prim["adpw"])]+cached_admins:
        hl=h_dcc2(pw,u); dcc.append(hl); record("site2",m,"dcc2",u,pw,hl)
    emit("site2",m,"dcc2",dcc)

# ---------------------------------------------------------------------------
# SITE 3 -- shipping facility
# ---------------------------------------------------------------------------
# SHIP01/02: Unix shipment control ($6$); root reused by garcia
for mach in ["SHIP01","SHIP02"]:
    lines=[]
    for tag,pw in [("root",ADMIN_REUSE),("shipop",w(311)),("label",w(333))]:
        hl=h_s512(pw,mach+":"+tag); lines.append(hl); record("site3",mach,"sha512crypt",tag,pw,hl)
    emit("site3",mach,"sha512crypt",lines)
# IoT: barcode scanners, scales, label printers -- weak md5crypt, firmware ships
# an IDENTICAL default account (same salt), so the hash repeats across devices.
IOT_SALT = "f00df00d"
for prefix, count in [("SCAN",4),("SCALE",2),("LP",2)]:
    for n in range(1,count+1):
        m="%s-%02d"%(prefix,n)
        hl=h_md5c_fixed(IOT_DEFAULT, IOT_SALT); record("site3",m,"md5crypt","operator",IOT_DEFAULT,hl)
        emit("site3",m,"md5crypt",[hl])
# 3 Windows boxes
for n in range(1,4):
    m="WS3-%02d"%n; prim=emps[(20+n)%len(emps)]
    hl=h_nt(LOCAL_ADMIN); record("site3",m,"ntlm","Administrator (local)",LOCAL_ADMIN,hl); emit("site3",m,"ntlm",[hl])
    dcc=[]
    for u,pw in [(prim["user"],prim["adpw"])]+cached_admins:
        hl=h_dcc2(pw,u); dcc.append(hl); record("site3",m,"dcc2",u,pw,hl)
    emit("site3",m,"dcc2",dcc)

# DC01 Kerberoast: TGS-REP etype 23 for each service account (mdxfind type
# KRB5TGS23 = hashcat 13100).  mdxfind -z forward-computes a valid, crackable
# blob; the *user$realm$spn* label is cosmetic for etype 23, so we relabel the
# generated crypto with a realistic SPN (colon-free: mdxfind's hash grammar
# cannot contain a ':').
REALM = DOMAIN.upper()
KTMPL = "$krb5tgs$23$*x$x$x*$" + "0"*32 + "$" + "0"*128
def h_krb(pw, user, spn):
    import tempfile
    sf = os.path.join(ROOT, ".ktmpl.tmp"); wf = os.path.join(ROOT, ".kword.tmp")
    open(sf,"w").write(KTMPL+"\n"); open(wf,"w").write(pw+"\n")
    out = subprocess.run(["mdxfind","-h","^KRB5TGS23$","-F",sf,"-z",wf],
                         capture_output=True, text=True,
                         env={**os.environ,"MDXFIND_CACHE":os.path.expanduser("~/.mdxfind/cache")}).stdout
    os.remove(sf); os.remove(wf)
    blob = [l for l in out.splitlines() if "$krb5tgs$" in l][0].split(":")[0].split()[-1]
    crypto = blob.split("*$",1)[1]
    return "$krb5tgs$23$*%s$%s$%s*$%s" % (user, REALM, spn, crypto)

krb = []
for u, pw, spn in [("svc_sql","Lobo#1","MSSQLSvc/db01.companya.example"),
                   ("svc_backup","Medicine#1","CIFS/backup01.companya.example"),
                   ("svc_web","Blade#1","HTTP/web01.companya.example")]:
    hl = h_krb(pw, u, spn); krb.append(hl); record("site1","DC01","krb5tgs23",u,pw,hl)
emit("site1","DC01","kerberoast", krb)

# --- truth + roster (NOT hash-input files) ---------------------------------
with open(os.path.join(ROOT,"truth.txt"),"w") as f:
    for hl,pw in sorted(truth.items()):
        f.write("%s\t%s\n" % (hl, pw))
with open(os.path.join(ROOT,"roster.txt"),"w") as f:
    f.write("site\tmachine\ttype\taccount\tplaintext\n")
    for row in roster:
        f.write("\t".join(row)+"\n")

# --- verification: regenerate-and-compare + mdxfind where supported --------
def mdx(typ, hfile, wl, byhash=False):
    # byhash=True: salts come from the hash list (-F); else plain -f
    flag = "-F" if byhash else "-f"
    try:
        out = subprocess.run(["mdxfind","-m",typ,flag,hfile,wl],
                             capture_output=True, text=True, timeout=120).stdout
    except Exception:
        return None
    return out

allwords = os.path.join(ROOT,"all-plain.tmp")
with open(allwords,"w") as f:
    for pw in set(truth.values()): f.write(pw+"\n")

fails=0
# NT: mdxfind NTLMH over DC01 + one SAM file
nt_file = os.path.join(ROOT,"site1","DC01.ntlm")
got = mdx("1000", nt_file, allwords) or ""
ntfound = sum(1 for ln in got.splitlines() if ":" in ln)
want = sum(1 for (s,m,t,a,p) in roster if m=="DC01" and t=="ntlm" and p)  # crackable DC01 NT accts
if ntfound < want:
    print("VERIFY NT: mdxfind found %d of %d crackable DC01 hashes" % (ntfound, want)); fails+=1
else:
    print("verify NT   : %d/%d DC01 hashes solve via mdxfind NTLMH" % (ntfound, want))
# DCC2: one workstation
dcc_file = os.path.join(ROOT,"site1","WS1-01.dcc2")
got = mdx("2100", dcc_file, allwords, byhash=True) or ""
dfound = sum(1 for ln in got.splitlines() if "$DCC2$" in ln and ":" in ln.split("#")[-1])
print("verify DCC2 : %s" % ("ok" if dfound>=1 else "FAIL")); fails += 0 if dfound>=1 else 1
# md5crypt: IoT
mc_file = os.path.join(ROOT,"site3","SCAN-01.md5crypt")
got = mdx("e511", mc_file, allwords, byhash=True) or ""
print("verify md5c : %s" % ("ok" if IOT_DEFAULT in got else "FAIL")); fails += 0 if IOT_DEFAULT in got else 1
# sha512crypt: INV01 (passlib round-trip, authoritative)
ok512=True
for hl,pw in truth.items():
    if hl.startswith("$6$"):
        if not sha512_crypt.verify(pw, hl): ok512=False; break
print("verify $6$  : %s (passlib round-trip over all)" % ("ok" if ok512 else "FAIL")); fails += 0 if ok512 else 1
# PBKDF2 mac: recompute round-trip
okml=True
for (s,m,t,a,p) in roster:
    if t=="pbkdf2sha512":
        fn=os.path.join(ROOT,s,"%s.%s"%(m,"pbkdf2sha512"))
        hl=open(fn).read().strip(); _,it,sh,dh = hl.split("$")[1:]
        dk=hashlib.pbkdf2_hmac("sha512",p.encode(),bytes.fromhex(sh),int(it),128).hex()
        if dk!=dh: okml=False
print("verify 7100 : %s (recompute round-trip)" % ("ok" if okml else "FAIL")); fails += 0 if okml else 1

# Kerberoast: all 3 service TGS blobs must crack
krb_file = os.path.join(ROOT,"site1","DC01.kerberoast")
got = mdx("e914", krb_file, allwords, byhash=True) or ""
kfound = sum(1 for ln in got.splitlines() if "$krb5tgs$" in ln and ":" in ln.split("*$")[-1])
print("verify KRB   : %d/3 service TGS hashes solve via mdxfind KRB5TGS23" % kfound)
fails += 0 if kfound==3 else 1

os.remove(allwords)
nfiles = sum(len(fs) for _,_,fs in os.walk(ROOT) for fs in [[f for f in fs if "." in f]])
print("\n%d hash-only files written under %s" % (
    sum(1 for r,_,fs in os.walk(ROOT) for f in fs if f.rsplit(".",1)[-1] in
        {"ntlm","dcc2","sha512crypt","md5crypt","pbkdf2sha512"}), "CompanyA"))
print("accounts: %d rows in roster.txt, %d distinct plaintexts in truth.txt" % (len(roster), len(set(truth.values()))))
sys.exit(1 if fails else 0)

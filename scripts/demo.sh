#!/usr/bin/env bash
# Live demo of the PKI lab, one step at a time.
# At each step: Enter = run it, s = skip it, q = quit.

LAB="${LAB:-$HOME/pki-lab}"
export SOFTHSM2_CONF="$LAB/softhsm2.conf"
export OPENSSL_CONF="$LAB/pki.cnf"
cd "$LAB" || exit 1

B=$'\e[1m'; D=$'\e[2m'; G=$'\e[32m'; Y=$'\e[33m'; N=$'\e[0m'

title() {
  clear
  printf '%s%s%s   %s[%d:%02d elapsed]%s\n' "$B" "$1" "$N" "$D" $((SECONDS/60)) $((SECONDS%60)) "$N"
}
say() { printf '\n%s%s%s\n' "$Y" "$1" "$N"; }
next() { read -r -p $'\nPress Enter to continue... ' _; }
run() {
  printf '\n%s$ %s%s\n' "$G" "$1" "$N"
  read -r -p "${D}[Enter = run, s = skip, q = quit] ${N}" key
  case "$key" in q) echo; exit 0 ;; s) return ;; esac
  eval "$1"
  printf '%s[exit code %s]%s\n' "$D" "$?" "$N"
}

# make sure the lab is in the state the demo expects
missing=""
for f in root/root.pem issuing/issuing.pem server/server.pem server/bad.pem \
         issuing/issuing.crl nginx.conf restore-test/test.sig handin/config/pki.cnf; do
  [ -e "$f" ] || { echo "missing: $f"; missing=1; }
done
[ -d tokens ] || { echo "missing: tokens/ (run: mv tokens.original tokens)"; missing=1; }
[ -z "$missing" ] || exit 1

sudo -v   # ask for the sudo password now, so it doesn't interrupt the demo
trap '[ -f "$LAB/nginx.pid" ] && sudo nginx -c "$LAB/nginx.conf" -s stop 2>/dev/null' EXIT

part1() {
  title "1. The safes"
  say "I made two SoftHSM tokens, one for the Root CA and one for the Issuing CA."
  run 'softhsm2-util --show-slots | grep -E "Slot|Label"'
  say "Each token holds one key pair, generated inside it. The PIN prompt is hidden."
  run 'pkcs11-tool --module /usr/lib/softhsm/libsofthsm2.so --token-label RootCA --login --list-objects'
  say "There is no root key file on disk. Only the certificate, and the CA's record books."
  run 'ls root/'
  say "OpenSSL finds the key through a PKCS#11 URI instead of a file path."
  run 'grep private_key handin/config/pki.cnf'
  next
}

part2() {
  title "2. The chain"
  say "The Root signed itself, so subject and issuer are the same. pathlen:1 means it can create one level of CA."
  run 'openssl x509 -in root/root.pem -noout -subject -issuer -ext basicConstraints,keyUsage'
  say "The Issuing CA was signed by the Root. pathlen:0 means it can only issue end certificates."
  run 'openssl x509 -in issuing/issuing.pem -noout -subject -issuer -ext basicConstraints,keyUsage'
  run 'openssl verify -CAfile root/root.pem issuing/issuing.pem'
  next
}

part3() {
  title "3. The server certificate"
  say "Issued by the Issuing CA. The SAN is what browsers check, and serverAuth limits what it can be used for."
  run 'openssl x509 -in server/server.pem -noout -subject -issuer -ext subjectAltName,extendedKeyUsage'
  run 'openssl verify -CAfile root/root.pem -untrusted issuing/issuing.pem server/server.pem'
  say "Now serve it with nginx on port 8443."
  run 'sudo nginx -c "$LAB/nginx.conf"'
  say "Trusting my Root: this works."
  run 'curl --cacert root/root.pem --resolve server.pki.local:8443:127.0.0.1 https://server.pki.local:8443'
  say "Not trusting it: this fails, because the server never sends the Root."
  run 'curl --resolve server.pki.local:8443:127.0.0.1 https://server.pki.local:8443'
  run 'sudo nginx -c "$LAB/nginx.conf" -s stop'
  next
}

part4() {
  title "4. Revocation"
  say "The CA's record book. V means valid, R means revoked."
  run 'cat issuing/index.txt'
  say "Same check on two certificates. The real server certificate passes."
  run 'openssl verify -crl_check -CAfile root/root.pem -untrusted issuing/issuing.pem -CRLfile issuing/issuing.crl server/server.pem'
  say "The revoked one fails. That failure is the point."
  run 'openssl verify -crl_check -CAfile root/root.pem -untrusted issuing/issuing.pem -CRLfile issuing/issuing.crl server/bad.pem'
  say "This is the CRL itself, signed by the Issuing CA's key in the HSM."
  run 'openssl crl -in issuing/issuing.crl -noout -text | grep -E -A3 "Revoked Certificates"'
  next
}

part5() {
  title "5. Backup and restore"
  say "The backup is the token folder, encrypted with gpg. These are the hashes I recorded."
  run 'ls -la backup/'
  run 'cat backup/hashes.txt'
  say "I renamed the original tokens away, then restored from the backup into a clean folder. Both tokens came back."
  run 'SOFTHSM2_CONF="$LAB/restore-test/softhsm2.conf" softhsm2-util --show-slots | grep Label'
  say "With the restored key I signed a file. Here I check it against the certificate I made before the 'disaster'."
  run 'openssl dgst -sha384 -verify restore-test/issuing.pub -signature restore-test/test.sig restore-test/test.txt'
  next
}

part6() {
  title "6. What I'd change in production"
  cat <<'TXT'

  - PINs are in a config for the lab. Never do that for real.
  - SoftHSM is software. A real HSM can't be backed up by copying files.
  - The Root should be offline after signing the Issuing CA.
  - The CRL URL points at localhost and nothing serves it. A real setup needs
    a published CRL or OCSP.
  - Use short-lived server certificates.
TXT
  next
}

while true; do
  title "PKI lab demo"
  cat <<'MENU'

  1  The safes
  2  The chain
  3  The server certificate
  4  Revocation
  5  Backup and restore
  6  What I'd change
  a  All of it, in order
  q  Quit

MENU
  read -r -p "Pick one: " c
  case "$c" in
    1) part1 ;; 2) part2 ;; 3) part3 ;; 4) part4 ;; 5) part5 ;; 6) part6 ;;
    a) part1; part2; part3; part4; part5; part6 ;;
    q) exit 0 ;;
  esac
done

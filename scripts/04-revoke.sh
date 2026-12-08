#!/usr/bin/env bash
# Act 4: issue a second certificate, revoke it, prove it now fails.
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); source "$HERE/env.sh"
CHECK="openssl verify -crl_check -CAfile root/root.pem -untrusted issuing/issuing.pem -CRLfile issuing/issuing.crl"
openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -propquery "provider=default" -out server/bad.key
openssl req -new -key server/bad.key -subj "/O=PKI Lab/CN=bad.pki.local" -out server/bad.csr
openssl ca -name issuing_ca -extensions v3_test -notext -batch -in server/bad.csr -out server/bad.pem
openssl ca -name issuing_ca -gencrl -out issuing/issuing.crl
$CHECK server/bad.pem
openssl ca -name issuing_ca -revoke server/bad.pem -crl_reason keyCompromise
openssl ca -name issuing_ca -gencrl -out issuing/issuing.crl
if $CHECK server/bad.pem; then echo "FAIL: revoked cert still validates"; exit 1; else echo "PASS: revoked cert rejected"; fi
$CHECK server/server.pem

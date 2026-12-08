#!/usr/bin/env bash
# Act 2: the Root signs itself, then signs the Issuing CA.
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); source "$HERE/env.sh"
for d in root issuing; do
  mkdir -p $d/newcerts; touch $d/index.txt; echo 1000 > $d/serial; echo 1000 > $d/crlnumber
done
RKEY="pkcs11:token=RootCA;object=root-key;type=private;pin-value=$ROOT_PIN"
IKEY="pkcs11:token=IssuingCA;object=issuing-key;type=private;pin-value=$ISSUING_PIN"
openssl req -new -x509 -days 3650 -sha384 -key "$RKEY" -subj "/O=PKI Lab/CN=PKI Lab Root CA" -extensions v3_root -out root/root.pem
openssl req -new -sha384 -key "$IKEY" -subj "/O=PKI Lab/CN=PKI Lab Issuing CA" -out issuing/issuing.csr
openssl ca -name root_ca -extensions v3_issuing -notext -batch -in issuing/issuing.csr -out issuing/issuing.pem
openssl verify -CAfile root/root.pem issuing/issuing.pem

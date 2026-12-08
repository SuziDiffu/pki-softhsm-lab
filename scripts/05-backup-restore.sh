#!/usr/bin/env bash
# Act 5: back up the tokens, lose them, restore them, prove the keys work.
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); source "$HERE/env.sh"
: "${BACKUP_PASS:?export BACKUP_PASS first}"
tar -czf backup/pki-backup.tar.gz tokens softhsm2.conf root issuing
gpg --batch --pinentry-mode loopback --passphrase "$BACKUP_PASS" --symmetric --cipher-algo AES256 \
    -o backup/pki-backup.tar.gz.gpg backup/pki-backup.tar.gz
rm backup/pki-backup.tar.gz
sha256sum backup/pki-backup.tar.gz.gpg root/root.pem | tee backup/hashes.txt

mv tokens tokens.disaster                      # the "disaster"
mkdir -p restore-test
gpg --batch --pinentry-mode loopback --passphrase "$BACKUP_PASS" --decrypt \
    -o restore-test/pki-backup.tar.gz backup/pki-backup.tar.gz.gpg
tar -xzf restore-test/pki-backup.tar.gz -C restore-test
echo "directories.tokendir = $LAB/restore-test/tokens" > restore-test/softhsm2.conf
export SOFTHSM2_CONF="$LAB/restore-test/softhsm2.conf"
softhsm2-util --show-slots | grep Label

echo "restore test" > restore-test/test.txt
openssl dgst -sha384 -sign "pkcs11:token=IssuingCA;object=issuing-key;type=private;pin-value=$ISSUING_PIN" \
    -out restore-test/test.sig restore-test/test.txt
openssl x509 -in issuing/issuing.pem -pubkey -noout > restore-test/issuing.pub
openssl dgst -sha384 -verify restore-test/issuing.pub -signature restore-test/test.sig restore-test/test.txt

openssl ca -name issuing_ca -gencrl -out issuing/restored.crl
if openssl verify -crl_check -CAfile root/root.pem -untrusted issuing/issuing.pem -CRLfile issuing/restored.crl server/bad.pem
then echo "FAIL"; else echo "PASS: restored key signed a CRL that still rejects the revoked cert"; fi
mv tokens.disaster tokens                      # put the lab back

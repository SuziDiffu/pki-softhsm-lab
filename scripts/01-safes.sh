#!/usr/bin/env bash
# Act 1: build two safes (tokens) and put a key inside each.
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); source "$HERE/env.sh"
mkdir -p root issuing server backup tokens
echo "directories.tokendir = $LAB/tokens" > softhsm2.conf
cp "$HERE/../config/pki.cnf" pki.cnf
softhsm2-util --init-token --free --label RootCA    --so-pin "$SO_PIN" --pin "$ROOT_PIN"
softhsm2-util --init-token --free --label IssuingCA --so-pin "$SO_PIN" --pin "$ISSUING_PIN"
pkcs11-tool --module "$P11MOD" --token-label RootCA    --login --pin "$ROOT_PIN"    --keypairgen --key-type EC:secp384r1 --label root-key    --id 01
pkcs11-tool --module "$P11MOD" --token-label IssuingCA --login --pin "$ISSUING_PIN" --keypairgen --key-type EC:secp384r1 --label issuing-key --id 02

# Shared setup. Sourced by every script.
export LAB="${LAB:-$HOME/pki-lab-rerun}"
export SOFTHSM2_CONF="$LAB/softhsm2.conf"
export OPENSSL_CONF="$LAB/pki.cnf"
export P11MOD=/usr/lib/softhsm/libsofthsm2.so
: "${SO_PIN:?export SO_PIN first}" "${ROOT_PIN:?export ROOT_PIN first}" "${ISSUING_PIN:?export ISSUING_PIN first}"
export ROOT_PIN ISSUING_PIN
set -euo pipefail
mkdir -p "$LAB"
cd "$LAB"

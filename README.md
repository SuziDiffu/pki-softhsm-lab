# Two Safes, One Chain of Trust

A two-tier PKI (Root CA + Issuing CA) with both CA private keys held in
SoftHSM, a server certificate served over TLS, a revoked certificate that
fails validation, and a token backup that is restored and proven.

- `WRITEUP.md`: the one-page write-up of the chain and my choices
- `WALKTHROUGH.md`: run sheet for the 10-minute walkthrough
- `config/pki.cnf`: OpenSSL config (PINs come from environment variables)
- `scripts/`: one script per stage, 01 to 05

## Re-run it
Needs Ubuntu (or WSL2), softhsm2, opensc, openssl 3.x, pkcs11-provider, nginx, gpg.

    export SO_PIN=1234 ROOT_PIN=1234 ISSUING_PIN=1234 BACKUP_PASS=labonly
    for s in scripts/0*.sh; do $s || break; done

This builds a fresh lab in ~/pki-lab-rerun. Lab PINs only; never use these
values for anything real.

## Walkthrough video
<<add link here>>

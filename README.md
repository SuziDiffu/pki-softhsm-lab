# PKI lab with SoftHSM

This is my build for the PKI learning path. I set up a Root CA and an Issuing CA on my laptop, with both private keys kept inside SoftHSM. I then issued a server certificate from that chain, revoked a second certificate and checked it fails, and backed up the tokens and restored them to prove the keys still work.

I did it on Windows, using Ubuntu under WSL2.

## What's in here

- `scripts/` has one script for each part, numbered 01 to 05
- `config/pki.cnf` is the OpenSSL config the scripts use

## Requirements

You need softhsm2, opensc, openssl 3, pkcs11-provider, nginx and gpg installed.

## Security and credentials

Security-sensitive credentials are kept outside this repository.

- SoftHSM token PINs are not committed to Git.
- The backup encryption passphrase is not stored in the repository.
- Credentials are supplied through environment variables when running the scripts.
- Private CA keys remain protected within the SoftHSM token store.

Before running the scripts, configure the required environment variables using your own lab credentials. Do not use example PINs or passphrases for an existing token store.

## Reproducing the lab

The scripts are numbered sequentially from `01` to `05`, corresponding to the main stages of the PKI implementation.

Review each script and its configuration before execution. Run the stages in order, checking the output at each stage before proceeding.

The scripts use `~/pki-lab-rerun` as their working directory to keep the reproduction separate from the original lab environment.

# PKI Implementation Using OpenSSL and SoftHSM

## Overview

The environment consists of a Root Certificate Authority and an Issuing Certificate Authority, with their private keys stored in separate SoftHSM2 tokens through the PKCS#11 interface.

The implementation covers certificate generation and issuance, certificate chain validation, certificate revocation, and encrypted backup and restoration.

The lab was implemented on Windows 11 using Ubuntu through Windows Subsystem for Linux 2 (WSL2).

## Repository Structure

- `scripts/` – Implementation scripts covering the different stages of the PKI setup.
- `config/` – OpenSSL configuration files used in the implementation.

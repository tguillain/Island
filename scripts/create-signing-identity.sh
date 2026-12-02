#!/bin/zsh
set -euo pipefail

identity="Island Local Signing"
local_config="$(cd "$(dirname "$0")/.." && pwd)/Config/Signing.local.xcconfig"
keychain="$HOME/Library/Keychains/login.keychain-db"

if ! security find-certificate -c "$identity" "$keychain" >/dev/null 2>&1; then
    work="$(mktemp -d)"
    trap 'rm -rf "$work"' EXIT
    cat > "$work/openssl.cnf" <<CONFIG
[req]
distinguished_name = subject
prompt = no
x509_extensions = code_signing
[subject]
CN = $identity
[code_signing]
basicConstraints = critical, CA:FALSE
keyUsage = critical, digitalSignature
extendedKeyUsage = critical, codeSigning
CONFIG
    openssl req -x509 -newkey rsa:2048 -nodes -days 3650 -config "$work/openssl.cnf" \
        -keyout "$work/key.pem" -out "$work/cert.pem" 2>/dev/null
    transfer_password="$(openssl rand -hex 16)"
    openssl pkcs12 -export -inkey "$work/key.pem" -in "$work/cert.pem" -name "$identity" \
        -out "$work/identity.p12" -passout "pass:$transfer_password"
    security import "$work/identity.p12" -k "$keychain" -P "$transfer_password" -T /usr/bin/codesign >/dev/null
    echo "Created the \"$identity\" certificate in the login keychain."
fi

echo "CODE_SIGN_IDENTITY = $identity" > "$local_config"
echo "Builds now sign with \"$identity\"."

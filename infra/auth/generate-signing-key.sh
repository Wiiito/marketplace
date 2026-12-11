#!/bin/sh
# Creates the JWT signing key (RSA 3072, PKCS#8 PEM) before the auth service starts.
# The service never generates it itself: it refuses to start without one.
# Keeps an existing key (only fixes its ownership), so the same key survives restarts.
set -eu

KEY_PATH="${AUTH_SIGNING_KEY_PATH:-/var/lib/auth/keys/signing-key.pem}"
OWNER="${AUTH_SIGNING_KEY_OWNER:-10001:10001}"

dir=$(dirname "$KEY_PATH")

if [ -s "$KEY_PATH" ]; then
  # Keep ownership in step with the service user, e.g. for keys created by older images.
  chown "$OWNER" "$dir" "$KEY_PATH"
  chmod 700 "$dir"
  chmod 600 "$KEY_PATH"
  echo "Signing key already present at $KEY_PATH"
  exit 0
fi

mkdir -p "$dir"
umask 077
tmp=$(mktemp "$dir/.signing-key.XXXXXX")
openssl genpkey -quiet -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out "$tmp"
chown "$OWNER" "$dir" "$tmp"
chmod 700 "$dir"
chmod 600 "$tmp"
mv "$tmp" "$KEY_PATH"
echo "Generated signing key at $KEY_PATH"

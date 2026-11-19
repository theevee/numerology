#!/bin/zsh
# Creates the Play upload keystore and android/key.properties.
# The password is typed here and never printed or stored anywhere else.
set -e

KS="$HOME/keystores/nimit-upload.jks"
PROPS="$(cd "$(dirname "$0")/.." && pwd)/android/key.properties"

if [[ -e "$KS" ]]; then
  echo "A keystore already exists at $KS. Not overwriting it."
  exit 1
fi

KEYTOOL=keytool
if ! command -v keytool >/dev/null 2>&1 || ! keytool -help >/dev/null 2>&1; then
  KEYTOOL="/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool"
fi

while true; do
  read -s "P1?Choose a keystore password (min 6 chars): "; echo
  read -s "P2?Type it again: "; echo
  if [[ "$P1" != "$P2" ]]; then echo "Passwords don't match, try again."; continue; fi
  if (( ${#P1} < 6 )); then echo "Too short, try again."; continue; fi
  break
done

mkdir -p "$HOME/keystores"
"$KEYTOOL" -genkeypair -keystore "$KS" -storetype JKS \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload \
  -storepass "$P1" -keypass "$P1" -dname "CN=Nimit, O=BlissByte"

umask 077
cat > "$PROPS" <<EOF
storePassword=$P1
keyPassword=$P1
keyAlias=upload
storeFile=$KS
EOF
unset P1 P2

echo
echo "Done."
echo "Keystore:       $KS"
echo "key.properties: $PROPS"
echo "Back up the keystore and its password somewhere safe."

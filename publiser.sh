#!/usr/bin/env bash
# SKIRR – publiser ny APK til GitHub. Kassa/Victa henter latest.json herfra og installerer om natta (kl. 01–05).
# Bruk:  ./publiser.sh pos   skirr-express-pos-1.2.0.apk    [--straks]
#        ./publiser.sh victa skirr-express-victa-1.0.21.apk [--straks]
# Krever gh (innlogget), aapt2/aapt eller apkanalyzer for å lese versionCode.
set -euo pipefail
APP="${1:?pos eller victa}"; APK="${2:?APK-fil}"; URGENT=false; [ "${3:-}" = "--straks" ] && URGENT=true
case "$APP" in pos) DIR=skirr-pos; PKG=no.skirr.kiosk;; victa) DIR=skirr-victa; PKG=no.skirr.express.victa;; *) echo "pos eller victa"; exit 1;; esac
BADGE=$(aapt2 dump badging "$APK" 2>/dev/null || aapt dump badging "$APK")
P=$(echo "$BADGE" | sed -n "s/.*package: name='\([^']*\)'.*/\1/p" | head -1)
VC=$(echo "$BADGE" | sed -n "s/.*versionCode='\([0-9]*\)'.*/\1/p" | head -1)
VN=$(echo "$BADGE" | sed -n "s/.*versionName='\([^']*\)'.*/\1/p" | head -1)
[ "$P" = "$PKG" ] || { echo "Feil pakke: $P (forventet $PKG)"; exit 1; }
OLD=$(sed -n 's/.*"versionCode":\([0-9]*\).*/\1/p' "$DIR/latest.json" 2>/dev/null || echo 0)
[ "${OLD:-0}" -lt "$VC" ] || { echo "versionCode $VC er ikke høyere enn publisert $OLD"; exit 1; }
BASE=$(basename "$APK"); TAG="$APP-$VN"; SHA=$(sha256sum "$APK" | cut -d' ' -f1)
if gh release view "$TAG" --repo SKIRRAS/skirr-updates >/dev/null 2>&1; then
  # Lagt ut til test tidligere: samme fil må ligge der
  HAR=$(gh release view "$TAG" --repo SKIRRAS/skirr-updates --json assets --jq ".assets[]|select(.name==\"$BASE\")|.digest")
  [ "$HAR" = "sha256:$SHA" ] || { echo "$TAG finnes fra før med en annen fil"; exit 1; }
else
  gh release create "$TAG" "$APK" --repo SKIRRAS/skirr-updates --title "$APP $VN" --notes "versionCode $VC · sha256 $SHA"
fi
URL="https://github.com/SKIRRAS/skirr-updates/releases/download/$TAG/$BASE"
printf '{"versionCode":%s,"versionName":"%s","apk":"%s","sha256":"%s","urgent":%s,"published":"%s"}\n' "$VC" "$VN" "$URL" "$SHA" "$URGENT" "$(date -Iseconds)" > "$DIR/latest.json"
git add "$DIR/latest.json"; git commit -qm "$APP $VN (versionCode $VC)$($URGENT && echo ' – straks')"; git push -q origin main
# Fast lenke til siste versjon: releases/download/<app>-siste/skirr-express-<app>.apk
FIXED_TAG="$APP-siste"; TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT; FIXED="$TMP/skirr-express-$APP.apk"; cp "$APK" "$FIXED"
NOTES="Fast lenke til siste versjon. Nå: $VN · versionCode $VC · sha256 $SHA"
if gh release view "$FIXED_TAG" --repo SKIRRAS/skirr-updates >/dev/null 2>&1; then
  gh release upload "$FIXED_TAG" "$FIXED" --clobber --repo SKIRRAS/skirr-updates
  gh release edit "$FIXED_TAG" --notes "$NOTES" --repo SKIRRAS/skirr-updates >/dev/null
else
  gh release create "$FIXED_TAG" "$FIXED" --latest=false --title "$APP – siste versjon" --notes "$NOTES" --repo SKIRRAS/skirr-updates
fi
echo "Publisert $APP $VN → $DIR/latest.json"; cat "$DIR/latest.json"

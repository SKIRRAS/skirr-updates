# SKIRR Express – oppdateringer

Kassa (`no.skirr.kiosk`, 1.2.0+) og Victa (`no.skirr.express.victa`, 1.0.21+) sjekker
`skirr-pos/latest.json` / `skirr-victa/latest.json` her 1,5 min etter oppstart og hvert 30. minutt.
Ny versjon installeres kl. 01–05, straks ved `"urgent": true`, eller via «Installer nå» i innstillingene.
APK-ene ligger som release-vedlegg. Appen sjekker SHA-256, og Android godtar bare APK-er signert med SKIRR-nøklene.
skirr-server (Tailscale) er reserve for kassa.

Publiser: `./publiser.sh pos skirr-express-pos-1.2.0.apk [--straks]` eller `./publiser.sh victa <apk> [--straks]`.

## Fast lenke til siste versjon
`publiser.sh` legger også APK-en på en adresse som ikke endrer seg:
https://github.com/SKIRRAS/skirr-updates/releases/download/pos-siste/skirr-express-pos.apk (Victa: `victa-siste/skirr-express-victa.apk`).
Ikke bruk `releases/latest`: repoet deles av kassa og Victa, så den kan peke på feil app.
I Scalefusion: last opp APK-fila, eller bruk versjonslenken (`pos-1.2.3`). En lenke der innholdet byttes kan gi feil ved nedlasting på enhetene.

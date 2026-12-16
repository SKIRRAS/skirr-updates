# SKIRR Express – oppdateringer

Kassa (`no.skirr.kiosk`, 1.2.0+) og Victa (`no.skirr.express.victa`, 1.0.21+) sjekker
`skirr-pos/latest.json` / `skirr-victa/latest.json` her 1,5 min etter oppstart og hvert 30. minutt.
Ny versjon installeres kl. 01–05, straks ved `"urgent": true`, eller via «Installer nå» i innstillingene.
APK-ene ligger som release-vedlegg. Appen sjekker SHA-256, og Android godtar bare APK-er signert med SKIRR-nøklene.
skirr-server (Tailscale) er reserve for kassa.

Publiser: `./publiser.sh pos skirr-express-pos-1.2.0.apk [--straks]` eller `./publiser.sh victa <apk> [--straks]`.

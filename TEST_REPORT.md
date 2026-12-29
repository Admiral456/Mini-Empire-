# Mini Empire v0.6.0 – testovací report

## Poslední úspěšný Android build
- GitHub Actions run: <https://github.com/Admiral456/Mini-Empire-/actions/runs/52551094776>
- Godot: 4.4.1
- Import a parsování projektu: **success**
- Smoke testy: **success**
- Android export ARM64: **success**
- APK: `build/MiniEmpire.apk`, přibližně 27 MB
- Debug signing: podpis vytvořen a ověřen
- Artifact: [MiniEmpire-v0.6.0-Android-ARM64-debug](https://github.com/Admiral456/Mini-Empire-/actions/runs/52551094776/artifacts/18157491476)
- Platnost artifactu do 28. ledna 2027.

## Ověřené herní systémy
- Čtyři sezóny a přechody po 24 herních dnech.
- Výchozí město, obyvatelstvo a vylepšování budov.
- Zakázky a odměny.
- Denní ekonomika, dynamický trh a prodej chleba.
- Bankovní úvěr, denní úrok a splácení.
- Ukládání a načítání postupu.
- Hledání propojených silničních tras a validita dopravních cest.
- Stavební fáze a nové assety restaurace a kanceláře.
- Všechny budovy používají lokální SVG assety.

## Sezónní grafika
Sezónní barvy trávy a stromů se mění podle herního dne. Květy, listí a sněhové akcenty jsou vykreslovány lokálně přímo v Godotu; nejsou potřeba vzdálené ani externí assety.

## Android konfigurace
- ARM64 only.
- Landscape.
- Internet permission disabled.
- ETC2/ASTC texture import enabled.
- Debug-signed APK určené pro ruční instalaci, ne pro Google Play release.

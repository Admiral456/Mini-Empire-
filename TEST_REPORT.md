# Mini Empire v0.5.4 – testovací report

## Poslední úspěšný Android build
- GitHub Actions run: <https://github.com/Admiral456/Mini-Empire-/actions/runs/52550218099>
- Godot: 4.4.1
- Import a parsování projektu: **success**
- Smoke testy: **success**
- Android export: **success**
- APK: `build/MiniEmpire.apk`, 27 MB
- Debug signing: podpis vytvořen a ověřen
- Artifact ID z prvního úspěšného exportu: `18157272085`

Název artifactu se v následujících bězích automaticky odvozuje z `config/version` v `project.godot`.

## Ověřené herní systémy
- Výchozí město, obyvatelstvo a vylepšování.
- Městské zakázky a vyzvednutí odměn.
- Denní ekonomika, dynamická cena chleba a prodej zásob.
- Bankovní úvěr, výpočet úroku a ruční splacení.
- Lokální uložení a obnovení zůstatku.
- Hledání cest po propojených silnicích a validita tras vozidel.
- Stavební fáze a dokončení kancelářské budovy.
- Lokální SVG assety restaurace a kanceláře.

## Android konfigurace
- ARM64 only.
- Landscape.
- Internet permission disabled.
- ETC2/ASTC texture import enabled.
- Debug-signed APK určené pro ruční instalaci, ne pro Google Play release.

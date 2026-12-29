# Mini Empire v0.5.3 – testovací report

## Automatická kontrola a Android export
GitHub Actions workflow `.github/workflows/godot-check.yml`:
1. Stáhne zdrojový snapshot přes GitHub API.
2. Nastaví JDK 17 a Android SDK/NDK.
3. Nainstaluje Godot 4.4.1 včetně exportních šablon.
4. Importuje a parsuje projekt.
5. Spustí smoke testy.
6. Vytvoří ARM64 debug-signed APK a nahraje jej jako artifact na 30 dní.

## Pokryté smoke testy
- Výchozí město, obyvatelstvo a vylepšování.
- Městské zakázky a vyzvednutí odměn.
- Denní ekonomika, dynamická cena chleba a prodej zásob.
- Bankovní úvěr, výpočet úroku a ruční splacení.
- Lokální uložení a obnovení zůstatku.
- Hledání cest po propojených silnicích a validita tras vozidel.
- Stavební fáze a dokončení kancelářské budovy.
- Lokální SVG assety restaurace a kanceláře.

## Android export
Export je pouze ARM64 a debug-podepsaný pro ruční instalaci. Nepoužívá internetové oprávnění. Není to release podpis pro Google Play.

## Omezení
APK bude považováno za hotové až po úspěšném běhu nové Android exportní úlohy a ověření nahraného artifactu.

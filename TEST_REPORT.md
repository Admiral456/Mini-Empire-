# Mini Empire v0.5.4 – testovací report

## Automatická kontrola a Android export
GitHub Actions workflow:
1. Stáhne zdrojový snapshot přes GitHub API.
2. Nastaví JDK 17 a Android SDK/NDK/CMake.
3. Nainstaluje Godot 4.4.1 a exportní šablony.
4. Importuje a parsuje projekt.
5. Spustí smoke testy.
6. Vytvoří ARM64 debug-signed APK a nahraje jej jako artifact na 30 dní.

## Pokryté smoke testy
- Výchozí město, obyvatelstvo a vylepšování.
- Zakázky, trh, dynamická cena chleba.
- Bankovní úvěr, výpočet úroku a ruční splacení.
- Lokální uložení a obnovení zůstatku.
- Hledání cest po propojených silnicích a validita tras vozidel.
- Stavební fáze a dokončení kancelářské budovy.
- Lokální SVG assety restaurace a kanceláře.

## Android export
Export je pouze ARM64 a debug-podepsaný pro ruční instalaci. Nepoužívá internetové oprávnění. Android export zapíná ETC2/ASTC kompresi textur. Není to release podpis pro Google Play.

## Omezení
APK bude považováno za hotové až po úspěšném běhu Android exportní úlohy a ověření nahraného artifactu.

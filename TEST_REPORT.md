# Mini Empire v0.5.2 – testovací report

## Poslední automatický běh
<https://github.com/Admiral456/Mini-Empire-/actions/runs/52548823313>

- GitHub Actions: **success**
- Engine: Godot 4.4.1
- Import a parsování projektu: **success**
- Smoke testy: **success**
- Výstup: `Mini Empire smoke tests passed.`

## Pokryté testy
- Výchozí město, obyvatelstvo a vylepšování.
- Městské zakázky a vyzvednutí odměn.
- Denní ekonomika, dynamická cena chleba a prodej zásob.
- Bankovní úvěr, výpočet úroku a ruční splacení.
- Lokální uložení a obnovení zůstatku.
- Hledání cest po propojených silnicích.
- Ověření, že všechna vozidla mají platnou trasu pouze po postavených silnicích.
- Stavební fáze a dokončení kancelářské budovy po čtyřech herních dnech.
- Přítomnost lokálních SVG assetů restaurace a kancelářské budovy.

## Statické kontroly
- Všechny herní obrázky jsou lokální SVG soubory.
- Hra nepoužívá vzdálené URL, CDN, webové fonty, JavaScript ani localStorage.
- Ukládání používá `FileAccess` a cestu `user://mini_empire_save.json`.
- Android export preset je landscape, ARM64 a `permissions/internet=false`.

## Omezení
APK zatím nebylo exportováno ani testováno na fyzickém telefonu. K tomu jsou potřeba Android SDK/JDK a exportní šablony Godotu.

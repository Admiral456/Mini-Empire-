# Mini Empire v0.5.0 – testovací report

## Automatická kontrola na GitHubu
Workflow `.github/workflows/godot-check.yml`:
1. Stáhne přes GitHub API zdrojový ZIP konkrétního commitu.
2. Importuje a parsuje projekt přes Godot headless editor.
3. Spouští `tests/smoke_test.gd`.

## Pokryté smoke testy
- Načtení hlavní scény a vytvoření výchozího města.
- Vylepšení domu, zakázky, denní ekonomika a dynamická cena chleba.
- Bankovní úvěr, výpočet úroku a ruční splacení.
- Lokální uložení a obnovení zůstatku.
- Vyhledání cesty po propojené silniční síti.
- Ověření, že všechna vozidla mají platnou trasu pouze po postavených silnicích.
- Vznik staveniště, odpočet stavebních dní a dokončení kancelářské budovy.
- Přítomnost lokálních SVG assetů restaurace a kancelářské budovy.

## Statické kontroly
- Všechny herní obrázky jsou lokální SVG soubory.
- Hra nepoužívá vzdálené URL, CDN, webové fonty, JavaScript ani localStorage.
- Ukládání používá `FileAccess` a cestu `user://mini_empire_save.json`.
- Android export preset je landscape, ARM64 a `permissions/internet=false`.

## Omezení
APK zatím nebylo exportováno ani testováno na fyzickém telefonu. K tomu jsou potřeba Android SDK/JDK a exportní šablony Godotu.

# Mini Empire v0.5.2 – testovací report

## Automatická kontrola
Workflow <https://github.com/Admiral456/Mini-Empire-/actions> ověřuje:
1. Import a parsování projektu přes Godot 4.4.1.
2. Smoke testy ekonomiky, banky, dopravy, konstrukce a lokálních assetů.
3. Smoke test má časový limit a ukončí se ihned, když se herní skript nenačte.

## Pokryté testy
- Výchozí město, obyvatelstvo a vylepšování.
- Zakázky, trh, dynamická cena chleba.
- Bankovní úvěr, úrok a splácení.
- Ukládání a načítání.
- Hledání tras a kontrola, že vozidla používají jen existující silnice.
- Stavební fáze a dokončení kancelářské budovy.
- Lokální SVG assety restaurace a kanceláře.

## Omezení
APK zatím nebylo exportováno ani testováno na fyzickém telefonu. K tomu jsou potřeba Android SDK/JDK a exportní šablony Godotu.

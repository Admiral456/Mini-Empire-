# Mini Empire v0.5.1 – testovací report

## Poslední automatický běh
Aktuální kontrola: <https://github.com/Admiral456/Mini-Empire-/actions>

Workflow nejprve importuje projekt v Godot 4.4.1 a potom spouští smoke test s limitem 90 sekund. Test vypisuje jednotlivé fáze pro snazší diagnostiku.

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

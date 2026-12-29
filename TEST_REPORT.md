# Mini Empire v0.6.0 – testovací report

## Automatické kontroly
GitHub Actions workflow importuje projekt v Godot 4.4.1, spouští smoke testy a exportuje Android ARM64 debug APK jako artifact.

## Pokryté testy
- Čtyři sezóny a přechody po 24 herních dnech.
- Výchozí město, obyvatelstvo a vylepšování budov.
- Zakázky a odměny.
- Denní ekonomika, dynamický trh a prodej chleba.
- Bankovní úvěr, denní úrok a splácení.
- Ukládání a načítání postupu.
- Hledání propojených silničních tras a validita dopravních cest.
- Stavební fáze a nové assety restaurace a kanceláře.

## Sezónní grafika
Sezónní barvy trávy a stromů jsou generovány lokálně podle herního dne. Květy, listí a sněhové akcenty jsou kresleny přímo v Godotu; nejsou potřeba žádné nové vzdálené ani externí assety.

## Android
Workflow vytváří debug APK pro ARM64 a ukládá jej mezi GitHub Actions artifacts na 30 dní. APK není release build pro Google Play.

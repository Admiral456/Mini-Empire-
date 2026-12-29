# Mini Empire v0.4 – testovací report

## Automatická kontrola na GitHubu
Workflow `.github/workflows/godot-check.yml`:
1. Stáhne přes GitHub API zdrojový ZIP konkrétního commitu.
2. Importuje a parsuje projekt přes Godot headless editor.
3. Spouští `tests/smoke_test.gd`.

Poslední dokončený běh před bankovní aktualizací: **úspěšný** – Godot 4.4.1 importoval projekt a smoke testy prošly. Aktuální v0.4 commit spouští novou kontrolu.

## Pokryté smoke testy
- Načtení hlavní scény a vytvoření výchozího města.
- Výchozí počet obyvatel.
- Vylepšení domu a odečtení ceny.
- Čtyři městské zakázky a vyzvednutí odměny.
- Denní ekonomika, dynamická cena chleba a prodej zásob.
- Čerpání úvěru 25 000 Kč.
- Výpočet denního úroku 1,2 % (300 Kč z úvěru 25 000 Kč).
- Ruční splacení úvěru.
- Lokální uložení a obnovení zůstatku.

## Statické kontroly
- Všechny budovy používají lokální SVG soubory.
- Hra nepoužívá vzdálené URL, CDN, webové fonty, JavaScript ani localStorage.
- Ukládání používá `FileAccess` a cestu `user://mini_empire_save.json`.
- Android export preset je landscape, ARM64 a `permissions/internet=false`.

## Omezení
APK nebylo v tomto prostředí exportováno ani testováno na fyzickém telefonu. K tomu jsou potřeba Android SDK/JDK a exportní šablony Godotu.

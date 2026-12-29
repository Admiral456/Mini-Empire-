# Mini Empire v0.4.0 – testovací report

## Poslední automatický běh
<https://github.com/Admiral456/Mini-Empire-/actions/runs/52516928986>

- GitHub Actions: **success**
- Engine: Godot 4.4.1
- Import a parsování projektu: **success**
- Smoke testy: **success**
- Výstup: `Mini Empire smoke tests passed.`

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
Godot projekt je ověřený headless testem, ale APK nebylo v tomto prostředí exportováno ani testováno na fyzickém telefonu. K tomu jsou potřeba Android SDK/JDK a exportní šablony Godotu.

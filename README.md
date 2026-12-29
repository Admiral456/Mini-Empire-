# Mini Empire

**Nativní offline izometrická ekonomická strategie pro Android, vytvořená v Godot 4.**

## Stav projektu
Prototyp v0.5.1. Projekt je samostatná Godot aplikace — nejde o HTML/PWA a neotevírá webový prohlížeč. Ukládání používá interní cestu `user://mini_empire_save.json`; Android internetové oprávnění je vypnuté.

## Funkce
- Barevné izometrické město s vlastní sadou lokálních SVG ilustrací budov.
- Stavění silnic a budov, výběr, demolice a vylepšování.
- Úrovně hráče, XP a postupné odemykání budov.
- Budovy s úrovněmi 1–5, kapacitou, výnosy a provozními náklady.
- Obyvatelé, zaměstnanci a energetická bilance.
- Výrobní řetězec farma → pekárna → obchod.
- Proměnlivá cena chleba podle poptávky a skladových zásob.
- Městské zakázky s odměnami v penězích a XP.
- Bankovní úvěry do 100 000 Kč, úrok 1,2 % za den a ruční splácení.
- Samostatný finanční přehled s tržbami, výdaji, pracovní silou a energií.
- Silniční síť s hledáním tras po skutečně propojených silnicích.
- Doprava: osobní auta, taxi, dodávky, zásobovací vozy, kamiony a autobusy.
- Stavební fáze s lešením a postupem; nové budovy se zapojí do města až po dokončení.
- Dvě nové stavby: restaurace a kancelářská budova.
- Vizuální doplňky budov podle úrovně vylepšení.
- Ukládání postupu lokálně v zařízení.

## Otevření projektu
1. Nainstaluj Godot 4.4.1 nebo novější řadu Godot 4.
2. Otevři Godot Project Manager a zvol **Import**.
3. Vyber soubor `project.godot` v kořenové složce tohoto repozitáře.
4. Spusť projekt klávesou F6 nebo F5.

## Android APK
V projektu je připraven exportní preset Android ARM64. Pro export je nutné nainstalovat exportní šablony Godotu a nastavit Android SDK/JDK v editoru. APK nebylo sestaveno v tomto pracovním prostředí. GitHub Actions provádí headless načtení projektu a základní smoke test.

## Dokumentace
- [Vizuální směr](docs/ART_DIRECTION.md)
- [Postup a levelování](docs/PROGRESSION.md)
- [Změny](CHANGELOG.md)
- [Testovací report](TEST_REPORT.md)

Všechny herní obrázky jsou lokální SVG soubory v `assets/buildings/`. Hra nevyužívá vzdálené URL, obrázky z webu ani externí asset servery.

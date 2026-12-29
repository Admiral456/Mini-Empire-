# Mini Empire

**Nativní offline izometrická ekonomická strategie pro Android, vytvořená v Godot 4.**

## Stav projektu
Prototyp v0.6.0. Projekt je samostatná Godot aplikace — nejde o HTML/PWA a neotevírá webový prohlížeč. Ukládání používá interní cestu `user://mini_empire_save.json`; Android internetové oprávnění je vypnuté.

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
- Sezónní vzhled města: jarní květy, letní zeleň, podzimní listí a zimní sníh.
- Ukládání postupu lokálně v zařízení.

## Otevření projektu
1. Nainstaluj Godot 4.4.1 nebo novější řadu Godot 4.
2. Otevři Godot Project Manager a zvol **Import**.
3. Vyber soubor `project.godot` v kořenové složce tohoto repozitáře.
4. Spusť projekt klávesou F6 nebo F5.

## Android APK
GitHub Actions po úspěšných smoke testech automaticky sestavuje Android ARM64 debug APK. [Stáhnout Mini Empire v0.6.0 – Android ARM64 APK](https://github.com/Admiral456/Mini-Empire-/actions/runs/52551094776/artifacts/18157491476). APK má přibližně 27 MB, je podepsané dočasným debug klíčem pro ruční instalaci a není určeno k vydání na Google Play. Artifact je dostupný do 28. ledna 2027. Hra nepoužívá internetové oprávnění.

## Dokumentace
- [Vizuální směr](docs/ART_DIRECTION.md)
- [Postup a levelování](docs/PROGRESSION.md)
- [Změny](CHANGELOG.md)
- [Testovací report](TEST_REPORT.md)

Všechny herní obrázky jsou lokální SVG soubory v `assets/buildings/`. Hra nevyužívá vzdálené URL, obrázky z webu ani externí asset servery.

# Changelog

## v0.6.0 – Roční období a proměnlivá krajina
- Tráva a vegetace se vizuálně mění podle ročního období.
- Jaro přidává květy, podzim spadané listí a zima sněhové akcenty.
- Sezónní kalendář je sjednocen přes jednu funkci a pokrytý smoke testem.

## v0.5.4 – Oprava Android exportu
- Zapnuta ETC2/ASTC komprese textur vyžadovaná Android exportem v Godotu.
- GitHub Actions úspěšně exportovalo ARM64 APK; soubor byl debug podepsán a podpis ověřen.
- Název artifactu se automaticky odvozuje z verze projektu.
- Zvýšeno Android version code a projektová verze na 0.5.4.

# Changelog

## v0.5.3 – Automatický Android export
- GitHub Actions nově instaluje JDK 17, Android SDK/NDK a Godot exportní šablony.
- Po úspěšných smoke testech exportuje ARM64 Android debug APK.
- APK se ukládá jako GitHub Actions artifact na 30 dní.
- Export používá dočasný debug signing key; release keystore není součástí repozitáře.

# Changelog

## v0.5.2 – Oprava typování a test bootstrapu
- Explicitní typ Vector2i při čtení sousedních silničních políček.
- Smoke test nyní končí okamžitě s chybou, pokud se nenačte hlavní scéna nebo herní skript.

# Changelog

## v0.5.1 – Bezpečnější hledání tras
- Rekonstrukce silniční trasy má ochranu proti chybnému řetězení předchozích uzlů.
- Smoke test má výpisy jednotlivých částí a pevný časový limit.

# Changelog

## v0.5 – Živé město a stavební fáze
- Vozidla nyní hledají trasy po propojených silnicích pomocí BFS namísto dvou pevných tras.
- Přidány typy dopravy: taxi, autobus a zásobovací vůz.
- Vozidla dodržují odstup, pokud jedou stejnou trasou.
- Nové budovy mají viditelné staveniště a stavební dobu podle typu.
- Nedokončené stavby ještě nevytvářejí obyvatele, nevyžadují zaměstnance a negenerují provozní výnosy.
- Přidány restaurace a kancelářské budovy s lokálními SVG assety.
- Vyšší úrovně budov přidávají viditelné moduly, terasy, komíny, nákladové rampy a technická zařízení.
- Rozšířen smoke test o hledání tras, dopravu, stavební cyklus a nové assety.

## v0.4 – Banka a úvěry
- Bankovní úvěr s limitem 100 000 Kč, úrokem 1,2 % denně a ručním splácením.
- Finanční přehled zobrazuje dluh a denní úrok.

## v0.3 – Městské zakázky a ekonomický přehled
- Čtyři městské zakázky, finanční přehled a dynamická cena chleba.

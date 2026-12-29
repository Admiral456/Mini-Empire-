# Mini Empire v0.2 – kontrola projektu

## Statické kontroly
- Projekt obsahuje Godot konfiguraci, hlavní scénu, hlavní GDScript a lokální SVG assety.
- Všechny cesty uvedené v ASSET_PATHS odpovídají souborům v assets/buildings.
- Kód nepoužívá URL, webové fonty, CDN, JavaScript ani localStorage.
- Ukládání používá FileAccess a cestu user://mini_empire_save.json.
- Android export preset je nastaven na landscape, ARM64 a permissions/internet=false.

## Neověřeno
V pracovním prostředí není Godot 4, exportní šablony ani Android SDK/JDK. Nebyl proto proveden Godot parser/build, skutečný běh scény ani APK export či test na fyzickém telefonu.

## Doporučené testy v Godotu
1. Otevřít project.godot v Godot 4.3+ a spustit F6/F5.
2. Ověřit načtení všech SVG assetů.
3. Postavit dům, farmu, obchod a propojit je silnicí.
4. Vylepšit dům na úroveň 2 a 3; ověřit změnu sprite.
5. Odemknout další kategorie přes XP.
6. Uložit, restartovat aplikaci a ověřit načtení stavu.
7. Exportovat ARM64 APK a otestovat na Android zařízení.

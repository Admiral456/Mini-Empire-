# Mini Empire v0.3 – testovací report

## Přidané automatické kontroly
GitHub Actions workflow `.github/workflows/godot-check.yml`:
1. Importuje a parsuje projekt přes Godot headless editor.
2. Spouští `tests/smoke_test.gd`, který kontroluje výchozí město, obyvatelstvo, vylepšení domu, zakázky, denní ekonomiku a lokální uložení.

## Statické kontroly provedené při vývoji
- Cesty k devíti budovám odpovídají lokálním SVG souborům.
- Hra nepoužívá vzdálené URL, CDN, webové fonty, JavaScript ani localStorage.
- Ukládání používá `FileAccess` a cestu `user://mini_empire_save.json`.
- Android export preset je landscape, ARM64 a `permissions/internet=false`.

## Omezení
V lokálním pracovním prostředí není Godot ani Android SDK/JDK. Proto zde nebyl proveden vlastní Godot build, export APK ani test na fyzickém telefonu. Výsledek CI se ověří po spuštění workflow na GitHubu.

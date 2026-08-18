# Релиз и платформенные настройки

## Идентификаторы
- Android `applicationId`: `ru.kryzhovnik.kryzhovnik_app` (namespace тот же), `minSdk 23`, label «Крыжовник».
- iOS bundle id: задаётся в Xcode (`Runner` → Signing); Deployment target 15.0. `CFBundleDisplayName` «Крыжовник».
- Схема deep link: `kryzhovnik://` (Info.plist `CFBundleURLTypes`, AndroidManifest intent-filter).

## Иконки и сплэш
- Исходники: `assets/images/app_icon.png` (1024², белый фон), `assets/images/splash_logo.png`, фон сплэша `#e8e1d2`.
- Перегенерация: `dart run flutter_launcher_icons` и `dart run flutter_native_splash:create` (конфиг в `pubspec.yaml`).

## App Links / Universal Links (задача владельцу сайта)
Чтобы `https://крыжовник.рф/...` открывались в приложении без диалога, на домене `xn--b1ahhfdqfo3h.xn--p1ai` нужны файлы:
- `/.well-known/assetlinks.json` — package `ru.kryzhovnik.kryzhovnik_app` + SHA-256 отпечаток release-ключа
  (`keytool -list -v -keystore <keystore>`).
- `/.well-known/apple-app-site-association` — `{"applinks":{"details":[{"appIDs":["<TEAMID>.<bundle id>"],"components":[{"/":"/product/*"},{"/":"/catalog*"},{"/":"/cart"},{"/":"/favorites"},{"/":"/account*"}]}]}}`,
  а в Xcode включить capability **Associated Domains** → `applinks:xn--b1ahhfdqfo3h.xn--p1ai`.
До этого работают custom-scheme ссылки `kryzhovnik://…` и открытие https-ссылок через выбор приложения (Android).

## Подпись
- Android: создать `android/key.properties` + keystore, подключить в `android/app/build.gradle.kts` (`signingConfigs.release`); ProGuard-правил
  плагинам не требуется (R8 по умолчанию). Сборка: `flutter build appbundle --release`.
- iOS: `flutter build ipa --release` после настройки Team/Provisioning в Xcode. Первый запуск на маке: `cd ios && pod install`.

## Безопасность
- Cookie-сессия сайта хранится через `flutter_secure_storage` (Keychain / EncryptedSharedPreferences), см. `lib/core/api/secure_cookie_storage.dart`.
- В приложении нет секретов; ключ Яндекс.Карт приходит с сервера (`/fapi/checkout/options/`) так же, как на сайт.
- Логи `LogInterceptor` включены только в debug.

## Чек-лист перед публикацией
- [ ] `flutter analyze` / `flutter test` зелёные
- [ ] прогон на iPhone (Cupertino swipe-back, safe area, VoiceOver по главным кнопкам)
- [ ] прогон на Android (system/predictive back, TalkBack), слабое устройство — скролл каталога 60 fps
- [ ] авиарежим: баннер «Нет соединения», каталог/товар из кэша, корзина/избранное — понятная ошибка + «Повторить»
- [ ] крупный шрифт (Accessibility) — тексты не обрезаются
- [ ] deep links (`kryzhovnik://product/4082`, https при настроенных well-known)
- [ ] версия/билд в `pubspec.yaml` (`version: 1.0.0+1`) обновлены

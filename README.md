# Крыжовник — мобильное приложение (iOS + Android)

Flutter-клиент интернет-магазина товаров для сада и огорода [крыжовник.рф](https://xn--b1ahhfdqfo3h.xn--p1ai).
Дизайн 1:1 повторяет сайт (токены в [docs/design-tokens.md](docs/design-tokens.md)), данные — публичный API сайта `/fapi/*`
([docs/api.md](docs/api.md)), сервер не менялся.

## Что умеет (v1)

| Экран | Что внутри |
|---|---|
| **Главная** | шапка сайта + поиск, hero-плитки (каталог / распродажа / советы), преимущества, категории, «Хиты сезона» |
| **Каталог** | поиск, шит фильтров (цена, категории, бренды, объём, распродажа), сортировка, чипы активных фильтров, грид 2 колонки, бесконечная подгрузка (30/стр) |
| **Товар** | галерея, «Хит продаж»/«Опт», категория · артикул, «✓ Оригинал», бренд/объём/артикул, описание, варианты, преимущества, отзывы (просмотр + отправка для авторизованных), «С этим покупают», нижняя панель: цена · степпер · «В корзину» · ♥ |
| **Избранное** | серверное избранное (и для гостя), toggle с карточек |
| **Корзина** | серверная корзина, степпер, удаление (кнопка + свайп), итог, «Оформить заказ →» |
| **Оформление** | 1 корзина · 2 доставка (ПВЗ/курьер СДЭК, город с поиском, ПВЗ — список + Яндекс-карта, расчёт стоимости) · 3 получатель · 4 оплата → заказ |
| **Профиль** | вход / регистрация (с подтверждением по e-mail), карточка пользователя, «Мои заказы», ссылки, выход |
| **Чат** | консультант через WebSocket (бот 24/7 / оператор), реконнект |
| **Прочее** | контакты, советы агронома, политика/оферта (WebView), offline-баннер и кэш каталога/товаров, deep links |

## Стек

Flutter 3.47 · Dart 3.13 · Riverpod 2 · go_router (deep links, 5 вкладок с независимыми стеками) · dio + cookie_jar
(cookie-сессия Django в Keychain / EncryptedSharedPreferences) · cached_network_image · webview_flutter · web_socket_channel ·
connectivity_plus · Inter + Rubik (в ассетах).

```
lib/
  app/            тема (tokens/typography/theme), роутер, tab shell
  core/           api (client, endpoints, errors, secure cookie storage), cache, connectivity, utils, базовые виджеты
  features/       home · catalog · product · favorites · cart · checkout · auth · account · chat · contacts · blog · legal
                  (в каждой: data / application / presentation)
assets/           fonts, images (логотип, hero), map/pvz_map.html
test/             unit (модели, API-клиент, репозиторий, утилиты), widget (кнопки, карточка, корзина, smoke всего приложения)
docs/             api.md, design-tokens.md, release.md
```

## Запуск

```bash
flutter pub get
flutter run                     # iOS-симулятор / Android-эмулятор / устройство
flutter analyze && flutter test # 0 issues, 26 тестов
```

Deep links: `https://крыжовник.рф/product/4082`, `/catalog?cat=48&sale=1`, `/cart`, а также `kryzhovnik://product/4082`.
Проверка: `xcrun simctl openurl booted "kryzhovnik://product/4082"` /
`adb shell am start -a android.intent.action.VIEW -d "https://xn--b1ahhfdqfo3h.xn--p1ai/product/4082"`.

Релиз, подпись, App Links / Universal Links, иконки и сплэш — [docs/release.md](docs/release.md).

# Дизайн-токены сайта → приложение

Источник: `/_next/static/css/d98b65cabc0f9a3f.css` сайта крыжовник.рф. Все значения перенесены в `lib/app/theme/tokens.dart`.

| CSS var | Hex | Dart |
|---|---|---|
| --bg | #e8e1d2 | KColors.bg |
| --paper / --paper-2 | #ffffff / #f7f5ef | KColors.paper / paper2 |
| --ink | #2d2b26 | KColors.ink |
| --muted | #7c7969 | KColors.muted (placeholder #9aa094, old price #a7ab9f) |
| --line / --line-2 | #e7ddc7 / #ddd2ba | KColors.line / line2 |
| --forest / --forest-d / --moss | #5f7f39 / #4c6a2c | KColors.forest / forestDark |
| --clay / --clay-d | #6e476f / #573a58 | KColors.clay / clayDark |
| --sage / --butter | #a8c27d | KColors.sage |
| бейдж new | #bf8a3a | KColors.amber |
| фон превью | #f3e6df | KColors.thumb |
| «выбрано» (ship.on) | #f1f6f0 | KColors.selectedBg |
| hero eyebrow | #aecbb3, h1 em #e7ddc7, p #cdd9cd | KColors.heroEyebrow / heroEm / heroText |
| --r / --rl | 14 / 22 | KRadii.r / rl; кнопки 11, инпуты 10–12, бейджи 999 |
| --sh / --sh-sm | 0 18 40 -24 rgba(45,43,38,.32) / 0 6 18 -12 …28 | KShadows.card / sm |

Шрифты: Inter 400–800 (текст), Rubik 500/600 (заголовки, letter-spacing −0.01em, line-height 1.08).
Ключевые размеры: заголовок карточки 13.5–14.5/600; кнопка 14.5/600, radius 11, padding 12×20; бейдж 10.5/700, padding 5×12; категория 10.5 uppercase +0.08em; наличие 11.5/600; цена карточки 800; цена товара 26–30/800.

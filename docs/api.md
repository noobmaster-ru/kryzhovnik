# API сайта крыжовник.рф (используется приложением как есть)

Base URL: `https://xn--b1ahhfdqfo3h.xn--p1ai` (= https://крыжовник.рф). Бэкенд Django, JSON.
Авторизация и гостевая корзина — **cookie-сессия** (`sessionid`, `csrftoken`); приложение хранит cookies в защищённом хранилище и отправляет их с каждым запросом.
Все POST — `Content-Type: application/json`. Ошибки: HTTP 4xx с телом `{"error": "<code>"}`.

Снято с JS-чанков сайта (`/_next/static/chunks/app/**/page-*.js`, модуль `6264` = `R1`(GET) / `sg`(POST)) и проверено GET-запросами 2026-08-18.

## Каталог

| Метод | URL | Параметры | Ответ |
|---|---|---|---|
| GET | `/fapi/catalog/` | `q`, `sale=1`, `cat=<id>` (можно несколько), `brand=<name>` (несколько), `volume`, `price_min`, `price_max`, `sort=popularity\|price_asc\|price_desc`, `page` | `{count, page, page_size(30), total_pages, price_floor, price_ceil, brands[], volumes[], filters{q,sale,cat[],price_min,price_max,brand[],volume[],sort}, results[Variation]}` |
| GET | `/fapi/categories/` | — | `{results:[{id,name,count}]}` |
| GET | `/fapi/product/<product_id>/` | — | `{id,name,description,category,is_on_sale,free_delivery,variations[Variation],cross_sell[Variation]}` |
| GET | `/fapi/product/<product_id>/reviews/` | — | `{reviews:[{name,rating,text,date}],count,avg,authenticated,mine:{rating,text}\|null}` |
| POST | `/fapi/product/<product_id>/reviews/` | `{rating:1..5,text}` | (нужна авторизация) |

`Variation`: `{id, product_id, name, model, color, article, brand, volume, price:number, first_tier_price:number|null (→ бейдж «Опт»), category, description, image, images[], rating, reviews_count}`.
Картинки — относительные пути `/media/products/...` → префикс base URL. На сайте карточка всегда показывает бейдж «Хит».

## Пользователь

| Метод | URL | Тело | Ответ / ошибки |
|---|---|---|---|
| GET | `/fapi/me/` | — | `{authenticated:false}` или `{authenticated:true, fio, email, phone, ...}` |
| POST | `/fapi/auth/login/` | `{email,password}` | ошибки: `email_not_confirmed`, иначе «Неверный email или пароль» |
| POST | `/fapi/auth/register/` | `{fio,email,password,personal_data_consent:true}` | ошибки: `email_exists`, `bad_email`, `weak_password`, `email_failed`. После — письмо с подтверждением |
| GET | `/fapi/auth/registration-status/?email=` | — | `{confirmed:bool}` (сайт поллит каждые 3 с, затем логинится) |
| POST | `/fapi/auth/logout/` | `{}` | |
| GET | `/fapi/account/orders/` | — | `{results:[{id,date,count,status,status_display,total}]}` |

## Избранное и корзина (работают и для гостя)

| Метод | URL | Тело | Ответ |
|---|---|---|---|
| GET | `/fapi/favorites/` | — | `{items:[Variation], count, ids:[int]}` |
| POST | `/fapi/favorites/toggle/` | `{variation_id}` | `{active:bool}` |
| GET | `/fapi/cart/` | — | `{items:[{variation_id,product_id,name,model,image,price,qty,total}], count, subtotal}` |
| POST | `/fapi/cart/add/` | `{variation_id, qty}` | корзина |
| POST | `/fapi/cart/update/` | `{variation_id, qty>=1}` | корзина |
| POST | `/fapi/cart/remove/` | `{variation_id}` | корзина |

## Оформление заказа

| Метод | URL | Тело | Ответ |
|---|---|---|---|
| GET | `/fapi/checkout/options/` | — | `{cdek_default_city:44, tariff_pvz:136, tariff_door:137, yandex_maps_api_key, delivery_methods[], prefill{name,email,phone}}` |
| GET | `/fapi/cdek/cities/?q=<строка>` | — | `{cities:[{code,city,region}]}` (от 2 символов) |
| GET | `/fapi/cdek/pvz/?city_code=<code>` | — | `{points:[{code,name,work_time,type,nearest_metro_station,location{latitude,longitude,address,address_full,city}, ...}]}` |
| POST | `/fapi/cdek/calc/` | `{to_city_code:int, tariff_code:int}` | `{total_sum}` |
| POST | `/fapi/checkout/place/` | `{name,phone,email,city_code:"44",shipping:"pvz"\|"door",pvz_code,address,payment:"card"\|"sbp"\|"cash",comment}` | `{order_id,total}`; ошибки `name_phone_required`, `cart_empty` |

## Чат-консультант

1. `GET /fapi/chat/session/` → `{session_key}`
2. WebSocket `wss://<host>/ws/chat/<session_key>/`
   - входящие: `{type:"chat.initial_state", data:{messages:[{sender:"bot"|"user"|..., message}]}}`, `{type:"chat.new_message", data:{sender,message}}`
   - исходящие: `{type:"chat.send_message", message}`
   - реконнект: до 5 попыток с шагом 1.5 с × n.

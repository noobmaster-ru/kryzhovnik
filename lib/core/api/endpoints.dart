/// Все эндпоинты сайта (см. docs/api.md).
abstract final class Endpoints {
  static const String baseUrl = 'https://xn--b1ahhfdqfo3h.xn--p1ai';
  static const String wsBase = 'wss://xn--b1ahhfdqfo3h.xn--p1ai';
  static const String siteHost = 'xn--b1ahhfdqfo3h.xn--p1ai';

  // catalog
  static const String catalog = '/fapi/catalog/';
  static const String categories = '/fapi/categories/';
  static String product(int id) => '/fapi/product/$id/';
  static String reviews(int id) => '/fapi/product/$id/reviews/';

  // user
  static const String me = '/fapi/me/';
  static const String login = '/fapi/auth/login/';
  static const String register = '/fapi/auth/register/';
  static const String logout = '/fapi/auth/logout/';
  static const String registrationStatus = '/fapi/auth/registration-status/';
  static const String orders = '/fapi/account/orders/';

  // favorites / cart
  static const String favorites = '/fapi/favorites/';
  static const String favoritesToggle = '/fapi/favorites/toggle/';
  static const String cart = '/fapi/cart/';
  static const String cartAdd = '/fapi/cart/add/';
  static const String cartUpdate = '/fapi/cart/update/';
  static const String cartRemove = '/fapi/cart/remove/';

  // checkout
  static const String checkoutOptions = '/fapi/checkout/options/';
  static const String cdekCities = '/fapi/cdek/cities/';
  static const String cdekPvz = '/fapi/cdek/pvz/';
  static const String cdekCalc = '/fapi/cdek/calc/';
  static const String checkoutPlace = '/fapi/checkout/place/';

  // chat
  static const String chatSession = '/fapi/chat/session/';
  static String chatWs(String sessionKey) => '$wsBase/ws/chat/$sessionKey/';

  // site pages (WebView)
  static const String privacyPage = '$baseUrl/privacy';
  static const String offerPage = '$baseUrl/offer';
  static const String blogPage = '$baseUrl/blog';
}

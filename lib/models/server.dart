class VpnServer {
  const VpnServer({
    required this.id,
    required this.country,
    required this.city,
    required this.flag,
    required this.number,
    required this.lat,
    required this.lon,
    this.signal = 3,
  });

  final String id;
  final String country;
  final String city;

  /// Эмодзи-флаг. Для красивее поставь пакет country_flags.
  final String flag;

  /// Номер сервера в бейдже (#1, #17).
  final int number;
  final double lat;
  final double lon;

  /// Уровень сигнала 1..3.
  final int signal;
}

// Демо-данные. В боевом приложении список берётся из подписки.
const VpnServer kUsNewYork = VpnServer(
  id: 'us-ny-1', country: 'США', city: 'Нью-Йорк', flag: '🇺🇸',
  number: 1, lat: 40.7, lon: -74.0, signal: 2,
);
const VpnServer kNlAmsterdam = VpnServer(
  id: 'nl-ams-17', country: 'Нидерланды', city: 'Амстердам', flag: '🇳🇱',
  number: 17, lat: 52.4, lon: 4.9, signal: 3,
);
const VpnServer kRuMoscow = VpnServer(
  id: 'ru-msk-3', country: 'Россия', city: 'Москва', flag: '🇷🇺',
  number: 3, lat: 55.75, lon: 37.6, signal: 3,
);
const VpnServer kSeStockholm = VpnServer(
  id: 'se-sto-8', country: 'Швеция', city: 'Стокгольм', flag: '🇸🇪',
  number: 8, lat: 59.3, lon: 18.07, signal: 2,
);
const VpnServer kDeFrankfurt = VpnServer(
  id: 'de-fra-5', country: 'Германия', city: 'Франкфурт', flag: '🇩🇪',
  number: 5, lat: 50.1, lon: 8.7, signal: 3,
);
const VpnServer kFiHelsinki = VpnServer(
  id: 'fi-hel-2', country: 'Финляндия', city: 'Хельсинки', flag: '🇫🇮',
  number: 2, lat: 60.17, lon: 24.9, signal: 1,
);

const List<VpnServer> kDemoRecent = [kUsNewYork, kNlAmsterdam];
const List<VpnServer> kDemoWhitelist = [
  kRuMoscow, kSeStockholm, kDeFrankfurt, kFiHelsinki,
];

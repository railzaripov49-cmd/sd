import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/server.dart';

enum VpnStatus { disconnected, connecting, connected }

/// Демо-контроллер: подключение имитируется таймером.
///
/// Для настоящего клиента оставь публичный интерфейс (status, selected,
/// elapsed, recent, whitelist, toggle, select) и подвяжи [connect] /
/// [disconnect] к своему ядру (sing-box, Xray и т.п.).
class ConnectionController extends ChangeNotifier {
  ConnectionController({
    required List<VpnServer> recent,
    required List<VpnServer> whitelist,
  })  : _recent = List<VpnServer>.of(recent),
        _whitelist = List<VpnServer>.of(whitelist),
        _selected = recent.first;

  final List<VpnServer> _recent;
  final List<VpnServer> _whitelist;
  VpnServer _selected;
  VpnStatus _status = VpnStatus.disconnected;
  Duration _elapsed = Duration.zero;
  Timer? _ticker;
  int _epoch = 0;

  VpnStatus get status => _status;
  VpnServer get selected => _selected;
  Duration get elapsed => _elapsed;
  List<VpnServer> get recent => List<VpnServer>.unmodifiable(_recent);
  List<VpnServer> get whitelist => List<VpnServer>.unmodifiable(_whitelist);

  Future<void> toggle() async {
    if (_status == VpnStatus.disconnected) {
      await connect();
    } else {
      await disconnect();
    }
  }

  Future<void> connect() async {
    final epoch = ++_epoch;
    _ticker?.cancel();
    _status = VpnStatus.connecting;
    _elapsed = Duration.zero;
    notifyListeners();

    // TODO: здесь запуск реального туннеля.
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (epoch != _epoch) return; // пока ждали, нажали стоп или сменили сервер

    _status = VpnStatus.connected;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsed += const Duration(seconds: 1);
      notifyListeners();
    });
    notifyListeners();
  }

  Future<void> disconnect() async {
    _epoch++;
    _ticker?.cancel();
    // TODO: здесь остановка реального туннеля.
    _status = VpnStatus.disconnected;
    _elapsed = Duration.zero;
    notifyListeners();
  }

  /// Выбор сервера. Выбранный уходит в начало «Недавних».
  /// Если VPN уже включён, переподключаемся к новому серверу.
  Future<void> select(VpnServer server) async {
    _selected = server;
    _recent.removeWhere((e) => e.id == server.id);
    _recent.insert(0, server);
    if (_recent.length > 6) _recent.removeLast();
    notifyListeners();
    if (_status != VpnStatus.disconnected) {
      await connect();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

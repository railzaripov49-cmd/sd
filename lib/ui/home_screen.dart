import 'package:flutter/material.dart';

import '../brand.dart';
import '../state/connection_controller.dart';
import '../theme/app_theme.dart';
import 'connect_button.dart';
import 'server_section.dart';
import 'status_card.dart';
import 'world_dot_map.dart';

/// Главный экран. Все размеры заданы в пикселях скриншота шириной 1080 и
/// масштабируются коэффициентом `s = ширина экрана / 1080`.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});

  final ConnectionController controller;

  static String formatElapsed(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final sec = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (h > 0) return '$h:${m.toString().padLeft(2, '0')}:$sec';
    return '$m:$sec';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BC.bg,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth;
          final s = w / 1080;
          final bottomInset = MediaQuery.of(context).padding.bottom;

          return ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final status = controller.status;
              final selected = controller.selected;

              return SingleChildScrollView(
                padding: EdgeInsets.only(bottom: 120 * s + bottomInset),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: w,
                      height: 1003 * s,
                      child: Stack(
                        children: [
                          Positioned(
                            top: 353 * s,
                            left: 0,
                            right: 0,
                            child: WorldDotMap(
                              target: selected,
                              active: status == VpnStatus.connected,
                            ),
                          ),
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 120 * s,
                            child: _TopBar(s: s),
                          ),
                          Positioned(
                            top: 232 * s,
                            left: 0,
                            right: 0,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Время подключения',
                                  style: TextStyle(
                                    fontSize: 42 * s,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 18 * s),
                                Text(
                                  status == VpnStatus.connected
                                      ? formatElapsed(controller.elapsed)
                                      : '--:--',
                                  style: TextStyle(
                                    fontSize: 62 * s,
                                    fontWeight: FontWeight.w500,
                                    height: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            top: 450 * s,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: ConnectButton(
                                status: status,
                                s: s,
                                onTap: controller.toggle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 49 * s),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StatusCard(
                            s: s,
                            status: status,
                            server: selected,
                            onDetails: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Экран «Детали»: подключи свой'),
                              ),
                            ),
                          ),
                          SizedBox(height: 75 * s),
                          ServerSection(
                            title: 'Недавние',
                            servers: controller.recent,
                            selectedId: selected.id,
                            onSelect: controller.select,
                            s: s,
                          ),
                          SizedBox(height: 60 * s),
                          ServerSection(
                            title: 'Белый список',
                            servers: controller.whitelist,
                            selectedId: selected.id,
                            onSelect: controller.select,
                            s: s,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.s});

  final double s;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 62 * s),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(Icons.speaker_notes_outlined, size: 70 * s),
          // Замени на свой логотип. Фирменный логотип Blook не копируем.
          Text(
            kAppName,
            style: TextStyle(
              color: BC.lime,
              fontSize: 104 * s,
              fontWeight: FontWeight.w900,
              letterSpacing: -4 * s,
              height: 1,
            ),
          ),
          Icon(Icons.account_circle_outlined, size: 74 * s),
        ],
      ),
    );
  }
}

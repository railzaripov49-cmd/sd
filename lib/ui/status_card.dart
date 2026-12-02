import 'package:flutter/material.dart';

import '../models/server.dart';
import '../state/connection_controller.dart';
import '../theme/app_theme.dart';
import 'pixel_status_icon.dart';
import 'small_widgets.dart';

/// Карточка статуса и текущего сервера.
class StatusCard extends StatelessWidget {
  const StatusCard({
    super.key,
    required this.s,
    required this.status,
    required this.server,
    this.modeLabel = 'Обычные',
    this.onDetails,
    this.onFavorite,
  });

  final double s;
  final VpnStatus status;
  final VpnServer server;
  final String modeLabel;
  final VoidCallback? onDetails;
  final VoidCallback? onFavorite;

  String get _title {
    switch (status) {
      case VpnStatus.disconnected:
        return 'Отключено';
      case VpnStatus.connecting:
        return 'Подключение';
      case VpnStatus.connected:
        return 'Подключено';
    }
  }

  @override
  Widget build(BuildContext context) {
    final connected = status == VpnStatus.connected;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 48 * s),
      decoration: BoxDecoration(
        color: BC.card,
        borderRadius: BorderRadius.circular(80 * s),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 212 * s,
            child: Row(
              children: [
                PixelStatusIcon(status: status, size: 76 * s),
                SizedBox(width: 48 * s),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _title,
                        style: TextStyle(
                          fontSize: 56 * s,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                      SizedBox(height: 6 * s),
                      Text(
                        modeLabel,
                        style: TextStyle(
                          fontSize: 40 * s,
                          color: const Color(0xFFD0D0D2),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(height: 2 * s, color: const Color(0xFF2C2C2E)),
          SizedBox(
            height: 210 * s,
            child: Row(
              children: [
                FlagBadge(flag: server.flag, s: s),
                SizedBox(width: 42 * s),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        server.country,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 56 * s,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                      SizedBox(height: 6 * s),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              server.city,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 42 * s,
                                color: BC.muted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          SizedBox(width: 14 * s),
                          NumberBadge(number: server.number, s: s),
                        ],
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onFavorite,
                  child: Padding(
                    padding: EdgeInsets.all(12 * s),
                    child: Icon(
                      Icons.star_border_rounded,
                      size: 74 * s,
                      color: const Color(0xFFBDBDC0),
                    ),
                  ),
                ),
                if (connected)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onDetails,
                    child: Padding(
                      padding: EdgeInsets.only(left: 24 * s),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Детали',
                            style: TextStyle(
                              fontSize: 48 * s,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 64 * s,
                            color: BC.muted,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../models/server.dart';
import '../theme/app_theme.dart';
import 'small_widgets.dart';

/// Плитка сервера для сетки «Недавние» / «Белый список».
class ServerTile extends StatelessWidget {
  const ServerTile({
    super.key,
    required this.server,
    required this.selected,
    required this.s,
    required this.onTap,
  });

  final VpnServer server;
  final bool selected;
  final double s;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 320 * s,
        padding: EdgeInsets.fromLTRB(48 * s, 46 * s, 48 * s, 40 * s),
        decoration: BoxDecoration(
          color: BC.card,
          borderRadius: BorderRadius.circular(80 * s),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                FlagBadge(flag: server.flag, s: s),
                const Spacer(),
                if (selected) ...[
                  CheckBadge(s: s),
                  SizedBox(width: 24 * s),
                ],
                SignalBars(level: server.signal, s: s),
              ],
            ),
            const Spacer(),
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
            SizedBox(height: 8 * s),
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
    );
  }
}

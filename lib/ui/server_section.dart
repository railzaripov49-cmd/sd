import 'package:flutter/material.dart';

import '../models/server.dart';
import '../theme/app_theme.dart';
import 'server_tile.dart';

/// Секция с заголовком, чипом «спидтест | свернуть» и сеткой плиток в 2 колонки.
class ServerSection extends StatefulWidget {
  const ServerSection({
    super.key,
    required this.title,
    required this.servers,
    required this.selectedId,
    required this.onSelect,
    required this.s,
    this.onSpeedTest,
  });

  final String title;
  final List<VpnServer> servers;
  final String? selectedId;
  final ValueChanged<VpnServer> onSelect;
  final VoidCallback? onSpeedTest;
  final double s;

  @override
  State<ServerSection> createState() => _ServerSectionState();
}

class _ServerSectionState extends State<ServerSection> {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final s = widget.s;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 36 * s),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: 56 * s,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFA9A9AD),
                  ),
                ),
              ),
              _Pill(
                s: s,
                open: _open,
                onSpeed: widget.onSpeedTest,
                onToggle: () => setState(() => _open = !_open),
              ),
            ],
          ),
        ),
        SizedBox(height: 28 * s),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: _open
              ? LayoutBuilder(builder: (context, c) {
                  final gap = 30 * s;
                  final tileW = (c.maxWidth - gap) / 2;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final server in widget.servers)
                        SizedBox(
                          width: tileW,
                          child: ServerTile(
                            server: server,
                            selected: server.id == widget.selectedId,
                            s: s,
                            onTap: () => widget.onSelect(server),
                          ),
                        ),
                    ],
                  );
                })
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.s,
    required this.open,
    required this.onToggle,
    this.onSpeed,
  });

  final double s;
  final bool open;
  final VoidCallback onToggle;
  final VoidCallback? onSpeed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88 * s,
      decoration: BoxDecoration(
        color: BC.chip,
        borderRadius: BorderRadius.circular(44 * s),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onSpeed,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 30 * s),
              child: Icon(Icons.speed_rounded, size: 56 * s),
            ),
          ),
          Container(width: 2 * s, height: 40 * s, color: const Color(0xFF4A4A4C)),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 30 * s),
              child: AnimatedRotation(
                turns: open ? 0 : 0.5,
                duration: const Duration(milliseconds: 250),
                child: Icon(Icons.keyboard_arrow_up_rounded, size: 60 * s),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

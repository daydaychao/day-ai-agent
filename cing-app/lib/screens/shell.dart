import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/tokens.dart';

class HostShell extends ConsumerWidget {
  final StatefulNavigationShell shell;
  const HostShell({super.key, required this.shell});

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, '房源'),
    (Icons.calendar_month_outlined, Icons.calendar_month_rounded, '訂房'),
    (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, '訊息'),
    (Icons.person_outline_rounded, Icons.person_rounded, '我的'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadProvider);
    return Scaffold(
      backgroundColor: C.paper,
      body: SafeArea(bottom: false, child: shell),
      bottomNavigationBar: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            height: 82 + MediaQuery.of(context).padding.bottom * 0,
            decoration: BoxDecoration(
              color: C.paper.withValues(alpha: 0.92),
              border: const Border(top: BorderSide(color: C.line)),
            ),
            child: SafeArea(
              top: false,
              child: Row(children: [
                for (int i = 0; i < _items.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => shell.goBranch(i, initialLocation: i == shell.currentIndex),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Column(mainAxisAlignment: MainAxisAlignment.start, children: [
                          Stack(clipBehavior: Clip.none, children: [
                            Icon(
                              i == shell.currentIndex ? _items[i].$2 : _items[i].$1,
                              size: 25,
                              color: i == shell.currentIndex ? C.sageDeep : C.muted,
                            ),
                            if (i == 2 && unread > 0)
                              Positioned(
                                right: -3,
                                top: -1,
                                child: Container(
                                  width: 9,
                                  height: 9,
                                  decoration: BoxDecoration(
                                    color: C.danger,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: C.paper, width: 1.5),
                                  ),
                                ),
                              ),
                          ]),
                          const SizedBox(height: 4),
                          Text(_items[i].$3,
                              style: T.s(11,
                                  w: FontWeight.w500,
                                  c: i == shell.currentIndex ? C.sageDeep : C.muted)),
                        ]),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

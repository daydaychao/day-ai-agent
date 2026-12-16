import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../state/cleaner_state.dart';
import '../theme/tokens.dart';

typedef NavItem = (IconData, IconData, String);

class HostShell extends StatelessWidget {
  final StatefulNavigationShell shell;
  const HostShell({super.key, required this.shell});

  @override
  Widget build(BuildContext context) => TabShell(
        shell: shell,
        chatIndex: 2,
        unreadOf: (ref) => ref.watch(unreadProvider),
        items: const [
          (Icons.home_outlined, Icons.home_rounded, '房源'),
          (Icons.calendar_month_outlined, Icons.calendar_month_rounded, '訂房'),
          (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, '訊息'),
          (Icons.person_outline_rounded, Icons.person_rounded, '我的'),
        ],
      );
}

class CleanerShell extends StatelessWidget {
  final StatefulNavigationShell shell;
  const CleanerShell({super.key, required this.shell});

  @override
  Widget build(BuildContext context) => TabShell(
        shell: shell,
        chatIndex: 1,
        unreadOf: (ref) => ref.watch(cleanerThreadProvider).unread,
        items: const [
          (Icons.cleaning_services_outlined, Icons.cleaning_services_rounded, '清潔'),
          (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, '訊息'),
          (Icons.person_outline_rounded, Icons.person_rounded, '我的'),
        ],
      );
}

class TabShell extends ConsumerWidget {
  final StatefulNavigationShell shell;
  final List<NavItem> items;
  final int chatIndex;
  final int Function(WidgetRef ref) unreadOf;
  const TabShell({
    super.key,
    required this.shell,
    required this.items,
    required this.chatIndex,
    required this.unreadOf,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
        final unread = unreadOf(ref);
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
                for (int i = 0; i < items.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => shell.goBranch(i, initialLocation: i == shell.currentIndex),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Column(mainAxisAlignment: MainAxisAlignment.start, children: [
                          Stack(clipBehavior: Clip.none, children: [
                            Icon(
                              i == shell.currentIndex ? items[i].$2 : items[i].$1,
                              size: 25,
                              color: i == shell.currentIndex ? C.sageDeep : C.muted,
                            ),
                            if (i == chatIndex && unread > 0)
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
                          Text(items[i].$3,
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

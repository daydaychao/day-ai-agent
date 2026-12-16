import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/backend.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

class CleanerProfileScreen extends ConsumerWidget {
  const CleanerProfileScreen({super.key});

  static const _rows = [
    (Icons.vpn_key_outlined, '帳號與安全'),
    (Icons.language_rounded, '語言 · 繁體中文'),
    (Icons.notifications_none_rounded, '通知設定'),
    (Icons.help_outline_rounded, '幫助中心'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
      children: [
        Text('我的', style: T.title),
        const SizedBox(height: 18),
        AppCard(
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            Container(
              width: 60,
              height: 60,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: C.cleanerAv, shape: BoxShape.circle),
              child: Text('清', style: T.s(24, w: FontWeight.w700, c: C.amber)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('清潔員', style: T.s(18, w: FontWeight.w700, c: C.ink)),
                const SizedBox(height: 3),
                Text('cleaner@c-ing.app', style: T.s(13, c: C.sub)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: [
            for (int i = 0; i < _rows.length; i++)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showToast(context, '示範版：${_rows[i].$2} 尚未開放'),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    border: i == _rows.length - 1 ? null : const Border(bottom: BorderSide(color: C.line)),
                  ),
                  child: Row(children: [
                    Icon(_rows[i].$1, size: 20, color: C.sub),
                    const SizedBox(width: 12),
                    Expanded(child: Text(_rows[i].$2, style: T.s(14.5, w: FontWeight.w500, c: C.text))),
                    const Icon(Icons.chevron_right_rounded, color: C.muted),
                  ]),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 22),
        Tap(
          onTap: () async {
            await ref.read(backendProvider)?.signOut();
            if (context.mounted) context.go('/login');
          },
          child: Container(
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: C.cream, borderRadius: BorderRadius.circular(R.input)),
            child: Text('登出', style: T.s(16, w: FontWeight.w600, c: C.danger)),
          ),
        ),
      ],
    );
  }
}

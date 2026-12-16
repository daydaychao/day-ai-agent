import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../router.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

class DetailScreen extends ConsumerWidget {
  final String id;
  const DetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(bookingsProvider);
    final b = ref.read(bookingsProvider.notifier).byId(id);
    final pw = ref.watch(passwordProvider);
    if (b == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(children: [
            TopBar(title: '訂房詳情', onBack: () => goBack(context)),
            const Expanded(child: Center(child: EmptyState(icon: Icons.search_off_rounded, text: '找不到這筆訂房'))),
          ]),
        ),
      );
    }
    // 對應的訊息對話：訂房 → 房客對話；清潔員對話依房源
    final threads = ref.watch(threadsProvider);
    String? guestThread;
    String? cleanerThread;
    for (final t in threads) {
      if (t.prop == b.prop && t.type.name == 'guest' && t.name == b.guest) guestThread ??= t.id;
      if (t.prop == b.prop && t.type.name == 'cleaner' && !t.archived) cleanerThread ??= t.id;
    }
    guestThread ??= threads.firstWhere((t) => t.type.name == 'guest' && !t.archived).id;
    cleanerThread ??= threads.firstWhere((t) => t.type.name == 'cleaner' && !t.archived).id;

    Widget row(String k, String v, {bool last = false}) => Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            border: last ? null : const Border(bottom: BorderSide(color: C.line)),
          ),
          child: Row(children: [
            Text(k, style: T.s(13.5, c: C.sub)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(v,
                  textAlign: TextAlign.right,
                  style: T.s(14, w: FontWeight.w600, c: C.ink)),
            ),
          ]),
        );

    Widget link(IconData ic, String t1, String t2, VoidCallback onTap) => AppCard(
          onTap: onTap,
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(children: [
            IconBox(ic),
            const SizedBox(width: 13),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t1, style: T.s(15, w: FontWeight.w700, c: C.ink)),
                const SizedBox(height: 2),
                Text(t2, style: T.s(12.5, c: C.sub)),
              ]),
            ),
            const Icon(Icons.chevron_right_rounded, color: C.muted),
          ]),
        );

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          TopBar(title: '訂房詳情', onBack: () => goBack(context)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 28),
              children: [
                AppCard(
                  color: C.cream,
                  borderColor: C.cream,
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Mono(b.letter),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(b.prop, style: T.s(18, w: FontWeight.w700, c: C.ink)),
                        const SizedBox(height: 2),
                        Text('${b.addr} · 來自 ${b.src}', style: T.s(12.5, c: C.sub)),
                      ]),
                    ),
                    StatusPill(b.status, b.kind),
                  ]),
                ),
                const SecTitle('訂房資訊'),
                AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(children: [
                    row('入住', b.checkIn),
                    row('退房', b.checkOut),
                    row('姓名', b.guest),
                    row('電話', b.phone),
                    row('客人', b.guests),
                    row('確認碼', b.code, last: true),
                  ]),
                ),
                const SecTitle('退房後清潔'),
                AppCard(
                  onTap: () => context.push('/brief/${b.id}'),
                  radius: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  child: Row(children: [
                    const IconBox(Icons.cleaning_services_outlined),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('交代清潔', style: T.s(15, w: FontWeight.w700, c: C.ink)),
                        const SizedBox(height: 2),
                        Text('逐間指定加強清潔重點，送給清潔員', style: T.s(12.5, c: C.sub)),
                      ]),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: C.muted),
                  ]),
                ),
                const SecTitle('房門與設備'),
                AppCard(
                  gradient: gradCard,
                  borderColor: C.gradBorder,
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    const IconBox(Icons.lock_outline_rounded, bg: C.white, fg: C.sageInk, size: 42),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('房門密碼', style: T.s(12.5, c: C.sub)),
                        const SizedBox(height: 2),
                        Text(pw, style: T.s(25, w: FontWeight.w700, c: C.sageInk, ls: 4, tab: true)),
                      ]),
                    ),
                    SmallBtn('變更', onTap: () => context.push('/password')),
                  ]),
                ),
                const SizedBox(height: 11),
                link(Icons.show_chart_rounded, '設備進出紀錄', '查看大門進出時間', () => context.push('/devicelog')),
                const SizedBox(height: 11),
                link(Icons.chat_bubble_outline_rounded, '與房客訊息', '傳送入住資訊與密碼', () => context.push('/chat/$guestThread')),
                const SizedBox(height: 11),
                link(Icons.cleaning_services_outlined, '與清潔員訊息', '交代加強清潔與確認進度', () => context.push('/chat/$cleanerThread')),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

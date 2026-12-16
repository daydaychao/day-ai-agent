import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  static const _labels = ['即將開始', '入住中', '清潔中', '已完成'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(bookTabProvider);
    final all = ref.watch(bookingsProvider);
    final items = all[tab]!;

    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('訂房管理', style: T.title),
              const SizedBox(height: 4),
              Text('${items.length} 筆${_labels[tab.index]}', style: T.sub),
            ]),
          ),
          Tap(
            onTap: () => context.push('/add-booking'),
            scale: 0.92,
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(color: C.sage, shape: BoxShape.circle),
              child: const Icon(Icons.add_rounded, size: 22, color: C.sageInk),
            ),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: UnderlineTabs(
          labels: _labels,
          index: tab.index,
          onChanged: (i) => ref.read(bookTabProvider.notifier).set(BookTab.values[i]),
        ),
      ),
      Expanded(
        child: items.isEmpty
            ? const Center(child: EmptyState(icon: Icons.calendar_month_outlined, text: '目前沒有訂房'))
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 13),
                itemBuilder: (_, i) => _BookCard(b: items[i], tab: tab),
              ),
      ),
    ]);
  }
}

class _BookCard extends StatelessWidget {
  final Booking b;
  final BookTab tab;
  const _BookCard({required this.b, required this.tab});

  @override
  Widget build(BuildContext context) {
    final isCleanSrc = b.src.contains('清潔');
    final srcLabel = isCleanSrc ? b.src : '來自 ${b.src}';
    // 「清潔中」分頁的卡片沒有訂房詳情，只有待驗收可點驗收
    final Widget? action = b.reviewId != null
        ? SmallBtn('驗收', primary: true, onTap: () => context.push('/review/${b.reviewId}'))
        : tab == BookTab.cleaning
            ? null
            : SmallBtn('詳情', onTap: () => context.push('/booking/${b.id}'));

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        Row(children: [
          Mono(b.letter),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(b.prop, style: T.cardTitle),
              const SizedBox(height: 2),
              Text('${b.addr} · ${b.guest}', style: T.s(12.5, c: C.sub)),
            ]),
          ),
          StatusPill(b.status, b.kind),
        ]),
        const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Divider(height: 1, color: C.line)),
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(srcLabel, style: T.s(12, c: C.muted)),
              const SizedBox(height: 3),
              Text(b.when, style: T.s(14, w: FontWeight.w700, c: C.ink)),
            ]),
          ),
          if (action != null) action,
        ]),
      ]),
    );
  }
}

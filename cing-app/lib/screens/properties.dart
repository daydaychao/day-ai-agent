import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

class PropertiesScreen extends ConsumerStatefulWidget {
  const PropertiesScreen({super.key});

  @override
  ConsumerState<PropertiesScreen> createState() => _PropertiesState();
}

class _PropertiesState extends ConsumerState<PropertiesScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final props = ref.watch(propsProvider);
    final bookings = ref.watch(bookingsProvider);
    final reviews = ref.watch(reviewsProvider).values.where((r) => r.status == ReviewStatus.pending).toList();
    final f = _q.trim();
    final items = props.where((p) => f.isEmpty || p.name.contains(f) || p.addr.contains(f)).toList();
    final active = bookings.values.fold<int>(0, (a, l) => a + l.length) - bookings[BookTab.done]!.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
      children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('房源管理', style: T.title),
              const SizedBox(height: 4),
              Text('${props.length} 間房源 · $active 筆進行中訂房', style: T.sub),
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
        const SizedBox(height: 16),
        SearchBox(hint: '搜尋房源名稱或地址', onChanged: (v) => setState(() => _q = v)),
        const SizedBox(height: 14),
        if (reviews.isNotEmpty) ...[
          AppCard(
            gradient: gradCard,
            borderColor: C.gradBorder,
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: () => context.push('/review/${reviews.first.id}'),
            child: Row(children: [
              const IconBox(Icons.cleaning_services_outlined, bg: C.white, fg: C.sageInk, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${reviews.length} 筆清潔待驗收', style: T.s(15, w: FontWeight.w700, c: C.sageInk)),
                  const SizedBox(height: 2),
                  Text('${reviews.first.prop} · ${reviews.first.cleaner} 已提交', style: T.s(12.5, c: C.sub)),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: C.sageDeep),
            ]),
          ),
          const SizedBox(height: 14),
        ],
        if (items.isEmpty)
          EmptyState(icon: Icons.search_rounded, text: '找不到「$f」')
        else
          for (final p in items) ...[
            AppCard(
              onTap: () => context.go('/bookings'),
              child: Row(children: [
                Mono(p.letter),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name, style: T.cardTitle),
                    const SizedBox(height: 2),
                    Text(p.addr, style: T.s(12.5, c: C.sub)),
                    const SizedBox(height: 8),
                    p.live
                        ? const StatusPill('入住中', PillKind.live)
                        : const StatusPill('即將開始', PillKind.sage),
                  ]),
                ),
                const Icon(Icons.chevron_right_rounded, color: C.muted),
              ]),
            ),
            const SizedBox(height: 13),
          ],
      ],
    );
  }
}

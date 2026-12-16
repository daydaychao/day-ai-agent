import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = ref.watch(inboxTypeProvider);
    final archived = ref.watch(inboxArchivedProvider);
    final all = ref.watch(threadsProvider);
    final items = all.where((t) => (type == null || t.type == type) && t.archived == archived).toList();
    final typeIdx = type == null ? 0 : (type == ThreadType.guest ? 1 : 2);

    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('訊息', style: T.title),
            const SizedBox(height: 4),
            Text('房客與清潔員的對話', style: T.sub),
          ]),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Align(
          alignment: Alignment.centerLeft,
          child: PillSegments(
            labels: const ['全部', '房客', '清潔員'],
            index: typeIdx,
            onChanged: (i) => ref
                .read(inboxTypeProvider.notifier)
                .set(i == 0 ? null : (i == 1 ? ThreadType.guest : ThreadType.cleaner)),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: UnderlineTabs(
          labels: const ['進行中', '已完成'],
          index: archived ? 1 : 0,
          onChanged: (i) => ref.read(inboxArchivedProvider.notifier).set(i == 1),
        ),
      ),
      Expanded(
        child: items.isEmpty
            ? Center(
                child: EmptyState(
                  icon: Icons.chat_bubble_outline_rounded,
                  text: archived ? '沒有已完成的對話' : '目前沒有進行中的對話',
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 11),
                itemBuilder: (_, i) => _ThreadRow(t: items[i]),
              ),
      ),
    ]);
  }
}

class _ThreadRow extends StatelessWidget {
  final Thread t;
  const _ThreadRow({required this.t});

  @override
  Widget build(BuildContext context) {
    final guest = t.type == ThreadType.guest;
    return AppCard(
      color: t.archived ? C.paper : C.white,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      onTap: () => context.push('/chat/${t.id}'),
      child: Row(children: [
        Avatar(t.av, guest: guest, size: 48),
        const SizedBox(width: 13),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(
                child: Text(t.name,
                    overflow: TextOverflow.ellipsis,
                    style: T.s(15.5, w: FontWeight.w700, c: t.archived ? C.sub : C.ink)),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: guest ? C.tint : const Color(0xFFF7F2E7),
                  borderRadius: BorderRadius.circular(R.pill),
                ),
                child: Text(guest ? '房客' : '清潔員',
                    style: T.s(10.5, w: FontWeight.w700, c: guest ? C.sageDeep : C.amber)),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(t.prop,
                    overflow: TextOverflow.ellipsis, style: T.s(11.5, c: C.muted)),
              ),
            ]),
            const SizedBox(height: 4),
            Text(t.last, maxLines: 1, overflow: TextOverflow.ellipsis, style: T.s(13, c: C.sub)),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(t.time, style: T.s(11.5, c: C.muted)),
          const SizedBox(height: 6),
          if (t.archived)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: C.cream, borderRadius: BorderRadius.circular(R.pill)),
              child: Text(t.ctx, style: T.s(11, c: C.sub)),
            )
          else if (t.unread > 0)
            Container(
              constraints: const BoxConstraints(minWidth: 19),
              height: 19,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: C.sageDeep, borderRadius: BorderRadius.circular(R.pill)),
              child: Text('${t.unread}', style: T.s(11, w: FontWeight.w700, c: C.white)),
            )
          else
            const SizedBox(height: 19),
        ]),
      ]),
    );
  }
}

class Avatar extends StatelessWidget {
  final String text;
  final bool guest;
  final double size;
  const Avatar(this.text, {super.key, required this.guest, this.size = 48});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: guest ? C.tint : C.cleanerAv, shape: BoxShape.circle),
        child: Text(text,
            style: T.s(size * 0.38, w: FontWeight.w700, c: guest ? C.sageInk : C.amber)),
      );
}

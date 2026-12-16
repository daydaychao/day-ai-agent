import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/job.dart';
import '../models/models.dart';
import '../data/backend.dart';
import '../state/cleaner_state.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

class CleaningScreen extends ConsumerWidget {
  const CleaningScreen({super.key});

  static const _labels = ['開放', '預約', '清潔中', '待驗收'];
  static const _meta = {
    CleanTab.open: ('開放中房源', '依距離排序 · 附近 4 個可接案件', '目前沒有開放中的案件'),
    CleanTab.booked: ('您的預約訂單', '已接下的清潔案件', '還沒有預約任何案件'),
    CleanTab.active: ('清潔中', '進行中與被退回需重清的案件', '目前沒有進行中的清潔'),
    CleanTab.pending: ('待驗收', '已提交，等待房東驗收', '目前沒有待驗收的清潔'),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(cleanTabProvider);
    final items = ref.watch(jobsProvider)[tab]!;
    final m = _meta[tab]!;
    final sub = tab == CleanTab.open ? '依距離排序 · 附近 ${items.length} 個可接案件' : m.$2;

    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.$1, style: T.title),
            const SizedBox(height: 4),
            Text(sub, style: T.sub),
          ]),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: UnderlineTabs(
          labels: _labels,
          index: tab.index,
          onChanged: (i) => ref.read(cleanTabProvider.notifier).set(CleanTab.values[i]),
        ),
      ),
      Expanded(
        child: items.isEmpty
            ? Center(child: EmptyState(icon: Icons.cleaning_services_outlined, text: m.$3))
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 13),
                itemBuilder: (_, i) => _JobCard(job: items[i], tab: tab),
              ),
      ),
    ]);
  }
}

class _JobCard extends ConsumerWidget {
  final Job job;
  final CleanTab tab;
  const _JobCard({required this.job, required this.tab});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final returned = tab == CleanTab.active && job.returned;
    Widget header(Widget trailing) => Row(children: [
          Mono(job.letter),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(job.name, style: T.cardTitle),
              const SizedBox(height: 2),
              Text(job.addr, style: T.s(12.5, c: C.sub), maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
          trailing,
        ]);

    final divider = const Padding(
      padding: EdgeInsets.symmetric(vertical: 14),
      child: Divider(height: 1, color: C.line),
    );

    Widget when() => Text.rich(
          TextSpan(style: T.s(12.5, c: C.sub), children: [
            const TextSpan(text: '清潔時間 · '),
            TextSpan(text: job.time, style: T.s(13, w: FontWeight.w700, c: C.ink)),
          ]),
        );

    Widget price() => Text.rich(TextSpan(children: [
          TextSpan(text: job.price, style: T.s(18, w: FontWeight.w700, c: C.ink)),
          TextSpan(text: ' NTD', style: T.s(12, c: C.sub)),
        ]));

    switch (tab) {
      case CleanTab.open:
        return AppCard(
          padding: const EdgeInsets.all(16),
          onTap: () => context.push('/job/${job.id}'),
          child: Column(children: [
            header(_Dist(job.dist)),
            if (job.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(color: C.amberBg, borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  const Icon(Icons.auto_awesome_outlined, size: 15, color: C.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '房東要求加強：${job.notes.first}${job.notes.length > 1 ? ' 等 ${job.notes.length} 項' : ''}',
                      style: T.s(12.5, c: C.amber),
                    ),
                  ),
                ]),
              ),
            ],
            divider,
            Row(children: [Expanded(child: when()), price()]),
          ]),
        );
      case CleanTab.booked:
        return AppCard(
          padding: const EdgeInsets.all(16),
          onTap: () => context.push('/job/${job.id}'),
          child: Column(children: [
            header(const StatusPill('已預約', PillKind.sage)),
            divider,
            Row(children: [
              Expanded(child: when()),
              SmallBtn('取消訂單', onTap: () => _confirmCancel(context, ref)),
            ]),
          ]),
        );
      case CleanTab.active:
        if (returned) {
          return AppCard(
            color: C.dangerCard,
            borderColor: C.dangerBorder,
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              header(const StatusPill('被退回', PillKind.danger)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: C.rejectCard, borderRadius: BorderRadius.circular(12)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.warning_amber_rounded, size: 20, color: C.danger),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('房東退回，需重新清潔', style: T.s(13.5, w: FontWeight.w700, c: C.dangerInk)),
                      const SizedBox(height: 3),
                      Text(job.rejectReason, style: T.s(12.5, c: C.dangerInk, h: 1.5)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 13),
              Row(children: [
                Expanded(
                  child: Text.rich(TextSpan(style: T.s(12.5, c: C.sub), children: [
                    const TextSpan(text: '退回區域 · '),
                    TextSpan(text: job.rejectRooms.join('、'), style: T.s(13, w: FontWeight.w700, c: C.ink)),
                  ])),
                ),
                Tap(
                  onTap: () => context.push('/checklist/${job.id}'),
                  scale: 0.94,
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: C.danger, borderRadius: BorderRadius.circular(R.pill)),
                    child: Text('重新清潔', style: T.s(13.5, w: FontWeight.w600, c: C.white)),
                  ),
                ),
              ]),
            ]),
          );
        }
        return AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            header(const StatusPill('進行中', PillKind.amber)),
            divider,
            Row(children: [
              Expanded(child: when()),
              SmallBtn('開始清潔', primary: true, onTap: () => context.push('/checklist/${job.id}')),
            ]),
          ]),
        );
      case CleanTab.pending:
        return AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            header(const StatusPill('待驗收', PillKind.info)),
            divider,
            Row(children: [
              const Icon(Icons.schedule_rounded, size: 14, color: C.sub),
              const SizedBox(width: 6),
              Expanded(
                child: Text.rich(TextSpan(style: T.s(12.5, c: C.sub), children: [
                  const TextSpan(text: '等房東驗收 · '),
                  TextSpan(text: job.submitted, style: T.s(13, w: FontWeight.w700, c: C.ink)),
                ])),
              ),
              price(),
            ]),
          ]),
        );
    }
  }

  void _confirmCancel(BuildContext context, WidgetRef ref) {
    showAppModal(
      context,
      title: '取消預約',
      desc: '確定要取消「${job.name}」的預約嗎？${job.cancelBy.isEmpty ? '' : '\n（${job.cancelBy}）'}',
      okLabel: '確定取消',
      cancelLabel: '再想想',
      danger: true,
      icon: Icons.close_rounded,
      onOk: () async {
        if (!await runBackend(ref, (be) => be.cancelJob(job.id), (m) => showToast(context, m))) return;
        if (ref.read(backendProvider) == null) ref.read(jobsProvider.notifier).cancel(job);
        showToast(context, '預約已取消');
      },
    );
  }
}

class _Dist extends StatelessWidget {
  final String text;
  const _Dist(this.text);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(color: C.tint, borderRadius: BorderRadius.circular(R.pill)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.place_outlined, size: 13, color: C.sageDeep),
          const SizedBox(width: 3),
          Text(text, style: T.s(12, w: FontWeight.w600, c: C.sageDeep)),
        ]),
      );
}

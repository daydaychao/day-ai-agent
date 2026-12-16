import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/job.dart';
import '../router.dart';
import '../data/backend.dart';
import '../state/cleaner_state.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

class JobDetailScreen extends ConsumerWidget {
  final String id;
  const JobDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(jobsProvider);
    final found = ref.read(jobsProvider.notifier).find(id, preferTab: ref.read(cleanTabProvider));
    if (found == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(children: [
            TopBar(title: '案件詳情', onBack: () => goBack(context, fallback: '/cleaning')),
            const Expanded(child: Center(child: EmptyState(icon: Icons.search_off_rounded, text: '找不到這個案件'))),
          ]),
        ),
      );
    }
    final (job, tab) = found;

    Widget cell(String k, String v, {bool wide = false}) => Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: C.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: C.border),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(k, style: T.s(12, c: C.sub)),
            const SizedBox(height: 4),
            Text(v, style: T.s(wide ? 15 : 17, w: FontWeight.w700, c: C.ink)),
          ]),
        );

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          TopBar(title: '案件詳情', onBack: () => goBack(context, fallback: '/cleaning')),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 24),
              children: [
                AppCard(
                  color: C.cream,
                  borderColor: C.cream,
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Mono(job.letter),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(job.name, style: T.s(18, w: FontWeight.w700, c: C.ink)),
                        const SizedBox(height: 2),
                        Text(job.addr, style: T.s(12.5, c: C.sub)),
                      ]),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(color: C.tint, borderRadius: BorderRadius.circular(R.pill)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.place_outlined, size: 13, color: C.sageDeep),
                        const SizedBox(width: 3),
                        Text(job.dist, style: T.s(12, w: FontWeight.w600, c: C.sageDeep)),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(height: 14),
                AppCard(
                  gradient: gradCard,
                  borderColor: C.gradBorder,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Row(children: [
                    Expanded(child: Text('這次收入', style: T.s(13.5, w: FontWeight.w600, c: C.sageInk))),
                    Text.rich(TextSpan(children: [
                      TextSpan(text: job.price, style: T.s(26, w: FontWeight.w700, c: C.sageInk)),
                      TextSpan(text: ' NTD', style: T.s(13, c: C.sageInk)),
                    ])),
                  ]),
                ),
                const SecTitle('房源資訊'),
                Row(children: [
                  Expanded(child: cell('面積', job.area)),
                  const SizedBox(width: 11),
                  Expanded(child: cell('房型', job.type)),
                ]),
                const SizedBox(height: 11),
                SizedBox(width: double.infinity, child: cell('清潔時間', job.time, wide: true)),
                if (job.notes.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: C.amberBg, borderRadius: BorderRadius.circular(18)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        const Icon(Icons.auto_awesome_outlined, size: 16, color: C.amber),
                        const SizedBox(width: 8),
                        Text('房東加強清潔要求', style: T.s(13.5, w: FontWeight.w700, c: C.amber)),
                      ]),
                      const SizedBox(height: 10),
                      for (final n in job.notes)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('•  ', style: T.s(13.5, c: C.amber)),
                            Expanded(child: Text(n, style: T.s(13.5, c: C.text, h: 1.5))),
                          ]),
                        ),
                    ]),
                  ),
                ],
              ],
            ),
          ),
          if (tab == CleanTab.open)
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
              child: BigButton('接受訂單', onTap: () => _accept(context, ref, job)),
            ),
        ]),
      ),
    );
  }

  void _accept(BuildContext context, WidgetRef ref, Job job) {
    showAppModal(
      context,
      title: '您已預約成功',
      desc: '案件已加入「預約」，請準時前往清潔。',
      onOk: () async {
        if (!await runBackend(ref, (be) => be.acceptJob(job.id), (m) => showToast(context, m))) return;
        if (ref.read(backendProvider) == null) ref.read(jobsProvider.notifier).accept(job);
        ref.read(cleanTabProvider.notifier).set(CleanTab.booked);
        context.go('/cleaning');
      },
    );
  }
}

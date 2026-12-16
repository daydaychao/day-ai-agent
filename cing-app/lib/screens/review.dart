import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../router.dart';
import '../data/backend.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

enum _J { pass, reject }

class ReviewScreen extends ConsumerStatefulWidget {
  final String id;
  const ReviewScreen({super.key, required this.id});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewState();
}

class _ReviewState extends ConsumerState<ReviewScreen> {
  final Map<int, _J> _state = {};

  void _toggle(int i, _J j) => setState(() {
        if (_state[i] == j) {
          _state.remove(i);
        } else {
          _state[i] = j;
        }
      });

  @override
  Widget build(BuildContext context) {
    final r = ref.watch(reviewsProvider)[widget.id];
    if (r == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(children: [
            TopBar(title: '清潔驗收', onBack: () => goBack(context)),
            const Expanded(child: Center(child: EmptyState(icon: Icons.search_off_rounded, text: '找不到這筆驗收'))),
          ]),
        ),
      );
    }
    final total = r.areas.length;
    final judged = _state.length;
    final rejects = _state.values.where((j) => j == _J.reject).length;
    final allPass = judged == total && rejects == 0;

    Widget action;
    if (rejects > 0) {
      action = BigButton('退回重做（$rejects 區）', kind: BtnKind.soft, onTap: () => _reject(r));
    } else {
      action = BigButton(allPass ? '確認結案' : '還有 ${total - judged} 區待驗', onTap: allPass ? () => _approve(r) : null);
    }

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          TopBar(title: '清潔驗收', onBack: () => goBack(context)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 24),
              children: [
                AppCard(
                  color: C.cream,
                  borderColor: C.cream,
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Mono(r.prop.replaceAll('東京', '').substring(0, 1)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(r.prop, style: T.s(18, w: FontWeight.w700, c: C.ink)),
                        const SizedBox(height: 2),
                        Text('${r.cleaner} · ${r.submitted}', style: T.s(12.5, c: C.sub)),
                      ]),
                    ),
                    const StatusPill('待驗收', PillKind.amber),
                  ]),
                ),
                const SizedBox(height: 12),
                Text('請逐區檢查清潔照片，全部通過才能結案；任一區退回則退給清潔員重做。',
                    style: T.s(13, c: C.sub, h: 1.5)),
                const SizedBox(height: 14),
                for (int i = 0; i < r.areas.length; i++) ...[
                  _areaCard(r.areas[i], i),
                  const SizedBox(height: 13),
                ],
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(22, 8, 22, 16), child: action),
        ]),
      ),
    );
  }

  Widget _areaCard(ReviewArea a, int i) {
    final s = _state[i];
    final bg = s == _J.pass ? C.tintSoft : (s == _J.reject ? C.rejectCard : C.white);
    final bd = s == _J.pass ? C.passBorder : (s == _J.reject ? C.rejectBorder : C.border);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(R.card), border: Border.all(color: bd)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(a.name, style: T.s(16, w: FontWeight.w700, c: C.ink)),
          const SizedBox(width: 8),
          if (a.strong.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: C.amberBg, borderRadius: BorderRadius.circular(R.pill)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.auto_awesome_outlined, size: 12, color: C.amber),
                const SizedBox(width: 4),
                Text('加強', style: T.s(11, w: FontWeight.w700, c: C.amber)),
              ]),
            ),
        ]),
        if (a.strong.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(color: C.amberBg, borderRadius: BorderRadius.circular(12)),
            child: Text(a.strong, style: T.s(12.5, c: C.amber)),
          ),
        ],
        const SizedBox(height: 12),
        Row(children: [
          for (int k = 0; k < a.photos; k++)
            Container(
              width: 62,
              height: 62,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: k.isOdd
                      ? const [Color(0xFFC9B79A), Color(0xFFA88E6A)]
                      : const [C.sage, C.sageDeep],
                ),
              ),
              child: const Icon(Icons.photo_outlined, size: 20, color: C.white),
            ),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _judge('通過', Icons.check_rounded, C.sageDeep, s == _J.pass, () => _toggle(i, _J.pass))),
          const SizedBox(width: 10),
          Expanded(child: _judge('退回', Icons.close_rounded, C.danger, s == _J.reject, () => _toggle(i, _J.reject))),
        ]),
      ]),
    );
  }

  Widget _judge(String label, IconData ic, Color color, bool on, VoidCallback onTap) {
    return Tap(
      onTap: onTap,
      scale: 0.97,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 46,
        decoration: BoxDecoration(
          color: on ? color : C.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: on ? color : C.border),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(ic, size: 18, color: on ? C.white : color),
          const SizedBox(width: 6),
          Text(label, style: T.s(14.5, w: FontWeight.w700, c: on ? C.white : color)),
        ]),
      ),
    );
  }

  /// 有後端時送出判定（全部通過 → 結案；有退回 → 退回重做）
  Future<bool> _sync(Review r) {
    final results = {
      for (int i = 0; i < r.areas.length; i++) r.areas[i].name: _state[i] != _J.reject,
    };
    return runBackend(ref, (be) => be.reviewJob(r.id, results), (m) => showToast(context, m));
  }

  void _approve(Review r) {
    showAppModal(
      context,
      title: '驗收通過 · 已結案',
      desc: '房源已標記清潔完畢，可再上架。',
      onOk: () async {
        if (!await _sync(r)) return;
        ref.read(reviewsProvider.notifier).setStatus(r.id, ReviewStatus.closed);
        ref.read(bookingsProvider.notifier).closeReview(r);
        ref.read(bookTabProvider.notifier).set(BookTab.done);
        context.go('/bookings');
      },
    );
  }

  void _reject(Review r) {
    final n = _state.values.where((j) => j == _J.reject).length;
    showAppModal(
      context,
      title: '退回重做？',
      desc: '將退回 $n 區給 ${r.cleaner}，對方會在「清潔中」看到被退回的案件。',
      okLabel: '確認退回',
      cancelLabel: '再看看',
      danger: true,
      icon: Icons.undo_rounded,
      onOk: () async {
        if (!await _sync(r)) return;
        ref.read(reviewsProvider.notifier).setStatus(r.id, ReviewStatus.returned);
        ref.read(bookingsProvider.notifier).returnReview(r);
        ref.read(bookTabProvider.notifier).set(BookTab.cleaning);
        context.go('/bookings');
      },
    );
  }
}

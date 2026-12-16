import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/job.dart';
import '../router.dart';
import '../data/backend.dart';
import '../state/cleaner_state.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

class _RoomState {
  bool photo;
  bool done;
  final bool redo;
  _RoomState({this.photo = false, this.done = false, this.redo = false});
}

class ChecklistScreen extends ConsumerStatefulWidget {
  final String id;
  const ChecklistScreen({super.key, required this.id});

  @override
  ConsumerState<ChecklistScreen> createState() => _ChecklistState();
}

class _ChecklistState extends ConsumerState<ChecklistScreen> {
  Job? _job;
  List<_RoomState> _rooms = [];

  @override
  void initState() {
    super.initState();
    final f = ref.read(jobsProvider.notifier).find(widget.id, preferTab: CleanTab.active);
    _job = f?.$1;
    final j = _job;
    if (j != null) {
      // 被退回：只有退回區域需要重做，其餘已通過的預設打勾
      _rooms = [
        for (final r in j.rooms)
          if (j.returned)
            (j.rejectRooms.contains(r.name)
                ? _RoomState(redo: true)
                : _RoomState(photo: true, done: true))
          else
            _RoomState(),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final j = _job;
    if (j == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(children: [
            TopBar(title: '清潔清單', onBack: () => goBack(context, fallback: '/cleaning')),
            const Expanded(child: Center(child: EmptyState(icon: Icons.search_off_rounded, text: '找不到這個案件'))),
          ]),
        ),
      );
    }
    final total = _rooms.length;
    final done = _rooms.where((r) => r.done).length;
    final all = done == total;

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          TopBar(title: '清潔清單', onBack: () => goBack(context, fallback: '/cleaning')),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 24),
              children: [
                AppCard(
                  color: C.cream,
                  borderColor: C.cream,
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Mono(j.letter),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(j.name, style: T.s(18, w: FontWeight.w700, c: C.ink)),
                        const SizedBox(height: 2),
                        Text('${j.addr} · ${j.time}', style: T.s(12.5, c: C.sub)),
                      ]),
                    ),
                  ]),
                ),
                if (j.returned) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: C.rejectCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: C.rejectBorder),
                    ),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Icon(Icons.warning_amber_rounded, size: 20, color: C.danger),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('本案被房東退回，需重新清潔：${j.rejectRooms.join('、')}',
                              style: T.s(13.5, w: FontWeight.w700, c: C.dangerInk, h: 1.4)),
                          const SizedBox(height: 4),
                          Text(j.rejectReason, style: T.s(12.5, c: C.dangerInk, h: 1.5)),
                        ]),
                      ),
                    ]),
                  ),
                ],
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(R.pill),
                      child: Container(
                        height: 8,
                        color: C.cream,
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: total == 0 ? 0 : done / total,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 350),
                            color: C.sageDeep,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('$done/$total 完成', style: T.s(13, w: FontWeight.w600, c: C.sub)),
                ]),
                const SecTitle('清潔項目'),
                for (int i = 0; i < j.rooms.length; i++) ...[
                  _roomCard(j.rooms[i], _rooms[i]),
                  const SizedBox(height: 13),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
            child: BigButton(
              all ? '全數完成 · 提交房東驗收' : '還有 ${total - done} 項未完成',
              onTap: all ? () => _submit(j) : null,
            ),
          ),
        ]),
      ),
    );
  }

  Widget _roomCard(JobRoom r, _RoomState st) {
    final bg = st.redo ? C.dangerCard : (st.done ? C.tintSoft : C.white);
    final bd = st.redo ? C.dangerBorder : (st.done ? C.passBorder : C.border);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(R.card), border: Border.all(color: bd)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(r.name, style: T.s(16, w: FontWeight.w700, c: C.ink)),
          const SizedBox(width: 8),
          if (st.redo)
            _badge('被退回', Icons.warning_amber_rounded, C.danger, C.dangerBg)
          else if (r.strong.isNotEmpty)
            _badge('加強', Icons.auto_awesome_outlined, C.amber, C.amberBg),
          const Spacer(),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: st.done ? C.sageDeep : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: st.done ? C.sageDeep : C.border, width: 1.5),
            ),
            child: st.done ? const Icon(Icons.check_rounded, size: 16, color: C.white) : null,
          ),
        ]),
        if (r.strong.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(color: C.amberBg, borderRadius: BorderRadius.circular(12)),
            child: Text(r.strong, style: T.s(12.5, c: C.amber, h: 1.4)),
          ),
        ],
        const SizedBox(height: 12),
        Row(children: [
          Tap(
            onTap: () => setState(() => st.photo = true),
            scale: 0.94,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                gradient: st.photo ? const LinearGradient(colors: [C.sage, C.sageDeep]) : null,
                border: st.photo ? null : Border.all(color: C.muted.withValues(alpha: 0.6), width: 1.2),
              ),
              child: Icon(st.photo ? Icons.check_rounded : Icons.photo_camera_outlined,
                  color: st.photo ? C.white : C.muted),
            ),
          ),
          if (st.photo) ...[
            const SizedBox(width: 8),
            Opacity(
              opacity: 0.55,
              child: Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  gradient: const LinearGradient(colors: [Color(0xFFC9B79A), Color(0xFFA88E6A)]),
                ),
                child: Text('已拍', style: T.s(12, w: FontWeight.w600, c: C.white)),
              ),
            ),
          ] else ...[
            const SizedBox(width: 12),
            Text('上傳清潔照片（示意）', style: T.s(12.5, c: C.muted)),
          ],
        ]),
        const SizedBox(height: 12),
        Tap(
          onTap: () {
            if (!st.photo) {
              showToast(context, '請先上傳清潔照片');
              return;
            }
            setState(() => st.done = !st.done);
          },
          scale: 0.98,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 44,
            decoration: BoxDecoration(
              color: st.done ? C.sageDeep : C.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: st.done ? C.sageDeep : C.border),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (st.done) ...[
                const Icon(Icons.check_rounded, size: 17, color: C.white),
                const SizedBox(width: 6),
              ],
              Text(st.done ? '已完成' : '標記清潔完畢',
                  style: T.s(14, w: FontWeight.w700, c: st.done ? C.white : C.sageDeep)),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _badge(String text, IconData icon, Color fg, Color bg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(R.pill)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(text, style: T.s(11, w: FontWeight.w700, c: fg)),
        ]),
      );

  void _submit(Job j) {
    showAppModal(
      context,
      title: '已提交驗收',
      desc: '辛苦了！清潔紀錄已送出，等待房東驗收。',
      onOk: () async {
        if (!await runBackend(ref, (be) => be.submitCleaning(j.id), (m) => showToast(context, m))) return;
        if (ref.read(backendProvider) == null) ref.read(jobsProvider.notifier).submit(j);
        ref.read(cleanTabProvider.notifier).set(CleanTab.pending);
        context.go('/cleaning');
      },
    );
  }
}

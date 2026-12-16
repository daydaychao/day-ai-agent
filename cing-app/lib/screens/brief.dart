import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/backend.dart';
import '../data/mock_data.dart';
import '../router.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

class _Room {
  bool strong = false;
  final note = TextEditingController();
  bool photo = false;
}

class BriefScreen extends ConsumerStatefulWidget {
  final String bookingId;
  const BriefScreen({super.key, required this.bookingId});

  @override
  ConsumerState<BriefScreen> createState() => _BriefState();
}

class _BriefState extends ConsumerState<BriefScreen> {
  final rooms = {for (final r in briefRooms) r: _Room()};

  @override
  void dispose() {
    for (final r in rooms.values) {
      r.note.dispose();
    }
    super.dispose();
  }

  int get _count => rooms.values.where((r) => r.strong).length;

  @override
  Widget build(BuildContext context) {
    final b = ref.read(bookingsProvider.notifier).byId(widget.bookingId);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          TopBar(title: '交代清潔', onBack: () => goBack(context)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 24),
              children: [
                Text(b == null ? '' : '${b.prop} · ${b.guest}', style: T.s(16, w: FontWeight.w700, c: C.ink)),
                const SizedBox(height: 6),
                Text('指定哪些區域需要加強清潔，清潔員接案時會看到。', style: T.s(13, c: C.sub, h: 1.5)),
                const SizedBox(height: 6),
                Text(_count == 0 ? '尚未標記加強區域' : '已標記 $_count 處加強',
                    style: T.s(13, w: FontWeight.w700, c: _count == 0 ? C.muted : C.sageDeep)),
                const SizedBox(height: 14),
                for (final name in briefRooms) ...[
                  _roomCard(name, rooms[name]!),
                  const SizedBox(height: 13),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
            child: BigButton('送出給清潔員', onTap: _submit),
          ),
        ]),
      ),
    );
  }

  Widget _roomCard(String name, _Room r) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: r.strong ? C.tintSoft : C.white,
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(color: r.strong ? C.passBorder : C.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(name, style: T.s(16, w: FontWeight.w700, c: C.ink))),
          _Switch(on: r.strong, onChanged: (v) => setState(() => r.strong = v)),
        ]),
        if (!r.strong)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('一般清潔', style: T.s(12.5, c: C.muted)),
          )
        else ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: C.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: C.border),
            ),
            child: TextField(
              controller: r.note,
              maxLines: 3,
              minLines: 2,
              style: T.s(14),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: '備註，例如：轉角與磁磚縫加強刷洗',
                hintStyle: T.s(14, c: C.muted),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Tap(
              onTap: () => setState(() => r.photo = !r.photo),
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  gradient: r.photo
                      ? const LinearGradient(colors: [C.sage, C.sageDeep])
                      : null,
                  border: r.photo ? null : Border.all(color: C.muted.withValues(alpha: 0.6), width: 1.2),
                ),
                child: Icon(r.photo ? Icons.check_rounded : Icons.photo_camera_outlined,
                    color: r.photo ? C.white : C.muted),
              ),
            ),
            const SizedBox(width: 12),
            Text(r.photo ? '已加入參考照（示意）' : '加入參考照（示意）', style: T.s(12.5, c: C.sub)),
          ]),
        ],
      ]),
    );
  }

  void _submit() {
    final n = _count;
    showAppModal(
      context,
      title: '已送出給清潔員',
      desc: n == 0 ? '本次沒有加強項目，清潔員會依一般標準清潔。' : '已標記 $n 處加強清潔，清潔員接案時會看到。',
      onOk: () async {
        final ok = await runBackend(
          ref,
          (be) => be.submitBrief(widget.bookingId, {
            for (final e in rooms.entries) e.key: (strong: e.value.strong, note: e.value.note.text.trim()),
          }),
          (m) => showToast(context, m),
        );
        if (ok && mounted) goBack(context);
      },
    );
  }
}

class _Switch extends StatelessWidget {
  final bool on;
  final ValueChanged<bool> onChanged;
  const _Switch({required this.on, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!on),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 46,
        height: 27,
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          color: on ? C.sageDeep : C.border,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: C.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1))],
          ),
        ),
      ),
    );
  }
}

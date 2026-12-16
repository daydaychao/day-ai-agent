import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../router.dart';
import '../data/backend.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

class PasswordScreen extends ConsumerStatefulWidget {
  const PasswordScreen({super.key});

  @override
  ConsumerState<PasswordScreen> createState() => _PasswordState();
}

class _PasswordState extends ConsumerState<PasswordScreen> {
  String _buf = '';

  void _press(String k) {
    if (_buf.length >= 6 && k != 'del') return;
    setState(() => _buf = k == 'del' ? (_buf.isEmpty ? '' : _buf.substring(0, _buf.length - 1)) : _buf + k);
    if (_buf.length == 6) {
      Future.delayed(const Duration(milliseconds: 220), () {
        if (!mounted) return;
        final pw = _buf;
        runBackend(ref, (be) => be.setPassword(pw), (m) => showToast(context, m)).then((ok) {
          if (!ok || !mounted) return;
          ref.read(passwordProvider.notifier).set(pw);
          showAppModal(context, title: '變更成功', desc: '新的房門密碼已啟用', onOk: () => goBack(context));
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cur = ref.watch(passwordProvider);
    const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', 'del'];
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          TopBar(title: '變更房門密碼', onBack: () => goBack(context)),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
            child: AppCard(
              color: C.cream,
              borderColor: C.cream,
              padding: const EdgeInsets.all(18),
              child: Row(children: [
                Text('目前密碼', style: T.s(13.5, c: C.sub)),
                const Spacer(),
                Text(cur, style: T.s(21, w: FontWeight.w700, c: C.ink, ls: 3.4, tab: true)),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('輸入新的 6 位數密碼', style: T.s(13, w: FontWeight.w700, c: C.sub)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
            child: Row(children: [
              for (int i = 0; i < 6; i++) ...[
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 60,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: C.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: i < _buf.length || i == _buf.length ? C.sageDeep : C.border,
                        width: 1.5,
                      ),
                      boxShadow: i == _buf.length
                          ? [BoxShadow(color: C.sageDeep.withValues(alpha: 0.14), spreadRadius: 3)]
                          : null,
                    ),
                    child: Text(i < _buf.length ? '•' : '', style: T.s(28, w: FontWeight.w700, c: C.ink)),
                  ),
                ),
                if (i < 5) const SizedBox(width: 8),
              ]
            ]),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
            child: GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 58,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final k in keys)
                  if (k.isEmpty)
                    const SizedBox()
                  else
                    _Key(k: k, onTap: () => _press(k)),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _Key extends StatefulWidget {
  final String k;
  final VoidCallback onTap;
  const _Key({required this.k, required this.onTap});

  @override
  State<_Key> createState() => _KeyState();
}

class _KeyState extends State<_Key> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.96 : 1,
        duration: const Duration(milliseconds: 100),
        child: Container(
          decoration: BoxDecoration(
            color: _down ? C.cream : C.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: C.border),
          ),
          alignment: Alignment.center,
          child: widget.k == 'del'
              ? const Icon(Icons.backspace_outlined, size: 23, color: C.text)
              : Text(widget.k, style: T.s(23, w: FontWeight.w600, c: C.ink)),
        ),
      ),
    );
  }
}

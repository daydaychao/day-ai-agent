import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/backend.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

/// 帳號尚未通過平台審核
class PendingScreen extends ConsumerStatefulWidget {
  const PendingScreen({super.key});

  @override
  ConsumerState<PendingScreen> createState() => _PendingState();
}

class _PendingState extends ConsumerState<PendingScreen> {
  bool _busy = false;

  Future<void> _recheck() async {
    final be = ref.read(backendProvider);
    if (be == null) {
      showToast(context, '仍在審核中');
      return;
    }
    setState(() => _busy = true);
    try {
      final acc = await be.me();
      ref.read(statusProvider.notifier).set(acc.status, acc.note);
      if (acc.status == AccountStatus.approved) {
        ref.read(roleProvider.notifier).set(acc.role);
        await refreshAll(ref, role: acc.role);
        if (!mounted) return;
        context.go(acc.role == Role.host ? '/properties' : '/cleaning');
        return;
      }
      if (mounted) showToast(context, '仍在審核中');
    } catch (_) {
      if (mounted) showToast(context, '查詢失敗，請稍後再試');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _logout() async {
    await ref.read(backendProvider)?.signOut();
    ref.read(statusProvider.notifier).set(AccountStatus.approved);
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(statusProvider);
    final note = ref.read(statusProvider.notifier).note;
    final role = ref.watch(roleProvider);
    final (icon, title, desc, color) = switch (status) {
      AccountStatus.rejected => (
          Icons.cancel_outlined,
          '審核未通過',
          note == null || note.isEmpty ? '很抱歉，你的申請未通過審核。如有疑問請聯絡客服。' : note,
          C.danger,
        ),
      AccountStatus.suspended => (
          Icons.block_rounded,
          '帳號已停用',
          note == null || note.isEmpty ? '你的帳號目前已停用，請聯絡客服。' : note,
          C.danger,
        ),
      _ => (
          Icons.hourglass_top_rounded,
          '資料審核中',
          '感謝你註冊成為${role == Role.host ? '房東' : '清潔員'}！平台會在 1–2 個工作天內完成審核，通過後即可開始使用。',
          C.sageDeep,
        ),
    };
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(children: [
            const Spacer(),
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(color: C.tintSoft, shape: BoxShape.circle),
              child: Icon(icon, size: 40, color: color),
            ),
            const SizedBox(height: 22),
            Text(title, style: T.s(22, w: FontWeight.w700, c: C.ink)),
            const SizedBox(height: 12),
            Text(desc, textAlign: TextAlign.center, style: T.s(14, c: C.sub, h: 1.6)),
            const Spacer(),
            if (status == AccountStatus.pending) ...[
              BigButton(_busy ? '查詢中…' : '重新檢查審核狀態', onTap: _recheck),
              const SizedBox(height: 10),
            ],
            BigButton('登出', kind: BtnKind.ghost, onTap: _logout),
            const SizedBox(height: 20),
          ]),
        ),
      ),
    );
  }
}

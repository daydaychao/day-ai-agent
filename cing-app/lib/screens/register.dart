import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

import '../data/backend.dart';
import '../models/models.dart';
import '../router.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

/// 註冊（房東／清潔員皆需平台審核）
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterState();
}

class _RegisterState extends ConsumerState<RegisterScreen> {
  Role _role = Role.host;
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();
  final Map<String, String?> _err = {};
  bool _agree = false;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _pw, _pw2]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final email = _email.text.trim();
    setState(() {
      _err['name'] = _name.text.trim().isEmpty ? '請輸入姓名' : null;
      _err['phone'] = _phone.text.replaceAll(RegExp(r'\D'), '').length < 8 ? '請輸入正確電話' : null;
      _err['email'] = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email) ? null : '請輸入正確的 Email';
      _err['pw'] = _pw.text.length >= 6 ? null : '密碼至少 6 碼';
      _err['pw2'] = _pw2.text == _pw.text ? null : '兩次密碼不一致';
    });
    if (_err.values.any((e) => e != null)) return;
    if (!_agree) {
      showToast(context, '請先同意服務條款');
      return;
    }

    final be = ref.read(backendProvider);
    var needConfirm = false;
    if (be != null) {
      setState(() => _busy = true);
      try {
        needConfirm = await be.signUp(
          email: email,
          password: _pw.text,
          role: _role,
          name: _name.text.trim(),
          phone: _phone.text.trim(),
        );
      } on AuthException catch (e) {
        if (!mounted) return;
        setState(() => _busy = false);
        showToast(context, e.message.contains('registered') ? '此 Email 已註冊' : '註冊失敗：${e.message}');
        return;
      } catch (_) {
        if (!mounted) return;
        setState(() => _busy = false);
        showToast(context, '註冊失敗，請稍後再試');
        return;
      }
      if (!mounted) return;
      setState(() => _busy = false);
    }

    ref.read(roleProvider.notifier).set(_role);
    ref.read(statusProvider.notifier).set(AccountStatus.pending);
    if (needConfirm) {
      showAppModal(
        context,
        title: '請到信箱完成驗證',
        desc: '驗證信已寄到 $email。驗證後登入，資料會送交平台審核。',
        onOk: () => context.go('/login'),
      );
    } else {
      context.go('/pending');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          TopBar(title: '註冊帳號', onBack: () => goBack(context, fallback: '/login')),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(26, 6, 26, 24),
              children: [
                Text('選擇你的身份', style: T.s(13, w: FontWeight.w600, c: C.sub)),
                const SizedBox(height: 10),
                PillSegments(
                  boxed: true,
                  labels: const ['房東', '清潔員'],
                  index: _role == Role.host ? 0 : 1,
                  onChanged: (i) => setState(() => _role = i == 0 ? Role.host : Role.cleaner),
                ),
                const SizedBox(height: 10),
                Text(
                  _role == Role.host ? '管理房源、訂房，並把清潔工作派給清潔員。' : '接清潔案、回報照片，由房東驗收。',
                  style: T.s(12.5, c: C.muted, h: 1.5),
                ),
                const SizedBox(height: 18),
                Field(label: '姓名', controller: _name, error: _err['name']),
                const SizedBox(height: 14),
                Field(label: '手機', controller: _phone, keyboard: TextInputType.phone, error: _err['phone']),
                const SizedBox(height: 14),
                Field(label: 'Email', controller: _email, keyboard: TextInputType.emailAddress, error: _err['email']),
                const SizedBox(height: 14),
                Field(label: '密碼', controller: _pw, obscure: true, hint: '至少 6 碼', error: _err['pw']),
                const SizedBox(height: 14),
                Field(label: '確認密碼', controller: _pw2, obscure: true, error: _err['pw2']),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () => setState(() => _agree = !_agree),
                  child: Row(children: [
                    Icon(
                      _agree ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                      size: 22,
                      color: _agree ? C.sageDeep : C.muted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text('我同意服務條款與隱私權政策', style: T.s(13, c: C.text))),
                  ]),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: C.tintSoft, borderRadius: BorderRadius.circular(R.input)),
                  child: Text(
                    '為了保障房東與房客安全，所有帳號註冊後需經平台審核，通過後才能開始使用。',
                    style: T.s(12.5, c: C.sageDeep, h: 1.5),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(26, 8, 26, 16),
            child: BigButton(_busy ? '送出中…' : '送出註冊', onTap: _submit),
          ),
        ]),
      ),
    );
  }
}

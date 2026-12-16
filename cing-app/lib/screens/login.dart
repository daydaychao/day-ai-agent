import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginState();
}

class _LoginState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController(text: 'host@c-ing.app');
  final _pw = TextEditingController(text: '12345678');
  bool _show = false;
  String? _emailErr;
  String? _pwErr;

  @override
  void dispose() {
    _email.dispose();
    _pw.dispose();
    super.dispose();
  }

  void _setRole(int i) {
    final r = i == 0 ? Role.host : Role.cleaner;
    ref.read(roleProvider.notifier).set(r);
    _email.text = r == Role.host ? 'host@c-ing.app' : 'cleaner@c-ing.app';
  }

  void _login() {
    final okEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email.text.trim());
    setState(() {
      _emailErr = okEmail ? null : '請輸入正確的 Email';
      _pwErr = _pw.text.length >= 6 ? null : '密碼至少 6 碼';
    });
    if (_emailErr != null || _pwErr != null) return;
    // 後端依身份分流（目前為假資料，直接依切換器導向）
    context.go(ref.read(roleProvider) == Role.host ? '/properties' : '/cleaning');
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(roleProvider);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
            child: Column(children: [
              Image.asset('assets/logo-ink.png', height: 92),
              const SizedBox(height: 16),
              Text('歡迎回來', style: T.s(26, w: FontWeight.w700, c: C.ink, ls: -0.26)),
              const SizedBox(height: 16),
              Text(
                role == Role.host ? '登入以管理你的房源與訂房' : '登入以接案與管理你的清潔工作',
                style: T.s(14, c: C.sub),
              ),
              const SizedBox(height: 16),
              PillSegments(
                boxed: true,
                labels: const ['房東', '清潔員'],
                index: role == Role.host ? 0 : 1,
                onChanged: _setRole,
              ),
              const SizedBox(height: 16),
              Field(
                label: 'Email',
                controller: _email,
                keyboard: TextInputType.emailAddress,
                error: _emailErr,
              ),
              const SizedBox(height: 16),
              Field(
                label: '密碼',
                controller: _pw,
                obscure: !_show,
                error: _pwErr,
                suffix: GestureDetector(
                  onTap: () => setState(() => _show = !_show),
                  child: Icon(
                    _show ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    size: 20,
                    color: C.muted,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () => showToast(context, '示範版：尚未串接忘記密碼'),
                  child: Text('忘記密碼？', style: T.s(13, w: FontWeight.w600, c: C.sageDeep)),
                ),
              ),
              const SizedBox(height: 16),
              BigButton('登入', onTap: _login),
              const SizedBox(height: 16),
              Row(children: [
                const Expanded(child: Divider(color: C.line)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or', style: T.s(12.5, c: C.muted)),
                ),
                const Expanded(child: Divider(color: C.line)),
              ]),
              const SizedBox(height: 16),
              BigButton('使用 Google 登入',
                  kind: BtnKind.ghost,
                  icon: const Icon(Icons.g_mobiledata_rounded, size: 28, color: C.ink),
                  onTap: _login),
              const SizedBox(height: 10),
              BigButton('使用 Apple 登入',
                  kind: BtnKind.ghost,
                  icon: const Icon(Icons.apple_rounded, size: 22, color: C.ink),
                  onTap: _login),
            ]),
          ),
        ),
      ),
    );
  }
}

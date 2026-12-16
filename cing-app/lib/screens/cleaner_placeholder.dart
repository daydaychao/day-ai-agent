import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../widgets/ui.dart';

class CleanerPlaceholder extends StatelessWidget {
  const CleanerPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const IconBox(Icons.cleaning_services_outlined, size: 72),
            const SizedBox(height: 20),
            Text('清潔員端開發中', style: T.s(22, w: FontWeight.w700, c: C.ink)),
            const SizedBox(height: 8),
            Text('本版先完成房東端，清潔員端排在下一階段。',
                textAlign: TextAlign.center, style: T.sub),
            const SizedBox(height: 28),
            BigButton('回登入頁', kind: BtnKind.ghost, onTap: () => context.go('/login')),
          ]),
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'data/backend.dart';
import 'router.dart';
import 'theme/tokens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final backend = await Backend.init();
  runApp(ProviderScope(overrides: [backendProvider.overrideWithValue(backend)], child: const CingApp()));
}

class CingApp extends StatelessWidget {
  const CingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'c-ing 房東',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: router,
      locale: const Locale('zh', 'TW'),
      builder: (context, child) {
        // 桌面瀏覽器時，以手機寬度置中顯示
        return ColoredBox(
          color: const Color(0xFFE9E5DC),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: ClipRect(child: child),
            ),
          ),
        );
      },
    );
  }
}

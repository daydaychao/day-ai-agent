import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../router.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

class DeviceLogScreen extends ConsumerWidget {
  const DeviceLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(logsProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          TopBar(title: '設備進出紀錄', onBack: () => goBack(context)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
              children: [
                const SecTitle('大門 · 進出紀錄'),
                for (int i = 0; i < logs.length; i++)
                  IntrinsicHeight(
                    child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      SizedBox(
                        width: 28,
                        child: Stack(alignment: Alignment.topCenter, children: [
                          Positioned.fill(
                            top: i == 0 ? 20 : 0,
                            bottom: i == logs.length - 1 ? 40 : 0,
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Container(width: 2, color: C.line),
                            ),
                          ),
                          Positioned(
                            top: 20,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: C.paper,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: logs[i].inDir ? C.sageDeep : C.muted,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ]),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 11),
                          child: AppCard(
                            radius: 16,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                            child: Row(children: [
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(logs[i].act, style: T.s(14.5, w: FontWeight.w700, c: C.ink)),
                                  const SizedBox(height: 2),
                                  Text(logs[i].date, style: T.s(12, c: C.sub)),
                                ]),
                              ),
                              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                Text(logs[i].time, style: T.s(14, w: FontWeight.w700, c: C.ink, tab: true)),
                                const SizedBox(height: 2),
                                Text(logs[i].inDir ? '已開門' : '已關門', style: T.s(11, c: C.muted)),
                              ]),
                            ]),
                          ),
                        ),
                      ),
                    ]),
                  ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

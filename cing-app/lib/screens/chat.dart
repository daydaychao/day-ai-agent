import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../router.dart';
import '../data/backend.dart';
import '../state/app_state.dart';
import '../state/cleaner_state.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';
import 'inbox.dart' show Avatar;

class ChatScreen extends ConsumerStatefulWidget {
  final String threadId;
  /// 清潔員端：與房東的單一對話（顯示於底部導覽分頁內，無返回鍵）
  final bool cleaner;
  const ChatScreen({super.key, this.threadId = '', this.cleaner = false});

  @override
  ConsumerState<ChatScreen> createState() => _ChatState();
}

class _ChatState extends ConsumerState<ChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  Timer? _reply;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (widget.cleaner) {
        ref.read(cleanerThreadProvider.notifier).markRead();
      } else {
        ref.read(threadsProvider.notifier).markRead(widget.threadId);
      }
    });
  }

  @override
  void dispose() {
    _reply?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(_scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
        }
      });

  void _post(ChatMsg m) {
    final be = ref.read(backendProvider);
    if (be != null) {
      if (!m.photo) {
        final id = widget.cleaner ? ref.read(cleanerThreadProvider).id : widget.threadId;
        be.sendMessage(id, m.text!).then((_) => refreshAll(ref)).catchError((_) {
          if (mounted) showToast(context, '訊息送出失敗');
          return true;
        });
      }
      return;
    }
    if (widget.cleaner) {
      ref.read(cleanerThreadProvider.notifier).send(m);
    } else {
      ref.read(threadsProvider.notifier).send(widget.threadId, m);
    }
  }

  void _send(ChatMsg m) {
    _post(m);
    _toBottom();
    _reply?.cancel();
    if (ref.read(backendProvider) != null) return;
    _reply = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      _post(ChatMsg.text(m.photo ? '收到照片了，謝謝！' : '收到，謝謝您！', me: false));
      _toBottom();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.cleaner
        ? ref.watch(cleanerThreadProvider)
        : ref.watch(threadsProvider).firstWhere((x) => x.id == widget.threadId);
    final guest = t.type == ThreadType.guest;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients && _scroll.offset == 0) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          TopBar(
            title: '${t.prop} · ${t.name}',
            onBack: widget.cleaner ? null : () => goBack(context),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(t.meta, style: T.s(12, c: C.sub)),
            ),
          ),
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
              children: [
                Center(child: Text('今天', style: T.s(11.5, c: C.muted))),
                const SizedBox(height: 10),
                for (final m in t.msgs) ...[
                  _bubble(m, t, guest),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          if (t.archived)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(18, 4, 18, 14),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(color: C.cream, borderRadius: BorderRadius.circular(14)),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.lock_outline_rounded, size: 16, color: C.sub),
                const SizedBox(width: 8),
                Text('對話已結束，此訂單已完成、無法回覆', style: T.s(13.5, c: C.sub)),
              ]),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
              child: Row(children: [
                Tap(
                  onTap: () => _send(const ChatMsg.photo(me: true, caption: '已傳送照片')),
                  scale: 0.92,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(color: C.cream, shape: BoxShape.circle),
                    child: const Icon(Icons.photo_camera_outlined, size: 21, color: C.sageDeep),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      color: C.white,
                      borderRadius: BorderRadius.circular(R.pill),
                      border: Border.all(color: C.border),
                    ),
                    child: TextField(
                      controller: _input,
                      style: T.s(14.5),
                      onSubmitted: (_) => _sendText(),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        isCollapsed: true,
                        hintText: '輸入訊息',
                        hintStyle: T.s(14.5, c: C.muted),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Tap(
                  onTap: _sendText,
                  scale: 0.92,
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(color: C.sage, shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_forward_rounded, size: 21, color: C.sageInk),
                  ),
                ),
              ]),
            ),
        ]),
      ),
    );
  }

  void _sendText() {
    final v = _input.text.trim();
    if (v.isEmpty) return;
    _input.clear();
    _send(ChatMsg.text(v, me: true));
  }

  Widget _bubble(ChatMsg m, Thread t, bool guest) {
    final maxW = MediaQuery.of(context).size.width * 0.76;
    final Widget content;
    if (m.photo) {
      content = Column(
        crossAxisAlignment: m.me ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            width: 168,
            height: 126,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [C.sage, C.sageDeep],
              ),
            ),
            child: const Icon(Icons.photo_camera_outlined, size: 26, color: C.white),
          ),
          if (m.caption != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(m.caption!, style: T.s(12, c: C.muted)),
            ),
        ],
      );
    } else {
      content = Container(
        constraints: BoxConstraints(maxWidth: maxW),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: m.me ? C.sage : C.white,
          border: m.me ? null : Border.all(color: C.border),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(m.me ? 18 : 6),
            bottomRight: Radius.circular(m.me ? 6 : 18),
          ),
        ),
        child: Text(m.text!, style: T.s(14.5, c: m.me ? C.sageInk : C.text, h: 1.5)),
      );
    }
    if (m.me) {
      return Align(alignment: Alignment.centerRight, child: content);
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Avatar(t.av, guest: guest, size: 30),
      const SizedBox(width: 8),
      Flexible(child: content),
    ]);
  }
}

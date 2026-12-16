import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/tokens.dart';

/// 按下縮放的點擊容器
class Tap extends StatefulWidget {
  final VoidCallback? onTap;
  final Widget child;
  final double scale;
  const Tap({super.key, required this.child, this.onTap, this.scale = 0.985});

  @override
  State<Tap> createState() => _TapState();
}

class _TapState extends State<Tap> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 120),
        child: widget.child,
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double radius;
  final VoidCallback? onTap;
  final Gradient? gradient;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(15),
    this.color = C.white,
    this.borderColor = C.border,
    this.radius = R.card,
    this.onTap,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? color : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
    return onTap == null ? box : Tap(onTap: onTap, child: box);
  }
}

const gradCard = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [C.gradA, C.gradB],
);

/// 狀態標籤
class StatusPill extends StatelessWidget {
  final String label;
  final PillKind kind;
  final bool dot;
  const StatusPill(this.label, this.kind, {super.key, this.dot = true});

  @override
  Widget build(BuildContext context) {
    late Color bg, fg, dotC;
    switch (kind) {
      case PillKind.sage:
        bg = C.tint; fg = C.sageInk; dotC = C.sageDeep;
      case PillKind.amber:
        bg = C.amberPill; fg = C.amber; dotC = C.amberDot;
      case PillKind.gray:
        bg = C.grayPill; fg = C.sub; dotC = C.muted;
      case PillKind.danger:
        bg = C.dangerBg; fg = C.dangerInk; dotC = C.danger;
      case PillKind.info:
        bg = const Color(0xFFE8EEF2); fg = const Color(0xFF5A7385); dotC = const Color(0xFF7E9AAC);
      case PillKind.live:
        bg = C.liveBg; fg = C.sageInk; dotC = C.liveDot;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(R.pill)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (dot) ...[
          Container(width: 6, height: 6, decoration: BoxDecoration(color: dotC, shape: BoxShape.circle)),
          const SizedBox(width: 6),
        ],
        Text(label, style: T.s(12, w: FontWeight.w600, c: fg)),
      ]),
    );
  }
}

/// 方塊字母徽章（tint 底 + 45° 細斜紋）
class Mono extends StatelessWidget {
  final String letter;
  final double size;
  const Mono(this.letter, {super.key, this.size = 50});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: C.tint, borderRadius: BorderRadius.circular(size * 0.28)),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: _StripePainter(),
        child: Center(child: Text(letter, style: T.s(21, w: FontWeight.w700, c: C.sageInk))),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = C.sageDeep.withValues(alpha: 0.09)
      ..strokeWidth = 1;
    for (double x = -size.height; x < size.width; x += 6) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 底線式分頁
class UnderlineTabs extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  const UnderlineTabs({super.key, required this.labels, required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: C.line))),
      child: Row(children: [
        for (int i = 0; i < labels.length; i++)
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(i),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: i == index ? C.sageDeep : Colors.transparent, width: 2),
                  ),
                ),
                child: Center(
                  child: Text(labels[i],
                      style: T.s(14.5, w: FontWeight.w600, c: i == index ? C.ink : C.muted)),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

/// 膠囊分段（登入身份、收件匣篩選）
class PillSegments extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  /// true: 登入頁樣式（cream 底外框、選中白底）; false: 收件匣樣式（選中 sageDeep）
  final bool boxed;
  const PillSegments({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
    this.boxed = false,
  });

  @override
  Widget build(BuildContext context) {
    if (boxed) {
      return Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: C.cream, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == index ? C.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: i == index ? Sh.seg : null,
                  ),
                  child: Text(labels[i],
                      style: T.s(14.5, w: FontWeight.w600, c: i == index ? C.ink : C.sub)),
                ),
              ),
            ),
        ]),
      );
    }
    return Row(children: [
      for (int i = 0; i < labels.length; i++) ...[
        GestureDetector(
          onTap: () => onChanged(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: i == index ? C.sageDeep : C.cream,
              borderRadius: BorderRadius.circular(R.pill),
            ),
            child: Text(labels[i],
                style: T.s(13.5, w: FontWeight.w600, c: i == index ? C.white : C.sub)),
          ),
        ),
        const SizedBox(width: 8),
      ]
    ]);
  }
}

enum BtnKind { sage, soft, ghost, danger }

class BigButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final BtnKind kind;
  final Widget? icon;
  const BigButton(this.label, {super.key, this.onTap, this.kind = BtnKind.sage, this.icon});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    late Color bg, fg;
    Color? border;
    switch (kind) {
      case BtnKind.sage:
        bg = C.sage; fg = C.sageInk;
      case BtnKind.soft:
        bg = C.cream; fg = C.ink;
      case BtnKind.ghost:
        bg = C.white; fg = C.ink; border = C.border;
      case BtnKind.danger:
        bg = C.danger; fg = C.white;
    }
    return Tap(
      onTap: onTap,
      scale: 0.985,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Container(
          height: 54,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(R.input),
            border: border == null ? null : Border.all(color: border),
            boxShadow: kind == BtnKind.sage && enabled ? Sh.sageBtn : null,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[icon!, const SizedBox(width: 8)],
            Text(label, style: T.s(16, w: FontWeight.w600, c: fg)),
          ]),
        ),
      ),
    );
  }
}

/// 小的動作鈕（卡片內「詳情」「驗收」）
class SmallBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool primary;
  const SmallBtn(this.label, {super.key, required this.onTap, this.primary = false});

  @override
  Widget build(BuildContext context) {
    return Tap(
      onTap: onTap,
      scale: 0.94,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: primary ? C.sage : C.white,
          borderRadius: BorderRadius.circular(R.pill),
          border: Border.all(color: primary ? Colors.transparent : C.border),
        ),
        child: Text(label, style: T.s(13.5, w: FontWeight.w600, c: primary ? C.sageInk : C.ink)),
      ),
    );
  }
}

class SearchBox extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final String hint;
  const SearchBox({super.key, required this.onChanged, this.hint = '搜尋'});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(color: C.cream, borderRadius: BorderRadius.circular(13)),
      child: Row(children: [
        const Icon(Icons.search_rounded, size: 19, color: C.muted),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            onChanged: onChanged,
            style: T.s(14.5),
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: hint,
              hintStyle: T.s(14.5, c: C.muted),
            ),
          ),
        ),
      ]),
    );
  }
}

/// 子頁頂部列
class TopBar extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  const TopBar({super.key, required this.title, this.onBack, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 14, 6),
      child: SizedBox(
        height: 46,
        child: Row(children: [
          if (onBack != null)
            Tap(
              onTap: onBack,
              scale: 0.9,
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(Icons.chevron_left_rounded, size: 30, color: C.ink),
              ),
            )
          else
            const SizedBox(width: 12),
          Expanded(
            child: Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: T.s(17, w: FontWeight.w700, c: C.ink)),
          ),
          if (trailing != null) trailing!,
        ]),
      ),
    );
  }
}

class SecTitle extends StatelessWidget {
  final String text;
  const SecTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Text(text, style: T.s(13, w: FontWeight.w700, c: C.sub, ls: 0.3)),
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const EmptyState({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(children: [
          Icon(icon, size: 40, color: C.muted),
          const SizedBox(height: 12),
          Text(text, style: T.s(14, c: C.muted)),
        ]),
      );
}

/// 圓形圖示方塊（連結列、橫幅）
class IconBox extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color fg;
  final double size;
  const IconBox(this.icon, {super.key, this.bg = C.tint, this.fg = C.sageDeep, this.size = 40});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size * 0.3)),
        child: Icon(icon, size: size * 0.5, color: fg),
      );
}

// ---------------------------------------------------------------- Toast

OverlayEntry? _toast;
Timer? _toastTimer;

void showToast(BuildContext context, String msg) {
  _toastTimer?.cancel();
  _toast?.remove();
  final entry = OverlayEntry(
    builder: (_) => Positioned(
      left: 0,
      right: 0,
      bottom: 100,
      child: IgnorePointer(
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 250),
            builder: (_, v, child) => Opacity(
              opacity: v,
              child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: child),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: C.ink,
                borderRadius: BorderRadius.circular(R.pill),
                boxShadow: Sh.toast,
              ),
              child: Text(msg,
                  style: T.s(14, w: FontWeight.w500, c: C.white).copyWith(decoration: TextDecoration.none)),
            ),
          ),
        ),
      ),
    ),
  );
  _toast = entry;
  Overlay.of(context, rootOverlay: true).insert(entry);
  _toastTimer = Timer(const Duration(milliseconds: 1800), () {
    entry.remove();
    if (_toast == entry) _toast = null;
  });
}

// ---------------------------------------------------------------- Modal / Sheet

Future<void> showAppModal(
  BuildContext context, {
  required String title,
  required String desc,
  String okLabel = '好的',
  String? cancelLabel,
  IconData icon = Icons.check_rounded,
  bool danger = false,
  VoidCallback? onOk,
}) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: C.scrim,
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (ctx, a, b) => Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 300,
          padding: const EdgeInsets.fromLTRB(26, 30, 26, 22),
          decoration: BoxDecoration(color: C.white, borderRadius: BorderRadius.circular(R.sheet)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: danger ? C.dangerBg : C.tint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: danger ? C.danger : C.sageInk),
            ),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center, style: T.s(19, w: FontWeight.w700, c: C.ink)),
            const SizedBox(height: 8),
            Text(desc, textAlign: TextAlign.center, style: T.s(13.5, c: C.sub, h: 1.5)),
            const SizedBox(height: 22),
            BigButton(okLabel, kind: danger ? BtnKind.danger : BtnKind.sage, onTap: () {
              Navigator.of(ctx).pop();
              onOk?.call();
            }),
            if (cancelLabel != null) ...[
              const SizedBox(height: 10),
              BigButton(cancelLabel, kind: BtnKind.soft, onTap: () => Navigator.of(ctx).pop()),
            ],
          ]),
        ),
      ),
    ),
    transitionBuilder: (ctx, a, b, child) {
      final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(scale: Tween(begin: 0.94, end: 1.0).animate(curved), child: child),
      );
    },
  );
}

Future<V?> showPickSheet<V>(
  BuildContext context, {
  required String title,
  required List<(String, V)> options,
  V? selected,
}) {
  return showModalBottomSheet<V>(
    context: context,
    backgroundColor: C.white,
    barrierColor: C.scrim,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(R.sheet)),
    ),
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 10),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(color: C.border, borderRadius: BorderRadius.circular(2)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 6),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(title, style: T.s(13, w: FontWeight.w700, c: C.sub)),
          ),
        ),
        for (final o in options)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(ctx).pop(o.$2),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
              child: Row(children: [
                Expanded(
                  child: Text(o.$1,
                      style: T.s(15.5,
                          w: o.$2 == selected ? FontWeight.w700 : FontWeight.w500,
                          c: o.$2 == selected ? C.sageInk : C.text)),
                ),
                if (o.$2 == selected) const Icon(Icons.check_rounded, size: 20, color: C.sageDeep),
              ]),
            ),
          ),
        const SizedBox(height: 10),
      ]),
    ),
  );
}

/// 表單欄位（label + 輸入框）
class Field extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final TextInputType? keyboard;
  final bool obscure;
  final Widget? suffix;
  final String? error;
  final ValueChanged<String>? onChanged;
  const Field({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.keyboard,
    this.obscure = false,
    this.suffix,
    this.error,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: T.s(12.5, w: FontWeight.w600, c: C.sub)),
      const SizedBox(height: 7),
      _FocusBox(
        error: error != null,
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboard,
              obscureText: obscure,
              onChanged: onChanged,
              style: T.s(15, c: C.ink),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: T.s(15, c: C.muted),
              ),
            ),
          ),
          if (suffix != null) suffix!,
        ]),
      ),
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(error!, style: T.s(12, c: C.danger)),
        ),
    ]);
  }
}

class _FocusBox extends StatefulWidget {
  final Widget child;
  final bool error;
  const _FocusBox({required this.child, this.error = false});

  @override
  State<_FocusBox> createState() => _FocusBoxState();
}

class _FocusBoxState extends State<_FocusBox> {
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (f) => setState(() => _focus = f),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: C.white,
          borderRadius: BorderRadius.circular(R.input),
          border: Border.all(color: widget.error ? C.danger : (_focus ? C.sageDeep : C.border)),
          boxShadow: _focus
              ? [BoxShadow(color: C.sageDeep.withValues(alpha: 0.14), spreadRadius: 3)]
              : null,
        ),
        child: widget.child,
      ),
    );
  }
}

/// 可點擊的選擇欄位（下拉 / 日期）
class PickField extends StatelessWidget {
  final String label;
  final String? value;
  final String placeholder;
  final VoidCallback onTap;
  final IconData icon;
  final String? error;
  const PickField({
    super.key,
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
    this.icon = Icons.expand_more_rounded,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: T.s(12.5, w: FontWeight.w600, c: C.sub)),
      const SizedBox(height: 7),
      Tap(
        onTap: onTap,
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: C.white,
            borderRadius: BorderRadius.circular(R.input),
            border: Border.all(color: error != null ? C.danger : C.border),
          ),
          child: Row(children: [
            Expanded(
              child: Text(value ?? placeholder,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T.s(15, c: value == null ? C.muted : C.ink)),
            ),
            Icon(icon, size: 20, color: C.muted),
          ]),
        ),
      ),
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(error!, style: T.s(12, c: C.danger)),
        ),
    ]);
  }
}

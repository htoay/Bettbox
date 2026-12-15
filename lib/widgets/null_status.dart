import 'package:material_ui/material_ui.dart';

import '../common/common.dart';
import 'wallpaper.dart';

// 鸿蒙工具链（Dart 3.12）不支持上游 v1.19.9 用的 primary-constructors 语法
//（`class const NullStatus({...})`），改回常规构造 + 字段。
class NullStatus extends StatelessWidget {
  const NullStatus({
    super.key,
    required this.label,
    this.icon,
    this.description,
    this.action,
  });

  final String label;
  final IconData? icon;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    // 局部变量以启用空值提升（原 primary-constructor 写法的等价形式）
    final icon = this.icon;
    final description = this.description;
    final action = this.action;
    final colorScheme = context.colorScheme;
    final title = Text(
      label,
      textAlign: TextAlign.center,
      style: context.textTheme.titleMedium?.toBold,
    );
    if (icon == null && description == null && action == null) {
      return Center(child: WallpaperLabel(child: title));
    }
    final opacity = WallpaperScope.opacityOf(context);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              context.resolveIcon(icon),
              size: 34,
              color: colorScheme.primary.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 18),
        ],
        title,
        if (description != null) ...[
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (action != null) ...[const SizedBox(height: 22), action],
      ],
    );
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
        child: opacity == null
            ? content
            : Container(
                padding: const EdgeInsets.all(24),
                decoration: ShapeDecoration(
                  color: colorScheme.cardColor.withValues(alpha: opacity),
                  shape: RoundedSuperellipseBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: WallpaperScope.borderSideOf(colorScheme),
                  ),
                ),
                child: content,
              ),
      ),
    );
  }
}

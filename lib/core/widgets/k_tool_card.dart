import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/favorites/providers/favorites_provider.dart';
import '../../features/tools/domain/tool_definition.dart';
import '../constants/k_spacing.dart';
import '../theme/k_theme_extension.dart';
import 'k_glass_card.dart';

class KToolCard extends ConsumerStatefulWidget {
  final ToolDefinition tool;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool showCategoryBadge;
  final bool showFavoriteToggle;

  const KToolCard({
    super.key,
    required this.tool,
    required this.onTap,
    this.trailing,
    this.showCategoryBadge = false,
    this.showFavoriteToggle = true,
  });

  @override
  ConsumerState<KToolCard> createState() => _KToolCardState();
}

class _KToolCardState extends ConsumerState<KToolCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;
    final primaryColor = palette.primary;
    final textPrimary = palette.textPrimary;
    final textSecondary = palette.textSecondary;
    final isFavorite = ref.watch(favoritesProvider).contains(widget.tool.id);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: KGlassCard(
        onTap: widget.onTap,
        borderColor: _isHovered
            ? primaryColor.withValues(alpha: 0.55)
            : palette.glassBorder,
        padding: const EdgeInsets.all(KSpacing.md),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: _isHovered ? 0.22 : 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(widget.tool.icon, color: primaryColor, size: 22),
            ),
            const SizedBox(width: KSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.tool.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    widget.tool.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.trailing != null)
              widget.trailing!
            else if (widget.showFavoriteToggle)
              IconButton(
                tooltip: isFavorite ? 'Remove favorite' : 'Pin to favorites',
                visualDensity: VisualDensity.standard,
                icon: Icon(
                  isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 19,
                  color: isFavorite ? palette.warning : palette.textMuted,
                ),
                onPressed: () {
                  ref
                      .read(favoritesProvider.notifier)
                      .toggleFavorite(widget.tool.id);
                },
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/campus.dart';

extension LocalizedCampus on BuildContext {
  AppLocalizations get strings => AppLocalizations.of(this)!;
  String get language => Localizations.localeOf(this).languageCode;
}

class CampusPage extends StatelessWidget {
  const CampusPage({
    required this.title,
    required this.children,
    this.actions,
    this.maxWidth = 1080,
    super.key,
  });
  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: actions),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: children,
          ),
        ),
      ),
    ),
  );
}

/// A gradient banner with soft decorative circles, used at the top of the
/// guide and the building details.
class HeroBanner extends StatelessWidget {
  const HeroBanner({
    required this.icon,
    required this.title,
    this.subtitle,
    this.badge,
    this.trailing,
    this.footer,
    super.key,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? badge;
  final Widget? trailing;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final palette = CampusPalette.of(context);
    final text = Theme.of(context).textTheme;
    final onHero = palette.onHero;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: palette.heroGradient,
        borderRadius: BorderRadius.circular(28),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            PositionedDirectional(
              end: -50,
              top: -60,
              child: _Bubble(size: 170, color: onHero.withValues(alpha: 0.10)),
            ),
            PositionedDirectional(
              end: 50,
              bottom: -70,
              child: _Bubble(size: 130, color: onHero.withValues(alpha: 0.07)),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: onHero.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(icon, color: onHero, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: text.headlineSmall?.copyWith(
                                color: onHero,
                              ),
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                subtitle!,
                                style: text.bodyMedium?.copyWith(
                                  color: onHero.withValues(alpha: 0.88),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(width: 8),
                        trailing!,
                      ],
                    ],
                  ),
                  if (badge != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: onHero.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.science_outlined, size: 16, color: onHero),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              badge!,
                              style: text.labelMedium?.copyWith(
                                color: onHero,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (footer != null) ...[const SizedBox(height: 18), footer!],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A translucent figure shown inside a [HeroBanner].
class HeroStat extends StatelessWidget {
  const HeroStat({
    required this.icon,
    required this.value,
    required this.label,
    super.key,
  });
  final IconData icon;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final onHero = CampusPalette.of(context).onHero;
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: onHero.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: onHero),
                const SizedBox(width: 6),
                Text(
                  '$value',
                  style: text.titleMedium?.copyWith(color: onHero, height: 1.1),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelMedium?.copyWith(
                color: onHero.withValues(alpha: 0.88),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}

/// A rounded, tinted square that holds an icon.
class IconTile extends StatelessWidget {
  const IconTile({
    required this.icon,
    required this.background,
    required this.foreground,
    this.size = 46,
    super.key,
  });
  final IconData icon;
  final Color background;
  final Color foreground;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(size * 0.32),
    ),
    child: Icon(icon, color: foreground, size: size * 0.5),
  );
}

/// A compact figure card used in the summary row of the guide.
class StatCard extends StatelessWidget {
  const StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    super.key,
  });
  final IconData icon;
  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: MergeSemantics(
          child: Row(
            children: [
              IconTile(
                icon: icon,
                size: 42,
                background: color.withValues(alpha: 0.16),
                foreground: color,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$value',
                      style: theme.textTheme.titleLarge?.copyWith(height: 1.1),
                    ),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A section title with an optional count bubble.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {this.count, super.key});
  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 0, 12),
      child: Row(
        children: [
          Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
          if (count != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                '$count',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A centered message card for empty and error states.
class MessageCard extends StatelessWidget {
  const MessageCard({
    required this.icon,
    required this.message,
    required this.action,
    this.error = false,
    super.key,
  });
  final IconData icon;
  final String message;
  final Widget action;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        child: Column(
          children: [
            IconTile(
              icon: icon,
              size: 60,
              background: error
                  ? colors.errorContainer
                  : colors.secondaryContainer,
              foreground: error
                  ? colors.onErrorContainer
                  : colors.onSecondaryContainer,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            action,
          ],
        ),
      ),
    );
  }
}

/// A full-width notice shown under an action that could not be saved.
class ErrorNotice extends StatelessWidget {
  const ErrorNotice(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: colors.onErrorContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: colors.onErrorContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EntranceIcon extends StatelessWidget {
  const EntranceIcon(this.entrance, {super.key});
  final CampusEntrance entrance;

  @override
  Widget build(BuildContext context) {
    final palette = CampusPalette.of(context);
    return IconTile(
      icon: switch (entrance.access) {
        AccessKind.level => Icons.accessible_forward_rounded,
        AccessKind.ramp => Icons.accessible_rounded,
        AccessKind.steps => Icons.stairs_outlined,
      },
      background: entrance.stepFree
          ? palette.stepFreeContainer
          : palette.steppedContainer,
      foreground: entrance.stepFree
          ? palette.onStepFreeContainer
          : palette.onSteppedContainer,
    );
  }
}

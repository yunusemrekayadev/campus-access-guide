import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/preferences.dart';
import '../../../core/theme.dart';
import 'campus_widgets.dart';

class CampusSettingsPage extends StatefulWidget {
  const CampusSettingsPage({super.key});

  @override
  State<CampusSettingsPage> createState() => _CampusSettingsPageState();
}

class _CampusSettingsPageState extends State<CampusSettingsPage> {
  bool _saving = false;
  bool _failed = false;

  Future<void> _apply(Future<bool> Function() action) async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    final success = await action();
    if (!mounted) return;
    setState(() {
      _saving = false;
      _failed = !success;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final preferences = context.watch<AppPreferences>();
    return CampusPage(
      title: s.settings,
      maxWidth: 580,
      children: [
        _SettingsSection(
          icon: Icons.palette_outlined,
          title: s.theme,
          child: SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(s.system),
                icon: const Icon(Icons.brightness_auto_outlined),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(s.light),
                icon: const Icon(Icons.light_mode_outlined),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text(s.dark),
                icon: const Icon(Icons.dark_mode_outlined),
              ),
            ],
            selected: {preferences.theme},
            onSelectionChanged: _saving
                ? null
                : (value) => _apply(() => preferences.setTheme(value.first)),
          ),
        ),
        const SizedBox(height: 14),
        _SettingsSection(
          icon: Icons.translate_rounded,
          title: s.language,
          child: SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 'en', label: Text(s.english)),
              ButtonSegment(value: 'tr', label: Text(s.turkish)),
            ],
            selected: {preferences.language},
            onSelectionChanged: _saving
                ? null
                : (value) => _apply(() => preferences.setLanguage(value.first)),
          ),
        ),
        if (_saving) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(),
        ],
        if (_failed) ErrorNotice(s.prefsError),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: CampusPalette.of(context).heroGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.accessible_forward_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.about,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(s.appTitle, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        s.demo,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.icon,
    required this.title,
    required this.child,
  });
  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconTile(
                  icon: icon,
                  size: 40,
                  background: colors.primaryContainer,
                  foreground: colors.onPrimaryContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

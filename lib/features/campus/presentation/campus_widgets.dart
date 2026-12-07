import 'package:flutter/material.dart';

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
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: children,
          ),
        ),
      ),
    ),
  );
}

class EntranceIcon extends StatelessWidget {
  const EntranceIcon(this.entrance, {super.key});
  final CampusEntrance entrance;

  @override
  Widget build(BuildContext context) => Icon(switch (entrance.access) {
    AccessKind.level => Icons.accessible_forward,
    AccessKind.ramp => Icons.accessible,
    AccessKind.steps => Icons.stairs_outlined,
  }, color: entrance.stepFree ? Theme.of(context).colorScheme.primary : null);
}

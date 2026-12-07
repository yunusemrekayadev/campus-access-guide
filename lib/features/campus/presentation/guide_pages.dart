import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme.dart';
import '../domain/campus.dart';
import 'campus_controller.dart';
import 'campus_map.dart';
import 'campus_widgets.dart';

class CampusGuide extends StatefulWidget {
  const CampusGuide({this.buildingCode, super.key});
  final String? buildingCode;

  @override
  State<CampusGuide> createState() => _CampusGuideState();
}

class _CampusGuideState extends State<CampusGuide> {
  final _query = TextEditingController();
  late String? _selected = widget.buildingCode;
  bool _list = false;
  bool _favorites = false;
  bool _stepFree = false;

  @override
  void didUpdateWidget(covariant CampusGuide oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.buildingCode != null &&
        widget.buildingCode != oldWidget.buildingCode) {
      _selected = widget.buildingCode;
      _list = false;
      _favorites = false;
      _stepFree = false;
      _query.clear();
    }
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final palette = CampusPalette.of(context);
    final controller = context.watch<CampusController>();
    final matches = controller.filtered(
      search: _query.text,
      language: context.language,
      favorites: _favorites,
      stepFree: _stepFree,
    );
    final selected =
        matches.where((building) => building.code == _selected).firstOrNull ??
        matches.where((building) => building.stepFreeCount > 0).firstOrNull ??
        matches.firstOrNull;
    final all = controller.buildings;
    return CampusPage(
      title: s.appTitle,
      actions: [
        TextButton.icon(
          onPressed: () => context.push('/settings'),
          icon: const Icon(Icons.tune_rounded),
          label: Text(s.settings),
        ),
        const SizedBox(width: 8),
      ],
      children: [
        HeroBanner(
          icon: Icons.accessible_forward_rounded,
          title: s.campus,
          subtitle: s.intro,
          badge: s.demo,
          footer: controller.loading || controller.loadIssue != null
              ? null
              : Row(
                  children: [
                    Expanded(
                      child: HeroStat(
                        icon: Icons.apartment_rounded,
                        value: all.length,
                        label: s.statBuildings,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: HeroStat(
                        icon: Icons.accessible_rounded,
                        value: all.fold(
                          0,
                          (sum, item) => sum + item.stepFreeCount,
                        ),
                        label: s.statStepFree,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: HeroStat(
                        icon: Icons.star_rounded,
                        value: all.where((item) => item.favorite).length,
                        label: s.statSaved,
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 16),
        if (controller.loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (controller.loadIssue != null)
          const _LoadError()
        else ...[
          TextField(
            controller: _query,
            maxLength: 80,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: s.search,
              prefixIcon: const Icon(Icons.search_rounded),
              counterText: '',
            ),
          ),
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: false,
                label: Text(s.map),
                icon: const Icon(Icons.map_outlined),
              ),
              ButtonSegment(
                value: true,
                label: Text(s.list),
                icon: const Icon(Icons.view_list_rounded),
              ),
            ],
            selected: {_list},
            onSelectionChanged: (value) => setState(() => _list = value.first),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FilterChip(
                label: Text(s.stepFreeOnly),
                avatar: Icon(
                  Icons.accessible_rounded,
                  color: _stepFree ? palette.stepFree : null,
                ),
                selected: _stepFree,
                onSelected: (value) => setState(() => _stepFree = value),
              ),
              FilterChip(
                label: Text(s.favorites),
                avatar: Icon(
                  _favorites ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: _favorites ? palette.favorite : null,
                ),
                selected: _favorites,
                onSelected: (value) => setState(() => _favorites = value),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (selected == null)
            MessageCard(
              icon: Icons.search_off_rounded,
              message: s.noMatches,
              action: TextButton.icon(
                onPressed: () => setState(() {
                  _query.clear();
                  _favorites = false;
                  _stepFree = false;
                }),
                icon: const Icon(Icons.filter_alt_off_rounded),
                label: Text(s.clear),
              ),
            )
          else if (_list) ...[
            for (final item in matches)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _BuildingCard(
                  item: item,
                  open: () => context.push('/building/${item.code}'),
                ),
              ),
          ] else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    CampusMap(
                      buildings: controller.buildings,
                      visibleCodes: matches
                          .map((building) => building.code)
                          .toSet(),
                      selected: selected,
                      onSelected: (building) =>
                          setState(() => _selected = building.code),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 12, 10, 6),
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 6,
                        children: [
                          _LegendMark(
                            label: s.stepFree,
                            shape: Icons.circle,
                            color: palette.stepFree,
                          ),
                          _LegendMark(
                            label: s.stepped,
                            shape: Icons.square_rounded,
                            color: palette.stepped,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _BuildingCard(
              item: selected,
              highlighted: true,
              open: () => context.push('/building/${selected.code}'),
            ),
          ],
        ],
      ],
    );
  }
}

class _LegendMark extends StatelessWidget {
  const _LegendMark({
    required this.label,
    required this.shape,
    required this.color,
  });
  final String label;
  final IconData shape;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(shape, size: 12, color: color),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ],
  );
}

class _BuildingCard extends StatelessWidget {
  const _BuildingCard({
    required this.item,
    required this.open,
    this.highlighted = false,
  });
  final CampusBuilding item;
  final VoidCallback open;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final palette = CampusPalette.of(context);
    final accessible = item.stepFreeCount > 0;
    return Card(
      shape: highlighted
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(color: colors.primary, width: 1.5),
            )
          : null,
      child: InkWell(
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              IconTile(
                icon: item.favorite
                    ? Icons.star_rounded
                    : Icons.apartment_rounded,
                background: colors.primaryContainer,
                foreground: item.favorite
                    ? palette.favorite
                    : colors.onPrimaryContainer,
                size: 50,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name(context.language),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    _AccessPill(
                      label: accessible
                          ? s.stepFreeCount(item.stepFreeCount)
                          : s.noneStepFree,
                      stepFree: accessible,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccessPill extends StatelessWidget {
  const _AccessPill({required this.label, required this.stepFree});
  final String label;
  final bool stepFree;

  @override
  Widget build(BuildContext context) {
    final palette = CampusPalette.of(context);
    final foreground = stepFree
        ? palette.onStepFreeContainer
        : palette.onSteppedContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: stepFree ? palette.stepFreeContainer : palette.steppedContainer,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            stepFree ? Icons.accessible_rounded : Icons.stairs_outlined,
            size: 15,
            color: foreground,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: foreground, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError();

  @override
  Widget build(BuildContext context) => MessageCard(
    icon: Icons.cloud_off_rounded,
    error: true,
    message: context.strings.loadError,
    action: FilledButton.icon(
      onPressed: context.read<CampusController>().load,
      icon: const Icon(Icons.refresh_rounded),
      label: Text(context.strings.retry),
    ),
  );
}

class BuildingPage extends StatefulWidget {
  const BuildingPage({required this.code, super.key});
  final String code;

  @override
  State<BuildingPage> createState() => _BuildingPageState();
}

class _BuildingPageState extends State<BuildingPage> {
  bool _failed = false;

  Future<void> _favorite(CampusBuilding item) async {
    final saved = await context.read<CampusController>().toggleFavorite(item);
    if (mounted) setState(() => _failed = !saved);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final palette = CampusPalette.of(context);
    final controller = context.watch<CampusController>();
    final item = controller.find(widget.code);
    return CampusPage(
      title: s.details,
      maxWidth: 640,
      children: [
        if (controller.loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (controller.loadIssue != null)
          const _LoadError()
        else if (item == null)
          MessageCard(
            icon: Icons.location_off_rounded,
            message: s.missing,
            action: TextButton.icon(
              onPressed: () => context.go('/'),
              icon: const Icon(Icons.arrow_back_rounded),
              label: Text(s.back),
            ),
          )
        else ...[
          HeroBanner(
            icon: Icons.apartment_rounded,
            title: item.name(context.language),
            badge: s.demo,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: palette.onHero.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                item.abbreviation,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: palette.onHero,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.accessible_rounded,
                  value: item.stepFreeCount,
                  label: s.statStepFree,
                  color: palette.stepFree,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.stairs_outlined,
                  value: item.entrances.length - item.stepFreeCount,
                  label: s.statStepped,
                  color: palette.stepped,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton.tonalIcon(
            onPressed: controller.writing ? null : () => _favorite(item),
            icon: Icon(
              item.favorite ? Icons.star_rounded : Icons.star_outline_rounded,
              color: item.favorite ? palette.favorite : null,
            ),
            label: Text(item.favorite ? s.removeFavorite : s.addFavorite),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => context.go('/?building=${item.code}'),
            icon: const Icon(Icons.map_outlined),
            label: Text(s.locate),
          ),
          if (_failed) ErrorNotice(s.writeError),
          const SizedBox(height: 26),
          SectionHeader(s.entrances, count: item.entrances.length),
          if (item.stepFreeCount == 0) ...[
            ErrorNotice(s.noneStepFree),
            const SizedBox(height: 12),
          ],
          for (final entrance in item.entrances)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      EntranceIcon(entrance),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entrance.name(context.language),
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              [
                                entrance.stepFree ? s.stepFree : s.stepped,
                                if (entrance.access == AccessKind.ramp) s.ramp,
                                if (entrance.lift) s.lift,
                              ].join(' · '),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: entrance.stepFree
                                    ? palette.stepFree
                                    : theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (entrance.lift)
                        Tooltip(
                          message: s.lift,
                          excludeFromSemantics: true,
                          child: Icon(
                            Icons.elevator_outlined,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

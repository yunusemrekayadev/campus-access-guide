import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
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
    return CampusPage(
      title: s.appTitle,
      actions: [
        TextButton(
          onPressed: () => context.push('/settings'),
          child: Text(s.settings),
        ),
        const SizedBox(width: 8),
      ],
      children: [
        Container(
          padding: const EdgeInsets.all(21),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(21),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.campus,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                s.demo,
                style: TextStyle(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 7),
              Text(s.intro, style: TextStyle(color: colors.onPrimaryContainer)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (controller.loading)
          const LinearProgressIndicator()
        else if (controller.loadIssue != null)
          const _LoadError()
        else ...[
          TextField(
            controller: _query,
            maxLength: 80,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: s.search,
              prefixIcon: const Icon(Icons.search),
              counterText: '',
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChoiceChip(
                label: Text(s.map),
                avatar: const Icon(Icons.map_outlined),
                selected: !_list,
                onSelected: (_) => setState(() => _list = false),
              ),
              ChoiceChip(
                label: Text(s.list),
                avatar: const Icon(Icons.list),
                selected: _list,
                onSelected: (_) => setState(() => _list = true),
              ),
              FilterChip(
                label: Text(s.stepFreeOnly),
                selected: _stepFree,
                onSelected: (value) => setState(() => _stepFree = value),
              ),
              FilterChip(
                label: Text(s.favorites),
                selected: _favorites,
                onSelected: (value) => setState(() => _favorites = value),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (selected == null) ...[
            Text(s.noMatches, style: theme.textTheme.titleMedium),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => setState(() {
                  _query.clear();
                  _favorites = false;
                  _stepFree = false;
                }),
                child: Text(s.clear),
              ),
            ),
          ] else if (_list) ...[
            for (final item in matches)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _BuildingCard(
                  item: item,
                  open: () => context.push('/building/${item.code}'),
                ),
              ),
          ] else ...[
            CampusMap(
              buildings: controller.buildings,
              visibleCodes: matches.map((building) => building.code).toSet(),
              selected: selected,
              onSelected: (building) =>
                  setState(() => _selected = building.code),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                _LegendMark(
                  label: s.stepFree,
                  shape: Icons.circle,
                  color: colors.tertiary,
                ),
                _LegendMark(
                  label: s.stepped,
                  shape: Icons.square,
                  color: colors.outline,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _BuildingCard(
              item: selected,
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
      const SizedBox(width: 5),
      Flexible(child: Text(label)),
    ],
  );
}

class _BuildingCard extends StatelessWidget {
  const _BuildingCard({required this.item, required this.open});
  final CampusBuilding item;
  final VoidCallback open;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(item.favorite ? Icons.star : Icons.apartment_outlined),
        title: Text(item.name(context.language)),
        subtitle: Text(
          item.stepFreeCount == 0
              ? s.noneStepFree
              : s.stepFreeCount(item.stepFreeCount),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: open,
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(context.strings.loadError),
      TextButton(
        onPressed: context.read<CampusController>().load,
        child: Text(context.strings.retry),
      ),
    ],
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
    final controller = context.watch<CampusController>();
    final item = controller.find(widget.code);
    return CampusPage(
      title: s.details,
      maxWidth: 640,
      children: [
        if (controller.loading)
          const LinearProgressIndicator()
        else if (controller.loadIssue != null)
          const _LoadError()
        else if (item == null) ...[
          Text(s.missing),
          TextButton(onPressed: () => context.go('/'), child: Text(s.back)),
        ] else ...[
          Text(
            item.name(context.language),
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(s.demo),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: controller.writing ? null : () => _favorite(item),
                icon: Icon(item.favorite ? Icons.star : Icons.star_outline),
                label: Text(item.favorite ? s.removeFavorite : s.addFavorite),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go('/?building=${item.code}'),
                icon: const Icon(Icons.map_outlined),
                label: Text(s.locate),
              ),
            ],
          ),
          if (_failed) Semantics(liveRegion: true, child: Text(s.writeError)),
          const SizedBox(height: 22),
          Text(s.entrances, style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          if (item.stepFreeCount == 0) ...[
            Text(s.noneStepFree),
            const SizedBox(height: 10),
          ],
          for (final entrance in item.entrances)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Card(
                child: ListTile(
                  leading: EntranceIcon(entrance),
                  title: Text(entrance.name(context.language)),
                  subtitle: Text(
                    [
                      entrance.stepFree ? s.stepFree : s.stepped,
                      if (entrance.access == AccessKind.ramp) s.ramp,
                      if (entrance.lift) s.lift,
                    ].join(' · '),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

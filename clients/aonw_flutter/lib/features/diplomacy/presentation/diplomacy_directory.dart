part of 'diplomacy_overlay.dart';

enum _ContactFilter {
  contacts(AonwToolbarIconData.population),
  replies(AonwToolbarIconData.hourglass),
  wars(AonwToolbarIconData.crossedSwords),
  treaties(AonwToolbarIconData.diplomacy);

  const _ContactFilter(this.icon);
  final AonwToolbarIconData icon;

  bool includes(DiplomacyContact row) => switch (this) {
    contacts => true,
    replies => row.replyCount > 0,
    wars => row.atWar,
    treaties => row.hasTreaty,
  };
}

extension _DiplomacyDirectory on _DiplomacyPanelState {
  void _dismiss() {
    if (_filter == null) {
      widget.onClose?.call();
    } else {
      _changeFilter(null);
    }
  }

  Widget _backToContact() => IconButton(
    key: const ValueKey('diplomacy-back'),
    tooltip: context.aonwL10n.diplomacyDirectory('back'),
    onPressed: _dismiss,
    icon: const AonwToolbarIcon(
      AonwToolbarIconData.back,
      size: 20,
      color: AonwColorTokens.brandLight,
    ),
  );

  // Keep the draft and scroll position mounted but outside the focus tree
  // while browsing contacts. Merely opening a filter never loads a contact.
  Widget _withDirectory(Widget details) => Stack(
    children: [
      Visibility(visible: _filter == null, maintainState: true, child: details),
      if (_filter case final filter?)
        _ContactList(
          key: ValueKey((widget.actorPlayerId, filter)),
          filters: _filters(),
          contacts: _contacts.where(filter.includes).toList(),
          names: widget.playerNames,
          target: _target,
          currentTurn: widget.currentTurn,
          onSelect: widget.state.commandPending ? null : _selectContact,
        ),
    ],
  );

  Widget _filters() => LayoutBuilder(
    builder: (context, bounds) {
      final options = [
        for (final option in _ContactFilter.values)
          if (option == _filter || _contacts.any(option.includes)) option,
      ];
      final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
      final width = bounds.maxWidth / scale;
      final columns = width >= 92 * options.length
          ? options.length
          : width >= 184
          ? 2
          : 1;
      return Column(
        spacing: 6,
        children: [
          for (var start = 0; start < options.length; start += columns)
            IntrinsicHeight(
              child: Row(
                spacing: 6,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final option in options.skip(start).take(columns))
                    Expanded(
                      child: _filterButton(option, width / columns < 144),
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );

  Widget _filterButton(_ContactFilter option, bool compact) {
    final active = option == _filter;
    final label = context.aonwL10n.diplomacyDirectory(option.name);
    final count = _contacts.where(option.includes).length;
    final accent = switch (option) {
      _ContactFilter.wars => const Color(0xFFFF9985),
      _ContactFilter.treaties => AonwColorTokens.info,
      _ => AonwColorTokens.brand,
    };
    return Semantics(
      selected: active,
      expanded: active,
      child: OutlinedButton(
        key: option == _ContactFilter.contacts
            ? const ValueKey('diplomacy-target')
            : ValueKey(('diplomacy-filter', option.name)),
        autofocus: active,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AonwSizes.minimumInteractive),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
          side: BorderSide(color: accent.withAlpha(active ? 230 : 74)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          backgroundColor: active
              ? accent.withAlpha(48)
              : AonwColorTokens.chipSurface.withAlpha(150),
        ),
        onPressed: widget.state.commandPending && !active
            ? null
            : () => _changeFilter(active ? null : option),
        child: Semantics(
          label: '$label · $count',
          excludeSemantics: true,
          child: _filterLabel(
            active ? AonwToolbarIconData.close : option.icon,
            accent,
            count,
            label,
            compact,
          ),
        ),
      ),
    );
  }

  Widget _filterLabel(
    AonwToolbarIconData icon,
    Color accent,
    int count,
    String label,
    bool compact,
  ) {
    final value = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        AonwToolbarIcon(icon, color: accent, size: 16),
        Text(
          '$count',
          style: AonwTextStyles.bodyStrong.copyWith(
            fontSize: 15,
            color: accent,
          ),
        ),
      ],
    );
    final title = Text(
      label,
      textAlign: TextAlign.center,
      style: AonwTextStyles.bodyStrong,
    );
    if (compact) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 3,
        children: [value, title],
      );
    }
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [value, title],
    );
  }
}

final class _ContactList extends StatefulWidget {
  const _ContactList({
    required this.filters,
    required this.contacts,
    required this.names,
    required this.target,
    required this.currentTurn,
    required this.onSelect,
    super.key,
  });

  final Widget filters;
  final List<DiplomacyContact> contacts;
  final Map<String, String> names;
  final String? target;
  final int? currentTurn;
  final ValueChanged<String>? onSelect;

  @override
  State<_ContactList> createState() => _ContactListState();
}

final class _ContactListState extends State<_ContactList> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    final label = context.aonwL10n.diplomacyDirectory;
    String name(DiplomacyContact row) => copy.participant(row.id, widget.names);
    final onSelect = widget.onSelect;
    final query = _query.text.trim().toLowerCase();
    final rows = widget.contacts.where(
      (row) => name(row).toLowerCase().contains(query),
    );
    return ListView(
      key: const ValueKey('diplomacy-directory'),
      primary: false,
      padding: const EdgeInsets.all(AonwSpacing.md),
      children: [
        widget.filters,
        const SizedBox(height: AonwSpacing.md),
        if (widget.contacts.length >= 5 || _query.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AonwSpacing.md),
            child: TextField(
              key: const ValueKey('diplomacy-search'),
              controller: _query,
              onChanged: (_) => setState(() {}),
              decoration: _diplomacyField(label('search')).copyWith(
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: label('clear'),
                        onPressed: () => setState(_query.clear),
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
          ),
        if (rows.isEmpty) Text(label('empty'), style: AonwTextStyles.body),
        for (final row in rows)
          _ContactRow(
            key: ValueKey(('diplomacy-contact', row.id)),
            row: row,
            name: name(row),
            selected: widget.target == row.id,
            currentTurn: widget.currentTurn,
            onPressed: onSelect == null ? null : () => onSelect(row.id),
          ),
      ],
    );
  }
}

final class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.row,
    required this.name,
    required this.selected,
    required this.onPressed,
    required this.currentTurn,
    super.key,
  });
  final DiplomacyContact row;
  final String name;
  final bool selected;
  final int? currentTurn;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    return Semantics(
      selected: selected,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(AonwSizes.minimumInteractive),
            padding: const EdgeInsets.all(AonwSpacing.md),
            backgroundColor: selected
                ? AonwColorTokens.chipSurface
                : AonwColorTokens.card,
            side: BorderSide(
              color: selected
                  ? AonwColorTokens.brand
                  : AonwColorTokens.chipSurfaceDim,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AonwSpacing.xs,
                  children: [
                    Text(
                      name,
                      style: AonwTextStyles.bodyStrong.copyWith(fontSize: 15),
                    ),
                    _status(copy),
                    ..._activity(context, copy),
                  ],
                ),
              ),
              const SizedBox(width: AonwSpacing.sm),
              AonwToolbarIcon(
                selected
                    ? AonwToolbarIconData.checkCircle
                    : AonwToolbarIconData.arrowRight,
                size: 18,
                color: AonwColorTokens.brand,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _status(DiplomacyCopy copy) {
    final relation = row.relation;
    final color = _statusColor(relation.status);
    return Wrap(
      spacing: AonwSpacing.sm,
      runSpacing: AonwSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(Icons.circle, size: 10, color: color),
        Text(copy.name(relation.status), style: AonwTextStyles.bodyStrong),
        Text(
          copy.score(relation.relationScore),
          style: AonwTextStyles.bodySmall,
        ),
        if (relation.statusExpiresOnTurn case final expiry?)
          Text(
            copy.expires(expiry, currentTurn: currentTurn),
            style: AonwTextStyles.bodySmall,
          ),
      ],
    );
  }

  List<Widget> _activity(BuildContext context, DiplomacyCopy copy) {
    final l10n = context.aonwL10n;
    final label = l10n.diplomacyDirectory;
    return [
      if (row.replyDeadline case final deadline?)
        Text(
          '${label('due')} · ${row.replyCount}  ·  ${copy.expires(deadline, currentTurn: currentTurn)}',
          style: AonwTextStyles.bodyStrong.copyWith(
            color: AonwColorTokens.brandLight,
          ),
        ),
      if (row.tradeTurns case final turns?)
        Text(
          '${label('trade')} · ${row.tradeCount}  ·  ${label('next')} · ${l10n.turnCountLabel(turns)}',
          style: AonwTextStyles.bodySmall,
        ),
    ];
  }
}

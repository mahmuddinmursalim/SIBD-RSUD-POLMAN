import 'package:material_ui/material_ui.dart';

import '../core/data_store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/info_dialog.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({
    super.key,
    this.initialQuery = '',
    required this.onOpenHit,
  });

  final String initialQuery;
  final ValueChanged<SearchHit> onOpenHit;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const _quickQueries = [
    'O+',
    'Ahmad',
    'cito',
    'kritis',
    'pendonor',
    'REQ-2026',
  ];

  late final TextEditingController _controller;
  SearchCategory? _category;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyQuery(String query) {
    setState(() {
      _controller.text = query;
      _controller.selection = TextSelection.collapsed(offset: query.length);
    });
  }

  void _clear() {
    setState(() {
      _controller.clear();
      _category = null;
    });
  }

  void _openHit(SearchHit hit) {
    if (hit.category == SearchCategory.informasi) {
      for (final info in DataStore.instance.infos) {
        if (info.title == hit.title) {
          showInfoDialog(context, info);
          return;
        }
      }
    }
    widget.onOpenHit(hit);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataStore.instance,
      builder: (context, _) {
        final data = DataStore.instance;
        final query = _controller.text.trim();
        final allHits = data.search(query);
        final hits = _category == null
            ? allHits
            : allHits
                .where((hit) => hit.category == _category)
                .toList(growable: false);
        final counts = {
          for (final category in SearchCategory.values)
            category:
                allHits.where((hit) => hit.category == category).length,
        };

        return Padding(
          padding: const EdgeInsets.only(top: 28, bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeader(
                title: 'Pencarian',
                subtitle:
                    'Cari stok darah, pendonor, permintaan, dan informasi di '
                    'seluruh data SIBD dalam satu tempat.',
              ),
              const SizedBox(height: 20),
              AppCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _controller,
                      autofocus: true,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.ink,
                      ),
                      decoration: InputDecoration(
                        hintText:
                            'Cari golongan darah, nama pendonor, kode '
                            'permintaan, atau informasi…',
                        fillColor: Colors.white,
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 23,
                          color: AppColors.primary,
                        ),
                        suffixIcon: _controller.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Bersihkan pencarian',
                                onPressed: _clear,
                                icon: const Icon(
                                  Icons.close_rounded,
                                  size: 19,
                                  color: AppColors.muted,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          'Coba:',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                        for (final quick in _quickQueries)
                          _QuickQueryChip(
                            label: quick,
                            selected:
                                query.toLowerCase() == quick.toLowerCase(),
                            onTap: () => _applyQuery(quick),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilterPill(
                    label: 'Semua',
                    selected: _category == null,
                    count: query.isEmpty ? null : allHits.length,
                    onTap: () => setState(() => _category = null),
                  ),
                  for (final category in SearchCategory.values)
                    FilterPill(
                      label: category.label,
                      selected: _category == category,
                      count: query.isEmpty ? null : counts[category],
                      onTap: () => setState(() => _category = category),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              if (query.isEmpty)
                const AppCard(
                  padding: EdgeInsets.zero,
                  child: EmptyState(
                    icon: Icons.manage_search_rounded,
                    title: 'Mulai pencarian Anda',
                    message:
                        'Ketik kata kunci pada kolom di atas. Hasil dari '
                        'kategori stok darah, pendonor, permintaan, dan '
                        'informasi akan muncul secara langsung.',
                  ),
                )
              else if (hits.isEmpty)
                AppCard(
                  padding: EdgeInsets.zero,
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Tidak ada hasil untuk “$query”',
                    message:
                        'Periksa ejaan kata kunci atau coba istilah lain, '
                        'misalnya golongan darah (O+), nama pendonor, kode '
                        'permintaan (REQ-2026), atau topik informasi.',
                  ),
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.only(left: 2, bottom: 10),
                  child: Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.muted,
                      ),
                      children: [
                        TextSpan(
                          text: '${hits.length} hasil',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        TextSpan(
                          text: _category == null
                              ? ' untuk “$query”'
                              : ' di ${_category!.label} untuk “$query”',
                        ),
                      ],
                    ),
                  ),
                ),
                for (final category in SearchCategory.values)
                  if (hits.any((hit) => hit.category == category)) ...[
                    _ResultGroup(
                      category: category,
                      hits: hits
                          .where((hit) => hit.category == category)
                          .toList(growable: false),
                      query: query,
                      onOpenHit: _openHit,
                    ),
                    const SizedBox(height: 14),
                  ],
              ],
            ],
          ),
        );
      },
    );
  }
}

class _QuickQueryChip extends StatelessWidget {
  const _QuickQueryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.field,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.north_west_rounded,
                size: 12,
                color: selected ? AppColors.primary : AppColors.muted,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.primary : AppColors.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultGroup extends StatelessWidget {
  const _ResultGroup({
    required this.category,
    required this.hits,
    required this.query,
    required this.onOpenHit,
  });

  final SearchCategory category;
  final List<SearchHit> hits;
  final String query;
  final ValueChanged<SearchHit> onOpenHit;

  @override
  Widget build(BuildContext context) {
    final color = _categoryColor(category);
    final background = _categoryBackground(category);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 9),
          child: Row(
            children: [
              IconBadge(
                icon: _categoryIcon(category),
                color: color,
                background: background,
                size: 32,
                iconSize: 16,
              ),
              const SizedBox(width: 9),
              Text(
                category.label,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${hits.length}',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < hits.length; i++) ...[
                _ResultRow(
                  hit: hits[i],
                  query: query,
                  color: color,
                  background: background,
                  onTap: () => onOpenHit(hits[i]),
                ),
                if (i != hits.length - 1)
                  const Divider(height: 1, color: AppColors.borderSoft),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.hit,
    required this.query,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final SearchHit hit;
  final String query;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        hoverColor: AppColors.primarySoft.withValues(alpha: 0.35),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_categoryIcon(hit.category), size: 18, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildHighlightedText(
                      hit.title,
                      query,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    buildHighlightedText(
                      hit.subtitle,
                      query,
                      maxLines: 2,
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.45,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (hit.badge.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    hit.badge,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _categoryIcon(SearchCategory category) => switch (category) {
      SearchCategory.stok => Icons.bloodtype_rounded,
      SearchCategory.pendonor => Icons.groups_rounded,
      SearchCategory.permintaan => Icons.assignment_rounded,
      SearchCategory.informasi => Icons.campaign_rounded,
    };

Color _categoryColor(SearchCategory category) => switch (category) {
      SearchCategory.stok => AppColors.primary,
      SearchCategory.pendonor => AppColors.green,
      SearchCategory.permintaan => AppColors.blue,
      SearchCategory.informasi => AppColors.amber,
    };

Color _categoryBackground(SearchCategory category) => switch (category) {
      SearchCategory.stok => AppColors.primarySoft,
      SearchCategory.pendonor => AppColors.greenSoft,
      SearchCategory.permintaan => AppColors.blueSoft,
      SearchCategory.informasi => AppColors.amberSoft,
    };

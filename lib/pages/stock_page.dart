import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/data_store.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class StockPage extends StatefulWidget {
  const StockPage({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  late final TextEditingController _controller;
  StockStatus? _status;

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

  List<StockItem> _filtered(DataStore data) {
    final query = _controller.text.trim().toLowerCase();
    return data.stock.where((item) {
      if (_status != null && item.status != _status) return false;
      if (query.isEmpty) return true;
      final haystack =
          '${item.bloodType} ${item.status.label} prc wb tc ffp '
                  'golongan darah stok'
              .toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  Future<void> _openUpdate({String? initialType}) async {
    final message = await showDialog<String>(
      context: context,
      builder: (_) => _StockUpdateDialog(initialType: initialType),
    );
    if (message != null && mounted) {
      showAppSnack(context, message);
    }
  }

  Future<void> _openDetail(StockItem item) async {
    final action = await showDialog<String>(
      context: context,
      builder: (_) => _StockDetailDialog(item: item),
    );
    if (action == 'update' && mounted) {
      await _openUpdate(initialType: item.bloodType);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataStore.instance,
      builder: (context, _) {
        final data = DataStore.instance;
        final items = _filtered(data);

        return Padding(
          padding: const EdgeInsets.only(top: 28, bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Stok Darah',
                subtitle:
                    'Pantau ketersediaan kantong darah per golongan dan '
                    'komponen. Status diperbarui otomatis.',
                actions: [
                  FilledButton.icon(
                    onPressed: () => _openUpdate(),
                    icon: const Icon(Icons.tune_rounded, size: 17),
                    label: const Text('Perbarui Stok'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _SummaryGrid(data: data),
              const SizedBox(height: 18),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SearchInput(
                    controller: _controller,
                    width: 300,
                    hint: 'Cari golongan atau status…',
                    onChanged: (_) => setState(() {}),
                  ),
                  FilterPill(
                    label: 'Semua',
                    selected: _status == null,
                    count: data.stock.length,
                    onTap: () => setState(() => _status = null),
                  ),
                  FilterPill(
                    label: 'Aman',
                    selected: _status == StockStatus.aman,
                    count: data.safeTypes,
                    onTap: () => setState(() => _status = StockStatus.aman),
                  ),
                  FilterPill(
                    label: 'Menipis',
                    selected: _status == StockStatus.menipis,
                    count: data.lowTypes,
                    onTap: () => setState(() => _status = StockStatus.menipis),
                  ),
                  FilterPill(
                    label: 'Kritis',
                    selected: _status == StockStatus.kritis,
                    count: data.criticalTypes,
                    onTap: () => setState(() => _status = StockStatus.kritis),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _LegendDot(color: AppColors.primary, label: 'PRC'),
                  _LegendDot(color: AppColors.amber, label: 'WB'),
                  _LegendDot(color: AppColors.blue, label: 'TC'),
                  _LegendDot(color: AppColors.green, label: 'FFP'),
                  _LegendText(text: 'PRC: Packed Red Cells'),
                  _LegendText(text: 'WB: Whole Blood'),
                  _LegendText(text: 'TC: Thrombocyte'),
                  _LegendText(text: 'FFP: Fresh Frozen Plasma'),
                ],
              ),
              const SizedBox(height: 12),
              DataTableCard(
                minWidth: 900,
                children: [
                  AppDataRow(
                    header: true,
                    children: [
                      Expanded(
                        flex: 2,
                        child: TableHeading('Golongan'),
                      ),
                      const Expanded(child: TableHeading('PRC', align: TextAlign.right)),
                      const Expanded(child: TableHeading('WB', align: TextAlign.right)),
                      const Expanded(child: TableHeading('TC', align: TextAlign.right)),
                      const Expanded(child: TableHeading('FFP', align: TextAlign.right)),
                      const Expanded(
                        flex: 1,
                        child: TableHeading('Total', align: TextAlign.right),
                      ),
                      const Expanded(
                        flex: 15,
                        child: TableHeading('Status'),
                      ),
                      const Expanded(
                        flex: 1,
                        child: TableHeading('Aksi', align: TextAlign.right),
                      ),
                    ],
                  ),
                  for (final item in items)
                    AppDataRow(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.bloodtype_rounded,
                                  size: 15,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                item.bloodType,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: CellText(
                            '${item.prc}',
                            align: TextAlign.right,
                          ),
                        ),
                        Expanded(
                          child: CellText(
                            '${item.wb}',
                            align: TextAlign.right,
                          ),
                        ),
                        Expanded(
                          child: CellText(
                            '${item.tc}',
                            align: TextAlign.right,
                          ),
                        ),
                        Expanded(
                          child: CellText(
                            '${item.ffp}',
                            align: TextAlign.right,
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: CellText(
                            '${item.total}',
                            bold: true,
                            align: TextAlign.right,
                            color: AppColors.ink,
                          ),
                        ),
                        Expanded(
                          flex: 15,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: StockStatusPill(status: item.status),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => _openDetail(item),
                              style: TextButton.styleFrom(
                                minimumSize: const Size(0, 32),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              child: const Text('Detail'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (items.isEmpty)
                    SizedBox(
                      width: 900,
                      child: const EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'Stok tidak ditemukan',
                        message:
                            'Tidak ada data stok yang cocok dengan pencarian '
                            'atau filter Anda.',
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              const Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 13,
                    color: AppColors.muted,
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Ambang status: Kritis di bawah 10 kantong, Menipis di '
                      'bawah 25 kantong, Aman 25 kantong atau lebih. Target '
                      'ideal 40 kantong per golongan.',
                      style: TextStyle(fontSize: 11.5, color: AppColors.muted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.data});

  final DataStore data;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final itemWidth = width >= 900
            ? (width - 3 * 12) / 4
            : width >= 560
                ? (width - 12) / 2
                : width;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: itemWidth,
              child: _MiniSummary(
                label: 'Total kantong',
                value: formatNumber(data.totalBags),
                color: AppColors.primary,
                icon: Icons.water_drop_rounded,
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: _MiniSummary(
                label: 'Golongan aman',
                value: '${data.safeTypes}',
                color: AppColors.green,
                icon: Icons.verified_rounded,
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: _MiniSummary(
                label: 'Perlu penambahan',
                value: '${data.lowTypes}',
                color: AppColors.amber,
                icon: Icons.trending_down_rounded,
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: _MiniSummary(
                label: 'Stok kritis',
                value: '${data.criticalTypes}',
                color: AppColors.red,
                icon: Icons.warning_amber_rounded,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MiniSummary extends StatelessWidget {
  const _MiniSummary({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: AppColors.ink,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.inkSoft,
          ),
        ),
      ],
    );
  }
}

class _LegendText extends StatelessWidget {
  const _LegendText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
    );
  }
}

class _StockDetailDialog extends StatelessWidget {
  const _StockDetailDialog({required this.item});

  final StockItem item;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.bloodtype_rounded,
              color: AppColors.primary,
              size: 21,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Golongan ${item.bloodType}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.total} kantong tersedia',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Tutup',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StockStatusPill(status: item.status),
                  const SizedBox(width: 8),
                  Text(
                    'Diperbarui ${timeAgo(item.updatedAt)}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 6),
              for (final component in DataStore.components)
                _ComponentRow(
                  label: _componentName(component),
                  code: component,
                  value: item.bagsFor(component),
                  color: _componentColor(component),
                ),
              const SizedBox(height: 8),
              const Divider(),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.field,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 15,
                      color: AppColors.muted,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Target ideal 40 kantong per golongan. Status berubah '
                        'menjadi Menipis di bawah 25 kantong dan Kritis di '
                        'bawah 10 kantong.',
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.5,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Tutup'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).pop('update'),
          icon: const Icon(Icons.tune_rounded, size: 16),
          label: const Text('Perbarui'),
        ),
      ],
    );
  }
}

class _ComponentRow extends StatelessWidget {
  const _ComponentRow({
    required this.label,
    required this.code,
    required this.value,
    required this.color,
  });

  final String label;
  final String code;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 9),
          Text(
            code,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
          Text(
            '$value kantong',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

String _componentName(String code) => switch (code) {
      'PRC' => 'Packed Red Cells',
      'WB' => 'Whole Blood',
      'TC' => 'Thrombocyte',
      'FFP' => 'Fresh Frozen Plasma',
      _ => code,
    };

Color _componentColor(String code) => switch (code) {
      'PRC' => AppColors.primary,
      'WB' => AppColors.amber,
      'TC' => AppColors.blue,
      'FFP' => AppColors.green,
      _ => AppColors.muted,
    };

class _StockUpdateDialog extends StatefulWidget {
  const _StockUpdateDialog({this.initialType});

  final String? initialType;

  @override
  State<_StockUpdateDialog> createState() => _StockUpdateDialogState();
}

class _StockUpdateDialogState extends State<_StockUpdateDialog> {
  late String _type;
  String _component = 'PRC';
  bool _add = true;
  final TextEditingController _amountController =
      TextEditingController(text: '1');
  String? _error;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType ?? DataStore.bloodTypes.first;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  StockItem get _item {
    for (final item in DataStore.instance.stock) {
      if (item.bloodType == _type) return item;
    }
    return DataStore.instance.stock.first;
  }

  void _submit() {
    final amount = int.tryParse(_amountController.text.trim()) ?? 0;
    if (amount <= 0) {
      setState(() => _error = 'Jumlah harus lebih dari 0.');
      return;
    }
    final current = _item.bagsFor(_component);
    if (!_add && amount > current) {
      setState(
        () => _error = 'Stok tidak cukup. Tersedia $current kantong '
            '$_component untuk golongan $_type.',
      );
      return;
    }

    final delta = _add ? amount : -amount;
    final success = DataStore.instance.updateStock(_type, _component, delta);
    if (!success) {
      setState(() => _error = 'Stok tidak dapat diperbarui.');
      return;
    }
    Navigator.of(context).pop(
      'Stok $_type ($_component) ${_add ? 'ditambah' : 'dikurangi'} '
      '$amount kantong.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final available = _item.bagsFor(_component);

    return AlertDialog(
      title: Row(
        children: [
          const Expanded(child: Text('Perbarui Stok')),
          IconButton(
            tooltip: 'Tutup',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppFieldLabel('Golongan darah', required: true),
              AppSelect<String>(
                value: _type,
                items: [
                  for (final type in DataStore.bloodTypes)
                    DropdownMenuItem(value: type, child: Text(type)),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _type = value;
                      _error = null;
                    });
                  }
                },
              ),
              const SizedBox(height: 14),
              const AppFieldLabel('Komponen', required: true),
              AppSelect<String>(
                value: _component,
                items: [
                  for (final component in DataStore.components)
                    DropdownMenuItem(
                      value: component,
                      child: Text('$component · ${_componentName(component)}'),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _component = value;
                      _error = null;
                    });
                  }
                },
              ),
              const SizedBox(height: 14),
              const AppFieldLabel('Jenis pembaruan', required: true),
              Row(
                children: [
                  Expanded(
                    child: _ModeButton(
                      label: 'Tambah',
                      icon: Icons.add_rounded,
                      selected: _add,
                      color: AppColors.green,
                      onTap: () => setState(() {
                        _add = true;
                        _error = null;
                      }),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ModeButton(
                      label: 'Kurangi',
                      icon: Icons.remove_rounded,
                      selected: !_add,
                      color: AppColors.amber,
                      onTap: () => setState(() {
                        _add = false;
                        _error = null;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const AppFieldLabel('Jumlah kantong', required: true),
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  hintText: 'Contoh: 5',
                  prefixIcon: Icon(Icons.numbers_rounded, size: 19),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.blueSoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.blue.withValues(alpha: 0.15),
                  ),
                ),
                child: Text(
                  'Stok $_component golongan $_type saat ini: '
                  '$available kantong. Total golongan: ${_item.total} kantong.',
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.5,
                    color: AppColors.blue,
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.5,
                    color: AppColors.red,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Simpan')),
      ],
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color.withValues(alpha: 0.1) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: selected ? color : AppColors.border,
          width: selected ? 1.4 : 1.2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: selected ? color : AppColors.muted),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? color : AppColors.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

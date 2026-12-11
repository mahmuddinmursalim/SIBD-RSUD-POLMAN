import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/data_store.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../core/validators.dart';
import '../widgets/common.dart';

enum _RequestAction { detail, process, fulfill, reject }

class RequestsPage extends StatefulWidget {
  const RequestsPage({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<RequestsPage> createState() => _RequestsPageState();
}

class _RequestsPageState extends State<RequestsPage> {
  late final TextEditingController _controller;
  RequestStatus? _status;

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

  List<BloodRequest> _filtered(DataStore data) {
    final query = _controller.text.trim().toLowerCase();
    return data.requests.where((request) {
      if (_status != null && request.status != _status) return false;
      if (query.isEmpty) return true;
      final haystack =
          '${request.code} ${request.patient} ${request.room} '
                  '${request.bloodType} ${request.component} ${request.bags} '
                  '${request.priority.label} ${request.status.label} '
                  '${request.note}'
              .toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  int _count(DataStore data, RequestStatus? status) {
    if (status == null) return data.requests.length;
    return data.requests.where((request) => request.status == status).length;
  }

  Future<void> _openCreate() async {
    final request = await showDialog<BloodRequest>(
      context: context,
      builder: (_) => const _CreateRequestDialog(),
    );
    if (request == null || !mounted) return;
    setState(() {
      _controller.clear();
      _status = null;
    });
    showAppSnack(
      context,
      'Permintaan ${request.code} untuk ${request.patient} berhasil dibuat.',
    );
  }

  Future<void> _openDetail(BloodRequest request) async {
    final action = await showDialog<_RequestAction>(
      context: context,
      builder: (_) => _RequestDetailDialog(request: request),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case _RequestAction.detail:
        break;
      case _RequestAction.process:
        _process(request);
        break;
      case _RequestAction.fulfill:
        await _fulfill(request);
        break;
      case _RequestAction.reject:
        await _reject(request);
        break;
    }
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
    Color color = AppColors.primary,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            Expanded(child: Text(title)),
            IconButton(
              tooltip: 'Tutup',
              onPressed: () => Navigator.of(dialogContext).pop(false),
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          ],
        ),
        content: SizedBox(
          width: 420,
          child: Text(
            message,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.6,
              color: AppColors.inkSoft,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: color),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _process(BloodRequest request) {
    DataStore.instance.setRequestStatus(request, RequestStatus.diproses);
    showAppSnack(
      context,
      'Permintaan ${request.code} sekarang sedang diproses.',
      icon: Icons.local_shipping_outlined,
      color: AppColors.blue,
    );
  }

  Future<void> _fulfill(BloodRequest request) async {
    final data = DataStore.instance;
    final available = data.availableBags(request.bloodType, request.component);
    if (available <= 0) {
      showAppSnack(
        context,
        'Stok ${request.component} golongan ${request.bloodType} tidak '
        'tersedia. Permintaan belum dapat dipenuhi.',
        icon: Icons.error_outline_rounded,
        color: AppColors.red,
      );
      return;
    }

    final deduction = available < request.bags ? available : request.bags;
    final partial = available < request.bags;
    final confirmed = await _confirm(
      title: 'Penuhi permintaan?',
      message: partial
          ? 'Stok ${request.component} golongan ${request.bloodType} hanya '
              'tersedia $available kantong, sedangkan permintaan '
              '${request.bags} kantong. Stok yang tersedia ($deduction kantong) '
              'akan diserahkan dan permintaan ditandai terpenuhi.'
          : 'Stok ${request.component} golongan ${request.bloodType} akan '
              'dikurangi $deduction kantong dan permintaan ${request.code} '
              'ditandai terpenuhi.',
      confirmLabel: 'Penuhi',
    );
    if (!confirmed || !mounted) return;

    data.fulfillRequest(request);
    showAppSnack(
      context,
      'Permintaan ${request.code} terpenuhi. Stok ${request.component} '
      '${request.bloodType} berkurang $deduction kantong.',
    );
  }

  Future<void> _reject(BloodRequest request) async {
    final confirmed = await _confirm(
      title: 'Tolak permintaan?',
      message: 'Permintaan ${request.code} untuk ${request.patient} akan '
          'ditandai ditolak. Tindakan ini tidak mengubah stok darah.',
      confirmLabel: 'Tolak Permintaan',
      color: AppColors.red,
    );
    if (!confirmed || !mounted) return;

    DataStore.instance.setRequestStatus(request, RequestStatus.ditolak);
    showAppSnack(
      context,
      'Permintaan ${request.code} ditolak.',
      icon: Icons.cancel_outlined,
      color: AppColors.red,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataStore.instance,
      builder: (context, _) {
        final data = DataStore.instance;
        final requests = _filtered(data);

        return Padding(
          padding: const EdgeInsets.only(top: 28, bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Permintaan Darah',
                subtitle:
                    'Kelola permintaan darah dari ruang perawatan, mulai dari '
                    'pengajuan hingga kantong darah terpenuhi.',
                actions: [
                  FilledButton.icon(
                    onPressed: _openCreate,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Buat Permintaan'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final cardWidth = width >= 900
                      ? (width - 3 * 12) / 4
                      : width >= 560
                          ? (width - 12) / 2
                          : width;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: _RequestSummary(
                          label: 'Total permintaan',
                          value: '${data.requests.length}',
                          icon: Icons.assignment_rounded,
                          color: AppColors.blue,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _RequestSummary(
                          label: 'Menunggu',
                          value: '${data.pendingRequests}',
                          icon: Icons.hourglass_top_rounded,
                          color: AppColors.amber,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _RequestSummary(
                          label: 'Diproses',
                          value:
                              '${_count(data, RequestStatus.diproses)}',
                          icon: Icons.local_shipping_outlined,
                          color: AppColors.blue,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _RequestSummary(
                          label: 'Cito aktif',
                          value: '${data.citoRequests}',
                          icon: Icons.bolt_rounded,
                          color: AppColors.red,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SearchInput(
                    controller: _controller,
                    width: 310,
                    hint: 'Cari kode, pasien, ruang, atau status…',
                    onChanged: (_) => setState(() {}),
                  ),
                  FilterPill(
                    label: 'Semua',
                    selected: _status == null,
                    count: _count(data, null),
                    onTap: () => setState(() => _status = null),
                  ),
                  FilterPill(
                    label: 'Menunggu',
                    selected: _status == RequestStatus.menunggu,
                    count: _count(data, RequestStatus.menunggu),
                    onTap: () =>
                        setState(() => _status = RequestStatus.menunggu),
                  ),
                  FilterPill(
                    label: 'Diproses',
                    selected: _status == RequestStatus.diproses,
                    count: _count(data, RequestStatus.diproses),
                    onTap: () =>
                        setState(() => _status = RequestStatus.diproses),
                  ),
                  FilterPill(
                    label: 'Terpenuhi',
                    selected: _status == RequestStatus.terpenuhi,
                    count: _count(data, RequestStatus.terpenuhi),
                    onTap: () =>
                        setState(() => _status = RequestStatus.terpenuhi),
                  ),
                  FilterPill(
                    label: 'Ditolak',
                    selected: _status == RequestStatus.ditolak,
                    count: _count(data, RequestStatus.ditolak),
                    onTap: () =>
                        setState(() => _status = RequestStatus.ditolak),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              DataTableCard(
                minWidth: 1180,
                children: [
                  AppDataRow(
                    header: true,
                    children: const [
                      Expanded(flex: 3, child: TableHeading('Permintaan')),
                      Expanded(flex: 17, child: TableHeading('Ruang')),
                      Expanded(flex: 1, child: TableHeading('Golongan')),
                      Expanded(flex: 13, child: TableHeading('Komponen')),
                      Expanded(flex: 11, child: TableHeading('Prioritas')),
                      Expanded(flex: 12, child: TableHeading('Diajukan')),
                      Expanded(flex: 12, child: TableHeading('Status')),
                      Expanded(
                        flex: 15,
                        child: TableHeading('Aksi', align: TextAlign.right),
                      ),
                    ],
                  ),
                  for (final request in requests)
                    AppDataRow(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: _priorityColor(
                                    request.priority,
                                  ).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  request.priority == RequestPriority.cito
                                      ? Icons.bolt_rounded
                                      : Icons.assignment_outlined,
                                  size: 15,
                                  color: _priorityColor(request.priority),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      request.code,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      request.patient,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 17,
                          child: CellText(request.room),
                        ),
                        Expanded(
                          flex: 1,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                request.bloodType,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 13,
                          child: CellText(
                            '${request.component} · ${request.bags} kantong',
                          ),
                        ),
                        Expanded(
                          flex: 11,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: PriorityPill(priority: request.priority),
                          ),
                        ),
                        Expanded(
                          flex: 12,
                          child: CellText(timeAgo(request.createdAt)),
                        ),
                        Expanded(
                          flex: 12,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: RequestStatusPill(status: request.status),
                          ),
                        ),
                        Expanded(
                          flex: 15,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => _openDetail(request),
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(0, 32),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                child: const Text('Detail'),
                              ),
                              PopupMenuButton<_RequestAction>(
                                tooltip: 'Tindakan',
                                position: PopupMenuPosition.under,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                onSelected: (action) {
                                  switch (action) {
                                    case _RequestAction.detail:
                                      _openDetail(request);
                                      break;
                                    case _RequestAction.process:
                                      _process(request);
                                      break;
                                    case _RequestAction.fulfill:
                                      _fulfill(request);
                                      break;
                                    case _RequestAction.reject:
                                      _reject(request);
                                      break;
                                  }
                                },
                                itemBuilder: (_) => [
                                  const PopupMenuItem(
                                    value: _RequestAction.detail,
                                    child: _MenuLabel(
                                      icon: Icons.visibility_outlined,
                                      label: 'Lihat detail',
                                    ),
                                  ),
                                  if (request.status ==
                                      RequestStatus.menunggu)
                                    const PopupMenuItem(
                                      value: _RequestAction.process,
                                      child: _MenuLabel(
                                        icon: Icons.local_shipping_outlined,
                                        label: 'Proses permintaan',
                                      ),
                                    ),
                                  if (request.isActive)
                                    const PopupMenuItem(
                                      value: _RequestAction.fulfill,
                                      child: _MenuLabel(
                                        icon: Icons.check_circle_outline_rounded,
                                        label: 'Tandai terpenuhi',
                                      ),
                                    ),
                                  if (request.isActive)
                                    PopupMenuItem(
                                      value: _RequestAction.reject,
                                      child: const _MenuLabel(
                                        icon: Icons.cancel_outlined,
                                        label: 'Tolak permintaan',
                                        color: AppColors.red,
                                      ),
                                    ),
                                ],
                                icon: const Icon(
                                  Icons.more_horiz_rounded,
                                  size: 20,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  if (requests.isEmpty)
                    SizedBox(
                      width: 1180,
                      child: EmptyState(
                        icon: Icons.assignment_late_outlined,
                        title: 'Permintaan tidak ditemukan',
                        message:
                            'Tidak ada permintaan yang cocok dengan pencarian '
                            'atau filter status Anda.',
                        action: FilledButton.icon(
                          onPressed: _openCreate,
                          icon: const Icon(Icons.add_rounded, size: 17),
                          label: const Text('Buat Permintaan'),
                        ),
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
                      'Menandai permintaan sebagai terpenuhi akan mengurangi '
                      'stok komponen dan golongan darah terkait secara otomatis.',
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

Color _priorityColor(RequestPriority priority) => switch (priority) {
      RequestPriority.cito => AppColors.red,
      RequestPriority.urgent => AppColors.amber,
      RequestPriority.normal => AppColors.blue,
    };

class _MenuLabel extends StatelessWidget {
  const _MenuLabel({
    required this.icon,
    required this.label,
    this.color = AppColors.inkSoft,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 9),
        Text(label, style: TextStyle(fontSize: 13, color: color)),
      ],
    );
  }
}

class _RequestSummary extends StatelessWidget {
  const _RequestSummary({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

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

class _CreateRequestDialog extends StatefulWidget {
  const _CreateRequestDialog();

  @override
  State<_CreateRequestDialog> createState() => _CreateRequestDialogState();
}

class _CreateRequestDialogState extends State<_CreateRequestDialog> {
  final _formKey = GlobalKey<FormState>();
  final _patientController = TextEditingController();
  final _roomController = TextEditingController();
  final _bagsController = TextEditingController(text: '1');
  final _noteController = TextEditingController();

  String _bloodType = 'O+';
  String _component = 'PRC';
  RequestPriority _priority = RequestPriority.normal;

  @override
  void dispose() {
    _patientController.dispose();
    _roomController.dispose();
    _bagsController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int get _available =>
      DataStore.instance.availableBags(_bloodType, _component);

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final bags = int.parse(_bagsController.text.trim());
    final request = DataStore.instance.addRequest(
      patient: _patientController.text,
      room: _roomController.text,
      bloodType: _bloodType,
      component: _component,
      bags: bags,
      priority: _priority,
      note: _noteController.text,
    );
    Navigator.of(context).pop(request);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Expanded(child: Text('Buat Permintaan Darah')),
          IconButton(
            tooltip: 'Tutup',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppFieldLabel('Nama pasien', required: true),
                TextFormField(
                  controller: _patientController,
                  textInputAction: TextInputAction.next,
                  validator: (value) => validateRequired(value, 'Nama pasien'),
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Tn. Ahmad Yusuf',
                    prefixIcon: Icon(Icons.person_outline_rounded, size: 19),
                  ),
                ),
                const SizedBox(height: 14),
                const AppFieldLabel('Ruang / unit asal', required: true),
                TextFormField(
                  controller: _roomController,
                  textInputAction: TextInputAction.next,
                  validator: (value) => validateRequired(value, 'Ruang'),
                  decoration: const InputDecoration(
                    hintText: 'Contoh: IGD, ICU, Rawat Inap Melati',
                    prefixIcon: Icon(
                      Icons.meeting_room_outlined,
                      size: 19,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppFieldLabel('Golongan darah'),
                          AppSelect<String>(
                            value: _bloodType,
                            items: [
                              for (final type in DataStore.bloodTypes)
                                DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _bloodType = value);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppFieldLabel('Komponen'),
                          AppSelect<String>(
                            value: _component,
                            items: [
                              for (final component in DataStore.components)
                                DropdownMenuItem(
                                  value: component,
                                  child: Text(component),
                                ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _component = value);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppFieldLabel('Jumlah kantong', required: true),
                          TextFormField(
                            controller: _bagsController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator: (value) {
                              final bags = int.tryParse(value?.trim() ?? '');
                              if (bags == null || bags < 1) {
                                return 'Minimal 1 kantong.';
                              }
                              if (bags > 20) {
                                return 'Maksimal 20 kantong.';
                              }
                              return null;
                            },
                            decoration: const InputDecoration(
                              hintText: 'Contoh: 3',
                              prefixIcon: Icon(Icons.numbers_rounded, size: 19),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppFieldLabel('Prioritas'),
                          AppSelect<RequestPriority>(
                            value: _priority,
                            items: [
                              for (final priority in RequestPriority.values)
                                DropdownMenuItem(
                                  value: priority,
                                  child: Text(priority.label),
                                ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _priority = value);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const AppFieldLabel('Catatan klinis (opsional)'),
                TextFormField(
                  controller: _noteController,
                  maxLines: 3,
                  textInputAction: TextInputAction.newline,
                  decoration: const InputDecoration(
                    hintText:
                        'Contoh: Hb 6,8 g/dL, persiapan tindakan operasi…',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _available > 0
                        ? AppColors.blueSoft
                        : AppColors.redSoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: (_available > 0
                              ? AppColors.blue
                              : AppColors.red)
                          .withValues(alpha: 0.15),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        _available > 0
                            ? Icons.inventory_2_outlined
                            : Icons.warning_amber_rounded,
                        size: 16,
                        color: _available > 0
                            ? AppColors.blue
                            : AppColors.red,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Stok $_component golongan $_bloodType saat ini: '
                          '$_available kantong. Permintaan akan masuk dengan '
                          'status menunggu.',
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.5,
                            color: _available > 0
                                ? AppColors.blue
                                : AppColors.red,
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
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.send_rounded, size: 16),
          label: const Text('Kirim Permintaan'),
        ),
      ],
    );
  }
}

class _RequestDetailDialog extends StatelessWidget {
  const _RequestDetailDialog({required this.request});

  final BloodRequest request;

  @override
  Widget build(BuildContext context) {
    final available = DataStore.instance.availableBags(
      request.bloodType,
      request.component,
    );

    return AlertDialog(
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _priorityColor(
                request.priority,
              ).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              request.priority == RequestPriority.cito
                  ? Icons.bolt_rounded
                  : Icons.assignment_outlined,
              size: 21,
              color: _priorityColor(request.priority),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.code,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    PriorityPill(priority: request.priority),
                    const SizedBox(width: 6),
                    RequestStatusPill(status: request.status),
                  ],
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
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              _DetailRow(
                icon: Icons.person_outline_rounded,
                label: 'Pasien',
                value: request.patient,
              ),
              _DetailRow(
                icon: Icons.meeting_room_outlined,
                label: 'Ruang',
                value: request.room,
              ),
              _DetailRow(
                icon: Icons.bloodtype_outlined,
                label: 'Darah',
                value: '${request.component} golongan ${request.bloodType}',
              ),
              _DetailRow(
                icon: Icons.inventory_2_outlined,
                label: 'Jumlah',
                value: '${request.bags} kantong',
              ),
              _DetailRow(
                icon: Icons.schedule_rounded,
                label: 'Diajukan',
                value: formatDateTime(request.createdAt),
              ),
              const SizedBox(height: 6),
              const Divider(),
              const SizedBox(height: 10),
              const Text(
                'Catatan klinis',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                request.note.isEmpty ? 'Tidak ada catatan.' : request.note,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.6,
                  color: request.note.isEmpty
                      ? AppColors.muted
                      : AppColors.inkSoft,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: available > 0
                      ? AppColors.greenSoft
                      : AppColors.redSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      available > 0
                          ? Icons.verified_outlined
                          : Icons.error_outline_rounded,
                      size: 16,
                      color: available > 0
                          ? AppColors.green
                          : AppColors.red,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        available > 0
                            ? 'Stok tersedia saat ini $available kantong '
                                '${request.component} golongan '
                                '${request.bloodType}.'
                            : 'Stok ${request.component} golongan '
                                '${request.bloodType} sedang kosong.',
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.5,
                          color: available > 0
                              ? AppColors.green
                              : AppColors.red,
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
        if (request.status == RequestStatus.menunggu)
          OutlinedButton.icon(
            onPressed: () =>
                Navigator.of(context).pop(_RequestAction.process),
            icon: const Icon(Icons.local_shipping_outlined, size: 16),
            label: const Text('Proses'),
          ),
        if (request.isActive)
          FilledButton.icon(
            onPressed: () =>
                Navigator.of(context).pop(_RequestAction.fulfill),
            icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
            label: const Text('Penuhi'),
          ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.muted),
          const SizedBox(width: 9),
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.inkSoft,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

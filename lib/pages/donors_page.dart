import 'package:material_ui/material_ui.dart';

import '../core/data_store.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../core/validators.dart';
import '../widgets/common.dart';

class DonorsPage extends StatefulWidget {
  const DonorsPage({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<DonorsPage> createState() => _DonorsPageState();
}

class _DonorsPageState extends State<DonorsPage> {
  late final TextEditingController _controller;
  bool? _eligible;
  String _bloodType = 'Semua golongan';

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

  List<Donor> _filtered(DataStore data) {
    final query = _controller.text.trim().toLowerCase();
    return data.donors.where((donor) {
      if (_eligible != null && donor.isEligible != _eligible) return false;
      if (_bloodType != 'Semua golongan' && donor.bloodType != _bloodType) {
        return false;
      }
      if (query.isEmpty) return true;
      final haystack =
          '${donor.name} ${donor.nik} ${donor.phone} ${donor.city} '
                  '${donor.bloodType} ${donor.eligibilityLabel} ${donor.gender}'
              .toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  Future<void> _openAddDonor() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _AddDonorDialog(),
    );
    if (name == null || !mounted) return;
    setState(() {
      _controller.clear();
      _eligible = null;
      _bloodType = 'Semua golongan';
    });
    showAppSnack(context, 'Pendonor $name berhasil ditambahkan.');
  }

  void _openDetail(Donor donor) {
    showDialog<void>(
      context: context,
      builder: (_) => _DonorDetailDialog(donor: donor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataStore.instance,
      builder: (context, _) {
        final data = DataStore.instance;
        final donors = _filtered(data);
        final notEligible = data.donors.length - data.eligibleDonors;

        return Padding(
          padding: const EdgeInsets.only(top: 28, bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Pendonor',
                subtitle:
                    'Kelola data pendonor, riwayat donor, dan status '
                    'kelayakan donor (masa tunggu 60 hari).',
                actions: [
                  FilledButton.icon(
                    onPressed: _openAddDonor,
                    icon: const Icon(Icons.person_add_alt_1_rounded, size: 17),
                    label: const Text('Tambah Pendonor'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final cardWidth = width >= 900
                      ? (width - 2 * 12) / 3
                      : width >= 560
                          ? (width - 12) / 2
                          : width;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: _DonorSummary(
                          label: 'Total pendonor',
                          value: '${data.donors.length}',
                          icon: Icons.groups_rounded,
                          color: AppColors.blue,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _DonorSummary(
                          label: 'Siap donor',
                          value: '${data.eligibleDonors}',
                          icon: Icons.favorite_rounded,
                          color: AppColors.green,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _DonorSummary(
                          label: 'Belum siap',
                          value: '$notEligible',
                          icon: Icons.schedule_rounded,
                          color: AppColors.amber,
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
                    width: 300,
                    hint: 'Cari nama, NIK, kota, atau golongan…',
                    onChanged: (_) => setState(() {}),
                  ),
                  FilterPill(
                    label: 'Semua',
                    selected: _eligible == null,
                    count: data.donors.length,
                    onTap: () => setState(() => _eligible = null),
                  ),
                  FilterPill(
                    label: 'Siap donor',
                    selected: _eligible == true,
                    count: data.eligibleDonors,
                    onTap: () => setState(() => _eligible = true),
                  ),
                  FilterPill(
                    label: 'Belum siap',
                    selected: _eligible == false,
                    count: notEligible,
                    onTap: () => setState(() => _eligible = false),
                  ),
                  SizedBox(
                    width: 172,
                    child: AppSelect<String>(
                      value: _bloodType,
                      items: [
                        const DropdownMenuItem(
                          value: 'Semua golongan',
                          child: Text('Semua golongan'),
                        ),
                        for (final type in DataStore.bloodTypes)
                          DropdownMenuItem(value: type, child: Text(type)),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _bloodType = value);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              DataTableCard(
                minWidth: 1000,
                children: [
                  AppDataRow(
                    header: true,
                    children: const [
                      Expanded(flex: 3, child: TableHeading('Pendonor')),
                      Expanded(flex: 1, child: TableHeading('Golongan')),
                      Expanded(flex: 16, child: TableHeading('Nomor HP')),
                      Expanded(
                        flex: 14,
                        child: TableHeading('Donor terakhir'),
                      ),
                      Expanded(
                        flex: 9,
                        child: TableHeading('Total', align: TextAlign.right),
                      ),
                      Expanded(flex: 13, child: TableHeading('Status')),
                      Expanded(
                        flex: 9,
                        child: TableHeading('Aksi', align: TextAlign.right),
                      ),
                    ],
                  ),
                  for (final donor in donors)
                    AppDataRow(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Row(
                            children: [
                              InitialsAvatar(name: donor.name, size: 34),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      donor.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      '${donor.city} · ${donor.nik}',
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
                                donor.bloodType,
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
                          flex: 16,
                          child: CellText(donor.phone),
                        ),
                        Expanded(
                          flex: 14,
                          child: CellText(formatDate(donor.lastDonation)),
                        ),
                        Expanded(
                          flex: 9,
                          child: CellText(
                            '${donor.totalDonations}×',
                            align: TextAlign.right,
                            bold: true,
                            color: AppColors.ink,
                          ),
                        ),
                        Expanded(
                          flex: 13,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: StatusPill(
                              label: donor.eligibilityLabel,
                              color: donor.isEligible
                                  ? AppColors.green
                                  : AppColors.amber,
                              background: donor.isEligible
                                  ? AppColors.greenSoft
                                  : AppColors.amberSoft,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 9,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => _openDetail(donor),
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
                  if (donors.isEmpty)
                    SizedBox(
                      width: 1000,
                      child: const EmptyState(
                        icon: Icons.person_search_rounded,
                        title: 'Pendonor tidak ditemukan',
                        message:
                            'Tidak ada pendonor yang cocok dengan pencarian '
                            'atau filter Anda.',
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

class _DonorSummary extends StatelessWidget {
  const _DonorSummary({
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

class _AddDonorDialog extends StatefulWidget {
  const _AddDonorDialog();

  @override
  State<_AddDonorDialog> createState() => _AddDonorDialogState();
}

class _AddDonorDialogState extends State<_AddDonorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nikController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();

  String _bloodType = 'O+';
  String _gender = 'Laki-laki';
  DateTime _lastDonation = DateTime.now();

  @override
  void dispose() {
    _nameController.dispose();
    _nikController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _lastDonation,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      helpText: 'Pilih tanggal donor terakhir',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (picked != null) setState(() => _lastDonation = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final donor = DataStore.instance.addDonor(
      name: _nameController.text,
      nik: _nikController.text,
      bloodType: _bloodType,
      phone: _phoneController.text,
      city: _cityController.text,
      gender: _gender,
      lastDonation: _lastDonation,
    );
    Navigator.of(context).pop(donor.name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Expanded(child: Text('Tambah Pendonor')),
          IconButton(
            tooltip: 'Tutup',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppFieldLabel('Nama lengkap', required: true),
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  validator: (value) => validateRequired(value, 'Nama'),
                  decoration: const InputDecoration(
                    hintText: 'Nama sesuai KTP',
                    prefixIcon: Icon(Icons.person_outline_rounded, size: 19),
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
                          const AppFieldLabel('Jenis kelamin'),
                          AppSelect<String>(
                            value: _gender,
                            items: const [
                              DropdownMenuItem(
                                value: 'Laki-laki',
                                child: Text('Laki-laki'),
                              ),
                              DropdownMenuItem(
                                value: 'Perempuan',
                                child: Text('Perempuan'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _gender = value);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const AppFieldLabel('Nomor HP', required: true),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: validatePhone,
                  decoration: const InputDecoration(
                    hintText: '08xx xxxx xxxx',
                    prefixIcon: Icon(Icons.phone_outlined, size: 19),
                  ),
                ),
                const SizedBox(height: 14),
                const AppFieldLabel('Kota / kecamatan', required: true),
                TextFormField(
                  controller: _cityController,
                  textInputAction: TextInputAction.next,
                  validator: (value) => validateRequired(value, 'Kota'),
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Polewali',
                    prefixIcon: Icon(Icons.location_on_outlined, size: 19),
                  ),
                ),
                const SizedBox(height: 14),
                const AppFieldLabel('NIK (opsional)'),
                TextFormField(
                  controller: _nikController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText: '16 digit NIK',
                    prefixIcon: Icon(
                      Icons.badge_outlined,
                      size: 19,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const AppFieldLabel('Tanggal donor terakhir'),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.field,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border, width: 1.2),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          formatFullDate(_lastDonation),
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.ink,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.expand_more_rounded,
                          size: 18,
                          color: AppColors.muted,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Pendonor dapat mendonorkan darah kembali setelah 60 hari '
                  'sejak donor terakhir.',
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.5,
                    color: AppColors.muted,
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
          icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
          label: const Text('Simpan Pendonor'),
        ),
      ],
    );
  }
}

class _DonorDetailDialog extends StatelessWidget {
  const _DonorDetailDialog({required this.donor});

  final Donor donor;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Expanded(child: Text('Detail Pendonor')),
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
                  InitialsAvatar(name: donor.name, size: 52),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          donor.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        StatusPill(
                          label: donor.eligibilityLabel,
                          color: donor.isEligible
                              ? AppColors.green
                              : AppColors.amber,
                          background: donor.isEligible
                              ? AppColors.greenSoft
                              : AppColors.amberSoft,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(),
              const SizedBox(height: 10),
              _DetailRow(
                icon: Icons.badge_outlined,
                label: 'NIK',
                value: donor.nik,
              ),
              _DetailRow(
                icon: Icons.bloodtype_outlined,
                label: 'Golongan',
                value: donor.bloodType,
              ),
              _DetailRow(
                icon: Icons.wc_rounded,
                label: 'Gender',
                value: donor.gender,
              ),
              _DetailRow(
                icon: Icons.phone_outlined,
                label: 'Nomor HP',
                value: donor.phone,
              ),
              _DetailRow(
                icon: Icons.location_on_outlined,
                label: 'Kota',
                value: donor.city,
              ),
              _DetailRow(
                icon: Icons.calendar_today_outlined,
                label: 'Donor terakhir',
                value: formatFullDate(donor.lastDonation),
              ),
              _DetailRow(
                icon: Icons.favorite_border_rounded,
                label: 'Total donor',
                value: '${donor.totalDonations} kali',
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: donor.isEligible
                      ? AppColors.greenSoft
                      : AppColors.amberSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  donor.isEligible
                      ? 'Pendonor telah melewati masa tunggu 60 hari dan siap '
                          'dijadwalkan untuk donor berikutnya.'
                      : 'Pendonor perlu menunggu hingga 60 hari sejak donor '
                          'terakhir sebelum dapat mendonorkan darah kembali.',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.5,
                    color: donor.isEligible
                        ? AppColors.green
                        : AppColors.amber,
                  ),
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
            width: 96,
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

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'formatters.dart';

enum StockStatus {
  aman('Aman'),
  menipis('Menipis'),
  kritis('Kritis');

  const StockStatus(this.label);
  final String label;
}

enum RequestPriority {
  cito('Cito'),
  urgent('Urgent'),
  normal('Normal');

  const RequestPriority(this.label);
  final String label;
}

enum RequestStatus {
  menunggu('Menunggu'),
  diproses('Diproses'),
  terpenuhi('Terpenuhi'),
  ditolak('Ditolak');

  const RequestStatus(this.label);
  final String label;

  bool get isFinal => this == terpenuhi || this == ditolak;
}

enum SearchCategory {
  stok('Stok Darah'),
  pendonor('Pendonor'),
  permintaan('Permintaan'),
  informasi('Informasi');

  const SearchCategory(this.label);
  final String label;
}

class StockItem {
  StockItem({
    required this.bloodType,
    required this.prc,
    required this.wb,
    required this.tc,
    required this.ffp,
    required this.updatedAt,
  });

  final String bloodType;
  int prc;
  int wb;
  int tc;
  int ffp;
  DateTime updatedAt;

  int get total => prc + wb + tc + ffp;

  StockStatus get status {
    if (total < 10) return StockStatus.kritis;
    if (total < 25) return StockStatus.menipis;
    return StockStatus.aman;
  }

  int bagsFor(String component) {
    return switch (component) {
      'PRC' => prc,
      'WB' => wb,
      'TC' => tc,
      'FFP' => ffp,
      _ => 0,
    };
  }

  void addFor(String component, int delta) {
    switch (component) {
      case 'PRC':
        prc = math.max(0, prc + delta);
        break;
      case 'WB':
        wb = math.max(0, wb + delta);
        break;
      case 'TC':
        tc = math.max(0, tc + delta);
        break;
      case 'FFP':
        ffp = math.max(0, ffp + delta);
        break;
    }
    updatedAt = DateTime.now();
  }
}

class Donor {
  const Donor({
    required this.id,
    required this.name,
    required this.nik,
    required this.bloodType,
    required this.phone,
    required this.city,
    required this.gender,
    required this.lastDonation,
    required this.totalDonations,
  });

  final String id;
  final String name;
  final String nik;
  final String bloodType;
  final String phone;
  final String city;
  final String gender;
  final DateTime lastDonation;
  final int totalDonations;

  bool get isEligible =>
      DateTime.now().difference(lastDonation).inDays >= 60;

  String get eligibilityLabel => isEligible ? 'Siap donor' : 'Belum siap';
}

class BloodRequest {
  BloodRequest({
    required this.code,
    required this.patient,
    required this.room,
    required this.bloodType,
    required this.component,
    required this.bags,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.note = '',
  });

  final String code;
  final String patient;
  final String room;
  final String bloodType;
  final String component;
  final int bags;
  final RequestPriority priority;
  RequestStatus status;
  final DateTime createdAt;
  final String note;

  bool get isActive => !status.isFinal;
}

class InfoItem {
  const InfoItem({
    required this.title,
    required this.summary,
    required this.body,
    required this.tag,
    required this.date,
  });

  final String title;
  final String summary;
  final String body;
  final String tag;
  final DateTime date;
}

class SearchHit {
  const SearchHit({
    required this.category,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.filter,
    this.detail,
  });

  final SearchCategory category;
  final String title;
  final String subtitle;
  final String badge;

  /// Kata kunci yang dipakai saat membuka halaman terkait.
  final String filter;

  /// Dipakai untuk hasil kategori informasi.
  final String? detail;
}

/// Sumber data demo untuk SIBD RSUD-POLMAN.
class DataStore extends ChangeNotifier {
  DataStore._();

  static final DataStore instance = DataStore._();

  static const bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  static const components = ['PRC', 'WB', 'TC', 'FFP'];
  static const stockTarget = 40;

  final List<StockItem> stock = _seedStock();
  final List<Donor> donors = _seedDonors();
  final List<BloodRequest> requests = _seedRequests();
  final List<InfoItem> infos = _seedInfos();

  // ---------------------------------------------------------------------------
  // Ringkasan
  // ---------------------------------------------------------------------------

  int get totalBags => stock.fold(0, (sum, item) => sum + item.total);
  int get safeTypes =>
      stock.where((item) => item.status == StockStatus.aman).length;
  int get lowTypes =>
      stock.where((item) => item.status == StockStatus.menipis).length;
  int get criticalTypes =>
      stock.where((item) => item.status == StockStatus.kritis).length;
  int get attentionTypes => lowTypes + criticalTypes;
  int get eligibleDonors =>
      donors.where((donor) => donor.isEligible).length;
  int get activeRequests =>
      requests.where((request) => request.isActive).length;
  int get pendingRequests => requests
      .where((request) => request.status == RequestStatus.menunggu)
      .length;
  int get citoRequests => requests
      .where(
        (request) =>
            request.isActive && request.priority == RequestPriority.cito,
      )
      .length;

  int availableBags(String bloodType, String component) {
    for (final item in stock) {
      if (item.bloodType == bloodType) return item.bagsFor(component);
    }
    return 0;
  }

  // ---------------------------------------------------------------------------
  // Mutasi data
  // ---------------------------------------------------------------------------

  bool updateStock(String bloodType, String component, int delta) {
    for (final item in stock) {
      if (item.bloodType != bloodType) continue;
      if (delta < 0 && item.bagsFor(component) + delta < 0) return false;
      item.addFor(component, delta);
      notifyListeners();
      return true;
    }
    return false;
  }

  Donor addDonor({
    required String name,
    required String nik,
    required String bloodType,
    required String phone,
    required String city,
    required String gender,
    required DateTime lastDonation,
  }) {
    final donor = Donor(
      id: 'D-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      nik: nik.trim().isEmpty ? '—' : nik.trim(),
      bloodType: bloodType,
      phone: phone.trim(),
      city: city.trim(),
      gender: gender,
      lastDonation: lastDonation,
      totalDonations: 1,
    );
    donors.insert(0, donor);
    notifyListeners();
    return donor;
  }

  BloodRequest addRequest({
    required String patient,
    required String room,
    required String bloodType,
    required String component,
    required int bags,
    required RequestPriority priority,
    String note = '',
  }) {
    final request = BloodRequest(
      code: _nextRequestCode(),
      patient: patient.trim(),
      room: room.trim(),
      bloodType: bloodType,
      component: component,
      bags: bags,
      priority: priority,
      status: RequestStatus.menunggu,
      createdAt: DateTime.now(),
      note: note.trim(),
    );
    requests.insert(0, request);
    notifyListeners();
    return request;
  }

  void setRequestStatus(BloodRequest request, RequestStatus status) {
    request.status = status;
    notifyListeners();
  }

  void fulfillRequest(BloodRequest request) {
    final available = availableBags(request.bloodType, request.component);
    final deduction = math.min(available, request.bags);
    if (deduction > 0) {
      updateStock(request.bloodType, request.component, -deduction);
    }
    request.status = RequestStatus.terpenuhi;
    notifyListeners();
  }

  String _nextRequestCode() {
    var highest = 0;
    for (final request in requests) {
      final parts = request.code.split('-');
      final number = int.tryParse(parts.last);
      if (number != null && number > highest) highest = number;
    }
    return 'REQ-${DateTime.now().year}-'
        '${(highest + 1).toString().padLeft(3, '0')}';
  }

  // ---------------------------------------------------------------------------
  // Pencarian global
  // ---------------------------------------------------------------------------

  List<SearchHit> search(String rawQuery, {SearchCategory? category}) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return const [];
    final hits = <SearchHit>[];

    bool matches(String haystack) => haystack.toLowerCase().contains(query);

    if (category == null || category == SearchCategory.stok) {
      for (final item in stock) {
        final haystack =
            '${item.bloodType} golongan darah stok ${item.status.label} '
            'prc packed red cells wb whole blood tc trombosit ffp plasma '
            '${item.total} ${item.prc} ${item.wb} ${item.tc} ${item.ffp}';
        if (!matches(haystack)) continue;
        hits.add(
          SearchHit(
            category: SearchCategory.stok,
            title: 'Stok darah ${item.bloodType}',
            subtitle:
                '${formatNumber(item.total)} kantong • ${item.status.label} • '
                'PRC ${item.prc} · WB ${item.wb} · TC ${item.tc} · FFP ${item.ffp}',
            badge: item.bloodType,
            filter: item.bloodType,
          ),
        );
      }
    }

    if (category == null || category == SearchCategory.pendonor) {
      for (final donor in donors) {
        final haystack =
            '${donor.name} ${donor.nik} ${donor.bloodType} ${donor.phone} '
            '${donor.city} ${donor.gender} ${donor.eligibilityLabel} '
            'pendonor donor';
        if (!matches(haystack)) continue;
        hits.add(
          SearchHit(
            category: SearchCategory.pendonor,
            title: donor.name,
            subtitle:
                '${donor.bloodType} • ${donor.city} • Donor terakhir '
                '${formatDate(donor.lastDonation)} • ${donor.eligibilityLabel}',
            badge: donor.bloodType,
            filter: donor.name,
          ),
        );
      }
    }

    if (category == null || category == SearchCategory.permintaan) {
      for (final request in requests) {
        final haystack =
            '${request.code} ${request.patient} ${request.room} '
            '${request.bloodType} ${request.component} ${request.bags} '
            '${request.priority.label} ${request.status.label} '
            'permintaan ${request.note}';
        if (!matches(haystack)) continue;
        hits.add(
          SearchHit(
            category: SearchCategory.permintaan,
            title: '${request.code} — ${request.patient}',
            subtitle:
                '${request.component} ${request.bags} kantong • '
                '${request.room} • ${request.priority.label} • '
                '${request.status.label}',
            badge: request.bloodType,
            filter: request.code,
          ),
        );
      }
    }

    if (category == null || category == SearchCategory.informasi) {
      for (final info in infos) {
        final haystack =
            '${info.title} ${info.summary} ${info.body} ${info.tag} '
            'informasi pengumuman berita';
        if (!matches(haystack)) continue;
        hits.add(
          SearchHit(
            category: SearchCategory.informasi,
            title: info.title,
            subtitle: '${info.tag} • ${formatDate(info.date)} • ${info.summary}',
            badge: info.tag,
            filter: info.title,
            detail: '${info.summary}\n\n${info.body}',
          ),
        );
      }
    }

    return hits;
  }

  Map<SearchCategory, int> countByCategory(String query) {
    final hits = search(query);
    return {
      for (final category in SearchCategory.values)
        category: hits.where((hit) => hit.category == category).length,
    };
  }

  // ---------------------------------------------------------------------------
  // Data demo
  // ---------------------------------------------------------------------------

  static List<StockItem> _seedStock() {
    final now = DateTime.now();
    return [
      StockItem(
        bloodType: 'A+',
        prc: 42,
        wb: 12,
        tc: 8,
        ffp: 16,
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      StockItem(
        bloodType: 'A-',
        prc: 14,
        wb: 4,
        tc: 2,
        ffp: 4,
        updatedAt: now.subtract(const Duration(hours: 4)),
      ),
      StockItem(
        bloodType: 'B+',
        prc: 36,
        wb: 10,
        tc: 7,
        ffp: 12,
        updatedAt: now.subtract(const Duration(hours: 1)),
      ),
      StockItem(
        bloodType: 'B-',
        prc: 7,
        wb: 2,
        tc: 1,
        ffp: 2,
        updatedAt: now.subtract(const Duration(hours: 6)),
      ),
      StockItem(
        bloodType: 'AB+',
        prc: 16,
        wb: 5,
        tc: 3,
        ffp: 6,
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
      StockItem(
        bloodType: 'AB-',
        prc: 3,
        wb: 1,
        tc: 1,
        ffp: 1,
        updatedAt: now.subtract(const Duration(hours: 8)),
      ),
      StockItem(
        bloodType: 'O+',
        prc: 52,
        wb: 14,
        tc: 10,
        ffp: 16,
        updatedAt: now.subtract(const Duration(minutes: 40)),
      ),
      StockItem(
        bloodType: 'O-',
        prc: 10,
        wb: 3,
        tc: 2,
        ffp: 3,
        updatedAt: now.subtract(const Duration(hours: 2, minutes: 20)),
      ),
    ];
  }

  static List<Donor> _seedDonors() {
    final now = DateTime.now();
    return [
      Donor(
        id: 'D-001',
        name: 'Ahmad Fauzi',
        nik: '7602 **** 1245',
        bloodType: 'A+',
        phone: '0812 4455 1122',
        city: 'Polewali',
        gender: 'Laki-laki',
        lastDonation: now.subtract(const Duration(days: 95)),
        totalDonations: 8,
      ),
      Donor(
        id: 'D-002',
        name: 'Siti Aminah',
        nik: '7602 **** 0987',
        bloodType: 'O+',
        phone: '0852 7788 2233',
        city: 'Mandar',
        gender: 'Perempuan',
        lastDonation: now.subtract(const Duration(days: 120)),
        totalDonations: 12,
      ),
      Donor(
        id: 'D-003',
        name: 'Muh. Rizal',
        nik: '7602 **** 3310',
        bloodType: 'B+',
        phone: '0813 5566 7788',
        city: 'Polewali',
        gender: 'Laki-laki',
        lastDonation: now.subtract(const Duration(days: 40)),
        totalDonations: 5,
      ),
      Donor(
        id: 'D-004',
        name: 'Andi Saputra',
        nik: '7602 **** 7711',
        bloodType: 'O-',
        phone: '0821 9988 1122',
        city: 'Campalagian',
        gender: 'Laki-laki',
        lastDonation: now.subtract(const Duration(days: 200)),
        totalDonations: 14,
      ),
      Donor(
        id: 'D-005',
        name: 'Nurul Hidayah',
        nik: '7602 **** 4521',
        bloodType: 'AB+',
        phone: '0857 3344 5566',
        city: 'Polewali',
        gender: 'Perempuan',
        lastDonation: now.subtract(const Duration(days: 70)),
        totalDonations: 6,
      ),
      Donor(
        id: 'D-006',
        name: 'Hasrul',
        nik: '7602 **** 6120',
        bloodType: 'A-',
        phone: '0812 1122 9090',
        city: 'Tinambung',
        gender: 'Laki-laki',
        lastDonation: now.subtract(const Duration(days: 15)),
        totalDonations: 3,
      ),
      Donor(
        id: 'D-007',
        name: 'Dewi Lestari',
        nik: '7602 **** 8802',
        bloodType: 'B-',
        phone: '0895 6655 4433',
        city: 'Wonomulyo',
        gender: 'Perempuan',
        lastDonation: now.subtract(const Duration(days: 100)),
        totalDonations: 9,
      ),
      Donor(
        id: 'D-008',
        name: 'Fajar Ramadhan',
        nik: '7602 **** 1134',
        bloodType: 'O+',
        phone: '0822 3344 8899',
        city: 'Polewali',
        gender: 'Laki-laki',
        lastDonation: now.subtract(const Duration(days: 62)),
        totalDonations: 7,
      ),
      Donor(
        id: 'D-009',
        name: 'Rahmawati',
        nik: '7602 **** 5567',
        bloodType: 'A+',
        phone: '0813 2211 7766',
        city: 'Balanipa',
        gender: 'Perempuan',
        lastDonation: now.subtract(const Duration(days: 30)),
        totalDonations: 11,
      ),
      Donor(
        id: 'D-010',
        name: 'Yusuf Hamdani',
        nik: '7602 **** 9088',
        bloodType: 'AB-',
        phone: '0851 8899 2233',
        city: 'Mandar',
        gender: 'Laki-laki',
        lastDonation: now.subtract(const Duration(days: 150)),
        totalDonations: 4,
      ),
      Donor(
        id: 'D-011',
        name: 'Indah Permata',
        nik: '7602 **** 2211',
        bloodType: 'B+',
        phone: '0896 5544 1100',
        city: 'Polewali',
        gender: 'Perempuan',
        lastDonation: now.subtract(const Duration(days: 80)),
        totalDonations: 10,
      ),
      Donor(
        id: 'D-012',
        name: 'Arman',
        nik: '7602 **** 7744',
        bloodType: 'O+',
        phone: '0823 4455 6677',
        city: 'Limboro',
        gender: 'Laki-laki',
        lastDonation: now.subtract(const Duration(days: 10)),
        totalDonations: 2,
      ),
    ];
  }

  static List<BloodRequest> _seedRequests() {
    final now = DateTime.now();
    return [
      BloodRequest(
        code: 'REQ-2026-008',
        patient: 'Tn. Ahmad Yusuf',
        room: 'IGD',
        bloodType: 'O+',
        component: 'PRC',
        bags: 3,
        priority: RequestPriority.cito,
        status: RequestStatus.menunggu,
        createdAt: now.subtract(const Duration(minutes: 25)),
        note: 'Pasien kecelakaan lalu lintas, Hb 6,8 g/dL.',
      ),
      BloodRequest(
        code: 'REQ-2026-007',
        patient: 'Ny. Hasnah',
        room: 'Rawat Inap Melati',
        bloodType: 'A+',
        component: 'WB',
        bags: 2,
        priority: RequestPriority.urgent,
        status: RequestStatus.diproses,
        createdAt: now.subtract(const Duration(hours: 2)),
        note: 'Persiapan tindakan operasi.',
      ),
      BloodRequest(
        code: 'REQ-2026-006',
        patient: 'An. Rizky',
        room: 'ICU',
        bloodType: 'B+',
        component: 'TC',
        bags: 1,
        priority: RequestPriority.cito,
        status: RequestStatus.diproses,
        createdAt: now.subtract(const Duration(hours: 3)),
        note: 'Trombositopenia, trombosit 18.000/µL.',
      ),
      BloodRequest(
        code: 'REQ-2026-005',
        patient: 'Ny. Nurmala',
        room: 'Kamar Operasi',
        bloodType: 'O-',
        component: 'PRC',
        bags: 4,
        priority: RequestPriority.cito,
        status: RequestStatus.menunggu,
        createdAt: now.subtract(const Duration(hours: 4)),
        note: 'Sectio caesarea dengan perdarahan.',
      ),
      BloodRequest(
        code: 'REQ-2026-004',
        patient: 'Tn. Sudirman',
        room: 'Rawat Inap Anggrek',
        bloodType: 'AB+',
        component: 'FFP',
        bags: 2,
        priority: RequestPriority.normal,
        status: RequestStatus.terpenuhi,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      BloodRequest(
        code: 'REQ-2026-003',
        patient: 'Ny. Dewi',
        room: 'IGD',
        bloodType: 'A-',
        component: 'PRC',
        bags: 1,
        priority: RequestPriority.urgent,
        status: RequestStatus.terpenuhi,
        createdAt: now.subtract(const Duration(days: 1, hours: 4)),
      ),
      BloodRequest(
        code: 'REQ-2026-002',
        patient: 'An. Fahri',
        room: 'NICU',
        bloodType: 'O+',
        component: 'PRC',
        bags: 1,
        priority: RequestPriority.cito,
        status: RequestStatus.terpenuhi,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      BloodRequest(
        code: 'REQ-2026-001',
        patient: 'Tn. Basri',
        room: 'Rawat Jalan',
        bloodType: 'B-',
        component: 'WB',
        bags: 1,
        priority: RequestPriority.normal,
        status: RequestStatus.ditolak,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
    ];
  }

  static List<InfoItem> _seedInfos() {
    final now = DateTime.now();
    return [
      InfoItem(
        title: 'Jadwal donor keliling Desember 2026',
        summary:
            'Unit mobile bank darah hadir di 6 titik di Kabupaten Polewali Mandar.',
        body:
            'Unit Mobile Blood Bank RSUD Polewali Mandar akan beroperasi di '
            'Kecamatan Polewali (1–5 Desember), Campalagian (8–10 Desember), '
            'dan Wonomulyo (15–17 Desember). Pendaftaran dibuka pukul 08.00–13.00 '
            'WITA. Calon pendonor diimbau membawa KTP dan dalam kondisi sehat.',
        tag: 'Jadwal',
        date: now.subtract(const Duration(days: 1)),
      ),
      InfoItem(
        title: 'Stok O− menipis, donor diutamakan',
        summary:
            'Bank Darah membuka layanan donor tambahan untuk golongan O− akhir pekan ini.',
        body:
            'Ketersediaan kantong O− berada di bawah ambang aman. Bank Darah '
            'RSUD Polewali Mandar membuka layanan donor tambahan pada Sabtu dan '
            'Minggu pukul 08.00–12.00 WITA. Pendonor golongan O− yang sehat dan '
            'berusia 17–65 tahun sangat diharapkan hadir.',
        tag: 'Stok',
        date: now.subtract(const Duration(days: 2)),
      ),
      InfoItem(
        title: 'SOP penerimaan kantong darah berlaku 1 Januari 2027',
        summary:
            'Verifikasi barcode dan uji serologi wajib sebelum distribusi ke ruang perawatan.',
        body:
            'Mulai 1 Januari 2027, seluruh kantong darah yang diterima Bank Darah '
            'wajib melewati verifikasi barcode, uji golongan darah ulang, dan '
            'pemeriksaan serologi. Hasil pemeriksaan diunggah ke SIBD maksimal '
            '2 jam setelah sampel diterima.',
        tag: 'Regulasi',
        date: now.subtract(const Duration(days: 4)),
      ),
      InfoItem(
        title: 'Pendaftaran donor sukarela kini lewat SIBD',
        summary:
            'Masyarakat dapat mendaftar sebagai pendonor dan memantau riwayat donor secara daring.',
        body:
            'Mulai bulan ini, pendaftaran pendonor sukarela dapat dilakukan '
            'melalui menu Pendonor di SIBD. Setelah mendaftar, petugas akan '
            'menghubungi untuk verifikasi dan penjadwalan donor. Riwayat donor '
            'akan tersimpan otomatis pada akun pendonor.',
        tag: 'Layanan',
        date: now.subtract(const Duration(days: 6)),
      ),
    ];
  }
}

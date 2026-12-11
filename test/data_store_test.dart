import 'package:flutter_test/flutter_test.dart';
import 'package:sibd_rsud_polman/core/data_store.dart';

void main() {
  test('pencarian menemukan data lintas kategori', () {
    final hits = DataStore.instance.search('Ahmad');

    expect(hits, isNotEmpty);
    expect(
      hits.any((hit) => hit.category == SearchCategory.pendonor),
      isTrue,
    );
    expect(
      hits.any((hit) => hit.category == SearchCategory.permintaan),
      isTrue,
    );
  });

  test('pencarian kode permintaan mengembalikan kode tersebut', () {
    final hits = DataStore.instance.search('REQ-2026-008');

    expect(hits, hasLength(1));
    expect(hits.single.category, SearchCategory.permintaan);
    expect(hits.single.filter, 'REQ-2026-008');
  });

  test('memfilter pencarian berdasarkan kategori', () {
    final hits = DataStore.instance.search(
      'O+',
      category: SearchCategory.pendonor,
    );

    expect(hits, isNotEmpty);
    expect(
      hits.every((hit) => hit.category == SearchCategory.pendonor),
      isTrue,
    );
  });

  test('permintaan terpenuhi mengurangi stok sesuai ketersediaan', () {
    final data = DataStore.instance;
    final request = data.requests.firstWhere(
      (item) => item.code == 'REQ-2026-005',
    );
    final before = data.availableBags(request.bloodType, request.component);
    final deduction = before < request.bags ? before : request.bags;

    data.fulfillRequest(request);

    expect(request.status, RequestStatus.terpenuhi);
    expect(
      data.availableBags(request.bloodType, request.component),
      before - deduction,
    );
  });
}

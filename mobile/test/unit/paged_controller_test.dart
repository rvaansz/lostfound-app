import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/core/paged_controller.dart';
import 'package:lostfound/core/paged_result.dart';

PagedResult<int> page(List<int> items, int current, int last) =>
    PagedResult(items: items, currentPage: current, lastPage: last);

void main() {
  group('PagedController', () {
    test('refresh memuat halaman pertama', () async {
      final controller = PagedController<int>((p) async => page([1, 2], 1, 2));

      await controller.refresh();

      expect(controller.items, [1, 2]);
      expect(controller.hasLoaded, isTrue);
      expect(controller.isLoading, isFalse);
      expect(controller.error, isNull);
    });

    test('memberi tahu listener saat memuat', () async {
      final controller = PagedController<int>((p) async => page([1], 1, 1));
      var notified = 0;
      controller.addListener(() => notified++);

      await controller.refresh();

      // Minimal dua kali: saat mulai memuat dan saat selesai.
      expect(notified, greaterThanOrEqualTo(2));
    });

    test('loadMore menambahkan halaman berikutnya sampai habis', () async {
      final pages = {1: page([1, 2], 1, 2), 2: page([3, 4], 2, 2)};
      final requested = <int>[];
      final controller = PagedController<int>((p) async {
        requested.add(p);
        return pages[p]!;
      });

      await controller.refresh();
      await controller.loadMore();
      expect(controller.items, [1, 2, 3, 4]);

      // Halaman terakhir sudah dimuat, tidak ada permintaan ke halaman 3.
      await controller.loadMore();
      expect(requested, [1, 2]);
    });

    test('refresh yang gagal mengosongkan daftar dan menyimpan pesan', () async {
      final controller = PagedController<int>(
        (p) async => throw ApiException(500, 'Server bermasalah'),
      );

      await controller.refresh();

      expect(controller.items, isEmpty);
      expect(controller.error, 'Server bermasalah');
      expect(controller.hasLoaded, isTrue);
      expect(controller.isLoading, isFalse);
    });

    test('loadMore yang gagal tidak diulang otomatis', () async {
      final requested = <int>[];
      final controller = PagedController<int>((p) async {
        requested.add(p);
        if (p == 1) return page([1, 2], 1, 3);
        throw ApiException(0, 'Tidak ada koneksi');
      });

      await controller.refresh();
      await controller.loadMore();

      expect(controller.loadMoreFailed, isTrue);
      expect(controller.items, [1, 2]);

      await controller.loadMore();
      expect(requested, [1, 2], reason: 'tanpa retry tidak boleh meminta lagi');

      await controller.loadMore(retry: true);
      expect(requested, [1, 2, 2]);
    });

    test('respons lama diabaikan saat ada refresh yang lebih baru', () async {
      final first = Completer<PagedResult<int>>();
      var calls = 0;
      final controller = PagedController<int>((p) {
        calls++;
        return calls == 1 ? first.future : Future.value(page([9], 1, 1));
      });

      final firstRefresh = controller.refresh();
      await controller.refresh();

      first.complete(page([1], 1, 1));
      await firstRefresh;

      expect(controller.items, [9]);
    });

    test('reset mengosongkan data dan membatalkan permintaan yang berjalan', () async {
      final pending = Completer<PagedResult<int>>();
      final controller = PagedController<int>((p) => pending.future);

      final refresh = controller.refresh();
      controller.reset();

      pending.complete(page([1, 2], 1, 1));
      await refresh;

      expect(controller.items, isEmpty);
      expect(controller.hasLoaded, isFalse);
      expect(controller.isLoading, isFalse);
    });
  });
}

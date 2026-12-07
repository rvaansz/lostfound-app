import 'package:lostfound/core/formatters.dart';

class ItemFilter {
  const ItemFilter({
    this.categoryId,
    this.locationId,
    this.status = defaultStatus,
    this.dateFrom,
    this.dateTo,
  });

  /// Bawaan: tampilkan laporan yang belum selesai.
  static const defaultStatus = 'active';

  final int? categoryId;
  final int? locationId;

  /// 'active', 'open', 'in_verification', 'completed', atau 'all' (semua status).
  final String status;
  final DateTime? dateFrom;
  final DateTime? dateTo;

  /// Salinan filter dengan kategori diganti (null berarti semua kategori).
  ItemFilter withCategory(int? id) => ItemFilter(
        categoryId: id,
        locationId: locationId,
        status: status,
        dateFrom: dateFrom,
        dateTo: dateTo,
      );

  /// Jumlah filter yang diubah dari bawaan (rentang tanggal dihitung satu).
  int get activeCount =>
      (categoryId != null ? 1 : 0) +
      (locationId != null ? 1 : 0) +
      (status != defaultStatus ? 1 : 0) +
      (dateFrom != null ? 1 : 0);

  Map<String, String> toQuery() => {
        if (categoryId != null) 'category_id': '$categoryId',
        if (locationId != null) 'location_id': '$locationId',
        if (status != 'all') 'status': status,
        if (dateFrom != null) 'date_from': formatApiDate(dateFrom!),
        if (dateTo != null) 'date_to': formatApiDate(dateTo!),
      };
}

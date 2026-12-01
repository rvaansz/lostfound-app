import 'package:lostfound/core/formatters.dart';

class ItemFilter {
  const ItemFilter({
    this.categoryId,
    this.locationId,
    this.status,
    this.dateFrom,
    this.dateTo,
  });

  final int? categoryId;
  final int? locationId;
  final String? status;
  final DateTime? dateFrom;
  final DateTime? dateTo;

  /// Jumlah filter aktif (rentang tanggal dihitung satu).
  int get activeCount =>
      (categoryId != null ? 1 : 0) +
      (locationId != null ? 1 : 0) +
      (status != null ? 1 : 0) +
      (dateFrom != null ? 1 : 0);

  Map<String, String> toQuery() => {
    if (categoryId != null) 'category_id': '$categoryId',
    if (locationId != null) 'location_id': '$locationId',
    if (status != null) 'status': status!,
    if (dateFrom != null) 'date_from': formatApiDate(dateFrom!),
    if (dateTo != null) 'date_to': formatApiDate(dateTo!),
  };
}

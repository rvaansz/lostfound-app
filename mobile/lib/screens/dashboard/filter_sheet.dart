import 'package:flutter/material.dart';
import 'package:lostfound/core/formatters.dart';
import 'package:lostfound/models/item_filter.dart';
import 'package:lostfound/providers/master_data_provider.dart';
import 'package:provider/provider.dart';

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.initial});

  final ItemFilter initial;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  int? _categoryId;
  int? _locationId;
  String? _status;
  DateTimeRange? _range;

  @override
  void initState() {
    super.initState();
    final f = widget.initial;
    _categoryId = f.categoryId;
    _locationId = f.locationId;
    _status = f.status;
    if (f.dateFrom != null && f.dateTo != null) {
      _range = DateTimeRange(start: f.dateFrom!, end: f.dateTo!);
    }
    // Coba muat ulang kategori dan lokasi kalau sebelumnya gagal.
    context.read<MasterDataProvider>().load();
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
      initialDateRange: _range,
    );
    if (picked != null) setState(() => _range = picked);
  }

  void _apply() {
    Navigator.of(context).pop(
      ItemFilter(
        categoryId: _categoryId,
        locationId: _locationId,
        status: _status ?? ItemFilter.defaultStatus,
        dateFrom: _range?.start,
        dateTo: _range?.end,
      ),
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T?>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T?>(
            isExpanded: true,
            value: value,
            items: items,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final master = context.watch<MasterDataProvider>();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Filter laporan',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _dropdown<int>(
              label: 'Kategori',
              value: _categoryId,
              items: [
                const DropdownMenuItem<int?>(value: null, child: Text('Semua')),
                ...master.categories.map(
                  (c) =>
                      DropdownMenuItem<int?>(value: c.id, child: Text(c.name)),
                ),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
            ),
            _dropdown<int>(
              label: 'Lokasi',
              value: _locationId,
              items: [
                const DropdownMenuItem<int?>(value: null, child: Text('Semua')),
                ...master.locations.map(
                  (l) =>
                      DropdownMenuItem<int?>(value: l.id, child: Text(l.name)),
                ),
              ],
              onChanged: (v) => setState(() => _locationId = v),
            ),
            _dropdown<String>(
              label: 'Status',
              value: _status,
              items: const [
                DropdownMenuItem<String?>(
                  value: 'active',
                  child: Text('Belum selesai'),
                ),
                DropdownMenuItem<String?>(
                  value: 'open',
                  child: Text('Terbuka'),
                ),
                DropdownMenuItem<String?>(
                  value: 'in_verification',
                  child: Text('Dalam verifikasi'),
                ),
                DropdownMenuItem<String?>(
                  value: 'completed',
                  child: Text('Selesai'),
                ),
                DropdownMenuItem<String?>(
                  value: 'all',
                  child: Text('Semua status'),
                ),
              ],
              onChanged: (v) => setState(() => _status = v),
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickRange,
                    icon: const Icon(Icons.date_range),
                    label: Text(
                      _range == null
                          ? 'Semua tanggal'
                          : '${formatDate(_range!.start)} – ${formatDate(_range!.end)}',
                    ),
                  ),
                ),
                if (_range != null)
                  IconButton(
                    tooltip: 'Hapus tanggal',
                    onPressed: () => setState(() => _range = null),
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        Navigator.of(context).pop(const ItemFilter()),
                    child: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _apply,
                    child: const Text('Terapkan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

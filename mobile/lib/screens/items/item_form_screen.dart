import 'package:flutter/material.dart';
import 'package:lostfound/widgets/photo_picker_field.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/core/formatters.dart';
import 'package:lostfound/providers/master_data_provider.dart';
import 'package:lostfound/services/item_service.dart';
import 'package:lostfound/widgets/dropdown_field.dart';
import 'package:provider/provider.dart';

class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, required this.type});

  /// 'lost' (kehilangan) atau 'found' (penemuan).
  final String type;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  int? _categoryId;
  int? _locationId;
  DateTime _date = DateTime.now();
  TimeOfDay? _time;
  XFile? _photo;
  bool _submitting = false;

  bool get _isLost => widget.type == 'lost';

  // Laporan penemuan wajib berfoto agar pemilik bisa mengenali barangnya.
  bool get _photoRequired => !_isLost;

  @override
  void initState() {
    super.initState();
    context.read<MasterDataProvider>().load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _time = picked);
  }

  String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_photoRequired && _photo == null) {
      _showMessage('Foto wajib dilampirkan untuk laporan penemuan');
      return;
    }

    setState(() => _submitting = true);

    try {
      final item = await context.read<ItemService>().createItem(
        type: widget.type,
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        categoryId: _categoryId!,
        locationId: _locationId!,
        eventDate: _date,
        eventTime: _time == null ? null : _formatTime(_time!),
        photoPath: _photo?.path,
      );
      if (mounted) Navigator.of(context).pop(item);
    } on ApiException catch (e) {
      _showMessage(e.message);
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final master = context.watch<MasterDataProvider>();
    final title = _isLost ? 'Laporan Kehilangan' : 'Laporan Penemuan';

    if (!master.isLoaded) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: master.loadFailed
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Gagal memuat kategori dan lokasi'),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => master.retry(),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                )
              : const CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PhotoPickerField(
                  photo: _photo,
                  onChanged: (file) => setState(() => _photo = file),
                  enabled: !_submitting,
                  hint: _photoRequired
                      ? 'Foto wajib dilampirkan'
                      : 'Tambahkan foto (opsional)',
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameCtrl,
                  enabled: !_submitting,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nama barang',
                    hintText: 'Contoh: Dompet hitam',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama barang wajib diisi'
                      : null,
                ),
                const SizedBox(height: 16),
                DropdownField<int>(
                  label: 'Kategori',
                  value: _categoryId,
                  items: master.categories
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (v) => _categoryId = v,
                  validator: (v) => v == null ? 'Pilih kategori' : null,
                ),
                const SizedBox(height: 16),
                DropdownField<int>(
                  label: 'Lokasi',
                  value: _locationId,
                  items: master.locations
                      .map(
                        (l) =>
                            DropdownMenuItem(value: l.id, child: Text(l.name)),
                      )
                      .toList(),
                  onChanged: (v) => _locationId = v,
                  validator: (v) => v == null ? 'Pilih lokasi' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: _pickerField(
                        label: _isLost ? 'Tanggal hilang' : 'Tanggal ditemukan',
                        value: formatDate(_date),
                        icon: Icons.calendar_today,
                        onTap: _pickDate,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: _pickerField(
                        label: 'Jam (opsional)',
                        value: _time == null ? '-' : _formatTime(_time!),
                        icon: Icons.access_time,
                        onTap: _pickTime,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descCtrl,
                  enabled: !_submitting,
                  minLines: 4,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Deskripsi',
                    alignLabelWithHint: true,
                    border: const OutlineInputBorder(),
                    helperMaxLines: 3,
                    helperText: _isLost
                        ? 'Jelaskan warna, merek, atau tanda khusus pada barang.'
                        : 'Jangan tulis ciri yang hanya diketahui pemilik (misalnya isi '
                              'dompet). Ciri itu dipakai untuk memverifikasi klaim.',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Deskripsi wajib diisi'
                      : null,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Kirim Laporan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pickerField({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: _submitting ? null : onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: Icon(icon, size: 20),
        ),
        child: Text(value),
      ),
    );
  }
}

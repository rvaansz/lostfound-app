import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/models/item.dart';
import 'package:lostfound/services/claim_service.dart';
import 'package:lostfound/widgets/item_photo.dart';
import 'package:lostfound/widgets/photo_picker_field.dart';
import 'package:provider/provider.dart';

class ClaimFormScreen extends StatefulWidget {
  const ClaimFormScreen({super.key, required this.item});

  final Item item;

  @override
  State<ClaimFormScreen> createState() => _ClaimFormScreenState();
}

class _ClaimFormScreenState extends State<ClaimFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _proofCtrl = TextEditingController();
  XFile? _photo;
  bool _submitting = false;

  @override
  void dispose() {
    _proofCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    try {
      final claim = await context.read<ClaimService>().submit(
        itemId: widget.item.id,
        proofDescription: _proofCtrl.text.trim(),
        photoPath: _photo?.path,
      );
      if (mounted) Navigator.of(context).pop(claim);
    } on ApiException catch (e) {
      _showMessage(e.message);
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = widget.item;

    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan Klaim')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: SizedBox(
                      width: 56,
                      height: 56,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: ItemPhoto(url: item.photoUrl),
                      ),
                    ),
                    title: Text(item.name),
                    subtitle: const Text('Barang yang akan diklaim'),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Buktikan bahwa ini barang Anda',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Jelaskan ciri yang hanya diketahui pemilik asli, misalnya isi '
                  'barang, tanda khusus, atau nomor seri. Penemu akan memeriksa '
                  'penjelasan ini sebelum menyetujui klaim.',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _proofCtrl,
                  enabled: !_submitting,
                  minLines: 4,
                  maxLines: 8,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Bukti kepemilikan',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().length < 10)
                      ? 'Jelaskan minimal 10 karakter'
                      : null,
                ),
                const SizedBox(height: 16),
                PhotoPickerField(
                  photo: _photo,
                  onChanged: (file) => setState(() => _photo = file),
                  enabled: !_submitting,
                  hint:
                      'Foto bukti (opsional), misalnya foto lama barang '
                      'atau struk pembelian',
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
                      : const Text('Ajukan Klaim'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

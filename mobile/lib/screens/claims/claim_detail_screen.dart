import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/core/formatters.dart';
import 'package:lostfound/models/claim.dart';
import 'package:lostfound/providers/auth_provider.dart';
import 'package:lostfound/services/claim_service.dart';
import 'package:lostfound/widgets/item_photo.dart';
import 'package:lostfound/widgets/status_chips.dart';
import 'package:provider/provider.dart';
import 'package:lostfound/screens/items/photo_viewer_screen.dart';

class ClaimDetailScreen extends StatefulWidget {
  const ClaimDetailScreen({super.key, required this.claim});

  final Claim claim;

  @override
  State<ClaimDetailScreen> createState() => _ClaimDetailScreenState();
}

class _ClaimDetailScreenState extends State<ClaimDetailScreen> {
  late Claim _claim;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _claim = widget.claim;
    _refresh();
  }

  /// Tampilkan data dari daftar dulu, lalu perbarui.
  Future<void> _refresh() async {
    try {
      final fresh = await context.read<ClaimService>().fetch(_claim.id);
      if (mounted) setState(() => _claim = fresh);
    } on ApiException {
      // Tetap tampilkan data yang sudah ada.
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _decide({required bool approve}) async {
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(
        title: approve ? 'Setujui klaim?' : 'Tolak klaim?',
        message: approve
            ? 'Pastikan penjelasan pengaju sesuai dengan barang yang Anda '
                  'pegang. Setelah disetujui, laporan dianggap selesai dan klaim '
                  'lain otomatis ditolak.'
            : 'Tuliskan alasan agar pengaju tahu mengapa klaimnya ditolak.',
        confirmLabel: approve ? 'Setujui' : 'Tolak',
        noteRequired: !approve,
      ),
    );
    if (note == null || !mounted) return;

    setState(() => _busy = true);

    try {
      final service = context.read<ClaimService>();
      final updated = approve
          ? await service.approve(_claim.id, note: note)
          : await service.reject(_claim.id, note: note);

      if (!mounted) return;
      setState(() {
        _claim = updated;
        _busy = false;
      });
      _showMessage(approve ? 'Klaim disetujui' : 'Klaim ditolak');
    } on ApiException catch (e) {
      _showMessage(e.message);
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final claim = _claim;
    final item = claim.item;

    final canVerify =
        claim.status == 'pending' &&
        user != null &&
        claim.claimant?.id != user.id &&
        (user.isAdmin || item?.reporter?.id == user.id);

    final resultLines = [
      if (claim.verifierNote != null && claim.verifierNote!.isNotEmpty)
        claim.verifierNote!,
      if (claim.verifiedAt != null)
        'Diproses ${formatDateTime(claim.verifiedAt!)}',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Klaim')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: ClaimStatusChip(status: claim.status),
          ),
          const SizedBox(height: 12),
          if (item != null)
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
                subtitle: Text(
                  '${item.category?.name ?? '-'} • ${item.location?.name ?? '-'}',
                ),
              ),
            ),
          const SizedBox(height: 16),
          _Section(
            title: 'Pengaju klaim',
            child: Text(
              '${claim.claimant?.name ?? '-'}\n'
              'Diajukan ${formatDateTime(claim.createdAt)}',
            ),
          ),
          _Section(
            title: 'Bukti kepemilikan',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(claim.proofDescription),
                if (claim.proofPhotoUrl != null) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            PhotoViewerScreen(url: claim.proofPhotoUrl!),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: 4 / 3,
                        child: ItemPhoto(url: claim.proofPhotoUrl),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (claim.status != 'pending' && resultLines.isNotEmpty)
            _Section(
              title: 'Hasil verifikasi',
              child: Text(resultLines.join('\n')),
            ),
          if (claim.contact != null) _ContactCard(contact: claim.contact!),
          if (canVerify) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _busy ? null : () => _decide(approve: false),
                    child: const Text('Tolak'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _busy ? null : () => _decide(approve: true),
                    child: _busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Setujui'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.contact});

  final ClaimContact contact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final phone = contact.phone;

    return Card(
      color: theme.colorScheme.primaryContainer,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Serah terima barang', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(contact.name),
            Row(
              children: [
                Expanded(
                  child: SelectableText(phone ?? 'Nomor HP belum diisi'),
                ),
                if (phone != null)
                  IconButton(
                    tooltip: 'Salin nomor',
                    icon: const Icon(Icons.copy),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: phone));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Nomor disalin')),
                      );
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.noteRequired,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final bool noteRequired;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final _ctrl = TextEditingController();

  bool get _valid => !widget.noteRequired || _ctrl.text.trim().isNotEmpty;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.message),
          const SizedBox(height: 16),
          TextField(
            controller: _ctrl,
            maxLines: 3,
            maxLength: 500,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: widget.noteRequired
                  ? 'Alasan penolakan'
                  : 'Catatan (opsional)',
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _valid
              ? () => Navigator.of(context).pop(_ctrl.text.trim())
              : null,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

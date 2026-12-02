import 'package:flutter/material.dart';
import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/core/formatters.dart';
import 'package:lostfound/models/claim.dart';
import 'package:lostfound/models/item.dart';
import 'package:lostfound/screens/claims/claim_detail_screen.dart';
import 'package:lostfound/services/claim_service.dart';
import 'package:lostfound/widgets/status_chips.dart';
import 'package:provider/provider.dart';

class ItemClaimsScreen extends StatefulWidget {
  const ItemClaimsScreen({super.key, required this.item});

  final Item item;

  @override
  State<ItemClaimsScreen> createState() => _ItemClaimsScreenState();
}

class _ItemClaimsScreenState extends State<ItemClaimsScreen> {
  List<Claim>? _claims;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final claims = await context.read<ClaimService>().fetchForItem(
        widget.item.id,
      );
      if (mounted) {
        setState(() {
          _claims = claims;
          _error = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _open(Claim claim) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => ClaimDetailScreen(claim: claim)));
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Klaim Masuk')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final claims = _claims;

    if (claims == null && _error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () {
                  setState(() => _error = null);
                  _load();
                },
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (claims == null) return const Center(child: CircularProgressIndicator());

    if (claims.isEmpty) {
      return const Center(child: Text('Belum ada yang mengajukan klaim'));
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: claims.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final claim = claims[index];
          final name = claim.claimant?.name ?? '?';

          return Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              onTap: () => _open(claim),
              isThreeLine: true,
              leading: CircleAvatar(
                child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?'),
              ),
              title: Text(name),
              subtitle: Text(
                '${claim.proofDescription}\n${formatDateTime(claim.createdAt)}',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: ClaimStatusChip(status: claim.status),
            ),
          );
        },
      ),
    );
  }
}

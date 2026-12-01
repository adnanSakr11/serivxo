import 'package:flutter/material.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/di/injection.dart';
import 'package:servixo/features/auth/presentation/widgets/auth_button.dart';
import '../../data/tools_repository.dart';
import '../../domain/entities/tool_item.dart';

class ToolDetailScreen extends StatefulWidget {
  const ToolDetailScreen({super.key, required this.tool});
  final ToolItem tool;

  @override
  State<ToolDetailScreen> createState() => _ToolDetailScreenState();
}

class _ToolDetailScreenState extends State<ToolDetailScreen> {
  final _repo = sl<ToolsRepository>();
  int _days = 1;
  int _qty = 1;
  bool _busy = false;

  ToolItem get _t => widget.tool;
  bool get _isOwner => _repo.currentUid == _t.ownerId;
  double get _total => _t.pricePerDay * _days * _qty;

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ));
  }

  Future<void> _rent() async {
    setState(() => _busy = true);
    try {
      await _repo
          .rent(tool: _t, days: _days, quantity: _qty)
          .timeout(const Duration(seconds: 15));
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Tool reserved'),
          content: Text(
            '${_t.name} x$_qty for $_days day(s): ${formatPrice(_total)} EGP.\n\n'
            'Contact ${_t.ownerName}'
            '${_t.ownerPhone.isEmpty ? '' : ' on ${_t.ownerPhone}'} '
            'to arrange the pickup.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } on ToolUnavailableException {
      if (mounted) {
        setState(() => _busy = false);
        _snack('Not enough units left. Go back and refresh.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        _snack('Could not reserve the tool. Check your connection.');
      }
    }
  }

  Widget _stepper(String label, int value, int min, int max,
      ValueChanged<int> onChanged) {
    return Row(
      children: [
        Expanded(
          child: Text(label,
              style: const TextStyle(
                  fontFamily: fontFamily,
                  fontWeight: FontWeight.bold,
                  fontSize: 16)),
        ),
        IconButton.outlined(
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 44,
          child: Center(
            child: Text('$value',
                style: const TextStyle(fontFamily: fontFamily, fontSize: 18)),
          ),
        ),
        IconButton.outlined(
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_t.name, style: const TextStyle(fontFamily: fontFamily)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Image.network(
                _t.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: colors.primary.withValues(alpha: 0.08),
                  child: Icon(Icons.build_outlined,
                      size: 60, color: colors.primary),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _t.name,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${formatPrice(_t.pricePerDay)} EGP / day  •  ${_t.quantityAvailable} available',
            style: TextStyle(
              fontFamily: fontFamily,
              color: Colors.green.shade700,
            ),
          ),
          const SizedBox(height: 12),
          Text(_t.description,
              style: const TextStyle(fontFamily: fontFamily, fontSize: 15)),
          const SizedBox(height: 10),
          Text(
            'Owner: ${_t.ownerName}',
            style: TextStyle(
              fontFamily: fontFamily,
              color: colors.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const Divider(height: 36),
          if (_isOwner)
            const Text('This is your tool.',
                style: TextStyle(fontFamily: fontFamily))
          else ...[
            _stepper('Days', _days, 1, 30, (v) => setState(() => _days = v)),
            const SizedBox(height: 8),
            _stepper('Quantity', _qty, 1, _t.quantityAvailable,
                (v) => setState(() => _qty = v)),
            const SizedBox(height: 18),
            Text(
              'Total: ${formatPrice(_total)} EGP',
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 18),
            AuthButton(
              text: 'Rent now',
              isLoading: _busy,
              backgroundColor: colors.primary,
              textColor: colors.surface,
              onTap: _rent,
            ),
          ],
        ],
      ),
    );
  }
}
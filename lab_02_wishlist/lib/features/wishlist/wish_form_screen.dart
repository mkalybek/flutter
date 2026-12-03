import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/core/api/api_exception.dart';
import 'package:wishlist/core/widgets/busy_button.dart';
import 'package:wishlist/core/widgets/error_view.dart';
import 'package:wishlist/core/widgets/form_text_field.dart';
import 'package:wishlist/features/wishlist/duplicate_wish_exception.dart';
import 'package:wishlist/features/wishlist/priority.dart';
import 'package:wishlist/features/wishlist/wish.dart';
import 'package:wishlist/features/wishlist/wish_validators.dart';
import 'package:wishlist/features/wishlist/widgets/date_field.dart';
import 'package:wishlist/features/wishlist/widgets/priority_field.dart';
import 'package:wishlist/features/wishlist/wishlist_model.dart';

/// Create and edit in one screen. Pops with the saved [Wish] (R25).
class WishFormScreen extends StatefulWidget {
  const WishFormScreen({super.key, required this.initial});

  final Wish initial;

  @override
  State<WishFormScreen> createState() => _WishFormScreenState();
}

class _WishFormScreenState extends State<WishFormScreen> {
  final _form = GlobalKey<FormState>();
  // Created once here and disposed below (R24).
  late final _title = TextEditingController(text: widget.initial.title);
  late final _quantity = TextEditingController(
    text: '${widget.initial.quantity}',
  );
  late final _notes = TextEditingController(text: widget.initial.notes);
  late Priority _priority = widget.initial.priority;
  late DateTime? _buyBy = widget.initial.buyBy;
  late bool _bought = widget.initial.bought;
  bool _dirty = false;

  @override
  void dispose() {
    _title.dispose();
    _quantity.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _changed() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _save() async {
    final buyBy = _buyBy;
    if (!(_form.currentState?.validate() ?? false) || buyBy == null) return;
    final notes = _notes.text.trim();
    final wish = widget.initial.copyWith(
      title: _title.text.trim(),
      quantity: int.parse(_quantity.text),
      priority: _priority,
      buyBy: buyBy,
      notes: notes,
      bought: _bought,
    );
    final messenger = ScaffoldMessenger.of(context);
    try {
      final saved = await context.read<WishlistModel>().save(wish);
      if (!mounted) return;
      // Our own pop is not blocked by PopScope: Save never asks.
      Navigator.pop(context, saved);
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(ErrorView.messageFor(e))));
    } on DuplicateWishException {
      messenger.showSnackBar(
        const SnackBar(content: Text('Already in your wishlist')),
      );
    }
  }

  Future<void> _onPop(bool didPop, Object? result) async {
    if (didPop) return;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if ((discard ?? false) && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<WishlistModel, bool>((m) => m.busy);
    return PopScope(
      canPop: !_dirty, // R25: a clean form leaves without asking
      onPopInvokedWithResult: _onPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.initial.isNew ? 'Add to wishlist' : 'Edit wish'),
        ),
        body: Form(
          key: _form,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: _changed,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              FormTextField(
                controller: _title,
                label: 'Name',
                validator: WishValidators.title,
              ),
              FormTextField(
                controller: _quantity,
                label: 'Quantity',
                keyboardType: TextInputType.number,
                validator: WishValidators.quantity,
              ),
              PriorityField(
                value: _priority,
                onChanged: (p) => setState(() => _priority = p),
              ),
              DateField(
                label: 'Buy by',
                value: _buyBy,
                validator: WishValidators.buyBy,
                onChanged: (d) => setState(() {
                  _buyBy = d;
                  _dirty = true;
                }),
              ),
              FormTextField(
                controller: _notes,
                label: 'Notes',
                action: TextInputAction.done,
                onSubmitted: (_) => _save(),
                validator: WishValidators.notes,
              ),
              if (!widget.initial.isNew)
                SwitchListTile(
                  title: const Text('Bought'),
                  value: _bought,
                  onChanged: (v) => setState(() => _bought = v),
                ),
              BusyButton(busy: busy, label: 'Save', onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}

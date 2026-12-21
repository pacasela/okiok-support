import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/oki_button.dart';
import '../../../../core/widgets/oki_feedback.dart';
import '../../../../core/widgets/oki_fields.dart';
import '../../../../core/widgets/oki_sheet.dart';
import '../../data/listing_models.dart';
import '../../data/listings_providers.dart';

/// Edits the listing fields support is allowed to correct.
class ListingEditSheet extends ConsumerStatefulWidget {
  const ListingEditSheet({super.key, required this.listing});

  final ListingDetail listing;

  @override
  ConsumerState<ListingEditSheet> createState() => _ListingEditSheetState();
}

class _ListingEditSheetState extends ConsumerState<ListingEditSheet> {
  late final _title = TextEditingController(text: widget.listing.title);
  late final _description = TextEditingController(text: widget.listing.description);
  late final _price = TextEditingController(
    text: widget.listing.price == null ? '' : widget.listing.price!.toStringAsFixed(2),
  );
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty) {
      showOkiToast(context, 'Заголовок не может быть пустым', error: true);
      return;
    }
    final priceText = _price.text.trim().replaceAll(',', '.');
    final price = priceText.isEmpty ? null : double.tryParse(priceText);
    if (priceText.isNotEmpty && (price == null || price < 0)) {
      showOkiToast(context, 'Некорректная цена', error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(listingsRepositoryProvider).update(
            widget.listing.id,
            title: title,
            description: _description.text.trim(),
            price: price,
          );
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) showOkiToast(context, error.message, error: true);
    } catch (error) {
      if (mounted) showOkiToast(context, errorMessage(error), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const OkiSheetHeader(
          title: 'Редактировать объявление',
          subtitle: 'Изменения фиксируются в журнале аудита',
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              OkiLabeledField(
                label: 'Заголовок',
                child: TextField(
                  controller: _title,
                  maxLength: 200,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ),
              const SizedBox(height: OkiSpacing.sm),
              OkiLabeledField(
                label: 'Описание',
                child: TextField(
                  controller: _description,
                  minLines: 3,
                  maxLines: 8,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ),
              const SizedBox(height: OkiSpacing.sm),
              OkiLabeledField(
                label: 'Цена, ₽',
                child: TextField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
              const SizedBox(height: OkiSpacing.lg),
              OkiButton(
                label: 'Сохранить',
                icon: Icons.save_rounded,
                loading: _saving,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

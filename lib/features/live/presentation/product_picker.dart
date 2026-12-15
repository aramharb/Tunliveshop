import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/money.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Bottom sheet that picks products by ticking them; returns their ids in
/// the order they were ticked.
class ProductPicker extends StatefulWidget {
  const ProductPicker({required this.items, required this.selected, super.key});

  final List<SellerItem> items;
  final List<String> selected;

  @override
  State<ProductPicker> createState() => _ProductPickerState();
}

class _ProductPickerState extends State<ProductPicker> {
  late List<String> _chosen = [...widget.selected];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final item in widget.items)
                  CheckboxListTile(
                    key: Key('pick-${item.id}'),
                    value: _chosen.contains(item.id),
                    title: Text(
                      '${formatProductCode(item.code)} · ${item.title}',
                    ),
                    subtitle: Text(
                      '${formatMillimes(item.priceMillimes)} · '
                      '${l10n.itemStock(item.stock)}',
                    ),
                    onChanged: (on) => setState(
                      () => _chosen = on ?? false
                          ? [..._chosen, item.id]
                          : ([..._chosen]..remove(item.id)),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton(
              key: const Key('pickDone'),
              onPressed: () => Navigator.of(context).pop(_chosen),
              child: Text(l10n.liveProductsDone(_chosen.length)),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jdonuts_app/core/database/app_database.dart';
import 'package:jdonuts_app/core/motion/app_motion.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/core/widgets/app_controls.dart';
import 'package:jdonuts_app/features/catalog/presentation/catalog_widgets.dart';
import 'package:jdonuts_app/features/catalog/presentation/home_screen.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class ProductScreen extends ConsumerStatefulWidget {
  const new({required this.id, this.heroTag, super.key});
  final String id;
  final String? heroTag;
  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  int quantity = 1;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: RecordView(
        table: 'products',
        builder: (products) {
          final found = products.where((p) => p['id'] == widget.id);
          if (found.isEmpty) return Center(child: Text(l.noItems));
          final p = found.first;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Hero(
                tag: widget.heroTag ?? widget.id,
                child: CatalogImage(record: p, height: AppSpacing.xl * 8),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(p['code'] as String),
              Text(p['name'] as String, style: AppTypography.display),
              Text(money(p['priceMmk'] as int), style: AppTypography.title),
              if (p['isNew'] == true) Chip(label: Text(l.newLabel)),
              SectionHeader(l.whatsThis),
              Text(p['description'] as String),
              Row(
                children: [
                  Text(l.quantity),
                  IconButton(
                    onPressed: quantity > 1
                        ? () => setState(() => quantity--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  AnimatedSwitcher(
                    duration: AppMotion.resolve(context, AppMotion.fast),
                    child: Text('$quantity', key: ValueKey(quantity)),
                  ),
                  IconButton(
                    onPressed: () => setState(() => quantity++),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              PrimaryButton(
                label:
                    '${l.addToCart} · ${money((p['priceMmk'] as int) * quantity)}',
                onPressed: () async {
                  await ref
                      .read(databaseProvider)
                      .addToCart(widget.id, quantity);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l.cartAdded)));
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

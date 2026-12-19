import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/providers/core_providers.dart';
import 'package:ilist/core/utils/app_log.dart';
import 'package:ilist/core/utils/digit_normalizer.dart';
import 'package:ilist/core/utils/form_validators.dart';
import 'package:ilist/core/utils/money.dart';
import 'package:ilist/core/widgets/app_back_button.dart';
import 'package:ilist/core/widgets/app_button.dart';
import 'package:ilist/core/widgets/amount_currency_dropdown.dart';
import 'package:ilist/core/widgets/app_svg_icon.dart';
import 'package:ilist/core/widgets/keyboard_aware_bottom_sheet.dart';
import 'package:ilist/features/shopping_items/presentation/providers/shopping_item_providers.dart';
import 'package:ilist/features/shopping_lists/presentation/providers/shopping_list_providers.dart';
import 'package:ilist/features/wallet/presentation/providers/wallet_providers.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_currency_sheet.dart';

class CreateEditItemPage extends ConsumerStatefulWidget {
  const CreateEditItemPage({super.key, required this.listId, this.itemId});

  final String listId;
  final String? itemId;

  @override
  ConsumerState<CreateEditItemPage> createState() => _CreateEditItemPageState();
}

class _CreateEditItemPageState extends ConsumerState<CreateEditItemPage> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  final _name = TextEditingController();
  final _price = TextEditingController();
  final _quantity = TextEditingController(text: '1');

  final _nameFocus = FocusNode();
  final _priceFocus = FocusNode();
  final _quantityFocus = FocusNode();

  final _picker = ImagePicker();

  XFile? _picked;
  File? _existingImageFile;
  bool _clearImage = false;

  bool _loading = false;
  bool _hydrated = false;
  String _currency = WalletCurrency.afn.code;
  bool _currencyTouched = false;

  bool get _isEditing => widget.itemId != null;

  bool get _hasPreview =>
      _picked != null || (!_clearImage && _existingImageFile != null);

  @override
  void initState() {
    super.initState();

    _nameFocus.addListener(() {
      _ensureFocusedFieldVisible(_nameFocus);
    });

    _priceFocus.addListener(() {
      _ensureFocusedFieldVisible(_priceFocus);
    });

    _quantityFocus.addListener(() {
      _ensureFocusedFieldVisible(_quantityFocus);
    });

    if (_isEditing) {
      Future.microtask(_hydrate);
    }
  }

  void _ensureFocusedFieldVisible(FocusNode focusNode) {
    if (!focusNode.hasFocus) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      final renderBox = focusNode.context?.findRenderObject() as RenderBox?;

      if (renderBox == null) return;

      final offset = renderBox.localToGlobal(Offset.zero).dy;
      final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
      final target = offset - 120 - keyboardInset;

      if (target < 0) {
        _scrollController.animateTo(
          (_scrollController.offset + target)
              .clamp(0.0, _scrollController.position.maxScrollExtent)
              .toDouble(),
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _hydrate() async {
    try {
      final item = await ref
          .read(shoppingItemRepositoryProvider)
          .getItem(widget.itemId!);

      if (!mounted) return;

      if (item == null) {
        AppLog.error(
          AppLog.itemForm,
          'Item not found while editing ${widget.itemId}',
        );
        return;
      }

      _name.text = item.name;

      _price.text = DigitNormalizer.toPersian(
        (item.price ~/ MoneyConfig.scale).toString(),
      );

      if (item.price % MoneyConfig.scale != 0) {
        _price.text = DigitNormalizer.toPersian(
          '${item.price ~/ MoneyConfig.scale}.'
          '${(item.price % MoneyConfig.scale).toString().padLeft(2, '0')}',
        );
      }

      _quantity.text = DigitNormalizer.toPersian(item.quantity.toString());
      _currency = item.currency.trim().isEmpty
          ? WalletCurrency.afn.code
          : item.currency.trim().toUpperCase();
      _currencyTouched = true;
      _existingImageFile = await ref
          .read(imageStorageProvider)
          .fileFor(item.imagePath);

      _hydrated = true;

      setState(() {});

      AppLog.info(AppLog.itemForm, 'Loaded item ${widget.itemId} for edit');
    } catch (error, stack) {
      AppLog.error(
        AppLog.itemForm,
        'Failed to load item ${widget.itemId} for edit',
        error: error,
        stackTrace: stack,
      );
    }
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _priceFocus.dispose();
    _quantityFocus.dispose();

    _scrollController.dispose();

    _name.dispose();
    _price.dispose();
    _quantity.dispose();

    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    try {
      AppLog.info(AppLog.itemForm, 'Picking image from $source');

      final file = await _picker.pickImage(
        source: source,
        maxWidth: ImageConfig.maxDimension,
        maxHeight: ImageConfig.maxDimension,
        imageQuality: ImageConfig.quality,
      );

      if (file == null) {
        AppLog.info(AppLog.itemForm, 'Image pick cancelled ($source)');
        return;
      }

      if (!mounted) return;

      setState(() {
        _picked = file;
        _clearImage = false;
      });

      AppLog.info(AppLog.itemForm, 'Image selected: ${file.path}');
    } on Exception catch (error, stack) {
      AppLog.error(
        AppLog.itemForm,
        'Image pick failed ($source)',
        error: error,
        stackTrace: stack,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.imagePermissionError)),
      );
    }
  }

  void _removeImage() {
    setState(() {
      _picked = null;
      _clearImage = true;
    });
  }

  Future<void> _previewImage() async {
    if (!_hasPreview) return;

    final image = _picked != null
        ? Image.file(File(_picked!.path), fit: BoxFit.contain)
        : Image.file(_existingImageFile!, fit: BoxFit.contain);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.all(20),
          backgroundColor: Colors.black,
          child: Stack(
            children: [
              InteractiveViewer(child: Center(child: image)),
              PositionedDirectional(
                top: 8,
                end: 8,
                child: IconButton(
                  tooltip: MaterialLocalizations.of(
                    dialogContext,
                  ).closeButtonTooltip,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submit() async {
    AppLog.info(
      AppLog.itemForm,
      _isEditing
          ? 'Submitting edit for item ${widget.itemId}'
          : 'Submitting new item for list ${widget.listId}',
    );

    if (!_formKey.currentState!.validate()) {
      AppLog.warn(AppLog.itemForm, 'Submit blocked by validation');
      return;
    }

    setState(() => _loading = true);

    final l10n = context.l10n;
    final repo = ref.read(shoppingItemRepositoryProvider);
    final storage = ref.read(imageStorageProvider);

    try {
      String? storedPath;

      if (_picked != null) {
        storedPath = await storage.save(_picked!);
      }

      final price = Money.tryParse(_price.text);
      final quantity = DigitNormalizer.tryParseInt(_quantity.text);

      if (price == null || quantity == null) {
        throw StateError('Invalid price or quantity after validation');
      }

      if (_isEditing) {
        await repo.updateItem(
          id: widget.itemId!,
          name: _name.text,
          price: price,
          quantity: quantity,
          imagePath: storedPath,
          clearImage: _clearImage && storedPath == null,
          currency: _resolvedCurrency(),
        );

        AppLog.info(AppLog.itemForm, 'Updated item ${widget.itemId}');
      } else {
        final id = await repo.createItem(
          listId: widget.listId,
          name: _name.text,
          price: price,
          quantity: quantity,
          imagePath: storedPath,
          currency: _resolvedCurrency(),
        );

        AppLog.info(AppLog.itemForm, 'Created item $id');
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error, stack) {
      AppLog.error(
        AppLog.itemForm,
        'Failed to save item',
        error: error,
        stackTrace: stack,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.genericError)));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  String _resolvedCurrency() {
    if (_currencyTouched) return _currency;
    final list = ref.read(shoppingListProvider(widget.listId)).valueOrNull;
    final listCurrency = list?.currency.trim().toUpperCase() ?? '';
    return listCurrency.isEmpty ? _currency : listCurrency;
  }

  Future<void> _addCurrency() async {
    final enabled =
        ref.read(walletCurrenciesProvider).valueOrNull ??
        const [WalletCurrency.afn];
    final available = WalletCurrency.addable
        .where((currency) => !enabled.contains(currency))
        .toList();
    final selected = await WalletCurrencySheet.show(
      context,
      available: available,
      existing: enabled,
    );
    if (selected == null) return;
    await ref.read(walletRepositoryProvider).addCurrency(selected);
    if (!mounted) return;
    setState(() {
      _currency = selected.code;
      _currencyTouched = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final list = ref.watch(shoppingListProvider(widget.listId)).valueOrNull;
    final currencies =
        ref.watch(walletCurrenciesProvider).valueOrNull ??
        const [WalletCurrency.afn];
    final selectedCurrency = _currencyTouched
        ? _currency
        : ((list?.currency.trim().isNotEmpty ?? false)
              ? list!.currency.trim().toUpperCase()
              : _currency);

    if (_isEditing && !_hydrated) {
      ref.watch(shoppingItemProvider(widget.itemId!));
    }

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Directionality(
        textDirection: Directionality.of(context),
        child: KeyboardAwareBottomSheet(
          scrollController: _scrollController,
          scrollPhysics: const ClampingScrollPhysics(),
          fitContent: true,
          maxHeightFactor: 0.92,
          handleWidth: 98,
          handleTopPadding: 24,
          handleColor: theme.colorScheme.onSurface.withValues(alpha: 0.8),
          sheetMargin: const EdgeInsets.fromLTRB(9, 20, 9, 0),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(50)),
          title: Row(
            children: [
              AppBackButton(onPressed: () => Navigator.of(context).maybePop()),
              Expanded(
                child: Text(
                  _isEditing ? l10n.editItemTitle : l10n.createItemTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          footer: Theme(
            data: theme.copyWith(
              filledButtonTheme: FilledButtonThemeData(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(80),
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            child: AppButton(
              label: l10n.confirm,
              isLoading: _loading,
              onPressed: _submit,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 24),
          footerPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.sm),
                _ItemImageEditor(
                  picked: _picked,
                  existingFile: _clearImage ? null : _existingImageFile,
                  onGallery: () => _pick(ImageSource.gallery),
                  onCamera: () => _pick(ImageSource.camera),
                  onPreview: _previewImage,
                  onRemove: _hasPreview ? _removeImage : null,
                ),
                const SizedBox(height: 28),
                TextFormField(
                  controller: _name,
                  focusNode: _nameFocus,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  textInputAction: TextInputAction.next,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _itemFieldDecoration(context, l10n.itemNameLabel),
                  validator: (value) => FormValidators.requiredName(
                    value,
                    l10n,
                    section: AppLog.itemForm,
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _price,
                  focusNode: _priceFocus,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.right,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _itemFieldDecoration(
                    context,
                    l10n.itemPriceLabel,
                    suffixIcon: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: AmountCurrencyDropdown(
                        currencies: currencies,
                        selectedCode: selectedCurrency,
                        enabled: !_loading,
                        onChanged: (code) {
                          setState(() {
                            _currency = code;
                            _currencyTouched = true;
                          });
                        },
                        onAddCurrency: _addCurrency,
                      ),
                    ),
                  ),
                  validator: (value) => FormValidators.price(
                    value,
                    l10n,
                    section: AppLog.itemForm,
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _quantity,
                  focusNode: _quantityFocus,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.right,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _itemFieldDecoration(
                    context,
                    l10n.itemQuantityLabel,
                  ),
                  validator: (value) => FormValidators.quantity(
                    value,
                    l10n,
                    section: AppLog.itemForm,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _itemFieldDecoration(
    BuildContext context,
    String label, {
    String? suffixText,
    Widget? suffixIcon,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: colorScheme.primary.withValues(alpha: 0.7),
        width: 1,
      ),
    );

    return InputDecoration(
      labelText: label,
      suffixText: suffixText,
      suffixIcon: suffixIcon,
      suffixIconConstraints: suffixIcon == null
          ? null
          : const BoxConstraints(minWidth: 88, minHeight: 40),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      floatingLabelStyle: TextStyle(
        color: colorScheme.onSurface.withValues(alpha: 0.7),
        fontSize: 18,
      ),
      filled: true,
      fillColor: theme.inputDecorationTheme.fillColor ?? colorScheme.surface,
      constraints: const BoxConstraints(minHeight: 64),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.error, width: 1.5),
      ),
    );
  }
}

class _ItemImageEditor extends StatelessWidget {
  const _ItemImageEditor({
    required this.picked,
    required this.existingFile,
    required this.onGallery,
    required this.onCamera,
    required this.onPreview,
    required this.onRemove,
  });

  final XFile? picked;
  final File? existingFile;
  final VoidCallback onGallery;
  final VoidCallback onCamera;
  final VoidCallback onPreview;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final previewFile = picked != null ? File(picked!.path) : existingFile;
    final hasImage = previewFile != null;

    return Column(
      children: [
        Material(
          color: theme.colorScheme.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: hasImage ? onPreview : onGallery,
            child: SizedBox(
              height: 176,
              width: double.infinity,
              child: hasImage
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(
                          previewFile,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) {
                            return Center(child: Text(l10n.missingImage));
                          },
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Color(0x99000000)],
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          start: 12,
                          end: 12,
                          bottom: 12,
                          child: Text(
                            l10n.changeImage,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppSvgIcon(
                          l10n.addImage,
                          assetPath: 'assets/icon/galary.svg',
                          size: 42,
                          tint: false,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.addImage,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ImageActionButton(
              tooltip: l10n.pickFromCamera,
              assetPath: 'assets/icon/camera.svg',
              onPressed: onCamera,
            ),
            const SizedBox(width: 18),
            _ImageActionButton(
              tooltip: l10n.pickFromGallery,
              assetPath: 'assets/icon/galary.svg',
              onPressed: onGallery,
            ),
            if (onRemove != null) ...[
              const SizedBox(width: 18),
              _ImageActionButton(
                tooltip: l10n.removeImage,
                assetPath: 'assets/icon/delete.svg',
                onPressed: onRemove!,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _ImageActionButton extends StatelessWidget {
  const _ImageActionButton({
    required this.tooltip,
    required this.onPressed,
    required this.assetPath,
  });

  final String tooltip;
  final VoidCallback onPressed;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return IconButton.filledTonal(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.12),
        foregroundColor: color,
        minimumSize: const Size(52, 52),
      ),
      icon: AppSvgIcon(tooltip, assetPath: assetPath, size: 26, color: color),
    );
  }
}

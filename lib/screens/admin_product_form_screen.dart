import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../data/products_data.dart';
import '../models/product.dart';
import '../services/product_image_storage.dart';
import '../state/shop_state.dart';
import '../theme/app_theme.dart';
import '../utils/ui_helpers.dart';
import '../widgets/product_image.dart';

typedef ImagePickCallback = Future<XFile?> Function(ImageSource source);
typedef ImageSaveCallback = Future<({String path, Uint8List bytes})> Function(
  XFile picked,
);

/// Form for creating or editing a boutique product with Camera or Gallery photo.
class AdminProductFormScreen extends StatefulWidget {
  const AdminProductFormScreen({
    super.key,
    this.product,
    this.onPickImage,
    this.onSaveImage,
  });

  final Product? product;
  final ImagePickCallback? onPickImage;
  final ImageSaveCallback? onSaveImage;

  @override
  State<AdminProductFormScreen> createState() => _AdminProductFormScreenState();
}

class _AdminProductFormScreenState extends State<AdminProductFormScreen> {
  static const List<int> _karatOptions = [14, 18, 21, 24];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ImagePicker _defaultPicker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _weightController;
  late final TextEditingController _descriptionController;

  late String _category;
  late int _karat;
  String _imagePath = '';
  Uint8List? _imageBytes;

  bool _pickingPhoto = false;
  bool _saving = false;
  String? _photoError;

  List<String> get _editableCategories =>
      categories.where((c) => c != 'All').toList();

  bool get _isEditing => widget.product != null;

  bool get _hasPhoto =>
      (_imageBytes != null && _imageBytes!.isNotEmpty) || _imagePath.isNotEmpty;

  @override
  void initState() {
    super.initState();
    final existing = widget.product;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _priceController = TextEditingController(
      text: existing != null ? _formatEditableNumber(existing.price) : '',
    );
    _weightController = TextEditingController(
      text: existing != null && existing.weightGrams > 0
          ? _formatEditableNumber(existing.weightGrams)
          : '',
    );
    _descriptionController =
        TextEditingController(text: existing?.description ?? '');

    final availableCategories = _editableCategories;
    _category = (existing != null && availableCategories.contains(existing.category))
        ? existing.category
        : availableCategories.first;
    _karat = existing?.karat ?? 18;
    _imagePath = existing?.imagePath ?? '';
    _imageBytes = existing?.imageBytes;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _weightController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _formatEditableNumber(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
  }

  /// Invokes either an injected test picker or the real [ImagePicker] plugin.
  Future<XFile?> _pickFromSource(ImageSource source) {
    final customPicker = widget.onPickImage;
    if (customPicker != null) {
      return customPicker(source);
    }
    return _defaultPicker.pickImage(
      source: source,
      maxWidth: 1400,
      maxHeight: 1400,
      imageQuality: 85,
    );
  }

  /// Opens the device camera or photo gallery and saves the selected photo.
  Future<void> _pickImage(ImageSource source) async {
    if (_pickingPhoto) return;
    setState(() => _pickingPhoto = true);

    try {
      final picked = await _pickFromSource(source);
      if (picked == null || !mounted) return;
      final saveFn = widget.onSaveImage ?? ProductImageStorage.savePickedImage;
      final saved = await saveFn(picked);
      if (!mounted) return;
      setState(() {
        _imageBytes = saved.bytes;
        _imagePath = saved.path;
        _photoError = null;
      });
    } on PlatformException catch (e) {
      // Handle missing camera, denied permission, or unavailable picker safely.
      if (!mounted) return;
      final fallback = source == ImageSource.camera
          ? 'Could not open the camera on this device.'
          : 'Could not open the photo gallery.';
      showMessage(
        context,
        (e.message != null && e.message!.trim().isNotEmpty)
            ? e.message!
            : fallback,
      );
    } catch (_) {
      if (!mounted) return;
      showMessage(context, 'Could not load the selected photo. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _pickingPhoto = false);
      }
    }
  }

  /// Clears the currently selected product photo preview.
  void _clearPhoto() {
    setState(() {
      _imageBytes = null;
      _imagePath = '';
    });
  }

  /// Parses numeric text while accepting either '.' or ',' decimal separators.
  double? _parseDecimal(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      borderSide: BorderSide(color: AppColors.beige),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.mutedBrown),
      filled: true,
      fillColor: Colors.white,
      border: border,
      enabledBorder: border,
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: AppColors.gold, width: 1.5),
      ),
    );
  }

  /// Validates photo + form inputs, builds the [Product], and persists it in [ShopState].
  Future<void> _save() async {
    if (_saving) return;
    final formValid = _formKey.currentState?.validate() ?? false;

    if (!_hasPhoto) {
      setState(() {
        _photoError = 'Please take a photo or pick one from the gallery.';
      });
    }

    if (!formValid || !_hasPhoto) return;

    setState(() => _saving = true);

    final price = _parseDecimal(_priceController.text)!;
    final weight = _parseDecimal(_weightController.text) ?? 0;

    final product = Product(
      id: widget.product?.id ?? 'custom_${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      category: _category,
      price: price,
      description: _descriptionController.text.trim(),
      imagePath: _imagePath,
      imageBytes: _imageBytes,
      karat: _karat,
      weightGrams: weight,
      isCustom: true,
    );

    if (_isEditing) {
      await ShopState.instance.updateProduct(product);
    } else {
      await ShopState.instance.addProduct(product);
    }

    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context, product);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'EDIT PRODUCT' : 'NEW PRODUCT'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            _buildPhotoPickerSection(),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: _inputDecoration(
                label: 'Product name',
                icon: Icons.diamond_outlined,
                hint: 'e.g. Lune Gold Ring',
              ),
              validator: (value) {
                if (value == null || value.trim().length < 2) {
                  return 'Enter a product name (at least 2 characters)';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Category',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _editableCategories.map((category) {
                final selected = category == _category;
                return ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.gold,
                  backgroundColor: AppColors.babyPink,
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.brown,
                    fontWeight: FontWeight.w500,
                  ),
                  onSelected: (_) => setState(() => _category = category),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                    decoration: _inputDecoration(
                      label: 'Price (TND)',
                      icon: Icons.sell_outlined,
                      hint: '450',
                    ),
                    validator: (value) {
                      final parsed = _parseDecimal(value ?? '');
                      if (parsed == null || parsed <= 0) {
                        return 'Enter valid price';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _weightController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                    decoration: _inputDecoration(
                      label: 'Weight (g)',
                      icon: Icons.scale_outlined,
                      hint: '3.2',
                    ),
                    validator: (value) {
                      final raw = (value ?? '').trim();
                      if (raw.isEmpty) return null;
                      final parsed = _parseDecimal(raw);
                      if (parsed == null || parsed < 0) {
                        return 'Invalid weight';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Gold purity',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _karatOptions.map((karat) {
                final selected = karat == _karat;
                return ChoiceChip(
                  label: Text('${karat}k'),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.gold,
                  backgroundColor: AppColors.beige,
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.brown,
                    fontWeight: FontWeight.w500,
                  ),
                  onSelected: (_) => setState(() => _karat = karat),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: _inputDecoration(
                label: 'Description',
                icon: Icons.edit_note_outlined,
                hint: 'Describe the design, finish, and stone details...',
              ),
              validator: (value) {
                if (value == null || value.trim().length < 5) {
                  return 'Enter a short description (at least 5 characters)';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle_outline),
                label: Text(_isEditing ? 'Save changes' : 'Add to boutique'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoPickerSection() {
    final borderColor = _photoError != null
        ? Theme.of(context).colorScheme.error
        : AppColors.beige;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor, width: _photoError != null ? 1.5 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Container(
              height: 220,
              color: AppColors.blush,
              child: _pickingPhoto
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.gold),
                    )
                  : _hasPhoto
                      ? ProductImage(
                          product: Product(
                            id: 'preview',
                            name: _nameController.text.isEmpty
                                ? 'New product'
                                : _nameController.text,
                            category: _category,
                            price: 0,
                            description: '',
                            imagePath: _imagePath,
                            imageBytes: _imageBytes,
                          ),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_a_photo_outlined,
                              size: 44,
                              color: AppColors.goldDark,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Add a jewelry photo',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.brown,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Take a picture or pick from your gallery',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.mutedBrown,
                              ),
                            ),
                          ],
                        ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickingPhoto
                      ? null
                      : () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined, size: 20),
                  label: const Text('Camera'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _pickingPhoto
                      ? null
                      : () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined, size: 20),
                  label: const Text('Gallery'),
                ),
              ),
            ],
          ),
          if (_hasPhoto)
            Align(
              alignment: Alignment.center,
              child: TextButton.icon(
                onPressed: _pickingPhoto ? null : _clearPhoto,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Remove photo'),
              ),
            ),
          if (_photoError != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _photoError!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

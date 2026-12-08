import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/delivery_method.dart';
import '../services/launcher_service.dart';
import '../state/shop_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/ui_helpers.dart';

/// Order form. The cart items and subtotal are received through the constructor.
/// The order is sent to the boutique through WhatsApp.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.items,
    required this.subtotal,
  });

  final List<CartItem> items;
  final double subtotal;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  DeliveryMethod _delivery = DeliveryMethod.pickup;
  bool _giftWrap = false;
  bool _agreed = false;
  bool _sending = false;

  String? _nameError;
  String? _phoneError;
  String? _addressError;
  String? _agreeError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  double get _total => widget.subtotal + _delivery.fee;

  InputDecoration _decoration({
    required String label,
    required IconData icon,
    String? error,
    String? hint,
  }) {
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      borderSide: BorderSide(color: AppColors.beige),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      errorText: error,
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

  /// Validates customer name, phone, delivery address (when needed), and consent.
  bool _validate() {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final address = _addressController.text.trim();
    final phoneIsValid = RegExp(r'^[+0-9 ]{8,15}$').hasMatch(phone);

    setState(() {
      _nameError = name.length < 2 ? 'Enter your full name' : null;
      _phoneError = phoneIsValid ? null : 'Enter a valid phone number';
      _addressError = (_delivery == DeliveryMethod.delivery && address.length < 5)
          ? 'Enter your delivery address'
          : null;
      _agreeError = _agreed ? null : 'Accept to continue';
    });

    return _nameError == null &&
        _phoneError == null &&
        _addressError == null &&
        _agreeError == null;
  }

  /// Builds the formatted WhatsApp order summary sent to the boutique.
  String _buildMessage() {
    final buffer = StringBuffer();
    buffer.writeln('Hello Orelle Bijoux! I would like to place an order:');
    buffer.writeln();
    for (final item in widget.items) {
      buffer.writeln(
        '- ${item.product.name} x${item.quantity} (${formatPrice(item.subtotal)})',
      );
    }
    buffer.writeln();
    buffer.writeln('Subtotal: ${formatPrice(widget.subtotal)}');
    buffer.writeln(
      'Delivery: ${_delivery.label} (${_delivery.fee == 0 ? 'free' : formatPrice(_delivery.fee)})',
    );
    if (_giftWrap) {
      buffer.writeln('Gift wrapping: yes');
    }
    buffer.writeln('Total: ${formatPrice(_total)}');
    buffer.writeln();
    buffer.writeln('Name: ${_nameController.text.trim()}');
    buffer.writeln('Phone: ${_phoneController.text.trim()}');
    if (_delivery == DeliveryMethod.delivery) {
      buffer.writeln('Address: ${_addressController.text.trim()}');
    }
    final note = _noteController.text.trim();
    if (note.isNotEmpty) {
      buffer.writeln('Note: $note');
    }
    return buffer.toString();
  }

  /// Validates the form, opens WhatsApp with the order, clears the cart,
  /// and confirms submission to the user.
  Future<void> _submit() async {
    if (!_validate()) return;

    setState(() => _sending = true);
    final opened = await LauncherService.openWhatsApp(_buildMessage());
    if (!mounted) return;
    setState(() => _sending = false);

    if (!opened) {
      showMessage(context, 'Could not open WhatsApp on this device.');
      return;
    }

    ShopState.instance.clearCart();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.cream,
        title: const Text('Order ready to send'),
        content: const Text(
          'WhatsApp opened with your order details. '
          'Send the message and Orelle Bijoux will confirm shortly.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Back to shop'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CHECKOUT')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _sectionTitle('Your order'),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.beige),
            ),
            child: Column(
              children: [
                for (final item in widget.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text('${item.product.name}  x${item.quantity}'),
                        ),
                        Text(formatPrice(item.subtotal)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _sectionTitle('Your details'),
          TextField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
            decoration: _decoration(
              label: 'Full name',
              icon: Icons.person_outline,
              error: _nameError,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_phoneError != null) setState(() => _phoneError = null);
            },
            decoration: _decoration(
              label: 'Phone number',
              icon: Icons.phone_outlined,
              hint: '+216 ...',
              error: _phoneError,
            ),
          ),
          const SizedBox(height: 22),
          _sectionTitle('Delivery'),
          Material(
            color: Colors.white,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: AppColors.beige),
            ),
            child: RadioGroup<DeliveryMethod>(
              groupValue: _delivery,
              onChanged: (value) {
                if (value != null) {
                  setState(() => _delivery = value);
                }
              },
              child: Column(
                children: [
                  for (final method in DeliveryMethod.values)
                    RadioListTile<DeliveryMethod>(
                      value: method,
                      title: Text(method.label),
                      subtitle: Text(
                        method.fee == 0 ? 'Free' : formatPrice(method.fee),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (_delivery == DeliveryMethod.delivery) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _addressController,
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_addressError != null) setState(() => _addressError = null);
              },
              decoration: _decoration(
                label: 'Delivery address',
                icon: Icons.location_on_outlined,
                error: _addressError,
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            maxLines: 2,
            decoration: _decoration(
              label: 'Note (optional)',
              icon: Icons.edit_note_outlined,
              hint: 'Ring size, engraving, gift message...',
            ),
          ),
          const SizedBox(height: 12),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _giftWrap,
            onChanged: (value) => setState(() => _giftWrap = value ?? false),
            title: const Text('Gift wrapping (free)'),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _agreed,
            onChanged: (value) {
              setState(() {
                _agreed = value ?? false;
                if (_agreed) _agreeError = null;
              });
            },
            title: const Text('I agree to be contacted on WhatsApp to confirm my order'),
            subtitle: _agreeError == null
                ? null
                : Text(
                    _agreeError!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.blush,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                _totalRow('Subtotal', formatPrice(widget.subtotal)),
                const SizedBox(height: 6),
                _totalRow(
                  'Delivery',
                  _delivery.fee == 0 ? 'Free' : formatPrice(_delivery.fee),
                ),
                const Divider(height: 22),
                _totalRow('Total', formatPrice(_total), bold: true),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _sending ? null : _submit,
              icon: _sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.chat_outlined),
              label: const Text('Send order on WhatsApp'),
            ),
          ),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back to cart'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'serif',
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _totalRow(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      fontSize: bold ? 17 : 14,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: bold ? AppColors.goldDark : AppColors.brown,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}

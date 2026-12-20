import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/common/widgets/appbar/appbar.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:grocery_app/features/shop/domain/entities/order.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_bloc.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_event.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_state.dart';
import 'package:grocery_app/features/shop/presentation/screens/orders/order_details_screen.dart';
import 'package:grocery_app/navigation_menu.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/size.dart';
import 'package:grocery_app/utils/helper/money.dart';
import 'package:iconsax/iconsax.dart';

/// Delivery form and "place order" action. Payment is added separately.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _pincode = TextEditingController();

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthBloc>().state;
    final user = auth is AuthAuthenticated ? auth.user : null;
    _name.text = user?.fullName ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _pincode.dispose();
    super.dispose();
  }

  String? _required(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  String? _validatePhone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter a phone number';
    if (!RegExp(r'^[0-9+\- ]{10,15}$').hasMatch(text)) {
      return 'Use 10 to 15 digits. +, - and space are allowed.';
    }
    return null;
  }

  String? _validateAddress(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your address';
    if (text.length < 5) return 'Address is too short';
    return null;
  }

  String? _validatePincode(String? value) {
    final text = value?.trim() ?? '';
    if (!RegExp(r'^[0-9]{6}$').hasMatch(text)) {
      return 'Enter a 6 digit pincode';
    }
    return null;
  }

  void _placeOrder() {
    if (!_formKey.currentState!.validate()) return;

    context.read<ShopBloc>().add(
          OrderPlaceRequested(
            delivery: EAppDelivery(
              name: _name.text,
              phone: _phone.text,
              address: _address.text,
              pincode: _pincode.text,
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<ShopBloc, ShopState>(
      listenWhen: (previous, current) =>
          previous.orders.isPlacing && !current.orders.isPlacing,
      listener: (context, shopState) {
        final state = shopState.orders;
        final order = state.placedOrder;
        if (order == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Could not place the order.'),
            ),
          );
          return;
        }

        // The server clears the cart when the order is placed.
        context.read<ShopBloc>().add(const CartFetchRequested());

        Get.offAll(() => const NavigationMenu());
        Get.to(() => OrderDetailsScreen(order: order, justPlaced: true));
      },
      builder: (context, shopState) {
        final state = shopState.orders;
        return Scaffold(
          appBar: EAppBar(showBackArrow: true, title: const Text('Checkout')),
          body: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(EAppSizes.defaultSpace),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Delivery details',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: EAppSizes.md),
                  TextFormField(
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    maxLength: 120,
                    decoration: const InputDecoration(
                      labelText: 'Full name',
                      prefixIcon: Icon(Iconsax.user),
                      counterText: '',
                    ),
                    validator: (value) => _required(value, 'Enter your name'),
                  ),
                  const SizedBox(height: EAppSizes.spaceBtInputField),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Phone',
                      prefixIcon: Icon(Iconsax.call),
                    ),
                    validator: _validatePhone,
                  ),
                  const SizedBox(height: EAppSizes.spaceBtInputField),
                  TextFormField(
                    controller: _address,
                    keyboardType: TextInputType.streetAddress,
                    textInputAction: TextInputAction.next,
                    maxLines: 3,
                    maxLength: 500,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      prefixIcon: Icon(Iconsax.location),
                      alignLabelWithHint: true,
                      counterText: '',
                    ),
                    validator: _validateAddress,
                  ),
                  const SizedBox(height: EAppSizes.spaceBtInputField),
                  TextFormField(
                    controller: _pincode,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _placeOrder(),
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Pincode',
                      prefixIcon: Icon(Iconsax.code),
                      counterText: '',
                    ),
                    validator: _validatePincode,
                  ),
                  const SizedBox(height: EAppSizes.spaceBtSections),
                  Text(
                    'Order summary',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: EAppSizes.sm),
                  BlocBuilder<ShopBloc, ShopState>(
                    builder: (context, shopState) {
                      final cart = shopState.cart.cart;
                      final itemCount = cart?.itemCount ?? 0;
                      final subtotal = cart?.subtotal ?? 0;
                      return Column(
                        children: [
                          _SummaryRow(
                            label: 'Items',
                            value: '$itemCount',
                          ),
                          _SummaryRow(
                            label: 'Subtotal',
                            value: formatMoney(subtotal),
                          ),
                          const Divider(),
                          _SummaryRow(
                            label: 'Total',
                            value: formatMoney(subtotal),
                            bold: true,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: EAppSizes.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Iconsax.info_circle,
                        size: 16,
                        color: EAppColor.darkGrey,
                      ),
                      const SizedBox(width: EAppSizes.sm),
                      Expanded(
                        child: Text(
                          'You can pay after you place the order.',
                          style: theme.textTheme.labelSmall
                              ?.apply(color: EAppColor.darkGrey),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(EAppSizes.md),
              child: BlocBuilder<ShopBloc, ShopState>(
                builder: (context, shopState) {
                  final total = shopState.cart.cart?.subtotal ?? 0;
                  return ElevatedButton(
                    onPressed: state.isPlacing ? null : _placeOrder,
                    child: state.isPlacing
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text('Place order · ${formatMoney(total)}'),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w700)
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: style),
          const Spacer(),
          Text(value, style: style),
        ],
      ),
    );
  }
}

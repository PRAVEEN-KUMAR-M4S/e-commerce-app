import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/common/widgets/appbar/appbar.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:grocery_app/features/auth/presentation/screens/login_screen.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_bloc.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_event.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/size.dart';
import 'package:iconsax/iconsax.dart';

import '../orders/orders_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          context.read<ShopBloc>().add(const CartResetRequested());
          Get.offAll(() => const LoginScreen());
        }
      },
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        final name = user?.fullName?.trim();
        final initials = _initials(name);

        return Scaffold(
          appBar: EAppBar(title: const Text('Profile')),
          body: ListView(
            padding: const EdgeInsets.all(EAppSizes.defaultSpace),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: EAppColor.primary.withOpacity(0.12),
                  child: Text(
                    initials,
                    style: theme.textTheme.headlineSmall
                        ?.apply(color: EAppColor.primary),
                  ),
                ),
              ),
              const SizedBox(height: EAppSizes.md),
              Center(
                child: Text(
                  name == null || name.isEmpty ? 'No name' : name,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: EAppSizes.xs),
              Center(
                child: Text(
                  user?.email ?? '',
                  style: theme.textTheme.bodyMedium
                      ?.apply(color: EAppColor.textSecondary),
                ),
              ),
              if (user?.isAdmin ?? false) ...[
                const SizedBox(height: EAppSizes.sm),
                const Center(
                  child: Chip(
                    avatar: Icon(Iconsax.shield_tick, size: 16),
                    label: Text('Admin'),
                  ),
                ),
              ],
              const SizedBox(height: EAppSizes.spaceBtSections),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Iconsax.receipt_item),
                title: const Text('My orders'),
                trailing: const Icon(Iconsax.arrow_right_3, size: 16),
                onTap: () => Get.to(() => const OrdersScreen()),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Iconsax.logout, color: EAppColor.error),
                title: const Text(
                  'Sign out',
                  style: TextStyle(color: EAppColor.error),
                ),
                onTap: () =>
                    context.read<AuthBloc>().add(const AuthLogoutRequested()),
              ),
            ],
          ),
        );
      },
    );
  }

  String _initials(String? name) {
    if (name == null || name.isEmpty) return 'U';
    final parts =
        name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

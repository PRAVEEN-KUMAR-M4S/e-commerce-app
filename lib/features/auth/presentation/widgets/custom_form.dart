import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/di/init_dependencies.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:grocery_app/features/auth/presentation/bloc/login_bloc.dart';
import 'package:grocery_app/features/auth/presentation/bloc/login_event.dart';
import 'package:grocery_app/features/auth/presentation/bloc/login_state.dart';
import 'package:grocery_app/features/auth/presentation/screens/forget_password_screen.dart';
import 'package:grocery_app/features/auth/presentation/screens/signup_screen.dart';
import 'package:grocery_app/navigation_menu.dart';
import 'package:grocery_app/utils/constants/size.dart';
import 'package:grocery_app/utils/constants/text_string.dart';
import 'package:iconsax/iconsax.dart';

class CustomForm extends StatefulWidget {
  const CustomForm({super.key});

  @override
  State<CustomForm> createState() => _CustomFormState();
}

class _CustomFormState extends State<CustomForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _showPassword = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Sends the event. [context] must be under the BlocProvider.
  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<LoginBloc>().add(
          LoginSubmitted(email: _email.text, password: _password.text),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => serviceLocator<LoginBloc>(),
      child: BlocConsumer<LoginBloc, LoginState>(
        listener: (context, state) {
          if (state.status == LoginStatus.success) {
            context.read<AuthBloc>().add(const AuthSessionRefreshed());
            Get.offAll(() => const NavigationMenu());
          }
          if (state.status == LoginStatus.failure) {
            Get.snackbar(
              'Sign in failed',
              state.message ?? 'Please try again.',
              snackPosition: SnackPosition.BOTTOM,
            );
          }
        },
        builder: (context, state) {
          return Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: EAppSizes.spaceBtSections),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                          prefixIcon: Icon(Iconsax.direct_right),
                          labelText: EAppTextString.email),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) return 'Enter your email';
                        if (!text.contains('@') || !text.contains('.')) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(
                      height: EAppSizes.spaceBtInputField,
                    ),
                    TextFormField(
                      controller: _password,
                      obscureText: !_showPassword,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(context),
                      decoration: InputDecoration(
                          prefixIcon: const Icon(Iconsax.password_check),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _showPassword = !_showPassword),
                            icon: Icon(
                                _showPassword ? Iconsax.eye : Iconsax.eye_slash),
                          ),
                          labelText: EAppTextString.password),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter your password';
                        }
                        if (value.length < 6) {
                          return 'Password is at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(
                      height: EAppSizes.spaceBtInputField / 2,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Checkbox(value: true, onChanged: (val) {}),
                            const Text(EAppTextString.rememberMe)
                          ],
                        ),
                        TextButton(
                            onPressed: () =>
                                Get.to(() => const ForgetPasswordScreen()),
                            child: const Text(EAppTextString.forgetPassword))
                      ],
                    ),
                    const SizedBox(
                      height: EAppSizes.spaceBtSections,
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                          onPressed:
                              state.isLoading ? null : () => _submit(context),
                          child: state.isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2),
                                )
                              : const Text(EAppTextString.signIN)),
                    ),
                    const SizedBox(
                      height: EAppSizes.spaceBtItems,
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                          onPressed: () => Get.to(() => const SignupScreen()),
                          child: const Text(EAppTextString.createAcc)),
                    ),
                    const SizedBox(
                      height: EAppSizes.spaceBtSections,
                    ),
                  ],
                ),
              ));
        },
      ),
    );
  }
}

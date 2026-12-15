import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/features/auth/controller/auth_controller.dart';
import 'package:grocery_app/features/auth/screens/password_config/forget_password_screen.dart';
import 'package:grocery_app/features/auth/screens/signup/screens/signup_screen.dart';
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = Get.find<AuthController>();
    final ok = await auth.login(
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;

    if (ok) {
      Get.offAll(() => const NavigationMenu());
    } else {
      Get.snackbar(
        'Sign in failed',
        auth.errorMessage.value ?? 'Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Form(
        key: _formKey,
        child: Padding(
          padding:
              const EdgeInsets.symmetric(vertical: EAppSizes.spaceBtSections),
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
                onFieldSubmitted: (_) => _submit(),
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
                child: Obx(() => ElevatedButton(
                    onPressed: auth.isLoading.value ? null : _submit,
                    child: auth.isLoading.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(EAppTextString.signIN))),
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
  }
}

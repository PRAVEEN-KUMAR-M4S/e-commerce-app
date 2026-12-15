import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/features/auth/controller/auth_controller.dart';
import 'package:grocery_app/navigation_menu.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/size.dart';
import 'package:grocery_app/utils/constants/text_string.dart';
import 'package:iconsax/iconsax.dart';

class CustomFormSignup extends StatefulWidget {
  const CustomFormSignup({
    super.key,
    required this.dark,
  });

  final bool dark;

  @override
  State<CustomFormSignup> createState() => _CustomFormSignupState();
}

class _CustomFormSignupState extends State<CustomFormSignup> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _showPassword = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final fullName = '${_firstName.text.trim()} ${_lastName.text.trim()}'.trim();
    final auth = Get.find<AuthController>();
    final ok = await auth.signup(
      fullName: fullName,
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;

    if (ok) {
      // The backend returns tokens at signup, so no email step is needed.
      Get.offAll(() => const NavigationMenu());
    } else {
      Get.snackbar(
        'Sign up failed',
        auth.errorMessage.value ?? 'Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final dark = widget.dark;
    return Form(
        key: _formKey,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _firstName,
                    expands: false,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                        labelText: EAppTextString.firstName,
                        prefixIcon: Icon(Iconsax.user)),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter your first name';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(
                  width: EAppSizes.spaceBtInputField,
                ),
                Expanded(
                  child: TextFormField(
                    controller: _lastName,
                    expands: false,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                        labelText: EAppTextString.lastName,
                        prefixIcon: Icon(Iconsax.user)),
                  ),
                )
              ],
            ),
            const SizedBox(
              height: EAppSizes.spaceBtInputField,
            ),
            TextFormField(
              decoration: const InputDecoration(
                  labelText: EAppTextString.userName,
                  prefixIcon: Icon(Iconsax.user_edit)),
            ),
            const SizedBox(
              height: EAppSizes.spaceBtInputField,
            ),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                  labelText: EAppTextString.email,
                  prefixIcon: Icon(Iconsax.direct)),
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
              decoration: const InputDecoration(
                  labelText: EAppTextString.phoneNumber,
                  prefixIcon: Icon(Iconsax.call)),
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
                  labelText: EAppTextString.password,
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _showPassword = !_showPassword),
                    icon:
                        Icon(_showPassword ? Iconsax.eye : Iconsax.eye_slash),
                  ),
                  prefixIcon: const Icon(Iconsax.password_check)),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Enter a password';
                }
                if (value.length < 6) {
                  return 'Password is at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(
              height: EAppSizes.spaceBtSections,
            ),
            Row(
              children: [
                Checkbox(value: true, onChanged: (val) {}),
                RichText(
                    text: TextSpan(children: [
                  TextSpan(
                      text: EAppTextString.agree,
                      style: Theme.of(context).textTheme.bodySmall),
                  TextSpan(
                      text: '${EAppTextString.privacy} ',
                      style: Theme.of(context).textTheme.bodyMedium!.apply(
                            color: dark ? EAppColor.white : EAppColor.primary,
                            decoration: TextDecoration.underline,
                            decorationColor:
                                dark ? EAppColor.white : EAppColor.primary,
                          )),
                  TextSpan(
                      text: '${EAppTextString.and} ',
                      style: Theme.of(context).textTheme.bodySmall),
                  TextSpan(
                      text: EAppTextString.terms,
                      style: Theme.of(context).textTheme.bodyMedium!.apply(
                            color: dark ? EAppColor.white : EAppColor.primary,
                            decoration: TextDecoration.underline,
                            decorationColor:
                                dark ? EAppColor.white : EAppColor.primary,
                          ))
                ]))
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
                      : const Text(EAppTextString.createAcc))),
            ),
          ],
        ));
  }
}

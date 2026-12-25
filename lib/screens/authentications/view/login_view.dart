import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';

class LoginView extends StatefulWidget {
  static const loginView = '/loginView';

  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final AuthenticationViewModel controller = Get.find();

  void _submit() {
    if (_formKey.currentState!.validate()) controller.login();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.inkColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 48.h, 24.w, 32.h),
              child: Row(
                children: [
                  Icon(
                    Icons.receipt_long_rounded,
                    size: 34.r,
                    color: AppColors.turmericColor,
                  ),
                  12.0.w.sizeBoxFromWidth(),
                  CustomWidget.text(
                    AppString.appName,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.whiteColor,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24.r),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(24.w, 32.h, 24.w, 32.h),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: _form(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _form() {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomWidget.text(
              'Log in to your counter',
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
            24.0.h.sizeBoxFromHeight(),
            CustomWidget.customTextFormField(
              key: const Key('login_email'),
              controller: controller.emailController,
              labelText: 'Email',
              textInputType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.username],
              validator:
                  (v) =>
                      GetUtils.isEmail((v ?? '').trim())
                          ? null
                          : 'Enter a valid email address',
            ),
            16.0.h.sizeBoxFromHeight(),
            Obx(
              () => CustomWidget.customTextFormField(
                key: const Key('login_password'),
                controller: controller.passwordController,
                labelText: 'Password',
                obscureText: controller.isPasswordHidden.value,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmit: (_) => _submit(),
                validator:
                    (v) => (v ?? '').isEmpty ? 'Enter your password' : null,
                suffixIcon: IconButton(
                  tooltip:
                      controller.isPasswordHidden.value
                          ? 'Show password'
                          : 'Hide password',
                  icon: Icon(
                    controller.isPasswordHidden.value
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: controller.isPasswordHidden.toggle,
                ),
              ),
            ),
            Obx(() {
              final String? error = controller.loginStatus.value.errorMsg;
              if (error == null) return 24.0.h.sizeBoxFromHeight();
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                child: Semantics(
                  liveRegion: true,
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 20.r,
                        color: AppColors.dangerColor,
                      ),
                      8.0.w.sizeBoxFromWidth(),
                      Expanded(
                        child: CustomWidget.text(
                          error,
                          color: AppColors.dangerColor,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            Obx(
              () => CustomWidget.customButton(
                callBack: _submit,
                btnText: 'Log in',
                isLoading: controller.loginStatus.value.isLoading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

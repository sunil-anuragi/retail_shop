import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/save_controller.dart';

/// Full-page form: fields in one readable column and a button that stays
/// visible. Leaving while it saves is blocked, and [isDirty] asks first.
class FormPageWidget extends StatefulWidget {
  final String title;
  final List<Widget> children;
  final String btnText;
  final SaveController controller;
  final VoidCallback onSave;
  final Widget? footer;
  final bool Function()? isDirty;

  const FormPageWidget({
    super.key,
    required this.title,
    required this.children,
    required this.btnText,
    required this.controller,
    required this.onSave,
    this.footer,
    this.isDirty,
  });

  @override
  State<FormPageWidget> createState() => _FormPageWidgetState();
}

class _FormPageWidgetState extends State<FormPageWidget> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  Future<void> _leave(bool didPop) async {
    if (didPop || widget.controller.isSaving.value) return;
    final bool ok = await CustomWidget.confirmDialog(
      title: 'Leave without saving?',
      message: 'What you entered here will be lost.',
      confirmText: 'Leave',
      isDestructive: true,
    );
    if (ok) widget.controller.closeScreen();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => PopScope(
        // closeScreen() after a save is not stopped by this.
        canPop:
            !widget.controller.isSaving.value &&
            !(widget.isDirty?.call() ?? false),
        onPopInvokedWithResult: (didPop, _) => _leave(didPop),
        child: Scaffold(
          appBar: CustomAppBar(title: widget.title),
          body: Form(
            key: _formKey,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  children: [
                    Expanded(
                      // Every field stays built, so all of them are validated.
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(16.r),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final Widget child in widget.children) ...[
                              child,
                              16.0.h.sizeBoxFromHeight(),
                            ],
                          ],
                        ),
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                        child: Column(
                          children: [
                            if (widget.footer != null) widget.footer!,
                            CustomWidget.customButton(
                              btnText: widget.btnText,
                              isLoading: widget.controller.isSaving.value,
                              callBack: () {
                                if (_formKey.currentState!.validate()) {
                                  widget.onSave();
                                } else {
                                  widget.controller.showError(
                                    msg: 'Check the fields marked in red',
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

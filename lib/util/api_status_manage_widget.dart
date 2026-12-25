import 'package:flutter/material.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/enum/api_status_type.dart';

/// Shows loading, error, empty or content for an [ApiStatus]. Content already
/// on screen stays there while it is being refreshed.
class ApiStatusManageWidget<T> extends StatelessWidget {
  final ApiStatus<T> apiStatus;
  final Widget child;
  final Widget? customNoDataFound;
  final Widget? loadingWidget;
  final VoidCallback? onRetry;

  const ApiStatusManageWidget({
    super.key,
    required this.apiStatus,
    required this.child,
    this.customNoDataFound,
    this.loadingWidget,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final T data = apiStatus.data;
    final bool isEmpty = data is List && data.isEmpty;
    if (apiStatus.isLoading && (isEmpty || data is! List)) {
      return loadingWidget ?? Center(child: CustomWidget.customLoader());
    }
    if (apiStatus.isError && (isEmpty || data is! List)) {
      return _scrollable(
        CustomWidget.messageWidget(
          icon: Icons.cloud_off_rounded,
          title: 'Could not load',
          message: apiStatus.errorMsg,
          btnText: onRetry == null ? null : 'Try again',
          callBack: onRetry,
        ),
      );
    }
    if (isEmpty) {
      return _scrollable(
        customNoDataFound ??
            CustomWidget.messageWidget(
              icon: Icons.inbox_outlined,
              title: 'Nothing here yet',
            ),
      );
    }
    return child;
  }

  /// Keeps pull-to-refresh working on empty and error states.
  Widget _scrollable(Widget content) {
    return LayoutBuilder(
      builder:
          (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    constraints.hasBoundedHeight ? constraints.maxHeight : 0,
              ),
              child: content,
            ),
          ),
    );
  }
}

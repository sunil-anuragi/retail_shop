import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/form_page_widget.dart';
import 'package:retail_shop/commonWidget/form_widgets.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/enum/payment_method.dart';
import 'package:retail_shop/screens/drawer/expense/model/expense_model.dart';
import 'package:retail_shop/screens/drawer/expense/viewModel/expense_view_model.dart';
import 'package:retail_shop/util/money.dart';

class AddExpenseView extends StatefulWidget {
  static const addExpenseView = '/addExpenseView';

  const AddExpenseView({super.key});

  @override
  State<AddExpenseView> createState() => _AddExpenseViewState();
}

class _AddExpenseViewState extends State<AddExpenseView> {
  final ExpenseViewModel controller = Get.find();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _notes = TextEditingController();
  String? _category;
  PaymentMethod _method = PaymentMethod.cash;
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormPageWidget(
      title: 'Add expense',
      btnText: 'Save expense',
      controller: controller,
      onSave:
          () => controller.addExpense(
            category: _category!,
            amount: Money.parse(_amount.text)!,
            method: _method,
            date: _date,
            notes: _notes.text.trim(),
          ),
      children: [
        SelectField<String>(
          label: 'Category',
          options: {for (final e in ExpenseData.categories) e: e},
          selected: _category,
          onSelected: (v) => _category = v,
          validator: (v) => v == null ? 'Choose a category' : null,
        ),
        MoneyField(
          key: const Key('expense_amount'),
          controller: _amount,
          label: 'Amount',
        ),
        ChoiceField.payment(
          selected: _method,
          onSelected: (v) => setState(() => _method = v),
        ),
        DateField(
          label: 'Date',
          date: _date,
          onSelected: (v) => setState(() => _date = v),
        ),
        CustomWidget.customTextFormField(
          controller: _notes,
          labelText: 'Note (optional)',
          maxLength: 255,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.sentences,
        ),
      ],
    );
  }
}

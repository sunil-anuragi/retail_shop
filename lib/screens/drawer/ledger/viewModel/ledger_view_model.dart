import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/controllers/paged_loader.dart';
import 'package:retail_shop/enum/payment_method.dart';
import 'package:retail_shop/screens/drawer/ledger/model/ledger_model.dart';
import 'package:retail_shop/util/json_parse.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/save_controller.dart';

/// Account of one customer or supplier.
class LedgerViewModel extends SaveController {
  LedgerViewModel(this.party);

  final LedgerParty party;

  /// Paise owed: by the customer, or to the supplier. Null until loaded.
  final RxnInt balance = RxnInt();

  late final PagedLoader<LedgerEntry> entries = PagedLoader(
    url: ApiUrl.ledger(party.path, party.id),
    parse: (json) {
      balance.value = parseInt(json['party']['current_balance']);
      return parsePage(json, LedgerEntry.fromJson);
    },
  );

  @override
  void onInit() {
    super.onInit();
    entries.reload();
  }

  @override
  void onClose() {
    entries.dispose();
    super.onClose();
  }

  Future<bool> pay(int amount, PaymentMethod method, String reference) async {
    final reply = await save(ApiUrl.payments(party.path, party.id), {
      'amount': amount,
      'method': method.code,
      if (reference.isNotEmpty) 'reference_note': reference,
    });
    if (reply == null) return false;
    balance.value = parseInt(reply['party']['current_balance']);
    showSnack(
      msg:
          party.isCustomer
              ? '@amount received'.trParams({'amount': Money.format(amount)})
              : '@amount paid'.trParams({'amount': Money.format(amount)}),
    );
    entries.reload();
    return true;
  }
}

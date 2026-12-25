/// How money is paid in or out, except at the billing counter ([TenderType]).
enum PaymentMethod {
  cash('Cash'),
  upi('UPI'),
  card('Card'),
  bankTransfer('Bank transfer');

  const PaymentMethod(this.label);

  final String label;

  /// The name the server uses.
  String get code => this == bankTransfer ? 'bank_transfer' : name;

  static PaymentMethod fromString(String? value) => PaymentMethod.values
      .firstWhere((e) => e.code == value, orElse: () => PaymentMethod.cash);
}

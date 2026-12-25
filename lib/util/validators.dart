/// Null when [v] is empty or a GSTIN, else what is wrong with it.
String? validateGstin(String? v) {
  final String text = (v ?? '').trim();
  if (text.isEmpty) return null;
  return RegExp(r'^\d{2}[A-Za-z0-9]{13}$').hasMatch(text)
      ? null
      : 'A GSTIN has 15 characters and starts with the 2-digit state code';
}

String? Function(String?) validateRequired(String message) =>
    (v) => (v ?? '').trim().isEmpty ? message : null;

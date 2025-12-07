String formatCurrency(double value) {
  return "${value.toStringAsFixed(2)} FCFA";
}

String formatDate(DateTime date) {
  return "${date.day}/${date.month}/${date.year}";
}

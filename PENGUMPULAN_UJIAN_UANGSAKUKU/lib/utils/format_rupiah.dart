String formatRupiah(double amount) {
  final num = amount.toInt();
  if (num == 0) return 'Rp0';
  
  String str = num.abs().toString();
  final result = <String>[];
  
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      result.add('.');
    }
    result.add(str[i]);
  }
  
  return 'Rp${result.join()}';
}
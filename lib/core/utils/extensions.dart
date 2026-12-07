import 'package:intl/intl.dart';

extension DateTimeFormatter on DateTime {
  String toFormattedDate({String format = 'dd MMMM yyyy'}) {
    return DateFormat(format, 'id_ID').format(this);
  }

  String toFormattedTime({String format = 'HH:mm'}) {
    return DateFormat(format, 'id_ID').format(this);
  }

  String toFormattedDateTime() {
    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(this);
  }

  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  bool get isPast {
    final now = DateTime.now();
    return isBefore(DateTime(now.year, now.month, now.day));
  }
}

extension StringNullOrEmpty on String? {
  bool get isNullOrEmpty => this == null || this!.isEmpty;

  bool get isNotNullOrEmpty => !isNullOrEmpty;
}

extension CurrencyFormatter on int {
  String toRupiah({String symbol = 'Rp'}) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: symbol,
      decimalDigits: 0,
    );
    return formatter.format(this);
  }
}

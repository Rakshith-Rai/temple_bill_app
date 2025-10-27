import 'package:equatable/equatable.dart';

class Bill extends Equatable {
  final int number;
  final String? devoteeName;
  final String phoneNumber;
  final String sevaName;
  final double amount;
  final String paymentMode;
  final DateTime date;

  const Bill({
    required this.number,
    this.devoteeName,
    required this.phoneNumber,
    required this.sevaName,
    required this.amount,
    this.paymentMode = 'Cash',
    required this.date,
  });

  String get fileName => 'temple_bill_$number.pdf';

  @override
  List<Object?> get props =>
      [number, devoteeName, phoneNumber, sevaName, amount, paymentMode, date];
}
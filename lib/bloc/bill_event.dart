import 'package:equatable/equatable.dart';

abstract class BillEvent extends Equatable {
  const BillEvent();
  @override
  List<Object?> get props => [];
}

class GenerateBill extends BillEvent {
  final String? devoteeName;
  final String phoneNumber;
  final String sevaName;
  final double amount;
  final String paymentMode;

  const GenerateBill({
    this.devoteeName,
    required this.phoneNumber,
    required this.sevaName,
    required this.amount,
    this.paymentMode = 'Cash',
  });

  @override
  List<Object?> get props => [devoteeName, phoneNumber, sevaName, amount, paymentMode];
}
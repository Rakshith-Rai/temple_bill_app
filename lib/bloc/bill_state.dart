import 'package:equatable/equatable.dart';

abstract class BillState extends Equatable {
  const BillState();
  @override
  List<Object?> get props => [];
}

class BillInitial extends BillState {}

class BillGenerating extends BillState {}

class BillGenerated extends BillState {
  final String filePath;
  final int billNumber;
  const BillGenerated({required this.filePath, required this.billNumber});
  @override
  List<Object?> get props => [filePath, billNumber];
}

class BillGenerationFailure extends BillState {
  final String error;
  const BillGenerationFailure(this.error);
  @override
  List<Object?> get props => [error];
}
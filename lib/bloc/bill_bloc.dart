import 'package:bloc/bloc.dart';
import 'bill_event.dart';
import 'bill_state.dart';
import '../repositories/bill_repository.dart';
import '../services/pdf_service.dart';
import '../models/bill.dart';

class BillBloc extends Bloc<BillEvent, BillState> {
  final BillRepository repository;
  final PdfService pdfService;

  BillBloc({required this.repository, required this.pdfService}) : super(BillInitial()) {
    on<GenerateBill>(_onGenerateBill);
  }

  Future<void> _onGenerateBill(GenerateBill event, Emitter<BillState> emit) async {
    emit(BillGenerating());
    try {
      final number = await repository.getNextBillNumber();
      final bill = Bill(
        number: number,
        devoteeName: event.devoteeName,
        phoneNumber: event.phoneNumber,
        sevaName: event.sevaName,
        amount: event.amount,
        paymentMode: event.paymentMode,
        date: DateTime.now(),
      );

      final path = await pdfService.generateBillPdf(bill);
      emit(BillGenerated(filePath: path, billNumber: number));
    } catch (e) {
      emit(BillGenerationFailure(e.toString()));
    }
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'repositories/bill_repository.dart';
import 'services/pdf_service.dart';
import 'bloc/bill_bloc.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final repository = BillRepository(prefs: prefs);
  final pdfService = PdfService();
  runApp(MyApp(repository: repository, pdfService: pdfService));
}

class MyApp extends StatelessWidget {
  final BillRepository repository;
  final PdfService pdfService;
  const MyApp({Key? key, required this.repository, required this.pdfService}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: repository,
      child: BlocProvider(
        create: (_) => BillBloc(repository: repository, pdfService: pdfService),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'TempleBill',
          theme: ThemeData(primarySwatch: Colors.deepPurple),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
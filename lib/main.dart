import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'repositories/bill_repository.dart';
import 'services/pdf_service.dart';
import 'bloc/bill_bloc.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyBootstrapApp());
}

class MyBootstrapApp extends StatelessWidget {
  const MyBootstrapApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FutureBuilder<AppDependencies>(
        future: _initializeDependencies(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Scaffold(
              backgroundColor: Colors.red[50],
              appBar: AppBar(
                title: const Text('Error'),
                backgroundColor: Colors.red,
              ),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Error: ${snapshot.error}',
                    style: const TextStyle(fontSize: 16, color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: Colors.deepPurple,
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Loading Temple Bill App...',
                      style: TextStyle(fontSize: 18, color: Colors.deepPurple),
                    ),
                  ],
                ),
              ),
            );
          }

          if (snapshot.hasData) {
            return MyApp(
              repository: snapshot.data!.repository,
              pdfService: snapshot.data!.pdfService,
            );
          }

          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        },
      ),
    );
  }

  Future<AppDependencies> _initializeDependencies() async {
    final prefs = await SharedPreferences.getInstance();
    final repository = BillRepository(prefs: prefs);
    final pdfService = PdfService();
    return AppDependencies(repository: repository, pdfService: pdfService);
  }
}

class AppDependencies {
  final BillRepository repository;
  final PdfService pdfService;

  AppDependencies({required this.repository, required this.pdfService});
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
          title: 'Temple Bill',
          theme: ThemeData(
            primarySwatch: Colors.deepPurple,
            useMaterial3: true,
          ),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
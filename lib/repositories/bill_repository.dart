import 'package:shared_preferences/shared_preferences.dart';

class BillRepository {
  static const _kLastBillKey = 'last_bill_number';
  final SharedPreferences prefs;

  BillRepository({required this.prefs});


  int _defaultStart = 1000;

  int getLastBillNumber() {
    return prefs.getInt(_kLastBillKey) ?? _defaultStart;
  }

  Future<int> getNextBillNumber() async {
    final last = getLastBillNumber();
    final next = last + 1;
    await prefs.setInt(_kLastBillKey, next);
    return next;
  }

  Future<void> reset(int to) => prefs.setInt(_kLastBillKey, to);
}
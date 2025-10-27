import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import '../bloc/bill_bloc.dart';
import '../bloc/bill_event.dart';
import '../bloc/bill_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _sevaController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _sevaController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _onGenerate() {
    final phone = _phoneController.text.trim();
    final seva = _sevaController.text.trim();
    final amountText = _amountController.text.trim();
    final devotionName = _nameController.text.trim().isEmpty ? null : _nameController.text.trim();

    if (phone.isEmpty || seva.isEmpty || amountText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill phone, seva and amount')));
      return;
    }

    final amount = double.tryParse(amountText.replaceAll(',', ''));
    if (amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid amount')));
      return;
    }

    context.read<BillBloc>().add(GenerateBill(
      devoteeName: devotionName,
      phoneNumber: phone,
      sevaName: seva,
      amount: amount,
    ));
  }

  Future<void> _sharePdf(String filePath, String message) async {
    // Use the modern SharePlus API with ShareParams
    final xfile = XFile(filePath);
    final params = ShareParams(files: [xfile], text: message);
    await SharePlus.instance.share(params);
  }

  Future<void> _viewPdf(String filePath) async {
    try {
      await OpenFilex.open(filePath);
    } on MissingPluginException catch (_) {
      // Plugin not registered (e.g., after hot reload) — offer useful fallbacks to the user
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Open not available'),
          content: const Text('This device does not support opening files from the app right now. You can share the file or copy its path to open it manually.'),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                try {
                  final xfile = XFile(filePath);
                  final params = ShareParams(files: [xfile], text: 'Temple bill');
                  await SharePlus.instance.share(params);
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Share failed: $e')));
                }
              },
              child: const Text('Share'),
            ),
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: filePath));
                Navigator.of(ctx).pop();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('File path copied to clipboard')));
              },
              child: const Text('Copy path'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Unable to open file: $e')));
    }
  }

  Future<void> _openSms(String phone, String message) async {
    final uri = Uri.parse('sms:$phone?body=${Uri.encodeComponent(message)}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      // open sms without recipient
      final uri2 = Uri.parse('sms:?body=${Uri.encodeComponent(message)}');
      if (await canLaunchUrl(uri2)) await launchUrl(uri2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SRI DURGA PARAMESHWARI TEMPLE'),
        centerTitle: true,
      ),
      body: BlocConsumer<BillBloc, BillState>(
        listener: (context, state) {
          if (state is BillGenerated) {
            final filePath = state.filePath;
            final billNo = state.billNumber;
            final whatsappMsg = '🙏 Sri Durga Parameshwari Temple 🙏\nYour seva bill is attached.\nThank you for your seva!';
            final smsMsg = 'Your seva bill from Sri Durga Parameshwari Temple is generated.\nAmount: ₹${_amountController.text}\nDownload your receipt from WhatsApp or contact temple office.';

            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text('Bill #$billNo generated'),
                content: Text('File saved at:\n$filePath\n\nChoose how to share:'),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _viewPdf(filePath);
                    },
                    child: const Text('View'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _sharePdf(filePath, whatsappMsg);
                    },
                    child: const Text('Share (WhatsApp)'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      final phone = _phoneController.text.trim();
                      _openSms(phone, smsMsg);
                    },
                    child: const Text('Send SMS'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Close'),
                  ),
                ],
              ),
            );
          } else if (state is BillGenerationFailure) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${state.error}')));
          }
        },
        builder: (context, state) {
          final isLoading = state is BillGenerating;
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                const SizedBox(height: 8),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Devotee Name (optional)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone Number (+91...)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _sevaController,
                  decoration: const InputDecoration(labelText: 'Seva Name'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Amount (₹)'),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: isLoading ? null : _onGenerate,
                  icon: isLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.receipt_long),
                  label: Text(isLoading ? 'Generating...' : 'GENERATE BILL'),
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                ),
                const SizedBox(height: 12),
                if (state is BillGenerated)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text('Last generated bill: ${state.billNumber}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                     // Text('File: ${state.filePath}'),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
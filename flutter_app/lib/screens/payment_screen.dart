// Keep compatibility with Flutter SDKs used by the existing project.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/api.dart';
import '../core/theme.dart';

class PaymentScreen extends StatefulWidget {
  final Map<String, dynamic> item;
  const PaymentScreen({super.key, required this.item});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late Future<Map<String, dynamic>> invoice;
  bool busy = false;
  String get path =>
      '/organizer/${widget.item['item_type'] == 'scholarship' ? 'scholarships' : 'competitions'}/${widget.item['id']}';
  @override
  void initState() {
    super.initState();
    invoice = Api.post('$path/checkout', {});
  }

  Future<void> confirm() async {
    if (busy) return;
    setState(() {
      busy = true;
    });
    try {
      await Api.post('$path/confirm-payment', {});
      if (!mounted) return;
      await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
                  icon: const Icon(Icons.check_circle_rounded,
                      color: Color(0xFF16865F), size: 56),
                  title: const Text('Pembayaran berhasil'),
                  content: const Text(
                      'Pengajuanmu sudah masuk antrean peninjauan admin. Pantau perkembangannya di Pengajuan Saya.',
                      textAlign: TextAlign.center),
                  actions: [
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Lihat Pengajuan'))
                  ]));
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
      canPop: !busy,
      child: Scaffold(
          appBar: AppBar(title: const Text('Pembayaran Publikasi')),
          body: Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: FutureBuilder<Map<String, dynamic>>(
                      future: invoice,
                      builder: (context, s) {
                        if (s.connectionState != ConnectionState.done) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (s.hasError) {
                          return Center(
                              child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text('${s.error}',
                                            textAlign: TextAlign.center),
                                        const SizedBox(height: 16),
                                        OutlinedButton(
                                            onPressed: () => setState(() {
                                                  invoice = Api.post(
                                                      '$path/checkout', {});
                                                }),
                                            child: const Text('Coba lagi'))
                                      ])));
                        }
                        final data = s.data!;
                        final qr = (data['qris_url'] ?? '').toString();
                        if (data['status'] == 'paid') {
                          return Center(
                              child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                const Icon(Icons.check_circle,
                                    color: Color(0xFF16865F), size: 56),
                                const SizedBox(height: 16),
                                const Text('Tagihan sudah lunas'),
                                const SizedBox(height: 16),
                                FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Kembali ke pengajuan'))
                              ]));
                        }
                        return ListView(
                            padding: const EdgeInsets.all(20),
                            children: [
                              Container(
                                  padding: const EdgeInsets.all(23),
                                  decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                          colors: [navy, Color(0xFF315CC9)]),
                                      borderRadius: BorderRadius.circular(23)),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text('BIAYA PUBLIKASI',
                                            style: TextStyle(
                                                color: Color(0xFFC5D6FF),
                                                fontSize: 11,
                                                letterSpacing: 1.6,
                                                fontWeight: FontWeight.w800)),
                                        const SizedBox(height: 10),
                                        Text(
                                            NumberFormat.currency(
                                                    locale: 'id',
                                                    symbol: 'Rp',
                                                    decimalDigits: 0)
                                                .format(data['amount']),
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w900,
                                                fontSize: 34)),
                                        const SizedBox(height: 7),
                                        Text(widget.item['title'].toString(),
                                            style: const TextStyle(
                                                color: Colors.white,
                                                height: 1.5)),
                                        const SizedBox(height: 12),
                                        Text(data['order_id'].toString(),
                                            style: const TextStyle(
                                                color: Color(0xFFCCD9F8),
                                                fontSize: 11))
                                      ])),
                              const SizedBox(height: 20),
                              Card(
                                  child: Padding(
                                      padding: const EdgeInsets.all(22),
                                      child: Column(children: [
                                        const Text('Bayar dengan QRIS',
                                            style: TextStyle(
                                                color: ink,
                                                fontSize: 20,
                                                fontWeight: FontWeight.w900)),
                                        const SizedBox(height: 5),
                                        Text(
                                            (data['merchant_name'] ??
                                                    'Scholarify')
                                                .toString(),
                                            style:
                                                const TextStyle(color: muted)),
                                        const SizedBox(height: 18),
                                        if (qr.isNotEmpty)
                                          ConstrainedBox(
                                              constraints: const BoxConstraints(
                                                  maxWidth: 320,
                                                  maxHeight: 390),
                                              child: Image.network(qr,
                                                  fit: BoxFit.contain,
                                                  errorBuilder: (_, __, ___) =>
                                                      const Padding(
                                                          padding:
                                                              EdgeInsets.all(
                                                                  30),
                                                          child: Text(
                                                              'QRIS belum dapat dimuat. Coba muat ulang halaman.',
                                                              textAlign:
                                                                  TextAlign
                                                                      .center))))
                                        else
                                          const Padding(
                                              padding: EdgeInsets.all(30),
                                              child: Column(children: [
                                                Icon(Icons.qr_code_2_rounded,
                                                    size: 90, color: muted),
                                                SizedBox(height: 12),
                                                Text(
                                                    'QRIS belum tersedia. Hubungi admin untuk memperbarui metode pembayaran.',
                                                    textAlign: TextAlign.center,
                                                    style:
                                                        TextStyle(color: muted))
                                              ])),
                                        const SizedBox(height: 18),
                                        const Text(
                                            'Pindai QRIS, lalu pilih Sudah Membayar untuk melanjutkan pengajuan.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                                color: muted,
                                                fontSize: 12,
                                                height: 1.6)),
                                      ]))),
                              const SizedBox(height: 16),
                              SizedBox(
                                  height: 54,
                                  child: FilledButton.icon(
                                      onPressed:
                                          busy || qr.isEmpty ? null : confirm,
                                      icon: busy
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: Colors.white))
                                          : const Icon(
                                              Icons.check_circle_outline),
                                      label: Text(busy
                                          ? 'Memverifikasi...'
                                          : 'Sudah Membayar'))),
                              const SizedBox(height: 14),
                              const Text(
                                  'Biaya ini untuk publikasi lomba/beasiswa, bukan HTM peserta.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: muted, fontSize: 11)),
                              TextButton(
                                  onPressed: busy
                                      ? null
                                      : () => setState(() {
                                            invoice =
                                                Api.post('$path/checkout', {});
                                          }),
                                  child: const Text('Muat ulang QRIS')),
                            ]);
                      })))));
}

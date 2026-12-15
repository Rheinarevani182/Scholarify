// Keep compatibility with Flutter SDKs used by the existing project.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../models/opportunity.dart';

class ReportScreen extends StatefulWidget {
  final Opportunity item;
  const ReportScreen({super.key, required this.item});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final form = GlobalKey<FormState>();
  final details = TextEditingController();
  String reason = 'Dugaan penipuan';
  bool busy = false;
  @override
  void dispose() {
    details.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
    });
    try {
      final result = await Api.post('/reports', {
        'item_type': widget.item.scholarship ? 'scholarship' : 'competition',
        'item_id': widget.item.id,
        'reason': reason,
        'details': details.text.trim()
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(result['message'].toString())));
      Navigator.pop(context, true);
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
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Laporkan Informasi')),
      body: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Form(
                  key: form,
                  child: ListView(padding: const EdgeInsets.all(20), children: [
                    const Icon(Icons.shield_outlined, color: blue, size: 46),
                    const SizedBox(height: 17),
                    const Text('Bantu jaga ruang yang aman.',
                        style: TextStyle(
                            fontSize: 24,
                            color: ink,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    const Text(
                        'Laporkan informasi mencurigakan agar tim Scholarify dapat memeriksanya.',
                        style: TextStyle(color: muted, height: 1.6)),
                    const SizedBox(height: 22),
                    Card(
                        child: Padding(
                            padding: const EdgeInsets.all(17),
                            child: Text(widget.item.title,
                                style: const TextStyle(
                                    color: ink, fontWeight: FontWeight.w800)))),
                    const SizedBox(height: 22),
                    DropdownButtonFormField<String>(
                        initialValue: reason,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'Alasan laporan'),
                        items: [
                          'Dugaan penipuan',
                          'Informasi tidak sesuai',
                          'Tautan bermasalah',
                          'Konten tidak pantas',
                          'Lainnya'
                        ]
                            .map((r) =>
                                DropdownMenuItem(value: r, child: Text(r)))
                            .toList(),
                        onChanged: busy
                            ? null
                            : (v) => setState(() {
                                  reason = v!;
                                })),
                    const SizedBox(height: 20),
                    TextFormField(
                        controller: details,
                        minLines: 5,
                        maxLines: 8,
                        maxLength: 2000,
                        validator: (v) => (v ?? '').trim().length < 15
                            ? 'Jelaskan sedikitnya 15 karakter'
                            : null,
                        decoration: const InputDecoration(
                            labelText: 'Ceritakan masalahnya',
                            hintText:
                                'Jelaskan informasi yang mencurigakan. Kamu juga dapat menyertakan tautan bukti.')),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                        onPressed: busy ? null : submit,
                        icon: const Icon(Icons.flag_outlined),
                        label: Text(
                            busy ? 'Mengirim laporan...' : 'Kirim Laporan')),
                    const SizedBox(height: 14),
                    const Text(
                        'Identitas pelapor tidak ditampilkan kepada publik.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: muted, fontSize: 11)),
                  ])))));
}

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});
  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  late Future<Map<String, dynamic>> loader;
  @override
  void initState() {
    super.initState();
    loader = Api.get('/reports/mine');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Laporan Saya'), actions: [
        IconButton(
            onPressed: () => setState(() {
                  loader = Api.get('/reports/mine');
                }),
            icon: const Icon(Icons.refresh))
      ]),
      body: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: FutureBuilder<Map<String, dynamic>>(
                  future: loader,
                  builder: (context, s) {
                    if (!s.hasData && !s.hasError) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (s.hasError) return Center(child: Text('${s.error}'));
                    final rows = (s.data?['data'] as List?) ?? [];
                    if (rows.isEmpty) {
                      return const Center(
                          child: Text('Belum ada laporan yang kamu kirim.'));
                    }
                    return RefreshIndicator(
                        onRefresh: () async {
                          setState(() {
                            loader = Api.get('/reports/mine');
                          });
                          await loader;
                        },
                        child: ListView(
                            padding: const EdgeInsets.all(20),
                            children: rows
                                .map((r) => Card(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    child: Padding(
                                        padding: const EdgeInsets.all(19),
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(r['title'].toString(),
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      color: ink)),
                                              const SizedBox(height: 9),
                                              Text(
                                                  {
                                                        'open':
                                                            'Menunggu pemeriksaan',
                                                        'investigating':
                                                            'Sedang ditinjau',
                                                        'resolved':
                                                            'Ditindaklanjuti • informasi disembunyikan',
                                                        'dismissed':
                                                            'Selesai • tidak terbukti'
                                                      }[r['status']] ??
                                                      r['status'].toString(),
                                                  style: const TextStyle(
                                                      color: blue,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: 12)),
                                              const SizedBox(height: 10),
                                              Text(
                                                  '${r['reason']}\n${r['details']}',
                                                  style: const TextStyle(
                                                      color: muted,
                                                      height: 1.6,
                                                      fontSize: 12)),
                                              if (r['admin_note'] != null) ...[
                                                const Divider(height: 25),
                                                Text(
                                                    'Tanggapan admin: ${r['admin_note']}',
                                                    style: const TextStyle(
                                                        color: ink,
                                                        fontSize: 12,
                                                        height: 1.6))
                                              ]
                                            ]))))
                                .toList()));
                  }))));
}

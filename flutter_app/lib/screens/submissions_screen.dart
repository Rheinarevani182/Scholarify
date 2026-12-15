import 'dart:async';
// Keep compatibility with Flutter SDKs used by the existing project.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/api.dart';
import '../core/theme.dart';
import 'payment_screen.dart';
import 'upload_screen.dart';

class SubmissionsScreen extends StatefulWidget {
  const SubmissionsScreen({super.key});
  @override
  State<SubmissionsScreen> createState() => _SubmissionsScreenState();
}

class _SubmissionsScreenState extends State<SubmissionsScreen> {
  late Future<List<dynamic>> loader;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    loader = fetch();
    timer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (ModalRoute.of(context)?.isCurrent == true) refresh();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<List<dynamic>> fetch() async {
    final result = await Api.get('/organizer/submissions');
    return result['data'] as List;
  }

  void refresh() {
    if (mounted) {
      setState(() {
        loader = fetch();
      });
    }
  }

  String rupiah(dynamic value) =>
      NumberFormat.currency(locale: 'id', symbol: 'Rp', decimalDigits: 0)
          .format(value ?? 0);
  String label(String status) =>
      {
        'awaiting_payment': 'Menunggu pembayaran',
        'pending_review': 'Menunggu tinjauan admin',
        'approved': 'Disetujui & tayang',
        'rejected': 'Perlu perbaikan',
        'hidden': 'Disembunyikan'
      }[status] ??
      status;
  Color statusColor(String status) => status == 'approved'
      ? const Color(0xFF16865F)
      : ['rejected', 'hidden'].contains(status)
          ? const Color(0xFFB53B51)
          : const Color(0xFFA06C0B);
  Future<void> checkout(Map<String, dynamic> item) async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => PaymentScreen(item: item)));
    refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Pengajuan Saya'), actions: [
        IconButton(
            tooltip: 'Muat ulang',
            onPressed: refresh,
            icon: const Icon(Icons.refresh_rounded))
      ]),
      body: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 790),
              child: FutureBuilder<List<dynamic>>(
                  future: loader,
                  builder: (context, s) {
                    if (s.connectionState != ConnectionState.done &&
                        !s.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (s.hasError) {
                      return Center(
                          child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('Gagal memuat: ${s.error}',
                                        textAlign: TextAlign.center),
                                    const SizedBox(height: 14),
                                    OutlinedButton(
                                        onPressed: refresh,
                                        child: const Text('Coba lagi'))
                                  ])));
                    }
                    final items = s.data ?? [];
                    return RefreshIndicator(
                        onRefresh: () async {
                          refresh();
                          await loader;
                        },
                        child: ListView(
                            padding: const EdgeInsets.all(18),
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              Container(
                                  padding: const EdgeInsets.all(18),
                                  margin: const EdgeInsets.only(bottom: 18),
                                  decoration: BoxDecoration(
                                      color: const Color(0xFFE8EFFF),
                                      borderRadius: BorderRadius.circular(18)),
                                  child: const Row(children: [
                                    Icon(Icons.track_changes_rounded,
                                        color: blue),
                                    SizedBox(width: 12),
                                    Expanded(
                                        child: Text(
                                            'Pantau pembayaran, keputusan admin, dan riwayat publikasi dalam satu tempat.',
                                            style: TextStyle(
                                                color: ink,
                                                fontSize: 12,
                                                height: 1.6)))
                                  ])),
                              if (items.isEmpty)
                                const Padding(
                                    padding: EdgeInsets.all(35),
                                    child: Text(
                                        'Belum ada pengajuan. Mulai bagikan lomba atau beasiswa melalui menu Publikasikan.',
                                        textAlign: TextAlign.center)),
                              ...items.map((raw) {
                                final item = raw as Map<String, dynamic>;
                                final isScholar =
                                    item['item_type'] == 'scholarship';
                                final status =
                                    (item['status'] ?? '').toString();
                                final history =
                                    (item['history'] as List?) ?? [];
                                final color = statusColor(status);
                                return Card(
                                    margin: const EdgeInsets.only(bottom: 15),
                                    child: Padding(
                                        padding: const EdgeInsets.all(19),
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(children: [
                                                Icon(
                                                    isScholar
                                                        ? Icons.school_outlined
                                                        : Icons
                                                            .emoji_events_outlined,
                                                    color: blue,
                                                    size: 18),
                                                const SizedBox(width: 7),
                                                Text(
                                                    isScholar
                                                        ? 'Beasiswa'
                                                        : 'Lomba',
                                                    style: const TextStyle(
                                                        color: blue,
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w800)),
                                                const Spacer(),
                                                Text(
                                                    rupiah(item[
                                                        'publication_fee']),
                                                    style: const TextStyle(
                                                        color: navy,
                                                        fontWeight:
                                                            FontWeight.w900))
                                              ]),
                                              const SizedBox(height: 12),
                                              Text(item['title'].toString(),
                                                  style: const TextStyle(
                                                      color: ink,
                                                      fontSize: 17,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      height: 1.4)),
                                              const SizedBox(height: 12),
                                              Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 10,
                                                      vertical: 7),
                                                  decoration: BoxDecoration(
                                                      color: color.withValues(
                                                          alpha: .09),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8)),
                                                  child: Text(label(status),
                                                      style:
                                                          TextStyle(
                                                              color: color,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800,
                                                              fontSize: 12))),
                                              const SizedBox(height: 10),
                                              Text(
                                                  'Tenggat: ${item['deadline']}  •  ${item['payment_status'] == 'paid' ? 'Pembayaran lunas' : 'Belum dibayar'}',
                                                  style: const TextStyle(
                                                      color: muted,
                                                      fontSize: 11)),
                                              if ((item['review_note'] ?? '')
                                                  .toString()
                                                  .isNotEmpty) ...[
                                                const SizedBox(height: 12),
                                                Container(
                                                    width: double.infinity,
                                                    padding:
                                                        const EdgeInsets.all(
                                                            13),
                                                    decoration: BoxDecoration(
                                                        color: const Color(
                                                            0xFFFFF0F3),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10)),
                                                    child: Text(
                                                        'Catatan admin\n${item['review_note']}',
                                                        style: const TextStyle(
                                                            color: Color(
                                                                0xFFA12F43),
                                                            fontSize: 12,
                                                            height: 1.6)))
                                              ],
                                              if (status ==
                                                  'awaiting_payment') ...[
                                                const SizedBox(height: 15),
                                                SizedBox(
                                                    width: double.infinity,
                                                    child: FilledButton(
                                                        onPressed: () =>
                                                            checkout(item),
                                                        child: const Text(
                                                            'Lanjutkan Pembayaran')))
                                              ],
                                              if (status == 'rejected') ...[
                                                const SizedBox(height: 15),
                                                SizedBox(
                                                    width: double.infinity,
                                                    child: OutlinedButton.icon(
                                                        onPressed: () async {
                                                          await Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                  builder: (_) => UploadScreen(
                                                                      scholarship:
                                                                          isScholar,
                                                                      initial:
                                                                          item)));
                                                          refresh();
                                                        },
                                                        icon: const Icon(
                                                            Icons.edit_note),
                                                        label: const Text(
                                                            'Perbaiki & ajukan kembali')))
                                              ],
                                              if (history.isNotEmpty)
                                                Theme(
                                                    data: Theme.of(context)
                                                        .copyWith(
                                                            dividerColor: Colors
                                                                .transparent),
                                                    child: ExpansionTile(
                                                        tilePadding:
                                                            EdgeInsets.zero,
                                                        childrenPadding:
                                                            const EdgeInsets
                                                                .only(
                                                                bottom: 6),
                                                        title: const Text(
                                                            'Riwayat pengajuan',
                                                            style: TextStyle(
                                                                color: blue,
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800)),
                                                        children:
                                                            history.map((h) {
                                                          final date = DateTime
                                                              .tryParse(h[
                                                                      'created_at']
                                                                  .toString());
                                                          return Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .only(
                                                                      top: 9,
                                                                      bottom:
                                                                          6),
                                                              child: Row(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    Padding(
                                                                        padding: const EdgeInsets
                                                                            .only(
                                                                            top:
                                                                                3),
                                                                        child: Icon(
                                                                            Icons
                                                                                .circle,
                                                                            size:
                                                                                9,
                                                                            color:
                                                                                statusColor(h['status'].toString()))),
                                                                    const SizedBox(
                                                                        width:
                                                                            12),
                                                                    Expanded(
                                                                        child: Column(
                                                                            crossAxisAlignment:
                                                                                CrossAxisAlignment.start,
                                                                            children: [
                                                                          Text(
                                                                              label(h['status'].toString()),
                                                                              style: const TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 12)),
                                                                          const SizedBox(
                                                                              height: 4),
                                                                          Text(
                                                                              (h['note'] ?? '').toString(),
                                                                              style: const TextStyle(color: muted, fontSize: 11, height: 1.5)),
                                                                          if (date !=
                                                                              null)
                                                                            Text(DateFormat('dd MMM yyyy • HH:mm', 'id').format(date.toLocal()),
                                                                                style: const TextStyle(color: muted, fontSize: 10))
                                                                        ]))
                                                                  ]));
                                                        }).toList())),
                                            ])));
                              }),
                            ]));
                  }))));
}

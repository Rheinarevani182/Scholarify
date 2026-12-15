// Keep compatibility with Flutter SDKs used by the existing project.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'dart:async';
import '../core/api.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../models/opportunity.dart';
import '../widgets/opportunity_card.dart';
import 'login_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});
  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  late Future<List<Opportunity>> loader;
  Timer? poller;
  @override
  void initState() {
    super.initState();
    loader = load();
    session.addListener(_sessionChanged);
    poller = Timer.periodic(const Duration(seconds: 20), (_) {
      if (session.loggedIn && ModalRoute.of(context)?.isCurrent == true) {
        refresh();
      }
    });
  }

  @override
  void dispose() {
    session.removeListener(_sessionChanged);
    poller?.cancel();
    super.dispose();
  }

  void _sessionChanged() {
    if (mounted) {
      setState(() {
        loader = load();
      });
    }
  }

  Future<List<Opportunity>> load() async {
    if (!session.loggedIn) return [];
    final data = await Api.get('/bookmarks');
    return (data['data'] as List).map((e) {
      final m = e as Map<String, dynamic>;
      return Opportunity.fromJson(m['data'] as Map<String, dynamic>,
          scholarship: m['type'] == 'scholarship');
    }).toList();
  }

  void refresh() {
    setState(() {
      loader = load();
    });
  }

  @override
  Widget build(BuildContext context) => SafeArea(
      child: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView(padding: const EdgeInsets.all(20), children: [
                const SizedBox(height: 12),
                const Text('Koleksi Tersimpan',
                    style: TextStyle(
                        color: ink, fontSize: 26, fontWeight: FontWeight.w900)),
                const SizedBox(height: 7),
                const Text('Simpan kesempatan yang ingin kamu ikuti.',
                    style: TextStyle(color: muted)),
                const SizedBox(height: 23),
                if (!session.loggedIn) ...[
                  const Icon(Icons.favorite_border_rounded,
                      size: 67, color: blue),
                  const SizedBox(height: 18),
                  const Text('Masuk untuk menyimpan lomba dan beasiswa.',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 18),
                  ElevatedButton(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const LoginScreen())),
                      child: const Text('Masuk / Daftar'))
                ],
                if (session.loggedIn) ...[
                  Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                          onPressed: refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Refresh'))),
                  FutureBuilder<List<Opportunity>>(
                      future: loader,
                      builder: (context, s) {
                        if (s.connectionState != ConnectionState.done &&
                            !s.hasData) {
                          return const Center(
                              child: Padding(
                                  padding: EdgeInsets.all(28),
                                  child: CircularProgressIndicator()));
                        }
                        if (s.hasError) {
                          return Column(children: [
                            Text('${s.error}'),
                            TextButton(
                                onPressed: refresh,
                                child: const Text('Coba lagi'))
                          ]);
                        }
                        final items = s.data ?? [];
                        if (items.isEmpty) {
                          return const Padding(
                              padding: EdgeInsets.all(40),
                              child: Text('Belum ada informasi yang disimpan.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: muted)));
                        }
                        return Column(
                            children: items
                                .map((item) => OpportunityCard(item: item))
                                .toList());
                      })
                ],
              ]))));
}

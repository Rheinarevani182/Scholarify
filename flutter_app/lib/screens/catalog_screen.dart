import 'dart:async';
// Keep compatibility with Flutter SDKs used by the existing project.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../core/session.dart';
import '../models/opportunity.dart';
import '../widgets/opportunity_card.dart';
import 'login_screen.dart';
import 'upload_screen.dart';
import 'profile_screen.dart';

class CatalogScreen extends StatefulWidget {
  final bool scholarships;
  const CatalogScreen({super.key, required this.scholarships});
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final search = TextEditingController();
  Timer? debounce;
  Timer? poller;
  Map<String, dynamic> appearance = {};
  String filter = 'Semua';
  late Future<List<Opportunity>> loader;
  static const categories = [
    'Semua',
    'IT & Teknologi',
    'Seni & Kreatif',
    'Akademik & Ilmiah',
    'Olahraga',
    'Bisnis & Kewirausahaan'
  ];
  static const locations = ['Semua', 'Dalam Negeri', 'Luar Negeri'];
  @override
  void initState() {
    super.initState();
    loader = load();
    loadAppearance();
    poller = Timer.periodic(const Duration(seconds: 20), (_) {
      if (ModalRoute.of(context)?.isCurrent == true) {
        reload();
        loadAppearance();
      }
    });
  }

  Future<void> loadAppearance() async {
    try {
      final data = await Api.get('/appearance');
      if (mounted) {
        setState(() {
          appearance = data['data'] as Map<String, dynamic>;
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    debounce?.cancel();
    poller?.cancel();
    search.dispose();
    super.dispose();
  }

  Future<List<Opportunity>> load() async {
    final params = <String, String>{};
    if (search.text.trim().isNotEmpty) params['q'] = search.text.trim();
    if (filter != 'Semua') {
      if (widget.scholarships) {
        params['location_type'] =
            filter == 'Dalam Negeri' ? 'domestic' : 'international';
      } else {
        params['category'] = filter;
      }
    }
    final data = await Api.get(
        widget.scholarships ? '/scholarships' : '/competitions', params);
    return (data['data'] as List)
        .map((v) => Opportunity.fromJson(v as Map<String, dynamic>,
            scholarship: widget.scholarships))
        .toList();
  }

  void reload() {
    if (!mounted) return;
    setState(() {
      loader = load();
    });
  }

  void searchChanged(String _) {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 400), reload);
  }

  @override
  Widget build(BuildContext context) => SafeArea(
      child: RefreshIndicator(
          onRefresh: () async {
            reload();
            await loader;
          },
          child: CustomScrollView(slivers: [
            SliverToBoxAdapter(
                child: Center(
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1000),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 18, 20, 10),
                                  child: Row(children: [
                                    const Expanded(
                                        child: Text.rich(
                                            TextSpan(children: [
                                              TextSpan(
                                                  text: 'scholar',
                                                  style:
                                                      TextStyle(color: navy)),
                                              TextSpan(
                                                  text: 'ify.',
                                                  style: TextStyle(color: blue))
                                            ]),
                                            style: TextStyle(
                                                fontSize: 27,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: -1.4))),
                                    IconButton(
                                        onPressed: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (_) => session.loggedIn
                                                    ? const ProfileScreen()
                                                    : const LoginScreen())),
                                        icon: const CircleAvatar(
                                            backgroundColor: Color(0xFFE5EEFF),
                                            child: Icon(
                                                Icons.person_outline_rounded,
                                                color: blue)))
                                  ])),
                              Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 4),
                                  child: _hero(context)),
                              Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 24, 20, 7),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                            widget.scholarships
                                                ? 'Temukan Beasiswa'
                                                : 'Jelajahi Kesempatan',
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineSmall),
                                        const SizedBox(height: 5),
                                        Text(
                                            widget.scholarships
                                                ? 'Pilihan dukungan pendidikan untuk masa depanmu.'
                                                : 'Temukan kompetisi sesuai minat dan jenjangmu.',
                                            style: const TextStyle(
                                                color: muted, fontSize: 13)),
                                        const SizedBox(height: 16),
                                        TextField(
                                            controller: search,
                                            onChanged: searchChanged,
                                            onSubmitted: (_) => reload(),
                                            decoration: InputDecoration(
                                                prefixIcon: const Icon(
                                                    Icons.search_rounded,
                                                    color: blue),
                                                hintText: widget.scholarships
                                                    ? 'Cari beasiswa, universitas, jenjang...'
                                                    : 'Cari lomba, kategori, penyelenggara...',
                                                suffixIcon: IconButton(
                                                    icon: const Icon(
                                                        Icons
                                                            .arrow_forward_rounded,
                                                        color: blue),
                                                    onPressed: reload))),
                                        const SizedBox(height: 13),
                                        SizedBox(
                                            height: 44,
                                            child: ListView(
                                                scrollDirection: Axis
                                                    .horizontal,
                                                children: (widget.scholarships
                                                        ? locations
                                                        : categories)
                                                    .map((label) => Padding(
                                                        padding: const EdgeInsets
                                                            .only(right: 7),
                                                        child: ChoiceChip(
                                                            label: Text(
                                                                label,
                                                                style: TextStyle(
                                                                    color: filter ==
                                                                            label
                                                                        ? Colors
                                                                            .white
                                                                        : ink,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700)),
                                                            selected:
                                                                filter == label,
                                                            selectedColor: navy,
                                                            showCheckmark:
                                                                false,
                                                            onSelected: (_) {
                                                              filter = label;
                                                              reload();
                                                            })))
                                                    .toList())),
                                        const SizedBox(height: 23),
                                        Row(children: [
                                          Icon(
                                              widget.scholarships
                                                  ? Icons.school_rounded
                                                  : Icons.auto_awesome_rounded,
                                              color: blue),
                                          const SizedBox(width: 8),
                                          Text(
                                              widget.scholarships
                                                  ? 'Beasiswa Terbaru'
                                                  : 'Lomba Terbaru',
                                              style: const TextStyle(
                                                  color: ink,
                                                  fontSize: 19,
                                                  fontWeight: FontWeight.w900))
                                        ]),
                                      ])),
                            ])))),
            FutureBuilder<List<Opportunity>>(
                future: loader,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done &&
                      !snapshot.hasData) {
                    return const SliverToBoxAdapter(
                        child: Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(child: CircularProgressIndicator())));
                  }
                  if (snapshot.hasError) {
                    return SliverToBoxAdapter(
                        child: Center(
                            child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 600),
                                child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Column(children: [
                                      const Icon(Icons.wifi_off_rounded,
                                          color: muted, size: 36),
                                      const SizedBox(height: 10),
                                      const Text(
                                          'Belum bisa memuat data dari server',
                                          style: TextStyle(
                                              fontWeight: FontWeight.w800)),
                                      const SizedBox(height: 8),
                                      Text('${snapshot.error}',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(color: muted)),
                                      const SizedBox(height: 12),
                                      OutlinedButton(
                                          onPressed: reload,
                                          child: const Text('Coba lagi'))
                                    ])))));
                  }
                  final items = snapshot.data ?? [];
                  return SliverToBoxAdapter(
                      child: Center(
                          child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1000),
                              child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 11, 16, 25),
                                  child: items.isEmpty
                                      ? const Padding(
                                          padding: EdgeInsets.all(30),
                                          child: Text(
                                              'Belum ada informasi sesuai pencarian. Coba kata kunci lain.',
                                              textAlign: TextAlign.center))
                                      : LayoutBuilder(builder: (context, cs) {
                                          if (cs.maxWidth < 680) {
                                            return Column(
                                                children: items
                                                    .map((item) =>
                                                        OpportunityCard(
                                                            item: item))
                                                    .toList());
                                          }
                                          return Wrap(
                                              spacing: 16,
                                              runSpacing: 16,
                                              children: items
                                                  .map((item) => SizedBox(
                                                      width:
                                                          (cs.maxWidth - 16) /
                                                              2,
                                                      child: OpportunityCard(
                                                          item: item)))
                                                  .toList());
                                        })))));
                }),
          ])));
  Widget _hero(BuildContext context) {
    final key = widget.scholarships
        ? 'scholarship_banner_url'
        : 'competition_banner_url';
    final banner = (appearance[key] ?? '').toString();
    Widget fallback() => Image.asset(
        'assets/images/${widget.scholarships ? 'banner-beasiswa' : 'banner-lomba'}.png',
        fit: BoxFit.contain);
    return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
            color: widget.scholarships ? const Color(0xFF006A82) : navy,
            borderRadius: BorderRadius.circular(25)),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(
              label: widget.scholarships
                  ? 'Belajar lebih jauh, melangkah lebih tinggi.'
                  : 'Peluang besar dimulai di sini.',
              image: true,
              child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: banner.isEmpty
                      ? fallback()
                      : Image.network(banner,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => fallback()))),
          Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
              child: Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: navy,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 12)),
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => session.organizerApproved
                                  ? UploadScreen(
                                      scholarship: widget.scholarships)
                                  : session.loggedIn
                                      ? const ApplyOrganizerScreen()
                                      : const LoginScreen())),
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      label: Text(
                          widget.scholarships
                              ? 'Publikasikan Beasiswa'
                              : 'Publikasikan Lomba',
                          style:
                              const TextStyle(fontWeight: FontWeight.w800))))),
        ]));
  }
}

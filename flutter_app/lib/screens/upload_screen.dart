// Keep compatibility with Flutter SDKs used by the existing project.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/api.dart';
import '../core/theme.dart';
import 'submissions_screen.dart';

class UploadScreen extends StatefulWidget {
  final bool scholarship;
  final Map<String, dynamic>? initial;
  const UploadScreen({super.key, this.scholarship = false, this.initial});
  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final form = GlobalKey<FormState>();
  final title = TextEditingController(),
      description = TextEditingController(),
      url = TextEditingController(),
      prize = TextEditingController(),
      feeAmount = TextEditingController(),
      levelStudy = TextEditingController(),
      sourceUrl = TextEditingController();
  String category = 'IT & Teknologi',
      geo = 'national',
      audience = 'mahasiswa',
      mode = 'online',
      fee = 'free',
      location = 'domestic';
  DateTime deadline = DateTime.now().add(const Duration(days: 35));
  XFile? poster;
  bool busy = false;
  bool get scholarship => widget.scholarship;
  bool get editing => widget.initial != null;
  bool internalForm = false;
  @override
  void initState() {
    super.initState();
    final d = widget.initial;
    if (d == null) return;
    title.text = (d['title'] ?? '').toString();
    description.text = (d['description'] ?? '').toString();
    url.text = (d['registration_url'] ?? '').toString();
    prize.text = (d[scholarship ? 'benefit' : 'prize'] ?? '').toString();
    feeAmount.text = (d['participant_fee_amount'] ?? '').toString();
    levelStudy.text = (d['level'] ?? '').toString();
    sourceUrl.text = (d['source_url'] ?? '').toString();
    category = (d['category'] ?? category).toString();
    geo = (d['geographic_level'] ?? geo).toString();
    audience = (d['audience'] ?? audience).toString();
    mode = (d['mode'] ?? mode).toString();
    fee = (d['participation_fee'] ?? fee).toString();
    location = (d['location_type'] ?? location).toString();
    internalForm = d['registration_mode'] == 'internal';
    final parsed = DateTime.tryParse((d['deadline'] ?? '').toString());
    if (parsed != null && parsed.isAfter(DateTime.now())) deadline = parsed;
  }

  int get publicationFee =>
      {'province': 5000, 'national': 10000, 'international': 15000}[geo]!;
  @override
  void dispose() {
    for (final c in [
      title,
      description,
      url,
      prize,
      feeAmount,
      levelStudy,
      sourceUrl
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> pickPoster() async {
    try {
      final image = await ImagePicker().pickImage(
          source: ImageSource.gallery, maxWidth: 1800, imageQuality: 82);
      if (image != null && mounted) {
        setState(() {
          poster = image;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> selectDeadline() async {
    final date = await showDatePicker(
        context: context,
        initialDate: deadline,
        firstDate: DateTime.now(),
        lastDate: DateTime(2035));
    if (date != null && mounted) {
      setState(() {
        deadline = date;
      });
    }
  }

  String get deadlineString =>
      '${deadline.year}-${deadline.month.toString().padLeft(2, '0')}-${deadline.day.toString().padLeft(2, '0')}';
  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
    });
    try {
      final fields = <String, String>{
        'registration_mode': internalForm ? 'internal' : 'external',
        'title': title.text.trim(),
        'description': description.text.trim(),
        'registration_url': url.text.trim(),
        'geographic_level': geo,
        'audience': audience,
        'mode': mode,
        'participation_fee': fee,
        'deadline': deadlineString,
        if (fee == 'paid') 'participant_fee_amount': feeAmount.text.trim(),
        if (sourceUrl.text.trim().isNotEmpty)
          'source_url': sourceUrl.text.trim(),
        if (scholarship) ...{
          'level': levelStudy.text.trim(),
          'location_type': location,
          'provider': 'Penyelenggara'
        },
        if (!scholarship) ...{'category': category, 'prize': prize.text.trim()},
        if (scholarship) 'benefit': prize.text.trim(),
      };
      final base =
          scholarship ? '/organizer/scholarships' : '/organizer/competitions';
      await Api.upload(editing ? '$base/${widget.initial!['id']}/revise' : base,
          fields, poster);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pengajuan berhasil disimpan.')));
      if (editing) {
        Navigator.pop(context, true);
      } else {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const SubmissionsScreen()));
      }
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
      appBar: AppBar(
          title: Text(editing
              ? 'Perbaiki Pengajuan'
              : scholarship
                  ? 'Publikasikan Beasiswa'
                  : 'Publikasikan Lomba')),
      body: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 690),
              child: Form(
                  key: form,
                  child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                      children: [
                        Container(
                            padding: const EdgeInsets.all(23),
                            decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                    colors: [navy, Color(0xFF2D60D4)]),
                                borderRadius: BorderRadius.circular(22)),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                      scholarship
                                          ? 'Buka kesempatan pendidikan.'
                                          : 'Bagikan peluang berprestasi.',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 23)),
                                  const SizedBox(height: 8),
                                  const Text(
                                      'Isi informasi sesuai sumber resminya. Tim Scholarify memeriksa pengajuan sebelum tayang.',
                                      style: TextStyle(
                                          color: Color(0xFFDDE8FF),
                                          height: 1.5))
                                ])),
                        _label(scholarship ? 'Nama beasiswa' : 'Nama lomba'),
                        TextFormField(
                            controller: title,
                            validator: (v) => (v ?? '').trim().length < 5
                                ? 'Minimal 5 karakter'
                                : null,
                            decoration: InputDecoration(
                                hintText: scholarship
                                    ? 'Beasiswa Pendidikan ...'
                                    : 'Kompetisi Nasional ...')),
                        if (!scholarship) ...[
                          _label('Kategori'),
                          _select(
                              category,
                              {
                                'IT & Teknologi': 'IT & Teknologi',
                                'Seni & Kreatif': 'Seni & Kreatif',
                                'Akademik & Ilmiah': 'Akademik & Ilmiah',
                                'Olahraga': 'Olahraga',
                                'Bisnis & Kewirausahaan':
                                    'Bisnis & Kewirausahaan',
                                'Bahasa & Public Speaking':
                                    'Bahasa & Public Speaking',
                                'Sosial & Lingkungan': 'Sosial & Lingkungan'
                              },
                              (v) => category = v)
                        ],
                        if (scholarship) ...[
                          _label('Jenjang beasiswa'),
                          TextFormField(
                              controller: levelStudy,
                              validator: (v) => (v ?? '').trim().isEmpty
                                  ? 'Isi jenjang (S1/S2/S3)'
                                  : null,
                              decoration: const InputDecoration(
                                  hintText: 'S1 / S2 / S3')),
                          _label('Lokasi beasiswa'),
                          _select(
                              location,
                              {
                                'domestic': 'Dalam Negeri',
                                'international': 'Luar Negeri'
                              },
                              (v) => location = v)
                        ],
                        _label(editing
                            ? 'Tingkat wilayah (sesuai tagihan awal)'
                            : 'Tingkat wilayah'),
                        _select(geo, {
                          'province': 'Provinsi • Rp5.000',
                          'national': 'Nasional • Rp10.000',
                          'international': 'Internasional • Rp15.000'
                        }, (v) {
                          if (!editing) geo = v;
                        }),
                        _label('Target peserta'),
                        _select(
                            audience,
                            {
                              'pelajar': 'Pelajar',
                              'mahasiswa': 'Mahasiswa',
                              'umum': 'Umum'
                            },
                            (v) => audience = v),
                        _label('Mode pelaksanaan'),
                        _select(
                            mode,
                            {
                              'online': 'Online',
                              'offline': 'Offline',
                              'hybrid': 'Hybrid'
                            },
                            (v) => mode = v),
                        _label('Biaya pendaftaran peserta'),
                        _select(fee, {'free': 'Gratis', 'paid': 'Berbayar'},
                            (v) => fee = v),
                        if (fee == 'paid') ...[
                          _label('HTM / biaya pendaftaran peserta (Rp)'),
                          TextFormField(
                              controller: feeAmount,
                              keyboardType: TextInputType.number,
                              validator: (v) =>
                                  int.tryParse((v ?? '').trim()) == null ||
                                          int.parse(v!.trim()) < 1
                                      ? 'Isi nominal HTM valid'
                                      : null,
                              decoration: const InputDecoration(
                                  prefixText: 'Rp ', hintText: 'Contoh: 50000'))
                        ],
                        _label('Deskripsi lengkap'),
                        TextFormField(
                            controller: description,
                            maxLines: 6,
                            validator: (v) => (v ?? '').trim().length < 25
                                ? 'Deskripsi minimal 25 karakter'
                                : null,
                            decoration: const InputDecoration(
                                hintText:
                                    'Syarat, benefit, ketentuan, tahapan, dan informasi lainnya...')),
                        _label(scholarship
                            ? 'Manfaat beasiswa'
                            : 'Hadiah / penghargaan'),
                        TextFormField(
                            controller: prize,
                            decoration: InputDecoration(
                                hintText: scholarship
                                    ? 'Biaya pendidikan, tunjangan, dan lainnya'
                                    : 'Hadiah, sertifikat, atau penghargaan')),
                        SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Gunakan formulir Scholarify',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w800)),
                            subtitle: const Text(
                                'Peserta dapat mengisi formulir melalui halaman pendaftaran.',
                                style: TextStyle(fontSize: 11)),
                            value: internalForm,
                            onChanged: busy
                                ? null
                                : (v) => setState(() {
                                      internalForm = v;
                                    })),
                        if (!internalForm) ...[
                          _label('Link pendaftaran'),
                          TextFormField(
                              controller: url,
                              keyboardType: TextInputType.url,
                              validator: (v) => ['https', 'http']
                                      .contains(Uri.tryParse(v ?? '')?.scheme)
                                  ? null
                                  : 'Masukkan URL diawali https://',
                              decoration: const InputDecoration(
                                  hintText: 'https://...'))
                        ],
                        _label('Link sumber resmi (opsional)'),
                        TextFormField(
                            controller: sourceUrl,
                            keyboardType: TextInputType.url,
                            validator: (v) => v == null ||
                                    v.trim().isEmpty ||
                                    ['http', 'https']
                                        .contains(Uri.tryParse(v)?.scheme)
                                ? null
                                : 'URL sumber harus valid',
                            decoration:
                                const InputDecoration(hintText: 'https://...')),
                        _label('Batas pendaftaran'),
                        OutlinedButton.icon(
                            onPressed: selectDeadline,
                            icon: const Icon(Icons.calendar_month_outlined),
                            label: Text(
                                '${deadline.day}/${deadline.month}/${deadline.year}')),
                        _label('Poster asli (JPG / PNG / WebP, maksimal 3 MB)'),
                        OutlinedButton.icon(
                            onPressed: busy ? null : pickPoster,
                            icon:
                                const Icon(Icons.add_photo_alternate_outlined),
                            label: Text(
                                poster?.name ?? 'Pilih poster dari galeri')),
                        const SizedBox(height: 20),
                        Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(19),
                            decoration: BoxDecoration(
                                color: const Color(0xFFE5EEFF),
                                borderRadius: BorderRadius.circular(18)),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Biaya Publikasi Scholarify',
                                      style: TextStyle(
                                          color: blue,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 7),
                                  Text(
                                      'Rp${publicationFee.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                                      style: const TextStyle(
                                          color: navy,
                                          fontSize: 26,
                                          fontWeight: FontWeight.w900)),
                                  const SizedBox(height: 7),
                                  const Text(
                                      'Harga ini merupakan biaya publikasi lomba/beasiswa, bukan HTM Peserta',
                                      style: TextStyle(
                                          color: Color(0xFF536A9A),
                                          fontSize: 11))
                                ])),
                        const SizedBox(height: 18),
                        SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                                onPressed: busy ? null : submit,
                                child: Text(busy
                                    ? 'Menyimpan...'
                                    : editing
                                        ? 'Kirim Perbaikan'
                                        : 'Publikasikan'))),
                      ])))));
  Widget _label(String value) => Padding(
      padding: const EdgeInsets.fromLTRB(0, 18, 0, 9),
      child: Text(value,
          style: const TextStyle(
              color: ink, fontWeight: FontWeight.w800, fontSize: 13)));
  Widget _select(String value, Map<String, String> options,
          ValueChanged<String> change) =>
      DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          items: options.entries
              .map((e) => DropdownMenuItem<String>(
                  value: e.key,
                  child: Text(e.value, overflow: TextOverflow.ellipsis)))
              .toList(),
          onChanged: (v) {
            if (v != null) {
              setState(() {
                change(v);
              });
            }
          });
}

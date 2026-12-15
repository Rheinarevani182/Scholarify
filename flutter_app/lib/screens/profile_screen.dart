// Keep compatibility with Flutter SDKs used by the existing project.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/session.dart';
import '../core/theme.dart';
import 'login_screen.dart';
import 'upload_screen.dart';
import 'submissions_screen.dart';
import 'report_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  Future<void> navigate(BuildContext ctx, Widget target) async {
    await Navigator.push(ctx, MaterialPageRoute(builder: (_) => target));
    try {
      await session.refresh();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: session,
      builder: (context, _) => SafeArea(
          child: Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 730),
                  child: ListView(padding: const EdgeInsets.all(20), children: [
                    const SizedBox(height: 14),
                    const Text('Akun Saya',
                        style: TextStyle(
                            color: ink,
                            fontSize: 26,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(height: 5),
                    const Text('Kelola profil, favorit, dan publikasi.',
                        style: TextStyle(color: muted)),
                    const SizedBox(height: 22),
                    Container(
                        padding: const EdgeInsets.all(23),
                        decoration: BoxDecoration(
                            gradient: const LinearGradient(
                                colors: [navy, Color(0xFF315EC9)]),
                            borderRadius: BorderRadius.circular(22)),
                        child: Row(children: [
                          CircleAvatar(
                              radius: 28,
                              backgroundColor:
                                  Colors.white.withValues(alpha: .16),
                              child: const Icon(Icons.person_rounded,
                                  color: Colors.white, size: 29)),
                          const SizedBox(width: 16),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(
                                    session.loggedIn
                                        ? session.name
                                        : 'Pengunjung Scholarify',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w900)),
                                const SizedBox(height: 5),
                                Text(
                                    session.loggedIn
                                        ? (session.user?['email'] ?? '')
                                            .toString()
                                        : 'Jelajahi tanpa akun',
                                    style: const TextStyle(
                                        color: Color(0xFFDCE7FF), fontSize: 12))
                              ]))
                        ])),
                    const SizedBox(height: 22),
                    if (!session.loggedIn) ...[
                      _action(
                          context,
                          Icons.login_rounded,
                          'Masuk / Daftar',
                          'Gunakan fitur personal dan publikasi',
                          () => navigate(context, const LoginScreen())),
                    ] else ...[
                      _action(
                          context,
                          Icons.edit_note_rounded,
                          'Edit Profil',
                          'Ubah nama dan alamat email',
                          () => navigate(context, const EditProfileScreen())),
                      _action(
                          context,
                          Icons.lock_outline_rounded,
                          'Ubah Password',
                          'Perbarui keamanan akun',
                          () =>
                              navigate(context, const ChangePasswordScreen())),
                      _action(
                          context,
                          Icons.verified_outlined,
                          'Status Penyelenggara',
                          session.organizerApproved
                              ? 'Terverifikasi'
                              : session.organizerPending
                                  ? 'Sedang diperiksa'
                                  : 'Akun pengguna umum',
                          () => navigate(
                              context, const OrganizerIdentityScreen())),
                      if (session.organizerApproved) ...[
                        _action(
                            context,
                            Icons.campaign_outlined,
                            'Publikasikan Lomba',
                            'Unggah lomba ke Scholarify',
                            () => navigate(context, const UploadScreen())),
                        _action(
                            context,
                            Icons.school_outlined,
                            'Publikasikan Beasiswa',
                            'Bagikan kesempatan pendidikan',
                            () => navigate(context,
                                const UploadScreen(scholarship: true))),
                      ] else if (!session.organizerPending)
                        _action(
                            context,
                            Icons.business_center_outlined,
                            'Daftar Jadi Penyelenggara',
                            'Aktifkan akses publikasi',
                            () => navigate(
                                context, const ApplyOrganizerScreen())),
                      _action(
                          context,
                          Icons.history_rounded,
                          'Pengajuan Saya',
                          'Semua pengajuan lomba dan beasiswa serta status ACC',
                          () => navigate(context, const SubmissionsScreen())),
                      _action(
                          context,
                          Icons.shield_outlined,
                          'Laporan Saya',
                          'Pantau tindak lanjut laporan informasi',
                          () => navigate(context, const MyReportsScreen())),
                      _action(context, Icons.logout_rounded, 'Keluar',
                          'Kembali ke mode pengunjung', () async {
                        await session.signOut();
                      }),
                    ],
                    const SizedBox(height: 24),
                    const Text('Scholarify • Learn, compete, grow.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: muted, fontSize: 11)),
                  ])))));
  Widget _action(BuildContext context, IconData icon, String title, String sub,
          VoidCallback fn) =>
      Card(
          margin: const EdgeInsets.only(bottom: 11),
          child: InkWell(
              borderRadius: BorderRadius.circular(21),
              onTap: fn,
              child: Padding(
                  padding: const EdgeInsets.all(17),
                  child: Row(children: [
                    Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: const Color(0xFFEAF1FF),
                            borderRadius: BorderRadius.circular(13)),
                        child: Icon(icon, color: blue)),
                    const SizedBox(width: 15),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(title,
                              style: const TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14)),
                          const SizedBox(height: 4),
                          Text(sub,
                              style:
                                  const TextStyle(color: muted, fontSize: 11),
                              maxLines: 2)
                        ])),
                    const Icon(Icons.chevron_right_rounded, color: muted)
                  ]))));
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final form = GlobalKey<FormState>();
  late final TextEditingController name, email;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: session.user?['name']?.toString() ?? '');
    email =
        TextEditingController(text: session.user?['email']?.toString() ?? '');
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
    });
    try {
      await session.updateProfile(name.text.trim(), email.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Profil diperbarui.')));
        Navigator.pop(context);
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
      appBar: AppBar(title: const Text('Edit Profil')),
      body: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                  key: form,
                  child: ListView(padding: const EdgeInsets.all(20), children: [
                    const SizedBox(height: 13),
                    TextFormField(
                        controller: name,
                        validator: (v) => (v ?? '').trim().length < 2
                            ? 'Masukkan nama minimal 2 karakter'
                            : null,
                        decoration:
                            const InputDecoration(labelText: 'Nama lengkap')),
                    const SizedBox(height: 18),
                    TextFormField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => (v ?? '').contains('@')
                            ? null
                            : 'Email tidak valid',
                        decoration:
                            const InputDecoration(labelText: 'Alamat email')),
                    const SizedBox(height: 21),
                    ElevatedButton(
                        onPressed: busy ? null : save,
                        child:
                            Text(busy ? 'Menyimpan...' : 'Simpan Perubahan')),
                  ])))));
}

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final form = GlobalKey<FormState>();
  final current = TextEditingController(),
      next = TextEditingController(),
      confirm = TextEditingController();
  bool busy = false;
  @override
  void dispose() {
    current.dispose();
    next.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
    });
    try {
      await session.changePassword(current.text, next.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Password berhasil diubah.')));
        Navigator.pop(context);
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
      appBar: AppBar(title: const Text('Ubah Password')),
      body: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                  key: form,
                  child: ListView(padding: const EdgeInsets.all(20), children: [
                    TextFormField(
                        controller: current,
                        obscureText: true,
                        validator: (v) =>
                            (v ?? '').isEmpty ? 'Masukkan password lama' : null,
                        decoration:
                            const InputDecoration(labelText: 'Password lama')),
                    const SizedBox(height: 17),
                    TextFormField(
                        controller: next,
                        obscureText: true,
                        validator: (v) => (v ?? '').length < 10
                            ? 'Minimal 10 karakter'
                            : null,
                        decoration:
                            const InputDecoration(labelText: 'Password baru')),
                    const SizedBox(height: 17),
                    TextFormField(
                        controller: confirm,
                        obscureText: true,
                        validator: (v) =>
                            v != next.text ? 'Konfirmasi tidak cocok' : null,
                        decoration: const InputDecoration(
                            labelText: 'Ulangi password baru')),
                    const SizedBox(height: 21),
                    ElevatedButton(
                        onPressed: busy ? null : save,
                        child: Text(busy ? 'Menyimpan...' : 'Ubah Password')),
                  ])))));
}

class ApplyOrganizerScreen extends StatefulWidget {
  const ApplyOrganizerScreen({super.key});
  @override
  State<ApplyOrganizerScreen> createState() => _ApplyOrganizerScreenState();
}

class _ApplyOrganizerScreenState extends State<ApplyOrganizerScreen> {
  final form = GlobalKey<FormState>();
  final org = TextEditingController(),
      phone = TextEditingController(),
      website = TextEditingController(),
      description = TextEditingController();
  bool busy = false;
  @override
  void initState() {
    super.initState();
    final p = session.user?['organizer_profile'];
    if (p != null) {
      org.text = (p['organization_name'] ?? '').toString();
      phone.text = (p['contact_phone'] ?? '').toString();
      website.text = (p['website'] ?? '').toString();
      description.text = (p['description'] ?? '').toString();
    }
  }

  @override
  void dispose() {
    org.dispose();
    phone.dispose();
    website.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
    });
    try {
      await Api.post('/organizer/apply', {
        'organization_name': org.text.trim(),
        'contact_phone': phone.text.trim(),
        'website': website.text.trim().isEmpty ? null : website.text.trim(),
        'description': description.text.trim()
      });
      await session.refresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Profil penyelenggara menunggu verifikasi.')));
        Navigator.pop(context);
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
      appBar: AppBar(title: const Text('Jadi Penyelenggara')),
      body: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: Form(
                  key: form,
                  child: ListView(padding: const EdgeInsets.all(20), children: [
                    const Text('Verifikasi penyelenggara',
                        style: TextStyle(
                            fontSize: 24,
                            color: ink,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(height: 9),
                    const Text(
                        'Isi data organisasi agar admin dapat memeriksa identitas dan kontak penyelenggara.',
                        style: TextStyle(color: muted)),
                    const SizedBox(height: 23),
                    TextFormField(
                        controller: org,
                        validator: (v) => (v ?? '').trim().length < 3
                            ? 'Minimal 3 karakter'
                            : null,
                        decoration: const InputDecoration(
                            labelText: 'Nama organisasi / komunitas')),
                    const SizedBox(height: 15),
                    TextFormField(
                        controller: phone,
                        keyboardType: TextInputType.phone,
                        validator: (v) => (v ?? '').trim().length < 8
                            ? 'Nomor kontak tidak valid'
                            : null,
                        decoration: const InputDecoration(
                            labelText: 'Nomor telepon / WhatsApp')),
                    const SizedBox(height: 15),
                    TextFormField(
                        controller: website,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                            labelText: 'Website organisasi (opsional)')),
                    const SizedBox(height: 15),
                    TextFormField(
                        controller: description,
                        maxLines: 4,
                        decoration: const InputDecoration(
                            labelText: 'Deskripsi / identitas organisasi')),
                    const SizedBox(height: 20),
                    ElevatedButton(
                        onPressed: busy ? null : submit,
                        child:
                            Text(busy ? 'Mengirim...' : 'Ajukan Verifikasi')),
                  ])))));
}

class OrganizerIdentityScreen extends StatefulWidget {
  const OrganizerIdentityScreen({super.key});
  @override
  State<OrganizerIdentityScreen> createState() =>
      _OrganizerIdentityScreenState();
}

class _OrganizerIdentityScreenState extends State<OrganizerIdentityScreen> {
  late Future<void> loader;
  @override
  void initState() {
    super.initState();
    loader = session.refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Profil Penyelenggara'), actions: [
        IconButton(
            onPressed: () => setState(() {
                  loader = session.refresh();
                }),
            icon: const Icon(Icons.refresh))
      ]),
      body: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 660),
              child: FutureBuilder<void>(
                  future: loader,
                  builder: (context, s) {
                    if (s.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (s.hasError) return Center(child: Text('${s.error}'));
                    final p = session.user?['organizer_profile']
                        as Map<String, dynamic>?;
                    if (p == null) {
                      return Center(
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                        const Text(
                            'Kamu belum mendaftar sebagai penyelenggara.'),
                        const SizedBox(height: 18),
                        FilledButton(
                            onPressed: () async {
                              await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const ApplyOrganizerScreen()));
                              if (mounted) {
                                setState(() {
                                  loader = session.refresh();
                                });
                              }
                            },
                            child: const Text('Daftar Penyelenggara'))
                      ]));
                    }
                    final approved = p['status'] == 'approved';
                    final rejected = p['status'] == 'rejected';
                    return ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          Container(
                              padding: const EdgeInsets.all(25),
                              decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                      colors: [navy, Color(0xFF315EC9)]),
                                  borderRadius: BorderRadius.circular(22)),
                              child: Column(children: [
                                Icon(
                                    approved
                                        ? Icons.verified_rounded
                                        : Icons.business_rounded,
                                    color: Colors.white,
                                    size: 52),
                                const SizedBox(height: 14),
                                Text(p['organization_name'].toString(),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 23,
                                        fontWeight: FontWeight.w900)),
                                const SizedBox(height: 10),
                                Text(
                                    approved
                                        ? 'Penyelenggara terverifikasi'
                                        : rejected
                                            ? 'Perlu perbaikan identitas'
                                            : 'Menunggu verifikasi admin',
                                    style: const TextStyle(
                                        color: Color(0xFFDCE7FF),
                                        fontWeight: FontWeight.w700))
                              ])),
                          const SizedBox(height: 20),
                          Card(
                              child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _field(
                                            'Penanggung jawab', session.name),
                                        _field('Email', session.user?['email']),
                                        _field('Telepon / WhatsApp',
                                            p['contact_phone']),
                                        _field('Website', p['website']),
                                        _field('Tentang organisasi',
                                            p['description']),
                                        if (p['review_note'] != null)
                                          _field('Catatan verifikasi',
                                              p['review_note']),
                                      ]))),
                          if (rejected) ...[
                            const SizedBox(height: 18),
                            FilledButton(
                                onPressed: () async {
                                  await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              const ApplyOrganizerScreen()));
                                  if (mounted) {
                                    setState(() {
                                      loader = session.refresh();
                                    });
                                  }
                                },
                                child: const Text('Perbaiki identitas'))
                          ],
                        ]);
                  }))));
  Widget _field(String label, dynamic value) => Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: muted, fontSize: 11)),
        const SizedBox(height: 5),
        Text(value == null || value.toString().isEmpty ? '—' : value.toString(),
            style: const TextStyle(
                color: ink,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                height: 1.5))
      ]));
}

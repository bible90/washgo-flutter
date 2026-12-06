import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/transaksi_model.dart';
import 'pelanggan_dashboard.dart';
import 'admin_dashboard.dart';

const Color _primary = Color(0xFF00ACC1);
const Color _primaryDark = Color(0xFF00838F);
const Color _bg = Color(0xFFF5F8FC);
const Color _textDark = Color(0xFF172B4D);
const Color _textMuted = Color(0xFF7B8798);

// Kode rahasia untuk mendaftar sebagai Admin
const String _secretAdminCode = 'WASHGO-ADMIN';

ThemeData _withFont(ThemeData base) {
  return base.copyWith(
    textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme),
    primaryTextTheme:
        GoogleFonts.plusJakartaSansTextTheme(base.primaryTextTheme),
  );
}

// Master data transaksi sementara sebelum dihubungkan ke Firestore.
final List<TransaksiLaundry> _masterTransaksiList = [
  TransaksiLaundry(
    id: 'WG-101',
    namaPelanggan: 'Eka Afrilia',
    beratKg: 3.5,
    paket: 'Cuci Setrika',
    totalHarga: 26000,
    status: 'Dicuci',
    statusPembayaran: 'Lunas',
    metodePengambilan: 'Diantar Kurir',
    alamat: 'Jl. Margonda Raya No. 45, Depok',
    catatan: 'Pisahkan pakaian berbahan halus',
  ),
  TransaksiLaundry(
    id: 'WG-102',
    namaPelanggan: 'Ahmad Syahroni',
    beratKg: 2.0,
    paket: 'Express',
    totalHarga: 20000,
    status: 'Siap Diantar / Diambil',
    statusPembayaran: 'Belum Bayar',
    metodePengambilan: 'Ambil Sendiri',
    alamat: null,
    catatan: 'Tolong disetrika rapi',
  ),
];

class _Bubble {
  final double x;
  final double y;
  final double size;
  final double phase;
  const _Bubble(this.x, this.y, this.size, this.phase);
}

const List<_Bubble> _bubbles = [
  _Bubble(0.08, 0.16, 30, 0.00),
  _Bubble(0.84, 0.10, 20, 0.30),
  _Bubble(0.90, 0.42, 46, 0.60),
  _Bubble(0.05, 0.50, 16, 0.80),
  _Bubble(0.72, 0.28, 11, 0.50),
  _Bubble(0.22, 0.70, 22, 0.20),
];

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _noHpController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _kodeAdminController = TextEditingController();

  final FocusNode _passwordFocus = FocusNode();
  late final AnimationController _ambient;

  String? _errorMessage;
  String? _successMessage;
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _agreeTerms = false;
  bool _loading = false;
  bool _isRegisterMode = false;

  @override
  void initState() {
    super.initState();
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
  }

  @override
  void dispose() {
    _ambient.dispose();
    _namaController.dispose();
    _usernameController.dispose();
    _noHpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _kodeAdminController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  // Konversi username menjadi format email untuk Firebase Authentication
  String _toAuthEmail(String input) {
    final clean = input.trim().toLowerCase().replaceAll(' ', '');
    return clean.contains('@') ? clean : '$clean@washgo.com';
  }

  Future<void> _submit() async {
    if (_isRegisterMode) {
      await _register();
    } else {
      await _login();
    }
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();

    final nama = _namaController.text.trim();
    final username = _usernameController.text.trim();
    final noHp = _noHpController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    final kodeAdmin = _kodeAdminController.text.trim();

    if (nama.isEmpty ||
        username.isEmpty ||
        noHp.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      setState(() {
        _errorMessage = 'Lengkapi seluruh data pendaftaran terlebih dahulu.';
        _successMessage = null;
      });
      return;
    }

    if (username.contains(' ')) {
      setState(() {
        _errorMessage = 'Username tidak boleh mengandung spasi.';
        _successMessage = null;
      });
      return;
    }

    if (password.length < 6) {
      setState(() {
        _errorMessage = 'Password minimal 6 karakter.';
        _successMessage = null;
      });
      return;
    }

    if (password != confirmPassword) {
      setState(() {
        _errorMessage = 'Password dan konfirmasi password tidak cocok.';
        _successMessage = null;
      });
      return;
    }

    if (!_agreeTerms) {
      setState(() {
        _errorMessage =
            'Centang persetujuan Syarat & Ketentuan dan Kebijakan Privasi WashGo.';
        _successMessage = null;
      });
      return;
    }

    if (kodeAdmin.isNotEmpty && kodeAdmin != _secretAdminCode) {
      setState(() {
        _errorMessage =
            'Kode admin tidak valid. Kosongkan jika mendaftar sebagai pelanggan.';
        _successMessage = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      final authEmail = _toAuthEmail(username);

      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: authEmail,
        password: password,
      );

      final uid = credential.user!.uid;
      final String roleOtomatis =
          (kodeAdmin == _secretAdminCode) ? 'admin' : 'pelanggan';

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'nama': nama,
        'username': username.toLowerCase(),
        'noHp': noHp,
        'email': authEmail,
        'role': roleOtomatis,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await FirebaseAuth.instance.signOut();

      if (!mounted) return;
      setState(() {
        _loading = false;
        _isRegisterMode = false;
        _namaController.clear();
        _noHpController.clear();
        _passwordController.clear();
        _confirmPasswordController.clear();
        _kodeAdminController.clear();
        _agreeTerms = false;
        _successMessage = roleOtomatis == 'admin'
            ? 'Akun Admin berhasil dibuat! Silakan masuk.'
            : 'Akun berhasil dibuat! Silakan masuk dengan username-mu.';
      });
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String pesan = 'Gagal mendaftar. Coba lagi.';
      if (e.code == 'email-already-in-use') {
        pesan = 'Username ini sudah digunakan. Pilih username lain.';
      } else if (e.code == 'invalid-email') {
        pesan = 'Format username tidak valid (gunakan huruf/angka saja).';
      } else if (e.code == 'weak-password') {
        pesan = 'Password terlalu lemah (minimal 6 karakter).';
      }
      setState(() {
        _loading = false;
        _errorMessage = pesan;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = 'Terjadi kesalahan: $e';
      });
    }
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();

    final usernameInput = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (usernameInput.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Isi username dan password terlebih dahulu.';
        _successMessage = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      final authEmail = _toAuthEmail(usernameInput);

      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: authEmail,
        password: password,
      );

      final uid = credential.user!.uid;
      final userDoc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();

      final data = userDoc.data();
      final namaUser = data?['nama'] ?? 'Pelanggan WashGo';
      final role = data?['role'] ?? 'pelanggan';

      if (!mounted) return;
      setState(() => _loading = false);

      final Widget tujuan = (role == 'admin')
          ? AdminDashboard(
              transaksiList: _masterTransaksiList,
              onDataChanged: () => setState(() {}),
            )
          : PelangganDashboard(
              userName: namaUser,
              transaksiList: _masterTransaksiList,
              onDataChanged: () => setState(() {}),
            );

      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => tujuan),
      );

      if (mounted) {
        _passwordController.clear();
        setState(() {
          _errorMessage = null;
          _successMessage = null;
        });
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String pesan = 'Username atau password salah.';
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        pesan = 'Akun tidak ditemukan atau password salah.';
      } else if (e.code == 'invalid-email') {
        pesan = 'Format username tidak valid.';
      }
      setState(() {
        _loading = false;
        _errorMessage = pesan;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = 'Terjadi kesalahan: $e';
      });
    }
  }

  InputDecoration _decoration(
    String hint,
    IconData icon, {
    Widget? suffix,
  }) {
    OutlineInputBorder border(Color color, [double width = 1.4]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: _textMuted,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      prefixIcon: Icon(icon, color: _primary, size: 22),
      suffixIcon: suffix,
      filled: true,
      fillColor: _bg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: border(Colors.transparent),
      enabledBorder: border(Colors.transparent),
      focusedBorder: border(_primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _withFont(Theme.of(context)),
      child: Builder(builder: _buildPage),
    );
  }

  Widget _buildPage(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final top = MediaQuery.of(context).padding.top;
    final canPop = Navigator.of(context).canPop();

    final heroH = (_isRegisterMode ? 220.0 : 322.0) + top;
    final sheetMin = math.max(0.0, size.height - heroH);

    return Scaffold(
      backgroundColor: _primaryDark,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_primary, _primaryDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: heroH,
                width: double.infinity,
                child: AnimatedBuilder(
                  animation: _ambient,
                  builder: (context, _) {
                    final t = _ambient.value;
                    return Stack(
                      children: [
                        Positioned(
                          left: -90,
                          top: 90 + top,
                          child: Container(
                            width: 240,
                            height: 240,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.06),
                            ),
                          ),
                        ),
                        for (final b in _bubbles)
                          Positioned(
                            left: b.x * size.width,
                            top: b.y * heroH +
                                math.sin((t + b.phase) * 2 * math.pi) * 9,
                            child: Container(
                              width: b.size,
                              height: b.size,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.10),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.32),
                                  width: 1.2,
                                ),
                              ),
                            ),
                          ),
                        if (canPop)
                          Positioned(
                            left: 14,
                            top: top + 10,
                            child: Material(
                              color: Colors.white.withOpacity(0.18),
                              shape: const CircleBorder(),
                              child: IconButton(
                                tooltip: 'Kembali',
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  color: Colors.white,
                                ),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ),
                          ),
                        Align(
                          alignment: Alignment.center,
                          child: Padding(
                            padding: EdgeInsets.only(top: top + 10, bottom: 16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!_isRegisterMode) ...[
                                  _washer(t),
                                  const SizedBox(height: 18),
                                ],
                                const Text(
                                  'WashGo',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.6,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Smart Laundry & Delivery Service',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.85),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) => Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, (1 - value) * 90),
                    child: child,
                  ),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 480,
                      minHeight: sheetMin,
                    ),
                    child: _buildSheet(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _washer(double t) {
    final bob = math.sin(t * 2 * math.pi) * 3.5;

    Widget dot(double s, double o) => Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(o),
          ),
        );

    return Container(
      width: 132,
      height: 146,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.14),
            blurRadius: 32,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                dot(8, 0.95),
                const SizedBox(width: 6),
                dot(8, 0.5),
                const Spacer(),
                Container(
                  width: 28,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Container(
            width: 88,
            height: 88,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(
                color: _primaryDark.withOpacity(0.22),
                width: 3,
              ),
            ),
            child: ClipOval(
              child: Stack(
                children: [
                  Container(color: const Color(0xFFE0F7FA)),
                  Positioned(
                    left: -12,
                    right: -12,
                    bottom: -14 + bob,
                    height: 54,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [_primary, _primaryDark],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(30),
                        ),
                      ),
                    ),
                  ),
                  Positioned(left: 16, bottom: 26 - bob, child: dot(7, 0.85)),
                  Positioned(right: 18, bottom: 34 + bob, child: dot(5, 0.7)),
                  Positioned(left: 38, bottom: 14 + bob, child: dot(4, 0.6)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _buildSheet() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(26, 30, 26, 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isRegisterMode ? 'Buat akun baru' : 'Selamat datang kembali',
            style: const TextStyle(
              color: _textDark,
              fontSize: 25,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _isRegisterMode
                ? 'Daftar untuk mulai memesan laundry dengan mudah.'
                : 'Masuk untuk melanjutkan ke akunmu.',
            style: const TextStyle(color: _textMuted, fontSize: 13.5),
          ),
          const SizedBox(height: 22),

          if (_successMessage != null) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    color: Color(0xFF16A34A),
                    size: 18,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      _successMessage!,
                      style: const TextStyle(
                        color: Color(0xFF15803D),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // 1. Nama lengkap (khusus Daftar)
          if (_isRegisterMode) ...[
            TextField(
              controller: _namaController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              style: GoogleFonts.plusJakartaSans(
                color: _textDark,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
              decoration: _decoration(
                'Nama lengkap',
                Icons.person_outline_rounded,
              ),
            ),
            const SizedBox(height: 14),
          ],

          // 2. Username
          TextField(
            controller: _usernameController,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            onSubmitted: (_) => _passwordFocus.requestFocus(),
            style: GoogleFonts.plusJakartaSans(
              color: _textDark,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
            ),
            decoration: _decoration(
              'Username',
              Icons.alternate_email_rounded,
            ),
          ),
          const SizedBox(height: 14),

          // 3. Nomor HP (khusus Daftar)
          if (_isRegisterMode) ...[
            TextField(
              controller: _noHpController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              style: GoogleFonts.plusJakartaSans(
                color: _textDark,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
              decoration: _decoration(
                'Nomor HP (contoh: 0812xxxxxxx)',
                Icons.phone_outlined,
              ),
            ),
            const SizedBox(height: 14),
          ],

          // 4. Password
          TextField(
            controller: _passwordController,
            focusNode: _passwordFocus,
            obscureText: _obscure,
            textInputAction:
                _isRegisterMode ? TextInputAction.next : TextInputAction.done,
            onSubmitted: (_) {
              if (!_isRegisterMode) _submit();
            },
            style: GoogleFonts.plusJakartaSans(
              color: _textDark,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
            ),
            decoration: _decoration(
              'Password',
              Icons.lock_outline_rounded,
              suffix: IconButton(
                tooltip: _obscure ? 'Tampilkan password' : 'Sembunyikan password',
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: _textMuted,
                  size: 21,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),

          // 5. Konfirmasi password, Kode Admin, dan Checkbox Syarat & Ketentuan (khusus Daftar)
          if (_isRegisterMode) ...[
            const SizedBox(height: 14),
            TextField(
              controller: _confirmPasswordController,
              obscureText: _obscureConfirm,
              textInputAction: TextInputAction.next,
              style: GoogleFonts.plusJakartaSans(
                color: _textDark,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
              decoration: _decoration(
                'Konfirmasi password',
                Icons.lock_outline_rounded,
                suffix: IconButton(
                  tooltip: _obscureConfirm
                      ? 'Tampilkan password'
                      : 'Sembunyikan password',
                  icon: Icon(
                    _obscureConfirm
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: _textMuted,
                    size: 21,
                  ),
                  onPressed: () =>
                      setState(() => _obscureConfirm = !_obscureConfirm),
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _kodeAdminController,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.characters,
              onSubmitted: (_) => _submit(),
              style: GoogleFonts.plusJakartaSans(
                color: _textDark,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
              decoration: _decoration(
                'Kode Admin (Opsional)',
                Icons.admin_panel_settings_outlined,
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() => _agreeTerms = !_agreeTerms),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _agreeTerms,
                      activeColor: _primaryDark,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      onChanged: (val) =>
                          setState(() => _agreeTerms = val ?? false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: GoogleFonts.plusJakartaSans(
                          color: _textMuted,
                          fontSize: 12.5,
                          height: 1.45,
                        ),
                        children: const [
                          TextSpan(text: 'Saya menyetujui '),
                          TextSpan(
                            text: 'Syarat & Ketentuan',
                            style: TextStyle(
                              color: _primaryDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(text: ' dan '),
                          TextSpan(
                            text: 'Kebijakan Privasi',
                            style: TextStyle(
                              color: _primaryDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(text: ' WashGo.'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: _errorMessage == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 1),
                            child: Icon(
                              Icons.error_outline_rounded,
                              color: Color(0xFFE05252),
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(
                                color: Color(0xFFB42323),
                                fontSize: 12,
                                height: 1.45,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 22),
          Opacity(
            opacity: _loading ? 0.7 : 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_primary, _primaryDark],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: _primary.withOpacity(0.38),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.transparent,
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isRegisterMode ? 'Daftar' : 'Masuk',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _isRegisterMode ? 'Sudah punya akun?' : 'Belum punya akun?',
                style: const TextStyle(color: _textMuted, fontSize: 13),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _isRegisterMode = !_isRegisterMode;
                    _errorMessage = null;
                    _successMessage = null;
                  });
                },
                child: Text(
                  _isRegisterMode ? 'Masuk' : 'Daftar',
                  style: const TextStyle(
                    color: _primaryDark,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (!_isRegisterMode) ...[
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Dengan masuk, kamu dapat memesan dan memantau laundry '
                'langsung dari aplikasi.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _textMuted,
                  fontSize: 11.5,
                  height: 1.55,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
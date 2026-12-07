import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/transaksi_model.dart';

// Palet warna admin: biru sedikit gelap (versi pelanggan memakai tosca).
// Cukup ubah dua warna utama ini untuk mengganti seluruh tema halaman.
const Color _primary = Color(0xFF1E5FD3);
const Color _primaryDark = Color(0xFF173C8F);
const Color _background = Color(0xFFF4F7FC);
const Color _textDark = Color(0xFF172B4D);
const Color _textMuted = Color(0xFF7B8798);
const Color _line = Color(0xFFE6ECF5);

// Font utama aplikasi: Plus Jakarta Sans (butuh paket google_fonts).
ThemeData _withFont(ThemeData base) {
  return base.copyWith(
    textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme),
    primaryTextTheme:
        GoogleFonts.plusJakartaSansTextTheme(base.primaryTextTheme),
  );
}

/// Membungkus bagian UI (halaman, bottom sheet, dialog) agar memakai font
/// utama. Material transparan dibutuhkan supaya DefaultTextStyle ikut berganti.
class _FontScope extends StatelessWidget {
  final Widget child;
  const _FontScope({required this.child});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _withFont(Theme.of(context)),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

// Pembungkus builder agar bottom sheet/dialog ikut memakai font utama.
Widget Function(BuildContext) _scoped(Widget Function(BuildContext) builder) {
  return (context) => _FontScope(child: Builder(builder: builder));
}

// ============================================================
// KOMPONEN BERSAMA (disamakan dengan tampilan pelanggan)
// ============================================================

// Data satu gelembung dekoratif: posisi relatif (0..1), ukuran, dan fase animasi.
class _Bubble {
  final double x;
  final double y;
  final double size;
  final double phase;
  const _Bubble(this.x, this.y, this.size, this.phase);
}

// Daftar gelembung yang melayang di header.
const List<_Bubble> _bubbles = [
  _Bubble(0.88, 0.14, 34, 0.00),
  _Bubble(0.72, 0.32, 12, 0.30),
  _Bubble(0.94, 0.52, 46, 0.60),
  _Bubble(0.58, 0.10, 10, 0.80),
  _Bubble(0.80, 0.72, 20, 0.20),
];

/// Latar gradient + gelembung melayang + sheet putih melengkung.
class _GradientShell extends StatefulWidget {
  final double heroBase; // tinggi header di luar status bar
  final Widget hero; // isi header (di atas gradient)
  final Widget child; // isi sheet putih
  final double bottomPadding;
  final double sheetHPad;

  const _GradientShell({
    super.key,
    required this.heroBase,
    required this.hero,
    required this.child,
    this.bottomPadding = 32,
    this.sheetHPad = 22,
  });

  @override
  State<_GradientShell> createState() => _GradientShellState();
}

class _GradientShellState extends State<_GradientShell>
    with SingleTickerProviderStateMixin {
  // Animasi berulang (7 detik) yang menggerakkan gelembung naik-turun.
  late final AnimationController _ambient;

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final top = MediaQuery.of(context).padding.top;
    final heroH = widget.heroBase + top;
    // Tinggi minimal sheet putih agar selalu memenuhi sisa layar.
    final sheetMin = math.max(0.0, size.height - heroH);

    return Container(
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
                child: Padding(
                  padding: EdgeInsets.fromLTRB(22, top + 10, 22, 0),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: widget.hero,
                    ),
                  ),
                ),
                builder: (context, child) {
                  final t = _ambient.value;
                  return Stack(
                    children: [
                      Positioned(
                        right: -90,
                        top: -70,
                        child: Container(
                          width: 250,
                          height: 250,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.07),
                          ),
                        ),
                      ),
                      Positioned(
                        left: -80,
                        bottom: -60,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.05),
                          ),
                        ),
                      ),
                      for (final b in _bubbles)
                        Positioned(
                          left: b.x * size.width,
                          top: b.y * heroH +
                              math.sin((t + b.phase) * 2 * math.pi) * 8,
                          child: Container(
                            width: b.size,
                            height: b.size,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.10),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.30),
                                width: 1.2,
                              ),
                            ),
                          ),
                        ),
                      child!,
                    ],
                  );
                },
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 560,
                  minHeight: sheetMin,
                ),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    widget.sheetHPad,
                    28,
                    widget.sheetHPad,
                    widget.bottomPadding,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(36)),
                  ),
                  child: widget.child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Tombol bulat transparan (efek kaca) untuk di atas header gradient.
Widget _glassButton({
  required IconData icon,
  required String tooltip,
  required VoidCallback onPressed,
}) {
  return Material(
    color: Colors.white.withOpacity(0.18),
    shape: CircleBorder(
      side: BorderSide(color: Colors.white.withOpacity(0.28)),
    ),
    child: IconButton(
      tooltip: tooltip,
      icon: Icon(icon, color: Colors.white, size: 22),
      onPressed: onPressed,
    ),
  );
}

// Bayangan lembut berwarna biru untuk kartu.
List<BoxShadow> _softShadow([double opacity = 0.07]) => [
      BoxShadow(
        color: _primaryDark.withOpacity(opacity),
        blurRadius: 24,
        offset: const Offset(0, 10),
      ),
    ];

// Garis kecil di atas bottom sheet sebagai penanda bisa digeser.
Widget _sheetHandle() {
  return Center(
    child: Container(
      width: 42,
      height: 5,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(10),
      ),
    ),
  );
}

// Dekorasi umum bottom sheet: putih dengan sudut atas membulat.
const BoxDecoration _bottomSheetDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
);

// Periode filter pembukuan transaksi.
enum _PeriodeRekap { harian, mingguan, bulanan, semua }

// ============================================================
// DASHBOARD ADMIN
// ============================================================

// Halaman utama admin: Kelola Antrean, Pembukuan, dan Profil Admin,
// dengan drawer dan navbar bawah.
class AdminDashboard extends StatefulWidget {
  final List<TransaksiLaundry> transaksiList;
  final VoidCallback onDataChanged;

  const AdminDashboard({
    super.key,
    required this.transaksiList,
    required this.onDataChanged,
  });

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  // Tab aktif: 0 = kelola antrean, 1 = rekap pembukuan, 2 = profil admin.
  int _currentIndex = 0;

  // Key untuk membuka drawer dari tombol menu di brand bar.
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  // Filter status aktif dan kata kunci pencarian.
  String _filter = 'Semua';
  String _query = '';
  final _searchController = TextEditingController();

  // State filter periode pembukuan.
  _PeriodeRekap _periode = _PeriodeRekap.harian;
  DateTime _selectedDate = DateTime.now();

  static const List<String> _namaBulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  // Daftar opsi status (urutan = tahapan proses)
  final List<String> _statusOptions = [
    'Diterima',
    'Dicuci',
    'Disetrika',
    'Siap Diantar / Diambil',
    'Selesai',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // HELPER
  // ============================================================

  // Format angka ke rupiah dengan pemisah titik, contoh 15000 -> Rp 15.000.
  String _formatRupiah(num value) {
    final text = value.round().toString();
    final result = text.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
    return 'Rp $result';
  }

  String _formatTanggal(DateTime dt) {
    final jam = dt.hour.toString().padLeft(2, '0');
    final menit = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${_namaBulan[dt.month - 1]} ${dt.year} • $jam:$menit';
  }

  String _formatTanggalSingkat(DateTime dt) {
    return '${dt.day} ${_namaBulan[dt.month - 1]} ${dt.year}';
  }

  // Awal minggu (Senin) dari tanggal terpilih.
  DateTime _startOfWeek(DateTime dt) {
    final dateOnly = DateTime(dt.year, dt.month, dt.day);
    return dateOnly.subtract(Duration(days: dateOnly.weekday - 1));
  }

  // Transaksi terfilter sesuai periode pembukuan (Harian / Mingguan / Bulanan / Semua).
  List<TransaksiLaundry> get _transaksiRekap {
    return widget.transaksiList.where((item) {
      final t = item.tanggal;
      switch (_periode) {
        case _PeriodeRekap.harian:
          return t.year == _selectedDate.year &&
              t.month == _selectedDate.month &&
              t.day == _selectedDate.day;
        case _PeriodeRekap.mingguan:
          final start = _startOfWeek(_selectedDate);
          final end = start.add(const Duration(days: 7));
          return !t.isBefore(start) && t.isBefore(end);
        case _PeriodeRekap.bulanan:
          return t.year == _selectedDate.year && t.month == _selectedDate.month;
        case _PeriodeRekap.semua:
          return true;
      }
    }).toList()
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));
  }

  String get _labelPeriodeAktif {
    switch (_periode) {
      case _PeriodeRekap.harian:
        final now = DateTime.now();
        final isToday = now.year == _selectedDate.year &&
            now.month == _selectedDate.month &&
            now.day == _selectedDate.day;
        return isToday
            ? 'Hari Ini (${_formatTanggalSingkat(_selectedDate)})'
            : _formatTanggalSingkat(_selectedDate);
      case _PeriodeRekap.mingguan:
        final start = _startOfWeek(_selectedDate);
        final end = start.add(const Duration(days: 6));
        return '${start.day} ${_namaBulan[start.month - 1]} - ${end.day} ${_namaBulan[end.month - 1]} ${end.year}';
      case _PeriodeRekap.bulanan:
        return 'Bulan ${_namaBulan[_selectedDate.month - 1]} ${_selectedDate.year}';
      case _PeriodeRekap.semua:
        return 'Semua Riwayat Transaksi';
    }
  }

  void _geserPeriode(int step) {
    setState(() {
      switch (_periode) {
        case _PeriodeRekap.harian:
          _selectedDate = _selectedDate.add(Duration(days: step));
          break;
        case _PeriodeRekap.mingguan:
          _selectedDate = _selectedDate.add(Duration(days: 7 * step));
          break;
        case _PeriodeRekap.bulanan:
          _selectedDate = DateTime(
            _selectedDate.year,
            _selectedDate.month + step,
            1,
          );
          break;
        case _PeriodeRekap.semua:
          break;
      }
    });
  }

  Future<void> _pilihTanggalManual() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  // Urutan tahap dari teks status (0-4). Status tak dikenal dianggap tahap 0.
  int _statusIndex(String status) {
    final i = _statusOptions.indexOf(status);
    return i < 0 ? 0 : i;
  }

  // Warna tiap tahap status.
  Color _getStatusColor(String status) {
    switch (_statusIndex(status)) {
      case 0:
        return const Color(0xFFF59E0B);
      case 1:
        return const Color(0xFF3B82F6);
      case 2:
        return const Color(0xFF8B5CF6);
      case 3:
        return const Color(0xFF0D9488);
      case 4:
        return const Color(0xFF16A34A);
      default:
        return _textMuted;
    }
  }

  // Ikon tiap tahap status.
  IconData _getStatusIcon(String status) {
    switch (_statusIndex(status)) {
      case 0:
        return Icons.receipt_long_rounded;
      case 1:
        return Icons.local_laundry_service_rounded;
      case 2:
        return Icons.iron_rounded;
      case 3:
        return Icons.local_shipping_rounded;
      case 4:
        return Icons.check_circle_rounded;
      default:
        return Icons.info_outline_rounded;
    }
  }

  // Jumlah seluruh nilai pesanan yang masuk.
  num get _totalPendapatan =>
      widget.transaksiList.fold<num>(0, (sum, o) => sum + o.totalHarga);

  // Jumlah pesanan pada satu tahap tertentu.
  int _countByIndex(int idx) => widget.transaksiList
      .where((o) => _statusIndex(o.status) == idx)
      .length;

  // Daftar pesanan setelah disaring status dan pencarian (nama / nomor pesanan).
  List<TransaksiLaundry> get _filtered {
    final q = _query.trim().toLowerCase();
    return widget.transaksiList.where((o) {
      final cocokStatus = _filter == 'Semua' ||
          _statusOptions[_statusIndex(o.status)] == _filter;
      final cocokCari = q.isEmpty ||
          o.id.toLowerCase().contains(q) ||
          o.namaPelanggan.toLowerCase().contains(q);
      return cocokStatus && cocokCari;
    }).toList();
  }

  // Snackbar melayang; bisa diberi tombol aksi (dipakai untuk "Batalkan").
  void _snack(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            text,
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          action: action,
        ),
      );
  }

  static final TextStyle _fieldTextStyle = GoogleFonts.plusJakartaSans(
    color: _textDark,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  // ============================================================
  // AKSI
  // ============================================================

  void _updateStatus(TransaksiLaundry item, String statusBaru) {
    setState(() {
      item.status = statusBaru;
    });
    widget.onDataChanged();
    _snack('${item.id} diubah menjadi "$statusBaru".');
  }

  void _tandaiLunas(TransaksiLaundry item) {
    setState(() {
      item.statusPembayaran = 'Lunas';
    });
    widget.onDataChanged();
    _snack('Pembayaran ${item.id} ditandai Lunas.');
  }

  Future<void> _konfirmasiHapus(TransaksiLaundry item) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _FontScope(
        child: AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          title: const Text(
            'Hapus pesanan?',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: Text(
            'Pesanan ${item.id} atas nama ${item.namaPelanggan} '
            'akan dihapus dari antrean.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Hapus',
                style: TextStyle(color: Color(0xFFE05252)),
              ),
            ),
          ],
        ),
      ),
    );

    if (yes != true || !mounted) return;

    final index = widget.transaksiList.indexOf(item);
    if (index < 0) return;

    setState(() {
      widget.transaksiList.removeAt(index);
    });
    widget.onDataChanged();

    _snack(
      'Pesanan ${item.id} dihapus.',
      action: SnackBarAction(
        label: 'Batalkan',
        onPressed: () {
          final pos = index > widget.transaksiList.length
              ? widget.transaksiList.length
              : index;
          setState(() {
            widget.transaksiList.insert(pos, item);
          });
          widget.onDataChanged();
        },
      ),
    );
  }

  Future<void> _konfirmasiLogout() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _FontScope(
        child: AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          title: const Text(
            'Keluar dari akun admin?',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content:
              const Text('Kamu perlu masuk lagi untuk mengelola antrean.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Keluar',
                style: TextStyle(color: Color(0xFFE05252)),
              ),
            ),
          ],
        ),
      ),
    );

    if (yes == true && mounted) {
      Navigator.pop(context);
    }
  }

  void _showStatusSheet(TransaksiLaundry item) {
    final current = _statusIndex(item.status);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: _scoped((sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.9,
          ),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
          decoration: _bottomSheetDecoration,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sheetHandle(),
                const SizedBox(height: 22),
                const Text(
                  'Ubah Status Pesanan',
                  style: TextStyle(
                    color: _textDark,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${item.id} • ${item.namaPelanggan}',
                  style: const TextStyle(color: _textMuted, fontSize: 13.5),
                ),
                const SizedBox(height: 18),
                ...List.generate(_statusOptions.length, (i) {
                  final st = _statusOptions[i];
                  final color = _getStatusColor(st);
                  final selected = i == current;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: selected ? color.withOpacity(0.10) : _background,
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          Navigator.pop(sheetContext);
                          if (!selected) _updateStatus(item, st);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Icon(
                                  _getStatusIcon(st),
                                  color: color,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  st,
                                  style: TextStyle(
                                    color: _textDark,
                                    fontSize: 14,
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (selected)
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: color,
                                  size: 22,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      }),
    );
  }

  // ============================================================
  // BUILD UTAMA
  // ============================================================

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_currentIndex == 0) {
      body = _buildKelolaAntreanPage();
    } else if (_currentIndex == 1) {
      body = _buildPembukuanPage();
    } else {
      body = _buildProfilAdminPage();
    }

    return _FontScope(
      child: Scaffold(
        key: _scaffoldKey,
        drawer: _buildDrawer(),
        backgroundColor: Colors.white,
        extendBody: true,
        body: body,
        bottomNavigationBar: _buildNavBar(),
      ),
    );
  }

  // ============================================================
  // DRAWER
  // ============================================================

  Widget _buildDrawer() {
    Widget item({
      required IconData icon,
      required String label,
      required VoidCallback onTap,
      bool selected = false,
      Color? color,
    }) {
      final fg = color ?? (selected ? _primaryDark : _textDark);
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        child: Material(
          color: selected ? _primary.withOpacity(0.10) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(icon, color: fg, size: 22),
                  const SizedBox(width: 14),
                  Text(
                    label,
                    style: TextStyle(
                      color: fg,
                      fontSize: 14.5,
                      fontWeight:
                          selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(32)),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              22,
              MediaQuery.of(context).padding.top + 28,
              22,
              24,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [_primary, _primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.45),
                      width: 3,
                    ),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_rounded,
                    color: _primaryDark,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Admin WashGo',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Administrator Kasir',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          item(
            icon: Icons.list_alt_rounded,
            label: 'Kelola Antrean',
            selected: _currentIndex == 0,
            onTap: () {
              Navigator.pop(context);
              setState(() => _currentIndex = 0);
            },
          ),
          item(
            icon: Icons.menu_book_rounded,
            label: 'Pembukuan & Rekap',
            selected: _currentIndex == 1,
            onTap: () {
              Navigator.pop(context);
              setState(() => _currentIndex = 1);
            },
          ),
          item(
            icon: Icons.person_rounded,
            label: 'Profil Admin',
            selected: _currentIndex == 2,
            onTap: () {
              Navigator.pop(context);
              setState(() => _currentIndex = 2);
            },
          ),
          const Spacer(),
          const Divider(height: 1, color: _line),
          const SizedBox(height: 8),
          item(
            icon: Icons.logout_rounded,
            label: 'Keluar',
            color: const Color(0xFFE05252),
            onTap: () {
              Navigator.pop(context);
              _konfirmasiLogout();
            },
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 12),
        ],
      ),
    );
  }

  // Navigasi bawah berbentuk pil dengan tiga tab: Antrean, Pembukuan, dan Profil.
  Widget _buildNavBar() {
    Widget item(int index, IconData icon, String label) {
      final selected = _currentIndex == index;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _currentIndex = index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              gradient: selected
                  ? const LinearGradient(
                      colors: [_primary, _primaryDark],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                  : null,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected ? Colors.white : const Color(0xFF9AA5B5),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color:
                          selected ? Colors.white : const Color(0xFF9AA5B5),
                      fontSize: 12,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
            child: Container(
              height: 64,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: _line),
                boxShadow: [
                  BoxShadow(
                    color: _primaryDark.withOpacity(0.16),
                    blurRadius: 30,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Row(
                children: [
                  item(0, Icons.list_alt_rounded, 'Antrean'),
                  const SizedBox(width: 4),
                  item(1, Icons.menu_book_rounded, 'Pembukuan'),
                  const SizedBox(width: 4),
                  item(2, Icons.person_rounded, 'Profil'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _brandBar() {
    return Row(
      children: [
        _glassButton(
          icon: Icons.menu_rounded,
          tooltip: 'Menu',
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        const SizedBox(width: 12),
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.10),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.local_laundry_service_rounded,
            color: _primary,
            size: 24,
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WashGo',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'Admin Area',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: _textDark,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 12.5, color: _textMuted),
        ),
      ],
    );
  }

  // ============================================================
  // TAB 1: KELOLA ANTREAN
  // ============================================================

  Widget _buildKelolaAntreanPage() {
    final list = _filtered;

    return _GradientShell(
      key: const ValueKey('antrean'),
      heroBase: 240,
      bottomPadding: 130,
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _brandBar(),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.25)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.inventory_2_rounded,
                  color: Colors.white,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  '${widget.transaksiList.length} pesanan dalam antrean',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Total nilai pesanan',
            style: TextStyle(
              color: Colors.white.withOpacity(0.82),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatRupiah(_totalPendapatan),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryTiles(),
          const SizedBox(height: 28),
          _buildSectionHeading(
            'Antrean Pesanan',
            'Cari dan kelola pesanan pelanggan',
          ),
          const SizedBox(height: 14),
          _buildSearchAndFilter(),
          const SizedBox(height: 18),
          if (list.isEmpty) _buildEmpty() else ...list.map(_buildOrderCard),
        ],
      ),
    );
  }

  Widget _buildSummaryTiles() {
    Widget tile(String label, int value, Color color, IconData icon) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.20),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(height: 10),
              Text(
                '$value',
                style: TextStyle(
                  color: color,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                style: const TextStyle(color: _textMuted, fontSize: 10.5),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        tile('Baru', _countByIndex(0), const Color(0xFFF59E0B),
            Icons.receipt_long_rounded),
        const SizedBox(width: 8),
        tile('Proses', _countByIndex(1) + _countByIndex(2),
            const Color(0xFF3B82F6), Icons.local_laundry_service_rounded),
        const SizedBox(width: 8),
        tile('Siap', _countByIndex(3), const Color(0xFF0D9488),
            Icons.local_shipping_rounded),
        const SizedBox(width: 8),
        tile('Selesai', _countByIndex(4), const Color(0xFF16A34A),
            Icons.check_circle_rounded),
      ],
    );
  }

  Widget _buildSearchAndFilter() {
    final filters = ['Semua', ..._statusOptions];

    int countFor(String f) {
      if (f == 'Semua') return widget.transaksiList.length;
      return widget.transaksiList
          .where((o) => _statusOptions[_statusIndex(o.status)] == f)
          .length;
    }

    OutlineInputBorder border(Color color, [double width = 1.4]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return Column(
      children: [
        TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _query = v),
          style: _fieldTextStyle,
          decoration: InputDecoration(
            hintText: 'Cari nama pelanggan atau nomor pesanan',
            hintStyle: const TextStyle(color: Color(0xFFB0B8C5), fontSize: 13),
            prefixIcon: const Icon(Icons.search_rounded, color: _primary),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  ),
            filled: true,
            fillColor: _background,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: border(Colors.transparent),
            enabledBorder: border(Colors.transparent),
            focusedBorder: border(_primary),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final f = filters[i];
              final selected = _filter == f;

              return GestureDetector(
                onTap: () => setState(() => _filter = f),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: selected
                        ? const LinearGradient(
                            colors: [_primary, _primaryDark],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          )
                        : null,
                    color: selected ? null : _background,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$f (${countFor(f)})',
                    style: TextStyle(
                      color: selected ? Colors.white : _textDark,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmpty() {
    final adaFilter = _query.isNotEmpty || _filter != 'Semua';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 34),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: _softShadow(0.10),
            ),
            child: Icon(
              adaFilter ? Icons.search_off_rounded : Icons.inbox_outlined,
              color: _primary,
              size: 38,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            adaFilter ? 'Pesanan tidak ditemukan' : 'Belum ada pesanan masuk',
            style: const TextStyle(
              color: _textDark,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            adaFilter
                ? 'Coba ubah kata kunci atau pilih filter lain.'
                : 'Pesanan dari pelanggan akan muncul di sini.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _textMuted,
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
          if (adaFilter) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _query = '';
                  _filter = 'Semua';
                });
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: _primaryDark,
                side: const BorderSide(color: _primary, width: 1.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Reset filter',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderCard(TransaksiLaundry item) {
    final idx = _statusIndex(item.status);
    final statusColor = _getStatusColor(item.status);
    final isLast = idx == _statusOptions.length - 1;
    final belumBayar = item.statusPembayaran.toLowerCase().contains('belum');
    final payColor =
        belumBayar ? const Color(0xFFD97706) : const Color(0xFF16A34A);

    Widget infoChip(IconData icon, String text, Color color) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 5),
            Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    final alamat = item.alamat?.toString().trim() ?? '';
    final catatan = item.catatan?.toString().trim() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _line),
        boxShadow: _softShadow(0.06),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _getStatusIcon(item.status),
                  color: statusColor,
                  size: 25,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.namaPelanggan,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _textDark,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${item.id} • ${_formatTanggalSingkat(item.tanggal)}',
                      style: const TextStyle(
                        color: _textMuted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _statusOptions[idx],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            key: ValueKey('${item.id}-${item.status}'),
            tween: Tween(begin: 0, end: (idx + 1) / _statusOptions.length),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFEDF1F6),
                  valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: _background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${item.paket} • ${item.beratKg} kg',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _textMuted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatRupiah(item.totalHarga),
                  style: const TextStyle(
                    color: _textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              infoChip(
                item.metodePengambilan == 'Diantar Kurir'
                    ? Icons.delivery_dining_rounded
                    : Icons.storefront_rounded,
                item.metodePengambilan,
                _primaryDark,
              ),
              infoChip(
                belumBayar
                    ? Icons.hourglass_bottom_rounded
                    : Icons.verified_rounded,
                item.statusPembayaran,
                payColor,
              ),
              if (belumBayar)
                GestureDetector(
                  onTap: () => _tandaiLunas(item),
                  child: infoChip(
                    Icons.check_rounded,
                    'Tandai Lunas',
                    const Color(0xFF16A34A),
                  ),
                ),
            ],
          ),
          if (alamat.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 15, color: _textMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    alamat,
                    style: const TextStyle(
                      color: _textMuted,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (catatan.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.sticky_note_2_outlined,
                    size: 15, color: _textMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    catatan,
                    style: const TextStyle(
                      color: _textMuted,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: isLast
                    ? Container(
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF16A34A).withOpacity(0.10),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle_rounded,
                                size: 18, color: Color(0xFF16A34A)),
                            SizedBox(width: 6),
                            Text(
                              'Pesanan selesai',
                              style: TextStyle(
                                color: Color(0xFF16A34A),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      )
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_primary, _primaryDark],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: _primary.withOpacity(0.30),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: SizedBox(
                          height: 46,
                          child: ElevatedButton.icon(
                            onPressed: () => _updateStatus(
                              item,
                              _statusOptions[idx + 1],
                            ),
                            icon: const Icon(Icons.arrow_forward_rounded,
                                size: 17),
                            label: Text(
                              'Lanjut: ${_statusOptions[idx + 1]}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: 8),
              _squareButton(
                icon: Icons.tune_rounded,
                color: _primaryDark,
                tooltip: 'Ubah status',
                onTap: () => _showStatusSheet(item),
              ),
              const SizedBox(width: 8),
              _squareButton(
                icon: Icons.delete_outline_rounded,
                color: const Color(0xFFE05252),
                tooltip: 'Hapus pesanan',
                onTap: () => _konfirmasiHapus(item),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _squareButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: SizedBox(
            width: 46,
            height: 46,
            child: Icon(icon, color: color, size: 21),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // TAB 2: PEMBUKUAN & REKAP (HARIAN / MINGGUAN / BULANAN)
  // ============================================================

  Widget _buildPembukuanPage() {
    final data = _transaksiRekap;
    final totalOmzet = data.fold<int>(0, (sum, e) => sum + e.totalHarga);
    final totalLunas = data
        .where((e) => e.statusPembayaran.toLowerCase() == 'lunas')
        .fold<int>(0, (sum, e) => sum + e.totalHarga);
    final totalBelumBayar = totalOmzet - totalLunas;
    final totalBerat = data.fold<double>(0, (sum, e) => sum + e.beratKg);

    // Rekap pemasukan per paket layanan
    final Map<String, ({int jumlah, int omzet})> perPaket = {};
    for (final item in data) {
      final prev = perPaket[item.paket] ?? (jumlah: 0, omzet: 0);
      perPaket[item.paket] = (
        jumlah: prev.jumlah + 1,
        omzet: prev.omzet + item.totalHarga,
      );
    }

    return _GradientShell(
      key: const ValueKey('pembukuan'),
      heroBase: 280,
      bottomPadding: 130,
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _brandBar(),
          const SizedBox(height: 18),
          Text(
            'Omzet • $_labelPeriodeAktif',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withOpacity(0.84),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatRupiah(totalOmzet),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 33,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _heroFinanceChip(
                  'Sudah Lunas',
                  _formatRupiah(totalLunas),
                  Icons.check_circle_outline_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _heroFinanceChip(
                  'Belum Bayar',
                  _formatRupiah(totalBelumBayar),
                  Icons.schedule_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Selector Periode: Harian / Mingguan / Bulanan / Semua
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: _background,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                _periodeChip('Harian', _PeriodeRekap.harian),
                _periodeChip('Mingguan', _PeriodeRekap.mingguan),
                _periodeChip('Bulanan', _PeriodeRekap.bulanan),
                _periodeChip('Semua', _PeriodeRekap.semua),
              ],
            ),
          ),

          // Navigasi mundur/maju tanggal/minggu/bulan
          if (_periode != _PeriodeRekap.semua) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _line),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => _geserPeriode(-1),
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: _textDark,
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _pilihTanggalManual,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 15,
                              color: _primaryDark,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                _labelPeriodeAktif,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: _textDark,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _geserPeriode(1),
                    icon: const Icon(
                      Icons.chevron_right_rounded,
                      color: _textDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),

          // 2 Kartu ringkasan jumlah transaksi & total cucian
          Row(
            children: [
              Expanded(
                child: _rekapStatCard(
                  label: 'Total Transaksi',
                  value: '${data.length} order',
                  icon: Icons.receipt_long_rounded,
                  color: _primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _rekapStatCard(
                  label: 'Total Cucian',
                  value:
                      '${totalBerat % 1 == 0 ? totalBerat.toInt() : totalBerat.toStringAsFixed(1)} kg/pcs',
                  icon: Icons.scale_rounded,
                  color: const Color(0xFF0D9488),
                ),
              ),
            ],
          ),

          // Rekap per Paket Layanan
          if (perPaket.isNotEmpty) ...[
            const SizedBox(height: 26),
            _buildSectionHeading(
              'Rekap Per Paket',
              'Rincian pemasukan berdasarkan layanan',
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: _line),
                boxShadow: _softShadow(0.05),
              ),
              child: Column(
                children: perPaket.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: _primary.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.local_laundry_service_rounded,
                            color: _primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.key,
                                style: const TextStyle(
                                  color: _textDark,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${entry.value.jumlah} transaksi',
                                style: const TextStyle(
                                  color: _textMuted,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _formatRupiah(entry.value.omzet),
                          style: const TextStyle(
                            color: _primaryDark,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          const SizedBox(height: 26),
          _buildSectionHeading(
            'Buku Transaksi',
            'Daftar transaksi yang tercatat pada periode ini',
          ),
          const SizedBox(height: 12),

          if (data.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 34),
              decoration: BoxDecoration(
                color: _background,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: _softShadow(0.10),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: _primary,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Belum ada transaksi',
                    style: TextStyle(
                      color: _textDark,
                      fontWeight: FontWeight.w800,
                      fontSize: 15.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tidak ada catatan transaksi pada periode yang dipilih.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _textMuted, fontSize: 12.5),
                  ),
                ],
              ),
            )
          else
            ...data.map((item) {
              final lunas = item.statusPembayaran.toLowerCase() == 'lunas';
              final payColor =
                  lunas ? const Color(0xFF16A34A) : const Color(0xFFD97706);

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: _line),
                  boxShadow: _softShadow(0.04),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: payColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        lunas
                            ? Icons.arrow_downward_rounded
                            : Icons.hourglass_bottom_rounded,
                        color: payColor,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${item.id} • ${item.namaPelanggan}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _textDark,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${item.paket} (${item.beratKg} kg) • ${item.status}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _textMuted,
                              fontSize: 11.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatTanggal(item.tanggal),
                            style: const TextStyle(
                              color: Color(0xFF9AA5B5),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _formatRupiah(item.totalHarga),
                          style: const TextStyle(
                            color: _textDark,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: payColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.statusPembayaran,
                            style: TextStyle(
                              color: payColor,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _periodeChip(String label, _PeriodeRekap value) {
    final selected = _periode == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _periode = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 11),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [_primary, _primaryDark],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : _textDark,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _heroFinanceChip(String label, String amount, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 14),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.86),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rekapStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: _textMuted, fontSize: 11),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TAB 3: PROFIL ADMIN
  // ============================================================

  Widget _buildProfilAdminPage() {
    final total = widget.transaksiList.length;
    final selesai = _countByIndex(4);
    final aktif = total - selesai;

    return _GradientShell(
      key: const ValueKey('profil'),
      heroBase: 214,
      bottomPadding: 130,
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _brandBar(),
          const SizedBox(height: 22),
          _buildProfileHeader(),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProfileStats(total: total, aktif: aktif, selesai: selesai),
          const SizedBox(height: 28),
          _buildSectionHeading(
            'Informasi Sistem',
            'Status dan hak akses akun admin',
          ),
          const SizedBox(height: 14),
          _profileGroup([
            _profileTile(
              icon: Icons.security_rounded,
              color: const Color(0xFF16A34A),
              title: 'Status sistem',
              subtitle: 'Online & terintegrasi',
            ),
            _profileTile(
              icon: Icons.badge_outlined,
              color: const Color(0xFF3986F6),
              title: 'Hak akses',
              subtitle: 'Kelola antrean, ubah status, pembukuan, hapus pesanan',
            ),
            _profileTile(
              icon: Icons.info_outline_rounded,
              color: _textMuted,
              title: 'Versi aplikasi',
              subtitle: 'WashGo v1.0 • Tugas Kelompok',
            ),
          ]),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: OutlinedButton.icon(
              onPressed: _konfirmasiLogout,
              icon: const Icon(Icons.logout_rounded, size: 20),
              label: const Text(
                'Keluar dari akun',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFE05252),
                side: const BorderSide(color: Color(0xFFF3C4C4)),
                backgroundColor: const Color(0xFFFEF7F7),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Row(
      children: [
        Container(
          width: 80,
          height: 80,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withOpacity(0.45),
              width: 4,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.admin_panel_settings_rounded,
            color: _primaryDark,
            size: 40,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Admin WashGo',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified_user_rounded,
                        size: 15, color: _primary),
                    SizedBox(width: 5),
                    Text(
                      'Administrator Kasir',
                      style: TextStyle(
                        color: _textDark,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfileStats({
    required int total,
    required int aktif,
    required int selesai,
  }) {
    Widget tile(String value, String label, Color color) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: const TextStyle(color: _textMuted, fontSize: 11),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            tile('$total', 'Total pesanan', _primaryDark),
            const SizedBox(width: 10),
            tile('$aktif', 'Diproses', const Color(0xFF3B82F6)),
            const SizedBox(width: 10),
            tile('$selesai', 'Selesai', const Color(0xFF16A34A)),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: _background,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total nilai pesanan',
                style: TextStyle(color: _textMuted, fontSize: 12.5),
              ),
              Text(
                _formatRupiah(_totalPendapatan),
                style: const TextStyle(
                  color: _primaryDark,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _profileGroup(List<Widget> tiles) {
    final children = <Widget>[];
    for (var i = 0; i < tiles.length; i++) {
      children.add(tiles[i]);
      if (i != tiles.length - 1) {
        children.add(
          const Divider(
            height: 1,
            thickness: 1,
            indent: 72,
            endIndent: 16,
            color: Color(0xFFF0F3F7),
          ),
        );
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _line),
        boxShadow: _softShadow(0.05),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.white,
          child: Column(children: children),
        ),
      ),
    );
  }

  Widget _profileTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _textDark,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _textMuted,
                    fontSize: 11.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
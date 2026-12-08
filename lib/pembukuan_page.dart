import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/transaksi_model.dart';

// Warna dan tampilan pembukuan mengikuti tema Admin WashGo.
const Color _primary = Color(0xFF1E5FD3);
const Color _primaryDark = Color(0xFF173C8F);
const Color _background = Color(0xFFF4F7FC);
const Color _textDark = Color(0xFF172B4D);
const Color _textMuted = Color(0xFF7B8798);
const Color _line = Color(0xFFE6ECF5);

ThemeData _withFont(ThemeData base) {
  return base.copyWith(
    textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme),
    primaryTextTheme:
        GoogleFonts.plusJakartaSansTextTheme(base.primaryTextTheme),
  );
}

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

List<BoxShadow> _softShadow([double opacity = 0.07]) => [
      BoxShadow(
        color: _primaryDark.withOpacity(opacity),
        blurRadius: 24,
        offset: const Offset(0, 10),
      ),
    ];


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


enum _PeriodeRekap { harian, mingguan, bulanan, semua }

/// Halaman khusus pembukuan dan rekap transaksi WashGo.
class PembukuanPage extends StatefulWidget {
  final List<TransaksiLaundry> transaksiList;
  final VoidCallback onMenuTap;

  const PembukuanPage({
    super.key,
    required this.transaksiList,
    required this.onMenuTap,
  });

  @override
  State<PembukuanPage> createState() => _PembukuanPageState();
}

class _PembukuanPageState extends State<PembukuanPage> {
  _PeriodeRekap _periode = _PeriodeRekap.harian;
  DateTime _selectedDate = DateTime.now();

  static const List<String> _namaBulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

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

  Widget _buildBrandBar() {
    return Row(
      children: [
        _glassButton(
          icon: Icons.menu_rounded,
          tooltip: 'Menu',
          onPressed: widget.onMenuTap,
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

  @override
  Widget build(BuildContext context) {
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
          _buildBrandBar(),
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

}

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/transaksi_model.dart';

// Palet warna utama aplikasi (dipakai di semua halaman).
const Color _primary = Color(0xFF00ACC1);
const Color _primaryDark = Color(0xFF00838F);
const Color _background = Color(0xFFF5F8FC);
const Color _textDark = Color(0xFF172B4D);
const Color _textMuted = Color(0xFF7B8798);
const Color _line = Color(0xFFE9EEF4);

// Font utama aplikasi: Plus Jakarta Sans (butuh paket google_fonts).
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

Widget Function(BuildContext) _scoped(Widget Function(BuildContext) builder) {
  return (context) => _FontScope(child: Builder(builder: builder));
}

// ============================================================
// DATA MODEL LAYANAN LAUNDRY
// ============================================================

class _LayananInfo {
  final String title;
  final int price;
  final String unit;
  final String estimate;
  final String minOrder;
  final String description;
  final IconData icon;
  final Color color;
  final List<String> benefits;

  const _LayananInfo({
    required this.title,
    required this.price,
    required this.unit,
    required this.estimate,
    required this.minOrder,
    required this.description,
    required this.icon,
    required this.color,
    required this.benefits,
  });

  bool get isPcs => unit == 'pcs';
}

const List<_LayananInfo> _daftarLayanan = [
  _LayananInfo(
    title: 'Cuci Setrika',
    price: 6000,
    unit: 'kg',
    estimate: 'Estimasi 2 hari kerja',
    minOrder: 'Min. 1 kg',
    description:
        'Cucian dicuci bersih, disetrika uap, lalu dilipat rapi dan diberi pewangi. Cocok untuk pakaian harian dan kerja.',
    icon: Icons.dry_cleaning_outlined,
    color: Color(0xFF2563EB),
    benefits: [
      'Dicuci dengan deterjen & pelembut pilihan',
      'Disetrika uap, lalu dilipat rapi',
      'Pewangi tahan lama',
      'Dikemas plastik bersih',
    ],
  ),
  _LayananInfo(
    title: 'Cuci Kering',
    price: 4000,
    unit: 'kg',
    estimate: 'Estimasi 1 hari kerja',
    minOrder: 'Min. 1 kg',
    description:
        'Cucian dicuci dan dikeringkan tanpa disetrika. Pas untuk handuk, sprei, dan pakaian santai.',
    icon: Icons.local_laundry_service_outlined,
    color: Color(0xFF0D7A5F),
    benefits: [
      'Dicuci bersih dengan mesin',
      'Dikeringkan sempurna',
      'Dilipat sederhana',
      'Pewangi standar',
    ],
  ),
  _LayananInfo(
    title: 'Express',
    price: 10000,
    unit: 'kg',
    estimate: 'Estimasi 6 jam',
    minOrder: 'Min. 1 kg',
    description:
        'Layanan kilat untuk cucian mendesak. Dicuci, dikeringkan, dan disetrika dengan antrean prioritas.',
    icon: Icons.bolt_rounded,
    color: Color(0xFFC25E00),
    benefits: [
      'Antrean prioritas',
      'Cuci + setrika kilat',
      'Selesai di hari yang sama',
      'Antar jemput cepat',
    ],
  ),
  _LayananInfo(
    title: 'Bedcover / Karpet',
    price: 25000,
    unit: 'pcs',
    estimate: 'Cuci satuan',
    minOrder: 'Per pcs',
    description:
        'Layanan cuci bedcover dan karpet per pcs. Bersihkan debu dan kotoran agar kembali bersih dan nyaman.',
    icon: Icons.bed_outlined,
    color: Color(0xFFB9384F),
    benefits: [
      'Cuci bedcover dan karpet',
      'Pembersihan debu dan kotoran',
      'Dicuci dan dikeringkan',
      'Dikemas rapi setelah dicuci',
    ],
  ),
];

_LayananInfo _getLayananByName(String namaPaket) {
  return _daftarLayanan.firstWhere(
    (l) => l.title.toLowerCase() == namaPaket.toLowerCase(),
    orElse: () => namaPaket.toLowerCase().contains('bed')
        ? _daftarLayanan.last
        : _daftarLayanan.first,
  );
}

String _formatJumlahSatuan(String paket, double jumlah) {
  final isPcs = _getLayananByName(paket).isPcs;
  final angka =
      jumlah % 1 == 0 ? jumlah.toInt().toString() : jumlah.toString();
  return isPcs ? '$angka pcs' : '$angka kg';
}

// ============================================================
// DATA MODEL & LOGIKA VOUCHER
// ============================================================

enum _VoucherType { fixed, percent, freeShipping }

class _VoucherInfo {
  final String code;
  final String badge;
  final String title;
  final String appliedName;
  final String conditionText;
  final String validUntil;
  final _VoucherType type;
  final int value;
  final int maxDiscount;
  final int minSubtotal;
  final double minKg;
  final bool newMemberOnly;
  final IconData icon;
  final Color color;
  final String disabledLabel;

  const _VoucherInfo({
    required this.code,
    required this.badge,
    required this.title,
    required this.appliedName,
    required this.conditionText,
    required this.validUntil,
    required this.type,
    required this.value,
    this.maxDiscount = 0,
    this.minSubtotal = 0,
    this.minKg = 0,
    this.newMemberOnly = false,
    required this.icon,
    required this.color,
    required this.disabledLabel,
  });
}

const List<_VoucherInfo> _daftarVoucher = [
  _VoucherInfo(
    code: 'NEWMEMBER',
    badge: 'BEST DEAL!',
    title: 'Potongan Rp 5.000',
    appliedName: 'Diskon Member Baru',
    conditionText: 'Khusus Member Baru • Min. Rp 20.000',
    validUntil: 'Berlaku s/d 15 Jan 2027',
    type: _VoucherType.fixed,
    value: 5000,
    minSubtotal: 20000,
    newMemberOnly: true,
    icon: Icons.card_giftcard_rounded,
    color: Color(0xFFD97706),
    disabledLabel: 'Min. Rp 20rb',
  ),
  _VoucherInfo(
    code: 'WASHGO10',
    badge: 'WASHGO10',
    title: 'Diskon 10%',
    appliedName: 'Diskon 10%',
    conditionText: 'Maks. Rp 10.000 • Min. 2 kg',
    validUntil: 'Berlaku s/d 31 Des 2026',
    type: _VoucherType.percent,
    value: 10,
    maxDiscount: 10000,
    minKg: 2,
    icon: Icons.percent_rounded,
    color: Color(0xFF00838F),
    disabledLabel: 'Min. 2 kg',
  ),
  _VoucherInfo(
    code: 'ONGKIRFREE',
    badge: 'ONGKIRFREE',
    title: 'Gratis Ongkir',
    appliedName: 'Gratis Ongkir',
    conditionText: 'Antar jemput gratis • Min. 5 kg',
    validUntil: 'Berlaku s/d 15 Jan 2027',
    type: _VoucherType.freeShipping,
    value: 5000,
    minKg: 5,
    icon: Icons.local_shipping_outlined,
    color: Color(0xFF0D9488),
    disabledLabel: 'Min. 5 kg',
  ),
];

// ============================================================
// PAINTER GARIS PUTUS-PUTUS (untuk tombol Pakai Voucher)
// ============================================================

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;
  final double dashWidth;
  final double dashGap;

  const _DashedBorderPainter({
    required this.color,
    this.radius = 20,
    this.strokeWidth = 1.5,
    this.dashWidth = 6,
    this.dashGap = 4,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth / 2,
        strokeWidth / 2,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(radius),
    );

    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = math.min(distance + dashWidth, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}

// ============================================================
// KOMPONEN BERSAMA (senada dengan halaman login)
// ============================================================

class _Bubble {
  final double x;
  final double y;
  final double size;
  final double phase;
  const _Bubble(this.x, this.y, this.size, this.phase);
}

const List<_Bubble> _bubbles = [
  _Bubble(0.88, 0.14, 34, 0.00),
  _Bubble(0.72, 0.32, 12, 0.30),
  _Bubble(0.94, 0.52, 46, 0.60),
  _Bubble(0.58, 0.10, 10, 0.80),
  _Bubble(0.80, 0.72, 20, 0.20),
];

class _GradientShell extends StatefulWidget {
  final double heroBase;
  final Widget hero;
  final Widget child;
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

Widget _gradientButton({
  required String label,
  required VoidCallback onPressed,
  double height = 56,
}) {
  return DecoratedBox(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [_primary, _primaryDark],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: _primary.withOpacity(0.36),
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    child: SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ),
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

Widget _sheetHandle([Color? color]) {
  return Center(
    child: Container(
      width: 42,
      height: 5,
      decoration: BoxDecoration(
        color: color ?? Colors.grey.shade300,
        borderRadius: BorderRadius.circular(10),
      ),
    ),
  );
}

const BoxDecoration _bottomSheetDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
);

// ============================================================
// BANNER PROMO (slide otomatis)
// ============================================================

class _PromoBanner extends StatefulWidget {
  const _PromoBanner();

  @override
  State<_PromoBanner> createState() => _PromoBannerState();
}

class _PromoBannerState extends State<_PromoBanner> {
  static const _promos = [
    (
      tag: 'PROMO MEMBER BARU',
      title: 'Diskon 20% Pesanan Pertama',
      subtitle: 'Khusus member baru WashGo',
      colors: [Color(0xFFFFA24C), Color(0xFFF2542D)],
      main: Icons.local_offer_rounded,
      accentA: Icons.dry_cleaning_rounded,
      accentB: Icons.auto_awesome_rounded,
      badge: '20%',
    ),
    (
      tag: 'GRATIS ONGKIR',
      title: 'Gratis Antar Jemput',
      subtitle: 'Untuk cucian minimal 5 kg',
      colors: [Color(0xFF2DD4A7), Color(0xFF0D9488)],
      main: Icons.delivery_dining_rounded,
      accentA: Icons.location_on_rounded,
      accentB: Icons.local_laundry_service_rounded,
      badge: '',
    ),
    (
      tag: 'LAYANAN KILAT',
      title: 'Express Selesai 1 Hari',
      subtitle: 'Cucian kilat tanpa antre',
      colors: [Color(0xFF7C5CFF), Color(0xFF3B6CF6)],
      main: Icons.bolt_rounded,
      accentA: Icons.timer_rounded,
      accentB: Icons.iron_rounded,
      badge: '1 Hari',
    ),
  ];

  final _controller = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_controller.hasClients) return;
      final next = (_index + 1) % _promos.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Widget _circle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
      ),
    );
  }

  Widget _floatIcon(IconData icon, Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.16),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, color: color, size: size * 0.55),
    );
  }

  Widget _buildIllustration({
    required IconData main,
    required IconData accentA,
    required IconData accentB,
    required Color color,
    required String badge,
  }) {
    return SizedBox(
      width: 124,
      height: 124,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          _circle(112, 0.16),
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.22),
              border: Border.all(
                color: Colors.white.withOpacity(0.35),
                width: 1.5,
              ),
            ),
          ),
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(main, color: color, size: 38),
          ),
          Positioned(top: 4, left: 2, child: _floatIcon(accentA, color, 30)),
          Positioned(
            bottom: 6,
            right: 0,
            child: _floatIcon(accentB, color, 34),
          ),
          if (badge.isNotEmpty)
            Positioned(
              top: 8,
              right: 0,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.16),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    color: color,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _timer?.cancel(),
      onPointerUp: (_) => _startTimer(),
      onPointerCancel: (_) => _startTimer(),
      child: SizedBox(
        width: double.infinity,
        height: 150,
        child: PageView.builder(
          controller: _controller,
          itemCount: _promos.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (context, i) {
            final p = _promos[i];
            return ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: p.colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(right: -30, top: -40, child: _circle(140, 0.10)),
                    Positioned(left: -24, bottom: -50, child: _circle(120, 0.08)),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 8, 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.22),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    p.tag,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  p.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16.5,
                                    height: 1.2,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  p.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 11.5,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: List.generate(_promos.length, (dot) {
                                    final active = dot == _index;
                                    return AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 250),
                                      width: active ? 18 : 6,
                                      height: 6,
                                      margin: const EdgeInsets.only(right: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.white
                                            .withOpacity(active ? 1 : 0.45),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ),
                          _buildIllustration(
                            main: p.main,
                            accentA: p.accentA,
                            accentB: p.accentB,
                            color: p.colors.last,
                            badge: p.badge,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ============================================================
// KODE QR DUMMY
// ============================================================

class _DummyQrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const n = 25;
    final cell = size.width / n;
    final dark = Paint()..color = _textDark;
    final light = Paint()..color = Colors.white;
    final rnd = math.Random(42);

    bool inFinder(int r, int c) =>
        (r < 8 && c < 8) || (r < 8 && c >= n - 8) || (r >= n - 8 && c < 8);

    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        if (inFinder(r, c)) continue;
        if (rnd.nextDouble() < 0.5) {
          canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell, cell), dark);
        }
      }
    }

    void finder(int r0, int c0) {
      canvas.drawRect(
        Rect.fromLTWH(c0 * cell, r0 * cell, 7 * cell, 7 * cell),
        dark,
      );
      canvas.drawRect(
        Rect.fromLTWH((c0 + 1) * cell, (r0 + 1) * cell, 5 * cell, 5 * cell),
        light,
      );
      canvas.drawRect(
        Rect.fromLTWH((c0 + 2) * cell, (r0 + 2) * cell, 3 * cell, 3 * cell),
        dark,
      );
    }

    finder(0, 0);
    finder(0, n - 7);
    finder(n - 7, 0);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================
// DASHBOARD PELANGGAN
// ============================================================

class PelangganDashboard extends StatefulWidget {
  final String userName;
  final List<TransaksiLaundry> transaksiList;
  final VoidCallback onDataChanged;

  const PelangganDashboard({
    super.key,
    required this.userName,
    required this.transaksiList,
    required this.onDataChanged,
  });

  @override
  State<PelangganDashboard> createState() => _PelangganDashboardState();
}

class _PelangganDashboardState extends State<PelangganDashboard> {
  int _currentIndex = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  final _beratController = TextEditingController();
  final _alamatController = TextEditingController();
  final _catatanController = TextEditingController();

  final ValueNotifier<bool> _alamatError = ValueNotifier<bool>(false);

  final _noHpController = TextEditingController();
  final _alamatUtamaController = TextEditingController();
  final _profilFormKey = GlobalKey<FormState>();

  String _noHp = '';
  String _alamatUtama = '';
  bool _notifikasi = true;

  String _selectedPaket = 'Cuci Setrika';
  String _metodePengambilan = 'Diantar Kurir';
  String _metodePembayaran = 'Cash';
  _VoucherInfo? _selectedVoucher;

  _LayananInfo get _currentLayanan => _getLayananByName(_selectedPaket);

  List<TransaksiLaundry> get _pesananSaya {
    return widget.transaksiList
        .where((item) => item.namaPelanggan == widget.userName)
        .toList();
  }

  // ============================================================
  // HELPER VALIDASI & HITUNG DISKON VOUCHER
  // ============================================================

  bool _isVoucherEligible({
    required _VoucherInfo voucher,
    required _LayananInfo layanan,
    required double jumlah,
    required int subtotal,
    required String metodePengambilan,
  }) {
    if (voucher.newMemberOnly && _pesananSaya.length >= 3) {
      return false;
    }
    if (voucher.minSubtotal > 0 && subtotal < voucher.minSubtotal) {
      return false;
    }
    if (voucher.minKg > 0 && (layanan.isPcs || jumlah < voucher.minKg)) {
      return false;
    }
    if (voucher.type == _VoucherType.freeShipping &&
        metodePengambilan != 'Diantar Kurir') {
      return false;
    }
    return true;
  }

  String _voucherIneligibleReason({
    required _VoucherInfo voucher,
    required _LayananInfo layanan,
    required double jumlah,
    required int subtotal,
    required String metodePengambilan,
  }) {
    if (voucher.newMemberOnly && _pesananSaya.length >= 3) {
      return 'Voucher ini hanya berlaku untuk Member Baru (< 3 pesanan).';
    }
    if (voucher.minSubtotal > 0 && subtotal < voucher.minSubtotal) {
      return 'Minimal belanja paket ${_formatRupiah(voucher.minSubtotal)} untuk memakai voucher ini.';
    }
    if (voucher.minKg > 0) {
      if (layanan.isPcs) {
        return 'Voucher ini berlaku untuk layanan kiloan minimal ${voucher.minKg.toInt()} kg.';
      }
      if (jumlah < voucher.minKg) {
        return 'Minimal cucian ${voucher.minKg.toInt()} kg untuk memakai voucher ini.';
      }
    }
    if (voucher.type == _VoucherType.freeShipping &&
        metodePengambilan != 'Diantar Kurir') {
      return 'Voucher Gratis Ongkir hanya berlaku untuk pengiriman kurir.';
    }
    return 'Syarat voucher belum terpenuhi.';
  }

  int _calculateVoucherDiscount({
    required _VoucherInfo? voucher,
    required _LayananInfo layanan,
    required double jumlah,
    required int subtotal,
    required int ongkir,
    required String metodePengambilan,
  }) {
    if (voucher == null) return 0;
    if (!_isVoucherEligible(
      voucher: voucher,
      layanan: layanan,
      jumlah: jumlah,
      subtotal: subtotal,
      metodePengambilan: metodePengambilan,
    )) {
      return 0;
    }

    switch (voucher.type) {
      case _VoucherType.fixed:
        return math.min(voucher.value, subtotal + ongkir);
      case _VoucherType.percent:
        final raw = ((subtotal * voucher.value) / 100).round();
        final capped =
            voucher.maxDiscount > 0 ? math.min(raw, voucher.maxDiscount) : raw;
        return math.min(capped, subtotal + ongkir);
      case _VoucherType.freeShipping:
        return ongkir;
    }
  }

  @override
  void dispose() {
    _beratController.dispose();
    _alamatController.dispose();
    _alamatError.dispose();
    _catatanController.dispose();
    _noHpController.dispose();
    _alamatUtamaController.dispose();
    super.dispose();
  }

  String _formatRupiah(num value) {
    final text = value.round().toString();
    final result = text.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
    return 'Rp $result';
  }

  int _statusIndex(String status) {
    switch (status.toLowerCase().trim()) {
      case 'diterima':
        return 0;
      case 'dicuci':
        return 1;
      case 'disetrika':
        return 2;
      case 'siap diantar / diambil':
      case 'siap diantar':
      case 'siap diambil':
        return 3;
      case 'selesai':
        return 4;
      default:
        return 0;
    }
  }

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

  String _statusDescription(String status) {
    switch (_statusIndex(status)) {
      case 0:
        return 'Pesanan sudah diterima dan menunggu proses.';
      case 1:
        return 'Pakaian kamu sedang dicuci.';
      case 2:
        return 'Pakaian sedang disetrika agar rapi.';
      case 3:
        return 'Cucian siap diantar atau diambil.';
      case 4:
        return 'Pesanan selesai. Terima kasih menggunakan WashGo!';
      default:
        return 'Status pesanan sedang diperbarui.';
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  void _tambahPesanan() {
    final berat = double.tryParse(_beratController.text.trim()) ?? 0;

    final alamatKosong = _metodePengambilan == 'Diantar Kurir' &&
        _alamatController.text.trim().isEmpty;
    _alamatError.value = alamatKosong;

    if (berat <= 0) {
      _snack(
        _currentLayanan.isPcs
            ? 'Masukkan jumlah cucian (pcs) yang valid.'
            : 'Masukkan berat cucian (kg) yang valid.',
      );
      return;
    }

    if (alamatKosong) {
      return;
    }

    final harga = _currentLayanan.price;
    final subtotal = (berat * harga).round();
    final ongkir = _metodePengambilan == 'Diantar Kurir' ? 5000 : 0;
    final diskon = _calculateVoucherDiscount(
      voucher: _selectedVoucher,
      layanan: _currentLayanan,
      jumlah: berat,
      subtotal: subtotal,
      ongkir: ongkir,
      metodePengambilan: _metodePengambilan,
    );
    final total = math.max(0, subtotal + ongkir - diskon);

    if (_metodePembayaran == 'QRIS') {
      _showQrisSheet(
        total,
        () => _simpanPesanan(
          berat: berat,
          total: total,
          statusPembayaran: 'Lunas',
        ),
      );
    } else {
      _simpanPesanan(
        berat: berat,
        total: total,
        statusPembayaran: 'Belum Bayar',
      );
    }
  }

  void _simpanPesanan({
    required double berat,
    required int total,
    required String statusPembayaran,
  }) {
    final bayarQris = statusPembayaran == 'Lunas';

    setState(() {
      widget.transaksiList.insert(
        0,
        TransaksiLaundry(
          id: 'WG-${101 + widget.transaksiList.length}',
          namaPelanggan: widget.userName,
          beratKg: berat,
          paket: _selectedPaket,
          totalHarga: total,
          status: 'Diterima',
          statusPembayaran: statusPembayaran,
          metodePengambilan: _metodePengambilan,
          alamat: _metodePengambilan == 'Diantar Kurir'
              ? _alamatController.text.trim()
              : null,
          catatan: _catatanController.text.trim().isNotEmpty
              ? _catatanController.text.trim()
              : null,
        ),
      );
      _metodePembayaran = 'Cash';
      _selectedVoucher = null;
    });

    widget.onDataChanged();

    _beratController.clear();
    _alamatController.clear();
    _catatanController.clear();

    Navigator.pop(context);

    _snack(
      bayarQris
          ? 'Pembayaran QRIS berhasil. Pesanan laundry dibuat!'
          : 'Pesanan dibuat. Silakan bayar cash di outlet.',
    );
  }

  void _showQrisSheet(int total, VoidCallback onPaid) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: _scoped((sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.92,
          ),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          decoration: _bottomSheetDecoration,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _sheetHandle(),
                const SizedBox(height: 20),
                const Text(
                  'Bayar dengan QRIS',
                  style: TextStyle(
                    color: _textDark,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Scan kode QR di bawah ini dengan aplikasi e-wallet '
                  'atau mobile banking kamu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _textMuted,
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: _line),
                    boxShadow: _softShadow(0.08),
                  ),
                  child: Column(
                    children: [
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.qr_code_2_rounded,
                              color: _primaryDark, size: 22),
                          SizedBox(width: 6),
                          Text(
                            'QRIS',
                            style: TextStyle(
                              color: _textDark,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: 200,
                        height: 200,
                        child: CustomPaint(painter: _DummyQrPainter()),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'WashGo Laundry',
                        style: TextStyle(
                          color: _textDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'NMID: DUMMY0000000000',
                        style: TextStyle(color: _textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: _background,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: _priceRow(
                    'Total pembayaran',
                    _formatRupiah(total),
                    bold: true,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Ini QRIS contoh (dummy). Tidak ada transaksi yang nyata.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _textMuted, fontSize: 11),
                ),
                const SizedBox(height: 18),
                _gradientButton(
                  label: 'Saya Sudah Bayar',
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    onPaid();
                  },
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text(
                    'Batal',
                    style: TextStyle(
                      color: _textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _paymentOption({
    required String value,
    required String label,
    required String desc,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final selected = _metodePembayaran == value;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? _primary.withOpacity(0.08) : _background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? _primary : Colors.transparent,
            width: 1.6,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: _primary, size: 21),
                ),
                const Spacer(),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? _primary : const Color(0xFFB0B8C5),
                  size: 22,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                color: _textDark,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              desc,
              style: const TextStyle(color: _textMuted, fontSize: 11.5),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // POP-UP PILIH VOUCHER
  // ============================================================

  Future<_VoucherInfo?> _showVoucherPickerModal({
    required _LayananInfo layanan,
    required double jumlah,
    required int subtotal,
    required String metodePengambilan,
    required _VoucherInfo? currentVoucher,
  }) {
    final kodeController = TextEditingController();
    String? errorMessage;

    return showModalBottomSheet<_VoucherInfo>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: _scoped((sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void tryApplyCode() {
              final raw = kodeController.text.trim().toUpperCase();
              if (raw.isEmpty) {
                setModalState(() {
                  errorMessage = 'Masukkan kode voucher terlebih dahulu.';
                });
                return;
              }

              final found = _daftarVoucher.where((v) => v.code == raw).toList();
              if (found.isEmpty) {
                setModalState(() {
                  errorMessage =
                      'Kode "$raw" tidak ditemukan. Coba NEWMEMBER, WASHGO10, atau ONGKIRFREE.';
                });
                return;
              }

              final v = found.first;
              final ok = _isVoucherEligible(
                voucher: v,
                layanan: layanan,
                jumlah: jumlah,
                subtotal: subtotal,
                metodePengambilan: metodePengambilan,
              );
              if (!ok) {
                setModalState(() {
                  errorMessage = _voucherIneligibleReason(
                    voucher: v,
                    layanan: layanan,
                    jumlah: jumlah,
                    subtotal: subtotal,
                    metodePengambilan: metodePengambilan,
                  );
                });
                return;
              }

              Navigator.pop(sheetContext, v);
            }

            final ringkasanJumlah = jumlah > 0
                ? 'Pesanan ${_formatJumlahSatuan(layanan.title, jumlah)} • ${layanan.title}'
                : 'Paket ${layanan.title}';

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.90,
              ),
              padding: EdgeInsets.fromLTRB(
                22,
                12,
                22,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              decoration: _bottomSheetDecoration,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _sheetHandle(),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Pilih Voucher',
                                style: TextStyle(
                                  color: _textDark,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                ringkasanJumlah,
                                style: const TextStyle(
                                  color: _textMuted,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Material(
                          color: _background,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.pop(sheetContext),
                            child: const Padding(
                              padding: EdgeInsets.all(9),
                              child: Icon(
                                Icons.close_rounded,
                                color: _textDark,
                                size: 19,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: kodeController,
                            textCapitalization: TextCapitalization.characters,
                            style: _fieldTextStyle,
                            onChanged: (_) {
                              if (errorMessage != null) {
                                setModalState(() => errorMessage = null);
                              }
                            },
                            onSubmitted: (_) => tryApplyCode(),
                            decoration: InputDecoration(
                              hintText: 'Masukkan kode voucher',
                              hintStyle: const TextStyle(
                                color: Color(0xFF9AA5B5),
                                fontSize: 13.5,
                              ),
                              prefixIcon: const Icon(
                                Icons.confirmation_number_outlined,
                                color: _primaryDark,
                                size: 21,
                              ),
                              filled: true,
                              fillColor: _background,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 15,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            onPressed: tryApplyCode,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryDark,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: const Text(
                              'Pakai',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(
                            color: _errorRed,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Voucher untukmu',
                          style: TextStyle(
                            color: _textDark,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${_daftarVoucher.length} tersedia',
                          style: const TextStyle(
                            color: _textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ..._daftarVoucher.map((voucher) {
                      final eligible = _isVoucherEligible(
                        voucher: voucher,
                        layanan: layanan,
                        jumlah: jumlah,
                        subtotal: subtotal,
                        metodePengambilan: metodePengambilan,
                      );
                      final isApplied = currentVoucher?.code == voucher.code;

                      final accentColor =
                          eligible ? voucher.color : const Color(0xFF9AA5B5);
                      final sideTint = eligible
                          ? voucher.color.withOpacity(0.11)
                          : const Color(0xFFF1F4F8);

                      String disabledText = voucher.disabledLabel;
                      if (!eligible &&
                          voucher.type == _VoucherType.freeShipping &&
                          !layanan.isPcs &&
                          jumlah >= voucher.minKg &&
                          metodePengambilan != 'Diantar Kurir') {
                        disabledText = 'Khusus Kurir';
                      }

                      return Opacity(
                        opacity: eligible ? 1.0 : 0.72,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: isApplied
                                  ? _primaryDark
                                  : eligible
                                      ? _primaryDark.withOpacity(0.28)
                                      : _line,
                              width: isApplied ? 1.8 : 1.2,
                            ),
                            boxShadow: _softShadow(0.04),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(21),
                            child: IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Container(
                                    width: 66,
                                    color: sideTint,
                                    child: Center(
                                      child: Icon(
                                        voucher.icon,
                                        color: accentColor,
                                        size: 28,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        14,
                                        13,
                                        12,
                                        13,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: eligible
                                                        ? _primary
                                                            .withOpacity(0.12)
                                                        : const Color(
                                                            0xFFEDF1F6),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  child: Text(
                                                    voucher.badge,
                                                    style: TextStyle(
                                                      color: eligible
                                                          ? _primaryDark
                                                          : _textMuted,
                                                      fontSize: 9.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      letterSpacing: 0.4,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  voucher.title,
                                                  style: TextStyle(
                                                    color: eligible
                                                        ? _textDark
                                                        : _textMuted,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  voucher.conditionText,
                                                  style: const TextStyle(
                                                    color: _textMuted,
                                                    fontSize: 11,
                                                    height: 1.35,
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  voucher.validUntil,
                                                  style: const TextStyle(
                                                    color: Color(0xFF9AA5B5),
                                                    fontSize: 10.5,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          if (eligible)
                                            ElevatedButton(
                                              onPressed: () => Navigator.pop(
                                                sheetContext,
                                                voucher,
                                              ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: _primaryDark,
                                                foregroundColor: Colors.white,
                                                elevation: 0,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                  vertical: 10,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(18),
                                                ),
                                              ),
                                              child: Text(
                                                isApplied ? 'Terpakai' : 'Pakai',
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            )
                                          else
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 11,
                                                vertical: 8,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFEDF1F6),
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                              child: Text(
                                                disabledText,
                                                style: const TextStyle(
                                                  color: _textMuted,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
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
          },
        );
      }),
    );
  }

  // ============================================================
  // POP-UP PENJELASAN LAYANAN LAUNDRY
  // ============================================================

  void _showServiceDetailModal(_LayananInfo service) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: _scoped((sheetContext) {
        Widget infoBadge(IconData icon, String label) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: service.color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: service.color),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: service.color,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        }

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.88,
          ),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          decoration: _bottomSheetDecoration,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _sheetHandle(service.color.withOpacity(0.35)),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: service.color.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        service.icon,
                        color: service.color,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service.title,
                            style: const TextStyle(
                              color: _textDark,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                _formatRupiah(service.price),
                                style: TextStyle(
                                  color: service.color,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '/${service.unit}',
                                style: const TextStyle(
                                  color: _textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: _background,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.pop(sheetContext),
                        child: const Padding(
                          padding: EdgeInsets.all(9),
                          child: Icon(
                            Icons.close_rounded,
                            color: _textDark,
                            size: 19,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  service.description,
                  style: const TextStyle(
                    color: _textMuted,
                    fontSize: 13.5,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    infoBadge(Icons.schedule_rounded, service.estimate),
                    infoBadge(
                      service.isPcs
                          ? Icons.layers_outlined
                          : Icons.scale_outlined,
                      service.minOrder,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'Yang kamu dapatkan',
                  style: TextStyle(
                    color: _textDark,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                ...service.benefits.map(
                  (benefit) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: service.color.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            color: service.color,
                            size: 14,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            benefit,
                            style: const TextStyle(
                              color: _textDark,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _gradientButton(
                  label: 'Pesan',
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _showAddOrderModal(initialPaket: service.title);
                  },
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  // ============================================================
  // POP-UP PEMILIH PAKET
  // ============================================================

  Future<String?> _showPackagePickerModal(String currentPaket) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: _scoped((sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          decoration: _bottomSheetDecoration,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sheetHandle(),
              const SizedBox(height: 18),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  'Pilih Paket Laundry',
                  style: TextStyle(
                    color: _textDark,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ..._daftarLayanan.map((layanan) {
                final selected =
                    layanan.title.toLowerCase() == currentPaket.toLowerCase();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: selected
                        ? _primary.withOpacity(0.11)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => Navigator.pop(sheetContext, layanan.title),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: layanan.color.withOpacity(0.11),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Icon(
                                layanan.icon,
                                color: layanan.color,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    layanan.title,
                                    style: const TextStyle(
                                      color: _textDark,
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    layanan.estimate,
                                    style: const TextStyle(
                                      color: _textMuted,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  _formatRupiah(layanan.price),
                                  style: TextStyle(
                                    color: layanan.color,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '/${layanan.unit}',
                                  style: const TextStyle(
                                    color: _textMuted,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                            if (selected) ...[
                              const SizedBox(width: 10),
                              Container(
                                width: 26,
                                height: 26,
                                decoration: const BoxDecoration(
                                  color: _primaryDark,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      }),
    );
  }

  // ============================================================
  // BOTTOM SHEET BUAT PESANAN LAUNDRY
  // ============================================================

  void _showAddOrderModal({String? initialPaket}) {
    if (initialPaket != null) {
      _selectedPaket = initialPaket;
    }

    if (_getLayananByName(_selectedPaket).isPcs &&
        _beratController.text.contains('.')) {
      final bulat = double.tryParse(_beratController.text.trim())?.round();
      _beratController.text =
          (bulat != null && bulat > 0) ? bulat.toString() : '';
    }

    if (_alamatController.text.trim().isEmpty && _alamatUtama.isNotEmpty) {
      _alamatController.text = _alamatUtama;
    }

    _alamatError.value = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: _scoped((sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final layanan = _getLayananByName(_selectedPaket);
            final isPcs = layanan.isPcs;
            final harga = layanan.price;
            final berat = double.tryParse(_beratController.text.trim()) ?? 0;
            final subtotal = (berat * harga).round();
            final ongkir = _metodePengambilan == 'Diantar Kurir' ? 5000 : 0;

            if (_selectedVoucher != null &&
                !_isVoucherEligible(
                  voucher: _selectedVoucher!,
                  layanan: layanan,
                  jumlah: berat,
                  subtotal: subtotal,
                  metodePengambilan: _metodePengambilan,
                )) {
              _selectedVoucher = null;
            }

            final diskonVoucher = _calculateVoucherDiscount(
              voucher: _selectedVoucher,
              layanan: layanan,
              jumlah: berat,
              subtotal: subtotal,
              ongkir: ongkir,
              metodePengambilan: _metodePengambilan,
            );
            final total = math.max(0, subtotal + ongkir - diskonVoucher);

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.92,
              ),
              padding: EdgeInsets.fromLTRB(
                24,
                12,
                24,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              decoration: _bottomSheetDecoration,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _sheetHandle(),
                    const SizedBox(height: 22),
                    const Text(
                      'Buat Pesanan Laundry',
                      style: TextStyle(
                        color: _textDark,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Isi detail cucian yang ingin kamu bersihkan.',
                      style: TextStyle(color: _textMuted, fontSize: 13.5),
                    ),
                    const SizedBox(height: 22),
                    _inputLabel('Pilih Paket Laundry'),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () async {
                        FocusScope.of(context).unfocus();
                        final chosen =
                            await _showPackagePickerModal(_selectedPaket);
                        if (chosen != null) {
                          setModalState(() {
                            _selectedPaket = chosen;
                            if (_getLayananByName(chosen).isPcs &&
                                _beratController.text.contains('.')) {
                              final bulat =
                                  double.tryParse(_beratController.text.trim())
                                      ?.round();
                              _beratController.text =
                                  (bulat != null && bulat > 0)
                                      ? bulat.toString()
                                      : '';
                            }
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: _background,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: layanan.color.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(
                                layanan.icon,
                                color: layanan.color,
                                size: 21,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    layanan.title,
                                    style: _fieldTextStyle,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${layanan.estimate} • ${_formatRupiah(layanan.price)}/${layanan.unit}',
                                    style: const TextStyle(
                                      color: _textMuted,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: _textMuted,
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _inputLabel(
                      isPcs ? 'Jumlah Cucian (pcs)' : 'Berat Cucian (kg)',
                    ),
                    TextField(
                      controller: _beratController,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: !isPcs,
                      ),
                      inputFormatters: isPcs
                          ? [
                              FilteringTextInputFormatter.digitsOnly,
                            ]
                          : [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d*'),
                              ),
                            ],
                      onChanged: (_) => setModalState(() {}),
                      style: _fieldTextStyle,
                      decoration: _inputDecoration(
                        isPcs ? 'Contoh: 2' : 'Contoh: 3.5',
                        isPcs
                            ? Icons.format_list_numbered_rounded
                            : Icons.scale_outlined,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _inputLabel('Metode Pengambilan'),
                    DropdownButtonFormField<String>(
                      value: _metodePengambilan,
                      isExpanded: true,
                      borderRadius: BorderRadius.circular(18),
                      style: _fieldTextStyle,
                      decoration: _inputDecoration(
                        'Pilih metode',
                        Icons.delivery_dining_outlined,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Diantar Kurir',
                          child: Text('Diantar ke rumah (+Rp 5.000)'),
                        ),
                        DropdownMenuItem(
                          value: 'Ambil Sendiri',
                          child: Text('Ambil sendiri (gratis)'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setModalState(() {
                            _metodePengambilan = value;
                          });
                        }
                      },
                    ),
                    if (_metodePengambilan == 'Diantar Kurir') ...[
                      const SizedBox(height: 16),
                      _inputLabel('Alamat Pengantaran'),
                      ValueListenableBuilder<bool>(
                        valueListenable: _alamatError,
                        builder: (context, showError, _) {
                          final base = _inputDecoration(
                            'Masukkan alamat lengkap',
                            Icons.location_on_outlined,
                          );
                          OutlineInputBorder redBorder() {
                            return OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: const BorderSide(
                                color: _errorRed,
                                width: 1.4,
                              ),
                            );
                          }

                          return TextField(
                            controller: _alamatController,
                            maxLines: 2,
                            style: _fieldTextStyle,
                            onChanged: (value) {
                              if (_alamatError.value &&
                                  value.trim().isNotEmpty) {
                                _alamatError.value = false;
                              }
                            },
                            decoration: base.copyWith(
                              errorText: showError
                                  ? 'Alamat belum diisi. Silakan masukkan alamat pengantaran.'
                                  : null,
                              errorMaxLines: 2,
                              errorStyle: const TextStyle(
                                color: _errorRed,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              enabledBorder:
                                  showError ? redBorder() : base.enabledBorder,
                              focusedBorder:
                                  showError ? redBorder() : base.focusedBorder,
                              errorBorder: redBorder(),
                              focusedErrorBorder: redBorder(),
                            ),
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 16),
                    _inputLabel('Catatan Tambahan (Opsional)'),
                    TextField(
                      controller: _catatanController,
                      maxLines: 2,
                      style: _fieldTextStyle,
                      decoration: _inputDecoration(
                        'Contoh: pakaian berwarna putih',
                        Icons.notes_rounded,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _inputLabel('Metode Pembayaran'),
                    Row(
                      children: [
                        Expanded(
                          child: _paymentOption(
                            value: 'Cash',
                            label: 'Cash',
                            desc: 'Bayar di outlet',
                            icon: Icons.payments_rounded,
                            onTap: () => setModalState(
                              () => _metodePembayaran = 'Cash',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _paymentOption(
                            value: 'QRIS',
                            label: 'QRIS',
                            desc: 'Scan & bayar',
                            icon: Icons.qr_code_2_rounded,
                            onTap: () => setModalState(
                              () => _metodePembayaran = 'QRIS',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _inputLabel('Voucher'),
                    if (_selectedVoucher == null)
                      CustomPaint(
                        painter: _DashedBorderPainter(
                          color: _primaryDark.withOpacity(0.55),
                          radius: 20,
                        ),
                        child: Material(
                          color: _primary.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () async {
                              FocusScope.of(context).unfocus();
                              final picked = await _showVoucherPickerModal(
                                layanan: layanan,
                                jumlah: berat,
                                subtotal: subtotal,
                                metodePengambilan: _metodePengambilan,
                                currentVoucher: _selectedVoucher,
                              );
                              if (picked != null) {
                                setModalState(() {
                                  _selectedVoucher = picked;
                                });
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 13,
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
                                    child: const Icon(
                                      Icons.confirmation_number_outlined,
                                      color: _primaryDark,
                                      size: 21,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Pakai voucher',
                                          style: TextStyle(
                                            color: _textDark,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${_daftarVoucher.length} voucher tersedia • atau masukkan kode',
                                          style: const TextStyle(
                                            color: _textMuted,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: _primaryDark,
                                    size: 22,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16A34A).withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF16A34A).withOpacity(0.55),
                            width: 1.4,
                          ),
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
                              child: const Icon(
                                Icons.check_circle_outline_rounded,
                                color: Color(0xFF16A34A),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Voucher terpakai!',
                                    style: TextStyle(
                                      color: _textDark,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${_selectedVoucher!.appliedName} • -${_formatRupiah(diskonVoucher)}',
                                    style: const TextStyle(
                                      color: Color(0xFF16A34A),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                setModalState(() {
                                  _selectedVoucher = null;
                                });
                              },
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: _errorRed,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Lepas',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _primary.withOpacity(0.10),
                            _primaryDark.withOpacity(0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        children: [
                          _priceRow(
                            berat > 0
                                ? 'Harga paket'
                                : (isPcs ? 'Harga per pcs' : 'Harga per kg'),
                            _formatRupiah(berat > 0 ? subtotal : harga),
                          ),
                          const SizedBox(height: 8),
                          _priceRow(
                            'Biaya pengantaran',
                            _formatRupiah(ongkir),
                          ),
                          if (_selectedVoucher != null &&
                              diskonVoucher > 0) ...[
                            const SizedBox(height: 8),
                            _priceRow(
                              'Diskon voucher (${_selectedVoucher!.code})',
                              '-${_formatRupiah(diskonVoucher)}',
                              valueColor: const Color(0xFF16A34A),
                              labelColor: const Color(0xFF16A34A),
                            ),
                          ],
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1, color: Color(0x22000000)),
                          ),
                          _priceRow(
                            'Estimasi total',
                            _formatRupiah(total),
                            bold: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _gradientButton(
                      label: _metodePembayaran == 'QRIS'
                          ? 'Lanjut Bayar dengan QRIS'
                          : 'Kirim Pesanan',
                      onPressed: _tambahPesanan,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }

  static const Color _errorRed = Color(0xFFD93025);

  static final TextStyle _fieldTextStyle = GoogleFonts.plusJakartaSans(
    color: _textDark,
    fontSize: 14.5,
    fontWeight: FontWeight.w600,
  );

  InputDecoration _inputDecoration(String hint, IconData icon) {
    OutlineInputBorder border(Color color, [double width = 1.4]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFB0B8C5), fontSize: 13.5),
      prefixIcon: Icon(icon, color: _primary, size: 22),
      filled: true,
      fillColor: _background,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 17,
      ),
      border: border(Colors.transparent),
      enabledBorder: border(Colors.transparent),
      focusedBorder: border(_primary),
    );
  }

  Widget _inputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          color: _textDark,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _priceRow(
    String label,
    String value, {
    bool bold = false,
    Color? labelColor,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              color: labelColor ?? (bold ? _textDark : _textMuted),
              fontSize: 13,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? (bold ? _primaryDark : _textDark),
            fontSize: bold ? 19 : 13,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // BUILD UTAMA
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return _FontScope(
      child: Scaffold(
        key: _scaffoldKey,
        drawer: _buildDrawer(),
        backgroundColor: Colors.white,
        extendBody: true,
        body: _currentIndex == 0 ? _buildHomePage() : _buildProfilePage(),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        floatingActionButton: _currentIndex == 0 ? _buildOrderFab() : null,
        bottomNavigationBar: _buildNavBar(),
      ),
    );
  }

  // ============================================================
  // DRAWER
  // ============================================================

  Widget _buildDrawer() {
    final level = _levelInfo(_pesananSaya.length);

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
                  child: Text(
                    _initials(),
                    style: const TextStyle(
                      color: _primaryDark,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  widget.userName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(level.icon, size: 15, color: Colors.white),
                    const SizedBox(width: 5),
                    Text(
                      level.name,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          item(
            icon: Icons.person_rounded,
            label: 'Profil',
            selected: _currentIndex == 1,
            onTap: () {
              Navigator.pop(context);
              setState(() => _currentIndex = 1);
            },
          ),
          item(
            icon: Icons.receipt_long_rounded,
            label: 'Pesanan',
            onTap: () {
              Navigator.pop(context);
              _showAllOrders();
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
              _confirmLogout();
            },
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 12),
        ],
      ),
    );
  }

  Widget _buildOrderFab() {
    return Padding(
      padding: const EdgeInsets.only(right: 6, bottom: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _primaryDark,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: _primaryDark.withOpacity(0.32),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => _showAddOrderModal(),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, color: Colors.white, size: 22),
                  SizedBox(width: 8),
                  Text(
                    'Pesan Laundry',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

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
              color: selected ? _primaryDark : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 21,
                  color: selected ? Colors.white : const Color(0xFF6B778C),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color:
                          selected ? Colors.white : const Color(0xFF6B778C),
                      fontSize: 13.5,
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
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
            child: Container(
              height: 68,
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: _line),
                boxShadow: [
                  BoxShadow(
                    color: _textDark.withOpacity(0.10),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  item(0, Icons.receipt_long_outlined, 'Pesanan Saya'),
                  const SizedBox(width: 6),
                  item(1, Icons.person_outline_rounded, 'Profil Saya'),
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
                'Laundry Express',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // BERANDA
  // ============================================================

  Widget _buildHomePage() {
    final orders = _pesananSaya;

    Widget hp(Widget child) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: child,
        );

    return _GradientShell(
      key: const ValueKey('home'),
      heroBase: 446,
      bottomPadding: 190,
      sheetHPad: 0,
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _brandBar(),
          const SizedBox(height: 26),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.25)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 14),
                SizedBox(width: 6),
                Text(
                  'Laundry made easy',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Halo, ${widget.userName}! 👋',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 29,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            'Cucian bersih, wangi, dan rapi tanpa ribet. Serahkan urusan laundry kepada kami!',
            style: TextStyle(
              color: Colors.white.withOpacity(0.88),
              fontSize: 13,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 18),
          const _PromoBanner(),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          hp(
            _buildSectionHeading(
              'Layanan Laundry',
              'Perawatan terbaik untuk pakaianmu',
            ),
          ),
          const SizedBox(height: 16),
          _buildServiceCatalog(),
          const SizedBox(height: 30),
          hp(
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pesanan Terbaru',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: _textDark,
                          letterSpacing: -0.4,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Pantau proses cucian kamu',
                        style: TextStyle(fontSize: 12.5, color: _textMuted),
                      ),
                    ],
                  ),
                ),
                if (orders.isNotEmpty)
                  TextButton(
                    onPressed: _showAllOrders,
                    style: TextButton.styleFrom(
                      backgroundColor: _primary.withOpacity(0.10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                    child: const Text(
                      'Lihat semua',
                      style: TextStyle(
                        color: _primaryDark,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          hp(
            orders.isEmpty
                ? _buildEmptyOrders()
                : Column(
                    children: orders.take(3).map(_buildOrderPreview).toList(),
                  ),
          ),
        ],
      ),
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

  Widget _buildServiceCatalog() {
    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        itemCount: _daftarLayanan.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final service = _daftarLayanan[index];

          return Material(
            color: service.color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(26),
            child: InkWell(
              borderRadius: BorderRadius.circular(26),
              onTap: () => _showServiceDetailModal(service),
              child: Container(
                width: 158,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: service.color.withOpacity(0.18),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Icon(service.icon, color: service.color, size: 24),
                    ),
                    const Spacer(),
                    Text(
                      service.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _textDark,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          _formatRupiah(service.price),
                          style: TextStyle(
                            color: service.color,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '/${service.unit}',
                          style: const TextStyle(
                            color: _textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyOrders() {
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
            child: const Icon(
              Icons.local_laundry_service_outlined,
              color: _primary,
              size: 38,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum Ada Pesanan',
            style: TextStyle(
              color: _textDark,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pesanan laundry kamu akan muncul di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _textMuted, fontSize: 12.5, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderPreview(TransaksiLaundry item) {
    final statusColor = _getStatusColor(item.status);
    final progress = (_statusIndex(item.status) + 1) / 5;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _line),
        boxShadow: _softShadow(0.06),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openOrderDetail(item),
          borderRadius: BorderRadius.circular(26),
          child: Padding(
            padding: const EdgeInsets.all(18),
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
                            item.id,
                            style: const TextStyle(
                              color: _textMuted,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.paket,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _textDark,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          item.status,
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
                const SizedBox(height: 18),
                TweenAnimationBuilder<double>(
                  key: ValueKey('${item.id}-${item.status}'),
                  tween: Tween(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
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
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _statusDescription(item.status),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _textMuted,
                          fontSize: 11.5,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: _textMuted,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: _background,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatJumlahSatuan(item.paket, item.beratKg),
                        style: const TextStyle(
                          color: _textMuted,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openOrderDetail(TransaksiLaundry item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LaundryOrderDetailPage(
          item: item,
          formatRupiah: _formatRupiah,
          getStatusColor: _getStatusColor,
          statusIndex: _statusIndex,
          statusDescription: _statusDescription,
        ),
      ),
    );
  }

  void _showAllOrders() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AllLaundryOrdersPage(
          orders: _pesananSaya,
          formatRupiah: _formatRupiah,
          getStatusColor: _getStatusColor,
          onOrderTap: _openOrderDetail,
        ),
      ),
    );
  }

  // ============================================================
  // PROFIL
  // ============================================================

  String _initials() {
    final parts = widget.userName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  ({
    String name,
    String? next,
    int target,
    Color color,
    IconData icon,
  }) _levelInfo(int totalPesanan) {
    if (totalPesanan >= 10) {
      return (
        name: 'Gold',
        next: null,
        target: 10,
        color: const Color(0xFFF5B301),
        icon: Icons.workspace_premium_rounded,
      );
    }
    if (totalPesanan >= 3) {
      return (
        name: 'Silver',
        next: 'Gold',
        target: 10,
        color: const Color(0xFF94A3B8),
        icon: Icons.military_tech_rounded,
      );
    }
    return (
      name: 'Member Baru',
      next: 'Silver',
      target: 3,
      color: const Color(0xFF38BDF8),
      icon: Icons.emoji_events_outlined,
    );
  }

  Widget _buildProfilePage() {
    final orders = _pesananSaya;
    final total = orders.length;
    final selesai = orders.where((o) => _statusIndex(o.status) == 4).length;
    final aktif = total - selesai;
    final pengeluaran = orders.fold<num>(0, (sum, o) => sum + o.totalHarga);

    return _GradientShell(
      key: const ValueKey('profile'),
      heroBase: 214,
      bottomPadding: 120,
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _brandBar(),
          const SizedBox(height: 22),
          _buildProfileHeader(total),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProfileStats(
            total: total,
            aktif: aktif,
            selesai: selesai,
            pengeluaran: pengeluaran,
          ),
          const SizedBox(height: 14),
          _buildLevelCard(total),
          const SizedBox(height: 28),
          _buildSectionHeading(
            'Informasi Akun',
            'Data yang dipakai untuk memudahkan pesananmu',
          ),
          const SizedBox(height: 14),
          _profileGroup([
            _profileTile(
              icon: Icons.phone_iphone_rounded,
              color: const Color(0xFF3986F6),
              title: 'Nomor HP',
              subtitle: _noHp.isEmpty ? 'Belum diisi' : _noHp,
              subtitleMuted: _noHp.isEmpty,
              trailing: _editChip(),
              onTap: _showEditPhone,
            ),
            _profileTile(
              icon: Icons.home_rounded,
              color: const Color(0xFF0D9488),
              title: 'Alamat pengantaran utama',
              subtitle: _alamatUtama.isEmpty ? 'Belum diisi' : _alamatUtama,
              subtitleMuted: _alamatUtama.isEmpty,
              trailing: _editChip(),
              onTap: _showEditAddress,
            ),
          ]),
          const SizedBox(height: 28),
          _buildSectionHeading(
            'Pengaturan',
            'Atur notifikasi sesuai kebutuhanmu',
          ),
          const SizedBox(height: 14),
          _profileGroup([
            _profileTile(
              icon: Icons.notifications_active_rounded,
              color: const Color(0xFFEA8A20),
              title: 'Notifikasi status pesanan',
              subtitle: _notifikasi
                  ? 'Aktif, kamu diberi kabar tiap status berubah'
                  : 'Nonaktif',
              trailing: Switch(
                value: _notifikasi,
                activeTrackColor: _primary,
                onChanged: (v) => setState(() => _notifikasi = v),
              ),
              onTap: () => setState(() => _notifikasi = !_notifikasi),
            ),
          ]),
          const SizedBox(height: 28),
          _buildSectionHeading(
            'Bantuan',
            'Hubungi kami jika ada kendala',
          ),
          const SizedBox(height: 14),
          _profileGroup([
            _profileTile(
              icon: Icons.chat_bubble_rounded,
              color: const Color(0xFF22A06B),
              title: 'Bantuan WhatsApp',
              subtitle: '0812-9876-5432',
              trailing: const Icon(
                Icons.copy_rounded,
                size: 18,
                color: _textMuted,
              ),
              onTap: () => _copyText('0812-9876-5432', 'Nomor WhatsApp'),
            ),
            _profileTile(
              icon: Icons.storefront_rounded,
              color: _primary,
              title: 'Alamat outlet',
              subtitle: 'Jl. Margonda Raya No. 45, Depok',
              trailing: const Icon(
                Icons.copy_rounded,
                size: 18,
                color: _textMuted,
              ),
              onTap: () => _copyText(
                'Jl. Margonda Raya No. 45, Depok',
                'Alamat outlet',
              ),
            ),
            _profileTile(
              icon: Icons.help_outline_rounded,
              color: const Color(0xFF8B5CF6),
              title: 'Pertanyaan umum',
              subtitle: 'Cara pesan, harga, dan arti status',
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: _textMuted,
              ),
              onTap: _showFaq,
            ),
            _profileTile(
              icon: Icons.info_outline_rounded,
              color: _textMuted,
              title: 'Tentang WashGo',
              subtitle: 'Versi 1.0.0',
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: _textMuted,
              ),
              onTap: () => showDialog(
                context: context,
                builder: (_) => _FontScope(
                  child: AboutDialog(
                    applicationName: 'WashGo',
                    applicationVersion: '1.0.0',
                    applicationIcon: const Icon(
                      Icons.local_laundry_service_rounded,
                      color: _primary,
                      size: 36,
                    ),
                    children: const [
                      Text(
                        'Aplikasi laundry untuk memesan dan memantau '
                        'cucianmu dengan mudah.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: OutlinedButton.icon(
              onPressed: _confirmLogout,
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

  Widget _buildProfileHeader(int totalPesanan) {
    final level = _levelInfo(totalPesanan);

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
          child: Text(
            _initials(),
            style: const TextStyle(
              color: _primaryDark,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.userName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _noHp.isEmpty ? 'Pelanggan WashGo' : _noHp,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.86),
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(level.icon, size: 15, color: level.color),
                    const SizedBox(width: 5),
                    Text(
                      level.name,
                      style: const TextStyle(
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
    required num pengeluaran,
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
                'Total pengeluaran laundry',
                style: TextStyle(color: _textMuted, fontSize: 12.5),
              ),
              Text(
                _formatRupiah(pengeluaran),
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

  Widget _buildLevelCard(int totalPesanan) {
    final level = _levelInfo(totalPesanan);
    final isMax = level.next == null;
    final progress =
        isMax ? 1.0 : (totalPesanan / level.target).clamp(0.0, 1.0);
    final sisa = level.target - totalPesanan;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _line),
        boxShadow: _softShadow(0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: level.color.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(level.icon, color: level.color, size: 26),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level ${level.name}',
                      style: const TextStyle(
                        color: _textDark,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isMax
                          ? 'Kamu sudah di level tertinggi. Terima kasih!'
                          : '$sisa pesanan lagi untuk naik ke ${level.next}',
                      style: const TextStyle(
                        color: _textMuted,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 9,
                  backgroundColor: const Color(0xFFEDF1F6),
                  valueColor: AlwaysStoppedAnimation<Color>(level.color),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _editChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: _primary.withOpacity(0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'Ubah',
        style: TextStyle(
          color: _primaryDark,
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
        ),
      ),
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
    bool subtitleMuted = false,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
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
                    style: TextStyle(
                      color:
                          subtitleMuted ? const Color(0xFFB0B8C5) : _textMuted,
                      fontSize: 11.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing,
            ],
          ],
        ),
      ),
    );
  }

  void _copyText(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    _snack('$label disalin.');
  }

  void _showEditPhone() {
    _noHpController.text = _noHp;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: _scoped((sheetContext) {
        return Container(
          padding: EdgeInsets.fromLTRB(
            24,
            12,
            24,
            MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          decoration: _bottomSheetDecoration,
          child: SingleChildScrollView(
            child: Form(
              key: _profilFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _sheetHandle(),
                  const SizedBox(height: 22),
                  const Text(
                    'Ubah Nomor HP',
                    style: TextStyle(
                      color: _textDark,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Nomor HP digunakan untuk menghubungimu terkait status pesanan.',
                    style: TextStyle(
                      color: _textMuted,
                      fontSize: 13.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  _inputLabel('Nomor HP'),
                  TextFormField(
                    controller: _noHpController,
                    autofocus: true,
                    keyboardType: TextInputType.phone,
                    style: _fieldTextStyle,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[0-9+\-\s]'),
                      ),
                    ],
                    decoration: _inputDecoration(
                      'Contoh: 0812-3456-7890',
                      Icons.phone_iphone_rounded,
                    ),
                    validator: (value) {
                      final text = (value ?? '').trim();
                      if (text.isEmpty) return null;
                      final digits = text.replaceAll(RegExp(r'\D'), '');
                      if (digits.length < 9 || digits.length > 15) {
                        return 'Nomor HP harus 9-15 digit.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  _gradientButton(
                    label: 'Simpan Nomor HP',
                    onPressed: () {
                      if (!(_profilFormKey.currentState?.validate() ?? false)) {
                        return;
                      }
                      setState(() {
                        _noHp = _noHpController.text.trim();
                      });
                      Navigator.pop(sheetContext);
                      _snack('Nomor HP disimpan.');
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  void _showEditAddress() {
    _alamatUtamaController.text = _alamatUtama;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: _scoped((sheetContext) {
        return Container(
          padding: EdgeInsets.fromLTRB(
            24,
            12,
            24,
            MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          decoration: _bottomSheetDecoration,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _sheetHandle(),
                const SizedBox(height: 22),
                const Text(
                  'Ubah Alamat Pengantaran',
                  style: TextStyle(
                    color: _textDark,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Alamat utama akan terisi otomatis saat kamu membuat pesanan.',
                  style: TextStyle(
                    color: _textMuted,
                    fontSize: 13.5,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                _inputLabel('Alamat pengantaran utama'),
                TextField(
                  controller: _alamatUtamaController,
                  autofocus: true,
                  maxLines: 3,
                  style: _fieldTextStyle,
                  decoration: _inputDecoration(
                    'Masukkan alamat lengkap',
                    Icons.home_outlined,
                  ),
                ),
                const SizedBox(height: 24),
                _gradientButton(
                  label: 'Simpan Alamat',
                  onPressed: () {
                    final alamat = _alamatUtamaController.text.trim();
                    setState(() {
                      _alamatUtama = alamat;
                      if (alamat.isNotEmpty) {
                        _alamatController.text = alamat;
                      }
                    });
                    Navigator.pop(sheetContext);
                    _snack('Alamat pengantaran disimpan.');
                  },
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  void _showFaq() {
    final faqs = <(String, String)>[
      (
        'Bagaimana cara membuat pesanan?',
        'Buka tab Pesanan Saya, tekan tombol Pesan Laundry, pilih paket, '
            'isi berat (kg) atau jumlah (pcs), dan metode pengambilan, lalu tekan Kirim Pesanan.',
      ),
      (
        'Bagaimana harga dihitung?',
        'Total = berat/jumlah cucian x harga paket (per kg atau per pcs), '
            'ditambah Rp 5.000 jika memilih diantar kurir, dikurangi diskon voucher jika ada.',
      ),
      (
        'Apa arti status pesanan?',
        'Diterima, Dicuci, Disetrika, Siap Diantar / Diambil, lalu '
            'Selesai. Kamu bisa memantaunya di halaman detail pesanan.',
      ),
      (
        'Pesananku salah, bagaimana?',
        'Hubungi Bantuan WhatsApp secepatnya agar pesanan bisa '
            'diperiksa sebelum masuk proses pencucian.',
      ),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: _scoped((sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.82,
          ),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          decoration: _bottomSheetDecoration,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sheetHandle(),
              const SizedBox(height: 20),
              const Text(
                'Pertanyaan Umum',
                style: TextStyle(
                  color: _textDark,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: faqs.map((faq) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: _background,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Theme(
                        data: Theme.of(sheetContext)
                            .copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          tilePadding:
                              const EdgeInsets.symmetric(horizontal: 16),
                          childrenPadding:
                              const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          expandedCrossAxisAlignment:
                              CrossAxisAlignment.start,
                          iconColor: _primaryDark,
                          collapsedIconColor: _textMuted,
                          title: Text(
                            faq.$1,
                            style: const TextStyle(
                              color: _textDark,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          children: [
                            Text(
                              faq.$2,
                              style: const TextStyle(
                                color: _textMuted,
                                fontSize: 12.5,
                                height: 1.55,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _confirmLogout() async {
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
            'Keluar dari akun?',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: const Text(
            'Kamu perlu masuk lagi untuk melihat pesananmu.',
          ),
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
}

// ============================================================
// HALAMAN SEMUA PESANAN
// ============================================================

class AllLaundryOrdersPage extends StatelessWidget {
  final List<TransaksiLaundry> orders;
  final String Function(num) formatRupiah;
  final Color Function(String) getStatusColor;
  final void Function(TransaksiLaundry) onOrderTap;

  const AllLaundryOrdersPage({
    super.key,
    required this.orders,
    required this.formatRupiah,
    required this.getStatusColor,
    required this.onOrderTap,
  });

  @override
  Widget build(BuildContext context) {
    return _FontScope(
      child: Scaffold(
        backgroundColor: _primaryDark,
        body: _GradientShell(
          heroBase: 150,
          bottomPadding: 40,
          hero: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _glassButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Kembali',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                'Semua Pesanan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${orders.length} pesanan',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.86),
                  fontSize: 13,
                ),
              ),
            ],
          ),
          child: orders.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text(
                      'Belum ada pesanan.',
                      style: TextStyle(color: _textMuted),
                    ),
                  ),
                )
              : Column(
                  children: orders.map((item) {
                    final color = getStatusColor(item.status);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: _line),
                        boxShadow: _softShadow(0.05),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => onOrderTap(item),
                          borderRadius: BorderRadius.circular(24),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                  child: Icon(
                                    Icons.local_laundry_service_rounded,
                                    color: color,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.id,
                                        style: const TextStyle(
                                          color: _textMuted,
                                          fontSize: 11.5,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        item.paket,
                                        style: const TextStyle(
                                          color: _textDark,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Container(
                                            width: 7,
                                            height: 7,
                                            decoration: BoxDecoration(
                                              color: color,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              item.status,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: color,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      formatRupiah(item.totalHarga),
                                      style: const TextStyle(
                                        color: _primaryDark,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: _textMuted,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ),
      ),
    );
  }
}

// ============================================================
// HALAMAN DETAIL PESANAN
// ============================================================

class LaundryOrderDetailPage extends StatelessWidget {
  final TransaksiLaundry item;
  final String Function(num) formatRupiah;
  final Color Function(String) getStatusColor;
  final int Function(String) statusIndex;
  final String Function(String) statusDescription;

  const LaundryOrderDetailPage({
    super.key,
    required this.item,
    required this.formatRupiah,
    required this.getStatusColor,
    required this.statusIndex,
    required this.statusDescription,
  });

  static const List<String> _steps = [
    'Diterima',
    'Dicuci',
    'Disetrika',
    'Siap Diantar / Diambil',
    'Selesai',
  ];

  static const List<IconData> _icons = [
    Icons.receipt_long_rounded,
    Icons.local_laundry_service_rounded,
    Icons.iron_rounded,
    Icons.local_shipping_rounded,
    Icons.check_circle_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final currentStep = statusIndex(item.status);
    final statusColor = getStatusColor(item.status);
    final isPcs = _getLayananByName(item.paket).isPcs;

    return _FontScope(
      child: Scaffold(
        backgroundColor: _primaryDark,
        body: _GradientShell(
          heroBase: 304,
          bottomPadding: 36,
          hero: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _glassButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Kembali',
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Detail Pesanan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                'Nomor pesanan',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.78),
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.id,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.25),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_icons[currentStep], color: Colors.white, size: 17),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        item.status,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                statusDescription(item.status),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Progres Cucian',
                style: TextStyle(
                  color: _textDark,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _background,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Column(
                  children: [
                    TweenAnimationBuilder<double>(
                      key: ValueKey('${item.id}-${item.status}'),
                      tween: Tween(
                        begin: 0,
                        end: (currentStep + 1) / _steps.length,
                      ),
                      duration: const Duration(milliseconds: 1100),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Tahapan selesai',
                                  style: TextStyle(
                                    color: _textMuted,
                                    fontSize: 12.5,
                                  ),
                                ),
                                Text(
                                  '${(value * 100).round()}%',
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: value,
                                minHeight: 10,
                                backgroundColor: const Color(0xFFE3E9F0),
                                valueColor:
                                    AlwaysStoppedAnimation(statusColor),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    ...List.generate(_steps.length, (index) {
                      final isDone = index <= currentStep;
                      final isCurrent = index == currentStep;
                      final color =
                          isDone ? statusColor : const Color(0xFFD0D8E3);

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 40,
                            child: Column(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 350),
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: isDone
                                        ? color.withOpacity(0.14)
                                        : Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: color,
                                      width: isCurrent ? 2 : 1,
                                    ),
                                  ),
                                  child: Icon(
                                    isDone
                                        ? _icons[index]
                                        : Icons.circle_outlined,
                                    color: color,
                                    size: 19,
                                  ),
                                ),
                                if (index != _steps.length - 1)
                                  Container(
                                    width: 2,
                                    height: 43,
                                    color: index < currentStep
                                        ? statusColor.withOpacity(0.5)
                                        : const Color(0xFFDDE3EB),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _steps[index],
                                    style: TextStyle(
                                      color: isDone ? _textDark : _textMuted,
                                      fontSize: 13.5,
                                      fontWeight: isCurrent
                                          ? FontWeight.w800
                                          : FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    isCurrent
                                        ? 'Tahap pesanan saat ini'
                                        : isDone
                                            ? 'Tahap telah dilewati'
                                            : 'Menunggu tahap sebelumnya selesai',
                                    style: const TextStyle(
                                      color: _textMuted,
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                ],
                              ),
                            ),
                          ),
                          if (isCurrent)
                            Container(
                              margin: const EdgeInsets.only(top: 3),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Saat ini',
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              _detailHeading('Informasi Laundry'),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _background,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Column(
                  children: [
                    _infoRow('Paket laundry', item.paket),
                    _infoRow(
                      isPcs ? 'Jumlah cucian' : 'Berat cucian',
                      _formatJumlahSatuan(item.paket, item.beratKg),
                    ),
                    _infoRow('Metode pengambilan', item.metodePengambilan),
                    if (item.alamat != null &&
                        item.alamat.toString().trim().isNotEmpty)
                      _infoRow('Alamat pengantaran', item.alamat!),
                    if (item.catatan != null &&
                        item.catatan.toString().trim().isNotEmpty)
                      _infoRow('Catatan', item.catatan!),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _detailHeading('Informasi Pembayaran'),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _background,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Column(
                  children: [
                    _infoRow('Status pembayaran', item.statusPembayaran),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(height: 1, color: Color(0xFFDDE3EB)),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total biaya',
                          style: TextStyle(
                            color: _textDark,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          formatRupiah(item.totalHarga),
                          style: const TextStyle(
                            color: _primaryDark,
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text(
                    'Kembali ke Pesanan',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _primaryDark,
                    side: const BorderSide(color: _primary, width: 1.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailHeading(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: _textDark,
        fontSize: 19,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                color: _textMuted,
                fontSize: 12.5,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: _textDark,
                fontSize: 12.5,
                height: 1.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
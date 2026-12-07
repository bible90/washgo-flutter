class TransaksiLaundry {
  final String id;
  final String namaPelanggan;
  final double beratKg;
  final String paket;
  final int totalHarga;
  String status; // 'Diterima', 'Dicuci', 'Disetrika', 'Siap Diantar / Diambil', 'Selesai'
  String statusPembayaran;
  final String metodePengambilan; // 'Diantar Kurir' atau 'Ambil Sendiri'
  final String? alamat;
  final String? catatan;
  final DateTime tanggal;

  TransaksiLaundry({
    required this.id,
    required this.namaPelanggan,
    required this.beratKg,
    required this.paket,
    required this.totalHarga,
    required this.status,
    this.statusPembayaran = 'Belum Bayar',
    required this.metodePengambilan,
    this.alamat,
    this.catatan,
    DateTime? tanggal,
  }) : tanggal = tanggal ?? DateTime.now();
}
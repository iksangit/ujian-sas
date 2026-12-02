import 'package:flutter/material.dart';
import 'package:uang_saku_iksan/data/riwayat_data.dart';
import 'package:uang_saku_iksan/utils/format_rupiah.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  late Future<List<Map<String, dynamic>>> _riwayatFuture;

  @override
  void initState() {
    super.initState();
    _muatRiwayat();
    RiwayatData.revision.addListener(_riwayatBerubah);
  }

  @override
  void dispose() {
    RiwayatData.revision.removeListener(_riwayatBerubah);
    super.dispose();
  }

  void _muatRiwayat() {
    _riwayatFuture = RiwayatData.getDaftarRiwayat();
  }

  void _riwayatBerubah() {
    if (!mounted) return;
    setState(_muatRiwayat);
  }

  double _hitungSaldo(List<Map<String, dynamic>> riwayat) {
    var saldo = 0.0;
    for (final transaksi in riwayat) {
      final total = transaksi['total'];
      if (total is! num) continue;
      if (transaksi['jenis'] == 'Pengeluaran') {
        saldo -= total.toDouble();
      } else {
        saldo += total.toDouble();
      }
    }
    return saldo;
  }

  String _formatTanggal(dynamic value) {
    if (value is! String) return '-';
    final tanggal = DateTime.tryParse(value);
    if (tanggal == null) return value;
    final local = tanggal.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Perhitungan'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _riwayatFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Riwayat gagal dimuat.'),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => setState(_muatRiwayat),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final riwayat = snapshot.data ?? const [];
          if (riwayat.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada riwayat perhitungan',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          final saldo = _hitungSaldo(riwayat);
          final transaksiTerbaru = riwayat.reversed.toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Saldo saat ini',
                        style: TextStyle(fontSize: 16, color: Colors.black87),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formatRupiah(saldo),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Transaksi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...transaksiTerbaru.map(_buildTransaksi),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTransaksi(Map<String, dynamic> data) {
    final jenis = data['jenis'] == 'Pengeluaran' ? 'Pengeluaran' : 'Pemasukan';
    final isPengeluaran = jenis == 'Pengeluaran';
    final uangHari = data['uangHari'] is num
        ? (data['uangHari'] as num).toDouble()
        : 0.0;
    final jumlahHari = data['jumlahHari'] is num
        ? (data['jumlahHari'] as num).toInt()
        : 0;
    final total = data['total'] is num
        ? (data['total'] as num).toDouble()
        : 0.0;
    final kategori = data['kategori'] is String
        ? data['kategori'] as String
        : '-';
    final warna = isPengeluaran ? Colors.red : const Color(0xFF2E7D32);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  jenis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: warna,
                  ),
                ),
                Text(
                  '${isPengeluaran ? '-' : '+'}${formatRupiah(total)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: warna,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _formatTanggal(data['tanggal']),
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const Divider(height: 20),
            _barisRincian('Uang harian', formatRupiah(uangHari)),
            _barisRincian('Jumlah hari', '$jumlahHari'),
            _barisRincian('Kategori', kategori),
          ],
        ),
      ),
    );
  }

  Widget _barisRincian(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(color: Colors.black87)),
        ],
      ),
    );
  }
}

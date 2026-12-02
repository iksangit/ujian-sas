import 'package:flutter/material.dart';
import 'package:uang_saku_iksan/utils/perhitungan.dart';
import 'package:uang_saku_iksan/utils/format_rupiah.dart';

class HasilPage extends StatelessWidget {
  const HasilPage({super.key});

  @override
  Widget build(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments;
    if (arguments is! Map<String, dynamic>) {
      return _halamanDataTidakValid(context);
    }

    final totalValue = arguments['total'];
    final kategoriValue = arguments['kategori'];
    final jumlahHariValue = arguments['jumlahHari'];
    final uangHariValue = arguments['uangHari'];
    final jenisTransaksiValue = arguments['jenis'];
    if (totalValue is! num ||
        kategoriValue is! String ||
        jumlahHariValue is! int ||
        uangHariValue is! num ||
        jenisTransaksiValue is! String ||
        !totalValue.toDouble().isFinite ||
        !uangHariValue.toDouble().isFinite ||
        jumlahHariValue < 1) {
      return _halamanDataTidakValid(context);
    }

    final double total = totalValue.toDouble();
    final String kategori = kategoriValue;
    final int jumlahHari = jumlahHariValue;
    final double uangHari = uangHariValue.toDouble();
    final String jenisTransaksi = jenisTransaksiValue;

    final List<String> rincianHari = [];
    double totalKumulatif = 0;

    for (int i = 1; i <= jumlahHari; i++) {
      totalKumulatif = hitungTotal(uangHari, i);
      rincianHari.add('Hari $i: ${formatRupiah(totalKumulatif)}');
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Perhitungan'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ringkasan Perhitungan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total $jenisTransaksi',
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),
                Text(
                  formatRupiah(total),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Kategori',
                  style: TextStyle(fontSize: 16, color: Colors.black87),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: kategori == 'Besar'
                        ? Colors.red[100]
                        : kategori == 'Cukup'
                        ? Colors.orange[100]
                        : Colors.green[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    kategori,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: kategori == 'Besar'
                          ? Colors.red[800]
                          : kategori == 'Cukup'
                          ? Colors.orange[800]
                          : Colors.green[800],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Jumlah Hari',
                  style: TextStyle(fontSize: 16, color: Colors.black87),
                ),
                Text(
                  '$jumlahHari',
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Rincian Harian:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            ...rincianHari.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(
                      Icons.remove_circle_outline,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(140, 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text('Kembali'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _halamanDataTidakValid(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Perhitungan'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Data hasil tidak tersedia. Silakan hitung transaksi terlebih dahulu.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

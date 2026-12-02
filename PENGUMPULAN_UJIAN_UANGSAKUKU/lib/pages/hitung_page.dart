import 'package:flutter/material.dart';
import 'package:uang_saku_iksan/data/riwayat_data.dart';
import 'package:uang_saku_iksan/utils/perhitungan.dart';
import 'package:uang_saku_iksan/utils/format_rupiah.dart';

class HitungPage extends StatefulWidget {
  const HitungPage({super.key});

  @override
  State<HitungPage> createState() => _HitungPageState();
}

class _HitungPageState extends State<HitungPage> {
  final _controllerUangHari = TextEditingController();
  final _controllerJumlahHari = TextEditingController();
  double _total = 0;
  String _kategori = '';
  int _jumlahHari = 0;
  String _jenisTransaksi = 'Pemasukan';
  bool _sudahHitung = false;
  bool _sedangMenyimpan = false;

  void _hitungSetoran() {
    final uangHari = _parseUang(_controllerUangHari.text);
    final jumlahHari = int.tryParse(_controllerJumlahHari.text.trim());
    if (uangHari == null ||
        !uangHari.isFinite ||
        uangHari <= 0 ||
        jumlahHari == null ||
        jumlahHari <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan jumlah uang dan hari yang valid.'),
        ),
      );
      return;
    }

    setState(() {
      _total = hitungTotal(uangHari, jumlahHari);
      _kategori = tentukanKategori(uangHari);
      _jumlahHari = jumlahHari;
      _sudahHitung = true;
    });
  }

  double? _parseUang(String input) {
    var normalized = input
        .trim()
        .replaceAll(RegExp(r'rp', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s'), '');
    if (normalized.contains(',') && normalized.contains('.')) {
      if (normalized.lastIndexOf(',') > normalized.lastIndexOf('.')) {
        normalized = normalized.replaceAll('.', '').replaceAll(',', '.');
      } else {
        normalized = normalized.replaceAll(',', '');
      }
    } else if (normalized.contains(',')) {
      normalized = normalized.replaceAll(',', '.');
    } else if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(normalized)) {
      normalized = normalized.replaceAll('.', '');
    }
    return double.tryParse(normalized);
  }

  Future<void> _simpanDanLihatHasil() async {
    if (_sedangMenyimpan || !_sudahHitung) return;

    final uangHari = _parseUang(_controllerUangHari.text);
    if (uangHari == null) return;

    setState(() {
      _sedangMenyimpan = true;
    });

    final tanggal = DateTime.now().toIso8601String();
    final dataTransaksi = <String, dynamic>{
      'tanggal': tanggal,
      'jenis': _jenisTransaksi,
      'uangHari': uangHari,
      'jumlahHari': _jumlahHari,
      'total': _total,
      'kategori': _kategori,
    };

    try {
      await RiwayatData.tambahRiwayat(dataTransaksi);
    } catch (error, stackTrace) {
      debugPrint('Gagal menyimpan transaksi: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _sedangMenyimpan = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Transaksi gagal disimpan: $error')),
      );
      return;
    }

    if (!mounted) return;
    setState(() {
      _sedangMenyimpan = false;
    });
    await Navigator.pushNamed(context, '/hasil', arguments: dataTransaksi);
  }

  @override
  void dispose() {
    _controllerUangHari.dispose();
    _controllerJumlahHari.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hitung Uang Saku'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(size < 600 ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Masukkan uang harian dan jumlah hari',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                initialValue: _jenisTransaksi,
                decoration: const InputDecoration(
                  labelText: 'Jenis transaksi',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Pemasukan',
                    child: Text('Pemasukan'),
                  ),
                  DropdownMenuItem(
                    value: 'Pengeluaran',
                    child: Text('Pengeluaran'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _jenisTransaksi = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: size < 600 ? 100 : 120,
                    child: TextField(
                      controller: _controllerUangHari,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Uang harian (Rp)',
                        hintText: 'Contoh: 100000',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: size < 600 ? 100 : 120,
                    child: TextField(
                      controller: _controllerJumlahHari,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Jumlah hari',
                        hintText: 'Masukkan jumlah hari',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _hitungSetoran,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text('Hitung'),
              ),
              const SizedBox(height: 24),
              if (_sudahHitung || _total > 0) ...[
                Card(
                  margin: const EdgeInsets.only(top: 16),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hasil Perhitungan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(color: Colors.black87),
                            ),
                            Text(
                              formatRupiah(_total),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Kategori',
                              style: TextStyle(color: Colors.black87),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _kategori == 'Besar'
                                    ? Colors.red[100]
                                    : _kategori == 'Cukup'
                                    ? Colors.orange[100]
                                    : Colors.green[100],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _kategori,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: _kategori == 'Besar'
                                      ? Colors.red[800]
                                      : _kategori == 'Cukup'
                                      ? Colors.orange[800]
                                      : Colors.green[800],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Jumlah Hari',
                              style: TextStyle(color: Colors.black87),
                            ),
                            Text(
                              _jumlahHari.toString(),
                              style: const TextStyle(color: Colors.black87),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _sedangMenyimpan ? null : _simpanDanLihatHasil,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: _sedangMenyimpan
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Lihat Hasil'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

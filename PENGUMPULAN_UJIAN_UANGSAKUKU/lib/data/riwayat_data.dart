import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class RiwayatData {
  static const storageChannel = MethodChannel(
    'com.iksan.uangsakuku/transactions',
  );
  @visibleForTesting
  static bool? useAndroidStorageForTesting;
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);
  static List<Map<String, dynamic>> _nonAndroidRiwayat = [];

  static bool get _useAndroidStorage =>
      useAndroidStorageForTesting ??
      (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  static Future<List<Map<String, dynamic>>> getDaftarRiwayat() async {
    final String storedData;
    if (_useAndroidStorage) {
      storedData =
          await storageChannel.invokeMethod<String>('readTransactions') ?? '[]';
    } else {
      storedData = jsonEncode(_nonAndroidRiwayat);
    }

    if (storedData.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(storedData);
    if (decoded is! List) {
      throw const FormatException('Data riwayat bukan sebuah daftar.');
    }

    return decoded.map((entry) {
      if (entry is! Map) {
        throw const FormatException('Data transaksi tidak valid.');
      }
      return Map<String, dynamic>.from(entry);
    }).toList();
  }

  static Future<void> tambahRiwayat(Map<String, dynamic> data) async {
    final riwayat = await getDaftarRiwayat();
    riwayat.add(Map<String, dynamic>.from(data));
    final storedData = jsonEncode(riwayat);

    if (_useAndroidStorage) {
      final berhasilDisimpan = await storageChannel.invokeMethod<bool>(
        'writeTransactions',
        {'data': storedData},
      );
      if (berhasilDisimpan != true) {
        throw StateError('Transaksi gagal disimpan ke penyimpanan lokal.');
      }
    } else {
      _nonAndroidRiwayat = riwayat;
    }
    revision.value++;
  }
}

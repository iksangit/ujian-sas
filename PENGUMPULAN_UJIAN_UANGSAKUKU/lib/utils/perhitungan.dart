double hitungTotal(double uangHari, int jumlahHari) {
  return uangHari * jumlahHari;
}

String tentukanKategori(double uangHari) {
  if (uangHari >= 20000) {
    return 'Besar';
  } else if (uangHari >= 10000) {
    return 'Cukup';
  } else {
    return 'Kecil';
  }
}
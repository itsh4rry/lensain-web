# Lensa.in

Aplikasi toko kacamata berbasis Java 17, Jakarta Servlet 6, JSP, Maven, dan MySQL.

## Menjalankan

1. Siapkan Java 17+, Maven, MySQL 8+, dan server servlet yang mendukung Jakarta Servlet 6 (misalnya Tomcat 10.1+).
2. Buat skema awal dengan `mysql -u root -p < database/schema.sql`, lalu opsional isi katalog awal dengan `mysql -u root -p < database/seed-products.sql` (katalog **50 produk + 6 kategori** juga di-seed otomatis oleh aplikasi saat pertama kali diakses).
3. Atur koneksi lewat environment: `LENSAIN_DB_URL`, `LENSAIN_DB_USER`, `LENSAIN_DB_PASSWORD`. Nilai bawaan lokal adalah `jdbc:mysql://127.0.0.1:3306/lensa_in_db...`, user `root`, password kosong.
4. Jalankan pengujian otomatis dengan `mvn test`, lalu kemas aplikasi dengan `mvn package` dan deploy `target/LensaIn.war` ke server.
5. Daftarkan akun `admin@gmail.com` melalui situs, lalu jalankan `database/promote-admin.sql` di database `lensa_in_db`. Jika memakai email lain, ubah email pada query sebelum menjalankannya. Keluar lalu masuk kembali agar sesi memuat role `ADMIN`.

## Fitur

- **Katalog & Smart Search 5 Kriteria**: 50 koleksi produk (46 kacamata — termasuk 15 seri Luxury dan 15 Ultra Limited Edition — serta 4 aksesoris), pencarian cerdas berdasarkan nama, bentuk, warna, jenis kelamin, dan penggunaan, rekomendasi otomatis, filter kategori/bentuk frame, sorting, dan detail produk dengan variasi.
- **SPK / DSS Metode SAW**: Asisten rekomendasi kacamata berbasis Simple Additive Weighting dengan 4 kriteria dan tabel normalisasi matriks transparan.
- **Virtual Try-On Studio**: 46 model kacamata, Mode Kamera Live (AI Face Tracking), Simulasi 4 Bentuk Wajah, Upload Foto, penyesuaian posisi/ukuran/kemiringan/tint, dan simpan foto PNG.
- **Wishlist Interaktif & Pemutar Musik**: Simpan produk favorit per browser serta audio latar yang persisten antar halaman.
- **Autentikasi & Belanja**: Registrasi/login BCrypt, keranjang sesi, checkout dengan pilihan alamat tersimpan & pemotongan stok atomik, upload bukti pembayaran Transfer Bank, serta riwayat pesanan lengkap dengan rincian item.
- **Panel Admin**: Tambah & edit produk, unggah/ganti foto katalog (tersimpan persisten di luar WAR), ubah stok, arsipkan/aktifkan produk, pratinjau & verifikasi bukti pembayaran, serta kelola status pesanan (`PENDING_PAYMENT`, `PROCESSING`, `SHIPPED`, `COMPLETED`, `CANCELLED` dengan pengembalian stok otomatis) dan status pembayaran (`UNPAID`, `WAITING_VERIFICATION`, `PAID`, `REFUNDED`, `FAILED`).

## Konfigurasi

- **Database**: `DBConnection` membaca system properties `lensain.db_url`, `lensain.db_user`, `lensain.db_password`, lalu environment `LENSAIN_DB_URL`, `LENSAIN_DB_USER`, `LENSAIN_DB_PASSWORD`. Jangan menaruh kredensial produksi dalam source control.
- **Direktori Upload Persisten**: `UploadStorageHelper` membaca system property `lensain.upload_dir` atau environment `LENSAIN_UPLOAD_DIR` (bawaan: `~/.lensain-data/uploads`) untuk menyimpan foto produk unggahan admin dan bukti pembayaran agar tidak hilang saat redeploy WAR.

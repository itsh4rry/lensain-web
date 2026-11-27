# Panduan Hosting Lensa.in (Railway & Render)

Proyek ini sudah dilengkapi `Dockerfile`, `docker/entrypoint.sh`, `.dockerignore`, dan `database/schema-cloud.sql` sehingga siap langsung di-deploy ke **Railway** (rekomendasi) maupun **Render + Aiven (Gratis)**.

---

## Persiapan Awal: Upload ke GitHub
1. Buat repository baru di GitHub (misalnya `lensain-web`, boleh *Private*).
2. Upload isi folder `LensaIn-Starter` ke GitHub (cukup `pom.xml`, `Dockerfile`, `.dockerignore`, `docker/`, `database/`, dan `src/` — file `.docx/.pdf/.pptx/.zip` tidak perlu ikut di-upload).

---

## Opsi A: Hosting di Railway (Paling Simpel & Stabil — ~$5/bulan)

1. Buka [railway.app](https://railway.app), login dengan GitHub, klik **New Project → Deploy from GitHub repo**, lalu pilih repo `lensain-web`.
2. Di dalam project yang sama, klik **+ New → Database → Add MySQL**.
3. **Import Skema Tabel**:
   * Klik layanan **MySQL** → tab **Data** atau salin kredensial dari tab **Variables** (`MYSQLHOST`, `MYSQLPORT`, `MYSQLDATABASE`, `MYSQLUSER`, `MYSQLPASSWORD`).
   * Jalankan isi file `database/schema-cloud.sql` ke database tersebut (via Railway Query/MySQL Workbench/DBeaver/CLI):
     ```bash
     mysql -h <MYSQLHOST> -P <MYSQLPORT> -u <MYSQLUSER> -p<MYSQLPASSWORD> <MYSQLDATABASE> < database/schema-cloud.sql
     ```
4. **Tambah Volume Persisten** (agar foto unggahan admin & bukti bayar tidak hilang saat redeploy):
   * Klik layanan web **LensaIn** → tab **Volumes → Add Volume** → isi Mount Path:
     ```
     /data/lensain-uploads
     ```
5. **Atur Variables** di layanan web **LensaIn** → tab **Variables**:
   ```env
   LENSAIN_DB_URL=jdbc:mysql://${{MySQL.MYSQLHOST}}:${{MySQL.MYSQLPORT}}/${{MySQL.MYSQLDATABASE}}?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Jakarta
   LENSAIN_DB_USER=${{MySQL.MYSQLUSER}}
   LENSAIN_DB_PASSWORD=${{MySQL.MYSQLPASSWORD}}
   LENSAIN_UPLOAD_DIR=/data/lensain-uploads
   ```
6. **Aktifkan Domain HTTPS**:
   * Di layanan web **LensaIn** → tab **Settings → Networking → Generate Domain**.
   * Buka URL `https://xxxx.up.railway.app/` — 50 produk katalog akan otomatis ter-seed pada akses pertama!

---

## Opsi B: Hosting Gratis Total (Render + Aiven MySQL — Rp0)

1. **Buat MySQL Gratis di Aiven**:
   * Daftar di [aiven.io](https://aiven.io) → **Create Service → MySQL → Free Plan**.
   * Catat `Host`, `Port`, `Database Name` (`defaultdb`), `User`, dan `Password`.
   * Import `database/schema-cloud.sql` ke database `defaultdb`.
2. **Deploy Web di Render**:
   * Buka [render.com](https://render.com) → **New + → Web Service** → pilih repo GitHub `lensain-web`.
   * **Runtime**: `Docker` (otomatis mendeteksi `Dockerfile`), **Instance Type**: `Free`.
   * Tambahkan **Environment Variables**:
     ```env
     LENSAIN_DB_URL=jdbc:mysql://<AIVEN_HOST>:<AIVEN_PORT>/defaultdb?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Jakarta&sslMode=REQUIRED
     LENSAIN_DB_USER=<AIVEN_USER>
     LENSAIN_DB_PASSWORD=<AIVEN_PASSWORD>
     LENSAIN_UPLOAD_DIR=/data/lensain-uploads
     ```
   * Klik **Create Web Service** dan tunggu build selesai (±3–5 menit). Akses langsung lewat link `https://xxxx.onrender.com/`.

---

## Langkah Terakhir: Mengaktifkan Akun Admin
1. Buka situs yang sudah online → daftar akun baru di `/register` (misalnya `admin@gmail.com`).
2. Jalankan query berikut di database MySQL hosting:
   ```sql
   UPDATE users SET role = 'ADMIN' WHERE email = 'admin@gmail.com';
   ```
3. Logout lalu login kembali agar tombol & akses `/admin` aktif.

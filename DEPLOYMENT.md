# Deployment MA Miftahul Ulum Sucolor

Paket berisi website publik dan portal madrasah (React + Vite), skema Supabase, panduan deployment, serta file mini installer RDM yang ditempatkan terpisah.

## 1. Siapkan Supabase

1. Buat project Supabase baru khusus MA Miftahul Ulum Sucolor.
2. Buka **SQL Editor**.
3. Untuk database baru/kosong, jalankan seluruh isi `supabase/schema.sql` satu kali.
4. Jika database website sebelumnya sudah menjalankan `schema.sql` versi awal, JANGAN jalankan ulang schema penuh. Jalankan hanya `supabase/migrations/20261209_academic_modules.sql`.
5. Buka **Authentication → Users → Add user**, buat akun administrator pertama dengan email dan password yang dikelola madrasah.
6. Jadikan akun tersebut administrator pertama melalui SQL Editor (ganti email dengan email yang benar):

```sql
update public.profiles
set role = 'admin', full_name = 'Administrator MA Miftahul Ulum'
where email = 'EMAIL-ADMIN-MADRASAH';
```

7. Ambil **Project URL** dan **Publishable key** (atau legacy `anon` key) dari Supabase. Jangan pernah memasukkan `service_role` key ke frontend atau Vercel.

### Membuat akun guru/siswa/orang tua

Buat akun di **Authentication → Users → Add user**. Profil otomatis dibuat dengan peran awal `siswa`. Administrator dapat mengubah peran pada menu **Akun Pengguna**. Untuk menghubungkan akun orang tua dengan siswa, gunakan menu **Relasi Orang Tua** setelah kedua akun dan data siswa dibuat. Akses orang tua ke data siswa, presensi, nilai, dan tagihan diberikan melalui relasi tersebut.

## 2. Jalankan lokal (opsional)

1. Ekstrak ZIP.
2. Salin `.env.example` menjadi `.env`.
3. Isi `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`, dan `VITE_RDM_URL` (jika RDM sudah terpasang).
4. Jalankan:

```bash
npm install
npm run dev
```

Tanpa konfigurasi Supabase, website tampil dalam **mode pratinjau**. Klik Login Portal → Pratinjau Portal Demo untuk membuka dashboard administrator contoh. Data demo bersifat sementara di browser dan bukan data resmi madrasah.

## 3. Deploy website publik dan portal ke Vercel

1. Buat repository GitHub baru, lalu unggah isi folder proyek (bukan folder pembungkus ZIP).
2. Login ke Vercel dan pilih **Add New → Project**; impor repository tersebut.
3. Framework preset: **Vite**. Build Command: `npm run build`. Output Directory: `dist`.
4. Tambahkan Environment Variables untuk Production:
   - `VITE_SUPABASE_URL` = Project URL Supabase.
   - `VITE_SUPABASE_ANON_KEY` = Publishable key / legacy anon key Supabase.
   - `VITE_RDM_URL` = URL instalasi RDM madrasah (kosongkan sampai RDM siap).
5. Klik Deploy. Vercel menyediakan subdomain gratis `*.vercel.app`. Nama `mamiftahululum-sucolor.vercel.app` hanya dapat dipakai apabila masih tersedia.
6. Pada Supabase → Authentication → URL Configuration, atur **Site URL** dan **Redirect URLs** ke domain Vercel yang benar-benar diberikan.
7. Pastikan URL HTTPS bisa dibuka dari HP dan komputer.

## 4. Pasang RDM Kemenag secara terpisah

RDM v4 tidak berjalan di Vercel. Gunakan hosting/VPS yang mendukung PHP dan ionCube Loader. File dari pemilik madrasah ada di `rdm-installer/index.php`; petunjuknya ada di `rdm-installer/README.md`.

Sesuai konfigurasi installer yang diberikan: PHP 7.4–8.4, ionCube Loader aktif (versi 15+ disarankan), ekstensi ZIP dan cURL serta ekstensi PHP yang tercantum di installer, dan folder tujuan harus writable. Gunakan domain/subdomain terpisah, misalnya `rdm.domain-madrasah.sch.id`. Ikuti alur installer hingga konfigurasi database RDM selesai.

Setelah alamat RDM siap, isi `VITE_RDM_URL` di Vercel dan lakukan redeploy. Portal hanya menyediakan tautan/akses ke RDM; login dan database RDM tetap terpisah. Tidak ada klaim sinkronisasi otomatis karena file installer yang disediakan tidak memuat dokumentasi API integrasi.

## 5. Modul yang tersedia

- Website publik: beranda, profil dinamis, akademik, berita/pengumuman, galeri, agenda, PPDB online, kontak.
- Akun: administrator, operator, kepala madrasah, waka kurikulum, guru mapel, wali kelas, guru BK, bendahara, pustakawan, siswa, orang tua/wali.
- Data madrasah: siswa, guru, kelas, mapel, jadwal, akun pengguna, relasi orang tua.
- Akademik: kurikulum/semester, presensi, jurnal mengajar, tugas/materi, ujian, komponen asesmen, nilai asesmen, input nilai, E-Rapor pendamping, detail nilai rapor, buku induk, prestasi, kenaikan/kelulusan.
- Administrasi: PPDB, tagihan, perpustakaan, pengumuman, berita, galeri, agenda, pesan, laporan/audit, pengaturan RDM.
- Tabel operasional menggunakan Supabase Row Level Security. Akses orang tua ditautkan secara eksplisit melalui `parent_student_links`.

## 6. Pemeriksaan sebelum diumumkan

- Isi identitas resmi: NPSN, alamat lengkap, nomor telepon, email, visi, misi, nama kepala madrasah, dan tahun berdiri.
- Buat akun nyata dan tetapkan peran sesuai SK/tugas.
- Isi master siswa, guru, kelas, mapel, dan tahun/semester aktif.
- Uji PPDB dan pastikan data masuk ke tabel `ppdb_applications`.
- Uji pembatasan hak akses dengan masing-masing jenis akun.
- Hubungkan relasi orang tua ke siswa yang benar.
- Uji pencetakan/ekspor data dan prosedur backup.
- Hapus semua data contoh/uji sebelum situs diumumkan.

## Catatan penting

Modul E-Rapor/Buku Induk pada portal ini merupakan modul administrasi akademik pendamping yang disiapkan dengan struktur periode semester, asesmen, nilai per mata pelajaran, validasi rapor, dan arsip riwayat siswa. Ini bukan pengganti/duplikasi aplikasi RDM resmi. Gunakan RDM Kemenag sebagai sistem rapor resmi madrasah; integrasi data langsung hanya dapat diaktifkan bila tersedia mekanisme resmi dan akses yang diizinkan.

# Installer RDM v4 — file referensi madrasah

`index.php` di folder ini adalah mini installer yang dikirim oleh pengelola MA Miftahul Ulum Sucolor. File ini bukan bagian dari aplikasi React dan tidak dijalankan di Vercel.

## Cara pemasangan terpisah
1. Siapkan hosting/VPS PHP khusus RDM dan domain/subdomain HTTPS, misalnya `rdm.domain-madrasah.sch.id`.
2. Pastikan versi PHP, ionCube Loader, ekstensi PHP, cURL, ZIP, dan izin folder memenuhi hasil pemeriksaan installer. Berdasarkan konfigurasi file yang dikirim: PHP 7.4–8.4; ionCube Loader aktif (versi 15+ disarankan); ekstensi ZIP/cURL dan daftar ekstensi PHP yang ditetapkan harus aktif.
3. Pastikan folder tujuan benar-benar folder kosong yang disiapkan untuk instalasi RDM. Cadangkan data terlebih dahulu bila bukan instalasi baru.
4. Unggah `index.php` ini ke folder tersebut, lalu buka melalui browser menggunakan HTTPS.
5. Ikuti pemeriksaan server, unduh paket resmi melalui installer, ekstrak, lalu lanjutkan ke proses konfigurasi database RDM.
6. Setelah instalasi selesai, verifikasi akses RDM dan kebijakan backup. Jangan membagikan kredensial database atau akun RDM.

Installer mengunduh paket dari alamat unduhan yang sudah ditetapkan di dalam file sumber. Tinjau perubahan versi dan ketentuan resmi RDM sebelum menjalankan installer. Jangan mengubah paket atau menaruh kredensial di file frontend.

## Hubungkan ke website publik
Setelah RDM berhasil dipasang, isi `VITE_RDM_URL` di pengaturan Environment Variables Vercel dengan URL RDM yang benar. Redeploy website. Tombol RDM di portal akan mengarah ke alamat tersebut. Login, database, dan operasional RDM tetap terpisah dari Supabase.

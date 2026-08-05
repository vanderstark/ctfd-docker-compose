# CTFd Docker Compose

Deploy **CTFd** — platform hosting kompetisi CTF (Capture The Flag) open
source — menggunakan Docker Compose, berbasis image resmi CTFd, untuk
dijalankan di Ubuntu 24.04 LTS (atau OS Linux lain yang support Docker).

## Apa Bedanya CTFd dengan Repo `ctf-lab-docker-compose`

| | `ctf-lab-docker-compose` | `ctfd-docker-compose` (repo ini) |
|---|---|---|
| Fungsi | Target latihan yang di-serang (DVWA, Juice Shop, dll) | Platform untuk **membuat & host CTF sendiri** |
| Yang login | Individu (Bos sendiri) | Peserta CTF (tim/individu) |
| Fitur utama | Kerentanan siap eksploitasi | Challenge management, scoreboard, leaderboard, teams |
| Cocok untuk | Belajar teknik pentest sendiri | Menjalankan event CTF untuk tim/lab AI OSINT akademi kepolisian |

**Keduanya saling melengkapi**: Bos bisa pakai `ctf-lab-docker-compose`
untuk latihan pribadi, dan CTFd (repo ini) untuk **menyelenggarakan**
kompetisi/latihan terstruktur bagi tim/taruna, misalnya di project AI
OSINT lab Bos.

## Fitur CTFd

- **Challenge Management** — buat challenge kategori Web, Crypto, Pwn,
  Reverse, Forensics, dll — dengan flag, hint, dan file attachment
- **Scoreboard & Leaderboard** — real-time, per individu atau tim
- **Team Mode** — peserta bisa daftar sebagai tim
- **Plugin System** — bisa diperluas (dynamic scoring, dsb)
- **Admin Panel** — kelola challenge, user, submission, statistik

## Struktur Repo

```
ctfd-docker-compose/
├── docker-compose.yml
├── .env.example        # salin jadi .env, isi kredensial
└── generate-env.sh      # script bantu generate .env dengan password random
```

## Komponen

| Service | Image | Fungsi |
|---|---|---|
| `ctfd` | `ctfd/ctfd:latest` | Aplikasi utama CTFd (Web UI + API) |
| `db` | `mariadb:10.11` | Database |
| `cache` | `redis:4` | Session & rate limiting |

## Prasyarat

- Docker Engine + Docker Compose plugin v2
  ```bash
  curl -fsSL https://get.docker.com | sudo sh
  sudo usermod -aG docker $USER   # logout/login setelah ini
  ```
- Minimal spek: 2 vCPU, 2GB RAM, 10GB disk (bisa lebih besar tergantung
  jumlah peserta & ukuran file challenge yang di-upload)

## Cara Pakai

```bash
git clone <url-repo-ini>
cd ctfd-docker-compose

# 1. Generate .env dengan kredensial random
chmod +x generate-env.sh
bash generate-env.sh

# 2. Jalankan
docker compose up -d

# 3. Cek status
docker compose ps
docker compose logs -f ctfd

# 4. Akses Web UI — setup wizard otomatis muncul
#    http://localhost:8000
```

## Setup Awal (Wizard)

Berbeda dari beberapa stack sebelumnya, CTFd **punya setup wizard
lengkap langsung dari Web UI** (tidak perlu setup manual database):

1. Buka `http://localhost:8000`
2. Isi nama event CTF, deskripsi
3. Buat akun admin pertama (username, email, password)
4. Pilih mode: **User Mode** (individu) atau **Teams Mode**
5. Atur waktu mulai/selesai kompetisi (opsional, bisa diatur nanti)
6. Selesai — langsung bisa mulai buat challenge

## Membuat Challenge Pertama

1. Login sebagai admin, buka menu **Admin Panel > Challenges**
2. Klik **Create Challenge**
3. Isi:
   - Nama & deskripsi challenge
   - Kategori (Web, Crypto, Pwn, Forensics, dll)
   - Value (poin)
   - Flag (jawaban yang benar — bisa static text atau regex)
   - File attachment (opsional, untuk challenge yang butuh file)
4. Save — challenge langsung muncul ke peserta

## Menghubungkan dengan Target dari `ctf-lab-docker-compose`

Kalau Bos ingin membuat challenge berbasis target hidup (bukan cuma file
statis), bisa referensikan container dari repo
[ctf-lab-docker-compose](https://github.com/vanderstark/ctf-lab-docker-compose)
sebagai target challenge — deskripsikan URL/IP target di deskripsi
challenge CTFd, misalnya "Temukan flag di http://10.x.x.x:8081 (DVWA)".

## Backup Database

```bash
docker compose exec db mysqldump -u ctfd -p ctfd > ctfd_backup_$(date +%Y%m%d).sql
```

## Keamanan

- Port web (`8000`) bind ke `127.0.0.1` — untuk akses peserta dari luar
  host Docker, gunakan reverse proxy + TLS (Traefik/Nginx Proxy
  Manager/Caddy) — **jangan** expose port 8000 langsung tanpa TLS kalau
  akan diakses lewat internet oleh banyak peserta
- `SECRET_KEY` wajib unik & rahasia — sudah otomatis di-generate oleh
  `generate-env.sh`
- Network `internal` mengisolasi database & cache dari akses luar
  (mengikuti konfigurasi resmi CTFd)
- Ganti semua password default sebelum event CTF dimulai
- Backup database sebelum & selama event berlangsung (submission
  peserta = data penting)

## Update CTFd

```bash
docker compose pull
docker compose up -d
```

Selalu backup database sebelum update versi major, terutama jika ada
event CTF yang sedang berjalan.

## Referensi Resmi

- Website CTFd: https://ctfd.io/
- Repo resmi: https://github.com/CTFd/CTFd
- Dokumentasi: https://docs.ctfd.io/

## Lisensi

MIT (untuk konfigurasi Docker Compose ini) — CTFd sendiri berlisensi
Apache 2.0. Silakan digunakan dan dimodifikasi bebas.

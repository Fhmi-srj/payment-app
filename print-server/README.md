# Print Server Lokal - Struk Pembayaran POS58

Print server kecil yang berjalan di setiap komputer kasir untuk mencetak struk pembayaran ke printer POS58 yang terhubung secara lokal.

## Cara Kerja

```
[Browser Kasir] → POST transaksi ke server pusat (via ngrok)
                → Response berisi data struk
                → Browser kirim data struk ke http://localhost:9100/print
                → Print server lokal cetak ke printer POS58
```

## Setup di Komputer Baru

### 1. Install PHP

Download PHP dari https://windows.php.net/download/ (Thread Safe, x64).
Atau jika sudah punya Laragon, PHP sudah tersedia.

Pastikan `php` bisa dijalankan dari CMD:
```
php -v
```

### 2. Copy Folder Ini

Copy seluruh folder `print-server/` ke komputer kasir.

### 3. Install Library (Sekali Saja)

Buka CMD di folder `print-server/`, jalankan:
```
composer install
```

### 4. Pastikan Driver Printer Terinstall

Buka **Control Panel → Devices and Printers**, pastikan printer POS58 terdaftar.
Catat nama printernya (default: `POS58`).

### 5. Jalankan Print Server

Double-click `start-print-server.bat`

Atau via CMD:
```
php print-server.php --port=9100 --printer=POS58
```

## Kustomisasi

### Ganti Nama Printer

Edit file `start-print-server.bat`, ubah bagian `--printer=POS58` sesuai nama printer di Windows.

### Ganti Port

Edit file `start-print-server.bat`, ubah bagian `--port=9100` sesuai port yang diinginkan.

## Endpoints

| Method | Path      | Fungsi |
|--------|-----------|--------|
| GET    | `/`       | Health check / status |
| GET    | `/status` | Health check / status |
| POST   | `/print`  | Cetak struk (kirim JSON data struk) |

## Troubleshooting

### Print server tidak bisa start
- Pastikan port 9100 tidak dipakai aplikasi lain
- Pastikan PHP ada di PATH

### Struk tidak tercetak
- Pastikan nama printer di `--printer` sesuai dengan yang terdaftar di Windows
- Pastikan printer menyala dan kabel USB terhubung
- Cek output CMD untuk pesan error

### Browser error CORS
- Print server sudah menangani CORS secara otomatis
- Pastikan mengakses via `localhost` bukan IP lain

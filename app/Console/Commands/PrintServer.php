<?php

namespace App\Console\Commands;

use App\Models\PrintJob;
use Illuminate\Console\Command;
use Mike42\Escpos\PrintConnectors\WindowsPrintConnector;
use Mike42\Escpos\Printer;

class PrintServer extends Command
{
    protected $signature = 'print:serve {--printer= : Nama printer (default dari .env PRINTER_NAME)} {--interval=2 : Polling interval dalam detik}';
    protected $description = 'Menjalankan print server yang memantau antrian print dan otomatis mencetak struk';

    private ?Printer $printer = null;
    private string $printerName;

    public function handle(): int
    {
        $this->printerName = $this->option('printer') ?: config('printing.printer_name', 'POS58');
        $interval = (int) $this->option('interval') ?: (int) config('printing.poll_interval', 2);

        $this->info('========================================');
        $this->info('  PRINT SERVER - Struk Pembayaran');
        $this->info('========================================');
        $this->info("Printer  : {$this->printerName}");
        $this->info("Interval : {$interval} detik");
        $this->info('Status   : Menunggu antrian print...');
        $this->info('----------------------------------------');
        $this->info('Tekan Ctrl+C untuk berhenti.');
        $this->newLine();

        // Register shutdown handler
        if (function_exists('pcntl_signal')) {
            pcntl_signal(SIGINT, function () {
                $this->shutdown();
                exit(0);
            });
            pcntl_signal(SIGTERM, function () {
                $this->shutdown();
                exit(0);
            });
        }

        // Main loop
        while (true) {
            try {
                $this->processQueue();
            } catch (\Exception $e) {
                $this->error("[ERROR] {$e->getMessage()}");
            }

            if (function_exists('pcntl_signal_dispatch')) {
                pcntl_signal_dispatch();
            }

            sleep($interval);
        }

        return self::SUCCESS;
    }

    private function processQueue(): void
    {
        $jobs = PrintJob::where('status', 'pending')
            ->where('attempts', '<', 3)
            ->orderBy('created_at', 'asc')
            ->limit(10)
            ->get();

        foreach ($jobs as $job) {
            $this->printJob($job);
            // Jeda 1.5 detik per struk agar antrian Windows Spooler tidak menumpuk dan stabil
            usleep(1500000); 
        }
    }

    private function printJob(PrintJob $job): void
    {
        $job->update(['status' => 'printing', 'attempts' => $job->attempts + 1]);

        $this->line("[" . now()->format('H:i:s') . "] Mencetak TRX #{$job->transaksi_id} (attempt {$job->attempts})...");

        try {
            $connector = new WindowsPrintConnector($this->printerName);
            $printer = new Printer($connector);
            $printer->initialize(); // Reset printer state

            $data = $job->receipt_data;

            // Tambahkan sedikit feed di awal agar teks tidak terpotong pisau sobekan kertas
            $printer->feed(1);

            // === HEADER ===
            $printer->setJustification(Printer::JUSTIFY_CENTER);
            $printer->setEmphasis(true);
            $printer->setTextSize(1, 1);
            $printer->text("PONDOK PESANTREN\n");
            $printer->text("NURUL HUDA AN NAJAH\n");
            $printer->setEmphasis(false);

            if (!empty($data['alamat'])) {
                $printer->text($data['alamat'] . "\n");
            }
            if (!empty($data['telepon'])) {
                $printer->text("Telp: " . $data['telepon'] . "\n");
            }

            // === DIVIDER ===
            $printer->text("================================\n");

            // === TRANSACTION INFO ===
            $printer->setJustification(Printer::JUSTIFY_LEFT);
            $printer->text($this->formatRow("No", $data['no_transaksi'] ?? '-'));
            $printer->text($this->formatRow("Tgl", $data['tanggal'] ?? '-'));
            $printer->text($this->formatRow("Jam", $data['waktu'] ?? '-'));

            $printer->text("--------------------------------\n");

            // === SANTRI INFO ===
            $printer->text($this->formatRow("Santri", $data['santri_nama'] ?? '-'));
            $printer->text($this->formatRow("Kelas", $data['santri_kelas'] ?? '-'));
            $printer->text($this->formatRow("Lembaga", $data['santri_lembaga'] ?? '-'));

            $printer->text("================================\n");

            // === ITEMS ===
            if (!empty($data['items'])) {
                foreach ($data['items'] as $item) {
                    $label = $item['label'] ?? $item['nama'] ?? '-';
                    $nominal = $this->formatIDR($item['nominal'] ?? 0);
                    $printer->text($this->formatRow($label, $nominal));
                }
            }

            $printer->text("================================\n");

            // === TOTAL ===
            $printer->setEmphasis(true);
            $printer->text($this->formatRow("TOTAL", $this->formatIDR($data['total'] ?? 0)));
            $printer->setEmphasis(false);
            $printer->text($this->formatRow("Metode", $data['metode'] ?? '-'));

            $printer->text("--------------------------------\n");

            // === FOOTER ===
            $printer->setJustification(Printer::JUSTIFY_CENTER);
            $printer->text("\n");
            $printer->text("Terima kasih atas pembayarannya\n");
            $printer->text("Semoga Allah membalas\n");
            $printer->text("kebaikan Anda\n");
            $printer->text("\n");
            $printer->setTextSize(1, 1);
            $printer->text("*** Struk ini adalah bukti ***\n");
            $printer->text("***   pembayaran sah      ***\n");

            // Feed
            $printer->feed(4);

            // Perhatian: POS-58 biasanya tidak memiliki auto-cutter fisik.
            // Mengirim perintah ->cut() dapat menyebabkan kebingungan hardware dan menelan job berikutnya.
            // Kita hilangkan cut(), cukup feed(4).

            $printer->close();

            // Mark as done
            $job->update(['status' => 'done', 'error_message' => null]);
            $this->info("[" . now()->format('H:i:s') . "] ✓ Berhasil mencetak TRX #{$job->transaksi_id}");

        } catch (\Exception $e) {
            $errorMsg = $e->getMessage();
            $status = $job->attempts >= 3 ? 'failed' : 'pending';
            $job->update(['status' => $status, 'error_message' => $errorMsg]);

            if ($status === 'failed') {
                $this->error("[" . now()->format('H:i:s') . "] ✗ GAGAL (max attempts) TRX #{$job->transaksi_id}: {$errorMsg}");
            } else {
                $this->warn("[" . now()->format('H:i:s') . "] ⚠ Retry TRX #{$job->transaksi_id}: {$errorMsg}");
            }
        }
    }

    /**
     * Format a row for 32-char width thermal receipt
     */
    private function formatRow(string $left, string $right): string
    {
        $width = 32;
        $gap = $width - mb_strlen($left) - mb_strlen($right);

        if ($gap < 1) {
            // If too long, put on two lines
            return $left . "\n" . str_pad('', $width - mb_strlen($right)) . $right . "\n";
        }

        return $left . str_repeat(' ', $gap) . $right . "\n";
    }

    private function formatIDR(int $amount): string
    {
        return 'Rp' . number_format($amount, 0, ',', '.');
    }

    private function shutdown(): void
    {
        $this->newLine();
        $this->info('Print server dihentikan.');
    }
}

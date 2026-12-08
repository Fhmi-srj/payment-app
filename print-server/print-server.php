<?php
/**
 * =============================================================
 *  LOCAL PRINT SERVER - Struk Pembayaran POS58
 * =============================================================
 * 
 *  Server HTTP kecil yang menerima data struk via POST request
 *  dan mencetaknya ke printer POS58 yang terhubung ke komputer ini.
 * 
 *  Cara pakai:
 *    php print-server.php [--port=9100] [--printer=POS58]
 * 
 *  Atau double-click: start-print-server.bat
 * =============================================================
 */

// ===================== KONFIGURASI =====================
if (!ini_get('date.timezone') || strtoupper(ini_get('date.timezone')) === 'UTC') {
    date_default_timezone_set('Asia/Jakarta');
}

$defaultPort = 9100;
$defaultPrinter = 'POS58';

// Parse command line arguments
$port = $defaultPort;
$printerName = $defaultPrinter;

foreach ($argv ?? [] as $arg) {
    if (str_starts_with($arg, '--port=')) {
        $port = (int) substr($arg, 7);
    }
    if (str_starts_with($arg, '--printer=')) {
        $printerName = substr($arg, 10);
    }
}

// ===================== AUTOLOAD ESCPOS =====================
// Check if vendor directory exists (for standalone mode)
$autoloadPaths = [
    __DIR__ . '/vendor/autoload.php',
];

$loaded = false;
foreach ($autoloadPaths as $path) {
    if (file_exists($path)) {
        require_once $path;
        $loaded = true;
        break;
    }
}

if (!$loaded) {
    echo "\n";
    echo "=== ERROR: Library escpos-php belum terinstall! ===\n";
    echo "\n";
    echo "Jalankan perintah ini di folder print-server:\n";
    echo "  composer require mike42/escpos-php\n";
    echo "\n";
    exit(1);
}

use Mike42\Escpos\PrintConnectors\WindowsPrintConnector;
use Mike42\Escpos\Printer;

// ===================== HTTP SERVER =====================

$socket = @stream_socket_server("tcp://0.0.0.0:$port", $errno, $errstr);

if (!$socket) {
    echo "ERROR: Tidak bisa membuka port $port: $errstr ($errno)\n";
    echo "Pastikan port $port tidak sedang dipakai aplikasi lain.\n";
    exit(1);
}

$startupHealth = checkWindowsPrinterHealth($printerName, false, true);

echo "==============================================\n";
echo "  LOCAL PRINT SERVER - Struk Pembayaran\n";
echo "==============================================\n";
echo "  Port     : $port\n";
echo "  Printer  : $printerName\n";
if (!empty($startupHealth['printer_port'])) {
    echo "  Port Win : {$startupHealth['printer_port']}\n";
}
echo "  Status   : BERJALAN\n";
if (!empty($startupHealth['auto_recovered'])) {
    echo "  Auto-Fix : {$startupHealth['auto_recovered']}\n";
}
echo "  Printer  : " . ($startupHealth['ready'] ? "SIAP ({$startupHealth['printer_status']})" : "BERMASALAH - {$startupHealth['error']}") . "\n";
echo "  URL      : http://localhost:$port/print\n";
echo "----------------------------------------------\n";
echo "  Tekan Ctrl+C untuk berhenti.\n";
echo "==============================================\n\n";

while ($conn = @stream_socket_accept($socket, -1)) {
    try {
        handleConnection($conn, $printerName);
    } catch (\Exception $e) {
        $errorResponse = json_encode(['success' => false, 'message' => $e->getMessage()]);
        $response = "HTTP/1.1 500 Internal Server Error\r\n";
        $response .= getCorsHeaders();
        $response .= "Content-Type: application/json\r\n";
        $response .= "Content-Length: " . strlen($errorResponse) . "\r\n";
        $response .= "Connection: close\r\n\r\n";
        $response .= $errorResponse;
        @fwrite($conn, $response);
    }
    @fclose($conn);
}

fclose($socket);

// ===================== FUNCTIONS =====================

function getCorsHeaders(): string
{
    return "Access-Control-Allow-Origin: *\r\n"
         . "Access-Control-Allow-Methods: POST, GET, OPTIONS\r\n"
         . "Access-Control-Allow-Headers: Content-Type, Authorization\r\n"
         . "Access-Control-Max-Age: 86400\r\n";
}

function handleConnection($conn, string $printerName): void
{
    // Read the full HTTP request
    $request = '';
    $contentLength = 0;
    $headersDone = false;
    $body = '';

    // Read headers
    while ($line = fgets($conn)) {
        $request .= $line;
        if (preg_match('/^Content-Length:\s*(\d+)/i', $line, $m)) {
            $contentLength = (int) $m[1];
        }
        if (trim($line) === '') {
            $headersDone = true;
            break;
        }
    }

    // Read body
    if ($contentLength > 0) {
        $body = '';
        $remaining = $contentLength;
        while ($remaining > 0) {
            $chunk = fread($conn, $remaining);
            if ($chunk === false || $chunk === '') break;
            $body .= $chunk;
            $remaining -= strlen($chunk);
        }
    }

    // Parse method and path
    $firstLine = strtok($request, "\r\n");
    $parts = explode(' ', $firstLine);
    $method = $parts[0] ?? 'GET';
    $rawTarget = $parts[1] ?? '/';
    $path = parse_url($rawTarget, PHP_URL_PATH) ?: '/';

    // Handle CORS preflight
    if ($method === 'OPTIONS') {
        $response = "HTTP/1.1 204 No Content\r\n";
        $response .= getCorsHeaders();
        $response .= "Content-Length: 0\r\n";
        $response .= "Connection: close\r\n\r\n";
        fwrite($conn, $response);
        return;
    }

    // Handle GET / (health check)
    if ($method === 'GET' && ($path === '/' || $path === '/status')) {
        $health = checkWindowsPrinterHealth($printerName);
        sendJson($conn, 200, [
            'success' => true,
            'message' => $health['ready'] ? 'Print server berjalan dan printer siap' : 'Print server berjalan, tetapi printer bermasalah',
            'printer' => $printerName,
            'printer_ready' => $health['ready'],
            'printer_port' => $health['printer_port'],
            'printer_status' => $health['printer_status'],
            'printer_error' => $health['error'],
            'jobs_count' => $health['jobs_count'],
            'timestamp' => date('Y-m-d H:i:s'),
        ]);
        return;
    }

    // Handle POST /print
    if ($method === 'POST' && $path === '/print') {
        $data = json_decode($body, true);

        if (!$data) {
            sendJson($conn, 400, ['success' => false, 'message' => 'Data JSON tidak valid']);
            return;
        }

        echo "[" . date('H:i:s') . "] Menerima request cetak...";

        try {
            $health = checkWindowsPrinterHealth($printerName, false, true);
            if (!empty($health['auto_recovered'])) {
                echo " [AUTO-FIX: {$health['auto_recovered']}]";
            }
            if (!$health['ready']) {
                throw new \RuntimeException($health['error'] ?? "Printer '$printerName' tidak siap.");
            }

            printReceipt($printerName, $data);

            // Beri jeda agar Windows Spooler menyelesaikan pengiriman job ke port USB,
            // lalu cek apakah job macet di port atau masuk status Error.
            usleep(1200000);
            $postHealth = checkWindowsPrinterHealth($printerName, true, false);
            if (!$postHealth['ready']) {
                throw new \RuntimeException($postHealth['error'] ?? "Job masuk ke status Error di Windows Spooler.");
            }

            echo " ✓ BERHASIL\n";
            sendJson($conn, 200, ['success' => true, 'message' => 'Struk berhasil dicetak']);
        } catch (\Exception $e) {
            echo " ✗ GAGAL: " . $e->getMessage() . "\n";
            sendJson($conn, 500, ['success' => false, 'message' => 'Gagal mencetak: ' . $e->getMessage()]);
        }
        return;
    }

    // 404 for anything else
    sendJson($conn, 404, ['success' => false, 'message' => 'Endpoint tidak ditemukan. Gunakan POST /print']);
}

function sendJson($conn, int $statusCode, array $data): void
{
    $statusTexts = [200 => 'OK', 400 => 'Bad Request', 404 => 'Not Found', 500 => 'Internal Server Error'];
    $statusText = $statusTexts[$statusCode] ?? 'Unknown';
    $json = json_encode($data, JSON_UNESCAPED_UNICODE);

    $response = "HTTP/1.1 $statusCode $statusText\r\n";
    $response .= getCorsHeaders();
    $response .= "Content-Type: application/json\r\n";
    $response .= "Content-Length: " . strlen($json) . "\r\n";
    $response .= "Connection: close\r\n\r\n";
    $response .= $json;

    fwrite($conn, $response);
}

function printReceipt(string $printerName, array $data): void
{
    $connector = new WindowsPrintConnector($printerName);
    $printer = new Printer($connector);
    $printer->initialize();

    // Feed awal agar teks tidak terpotong pisau sobekan kertas
    $printer->feed(1);

    // === HEADER ===
    $printer->setJustification(Printer::JUSTIFY_CENTER);
    $printer->setEmphasis(true);
    $printer->setTextSize(1, 1);
    $namaLines = wordwrap($data['nama_pondok'] ?? 'PONDOK PESANTREN', 32, "\n", true);
    $printer->text(strtoupper($namaLines) . "\n");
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
    $printer->text(formatRow("No", $data['no_transaksi'] ?? '-'));
    $printer->text(formatRow("Tgl", $data['tanggal'] ?? '-'));
    $printer->text(formatRow("Jam", $data['waktu'] ?? '-'));

    $printer->text("--------------------------------\n");

    // === SANTRI INFO ===
    $printer->text(formatRow("Santri", $data['santri_nama'] ?? '-'));
    $printer->text(formatRow("Kelas", $data['santri_kelas'] ?? '-'));
    $printer->text(formatRow("Lembaga", $data['santri_lembaga'] ?? '-'));

    $printer->text("================================\n");

    // === ITEMS ===
    if (!empty($data['items'])) {
        foreach ($data['items'] as $item) {
            $label = $item['label'] ?? $item['nama'] ?? '-';
            $nominal = formatIDR($item['nominal'] ?? 0);
            $printer->text(formatRow($label, $nominal));
        }
    }

    $printer->text("================================\n");

    // === TOTAL ===
    $printer->setEmphasis(true);
    $printer->text(formatRow("TOTAL", formatIDR($data['total'] ?? 0)));
    $printer->setEmphasis(false);
    $printer->text(formatRow("Metode", $data['metode'] ?? '-'));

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

    // Feed akhir
    $printer->feed(4);

    $printer->close();
}

/**
 * Format a row for 32-char width thermal receipt
 */
function formatRow(string $left, string $right): string
{
    $width = 32;
    $gap = $width - mb_strlen($left) - mb_strlen($right);

    if ($gap < 1) {
        return $left . "\n" . str_pad('', max(0, $width - mb_strlen($right))) . $right . "\n";
    }

    return $left . str_repeat(' ', $gap) . $right . "\n";
}

function formatIDR(int $amount): string
{
    return 'Rp' . number_format($amount, 0, ',', '.');
}

/**
 * Periksa status nyata printer di Windows Spooler dan koneksi port USB-nya.
 * Jika printer thermal ditukar/pindah colokan USB sehingga port terputus atau mode Offline aktif,
 * otomatis sinkronkan ke port USB thermal yang aktif (jika hanya ada 1 yang aktif).
 */
function checkWindowsPrinterHealth(string $printerName, bool $postPrintCheck = false, bool $autoRecover = true): array
{
    $default = [
        'ready' => true,
        'printer_port' => null,
        'printer_status' => 'Siap',
        'error' => null,
        'jobs_count' => 0,
        'auto_recovered' => null,
    ];

    if (PHP_OS_FAMILY !== 'Windows') {
        return $default;
    }

    $psScript = <<<'PS'
param(
    [string]$PrinterName,
    [int]$AutoRecover = 1
)
$ProgressPreference = 'SilentlyContinue'
$name = $PrinterName
$autoRecover = ($AutoRecover -eq 1)
$allPrinters = @(Get-CimInstance Win32_Printer)
$p = $allPrinters | Where-Object { $_.Name -eq $name } | Select-Object -First 1
if (-not $p) {
    @{ found = $false } | ConvertTo-Json -Compress
    exit 0
}

$jobs = @(Get-CimInstance Win32_PrintJob | Where-Object { $_.Name -like "$name,*" } | Select-Object JobId,Status,JobStatus,Size)
$activePnp = @(Get-PnpDevice -Status OK -ErrorAction SilentlyContinue)
$usbMonPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\Print\Monitors\USB Monitor\Ports'

$activeUsbPorts = @()
$activeThermalPorts = @()

if (Test-Path $usbMonPath) {
    Get-ChildItem $usbMonPath -ErrorAction SilentlyContinue | ForEach-Object {
        $portName = $_.PSChildName
        $props = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
        $devId = $props.'Device Id'
        if ($devId) {
            $matched = $activePnp | Where-Object { $_.InstanceId -ieq $devId } | Select-Object -First 1
            if ($matched) {
                $activeUsbPorts += ($portName + ' (' + $devId + ')')

                # Cek apakah port ini dipakai printer non-thermal (Canon, Epson, HP, dll.)
                $printersOnPort = $allPrinters | Where-Object { $_.PortName -eq $portName -and $_.Name -ne $name }
                $isNonThermal = $false
                foreach ($op in $printersOnPort) {
                    if (($op.Name + ' ' + $op.DriverName) -match 'Canon|Epson|HP |Hewlett|Brother|Samsung|Ricoh|Kyocera|Xerox|Fuji|Fax|XPS|PDF') {
                        $isNonThermal = $true
                    }
                }
                if ($devId -match 'VID_04A9|VID_04B8|VID_03F0|VID_04F9|CANON|EPSON|HP_|BROTHER') {
                    $isNonThermal = $true
                }
                if (-not $isNonThermal) {
                    $activeThermalPorts += $portName
                }
            }
        }
    }
}

function Test-PortConnected($portName, $usbMonPath, $activePnp) {
    if ($portName -match '^USB\d+$') {
        $regPort = Get-ItemProperty ("$usbMonPath\" + $portName) -ErrorAction SilentlyContinue
        if ($regPort -and $regPort.'Device Id') {
            $devId = $regPort.'Device Id'
            $matched = $activePnp | Where-Object { $_.InstanceId -ieq $devId } | Select-Object -First 1
            return [bool]$matched
        }
        return $false
    } elseif ($portName -match '^CP\d+$') {
        $cpReg = Get-ItemProperty ("HKLM:\SYSTEM\CurrentControlSet\Control\Print\Monitors\Common Port\Ports\" + $portName) -ErrorAction SilentlyContinue
        if ($cpReg -and $cpReg.UsbPort -match 'VID:0x([0-9A-Fa-f]+),PID:0x([0-9A-Fa-f]+)') {
            $vidPidPrefix = "USB\VID_" + $Matches[1].ToUpper() + "&PID_" + $Matches[2].ToUpper()
            $matched = $activePnp | Where-Object { $_.InstanceId -ilike ($vidPidPrefix + '*') } | Select-Object -First 1
            return [bool]$matched
        }
    }
    return $null
}

$portConnected = Test-PortConnected $p.PortName $usbMonPath $activePnp
$autoRecovered = $null

if ($autoRecover) {
    $needsPortSwitch = ($portConnected -eq $false) -and ($activeThermalPorts.Count -eq 1) -and ($p.PortName -ne $activeThermalPorts[0])
    if ($needsPortSwitch) {
        $oldPort = $p.PortName
        $newPort = $activeThermalPorts[0]
        try {
            Set-Printer -Name $name -PortName $newPort -ErrorAction Stop
            $pRefreshed = Get-CimInstance Win32_Printer -Filter ("Name='" + $name.Replace("'", "''") + "'")
            if ($pRefreshed -and $pRefreshed.WorkOffline) {
                Set-CimInstance -InputObject $pRefreshed -Property @{ WorkOffline = $false } -ErrorAction SilentlyContinue
            }
            $p = Get-CimInstance Win32_Printer -Filter ("Name='" + $name.Replace("'", "''") + "'")
            $portConnected = Test-PortConnected $p.PortName $usbMonPath $activePnp
            $autoRecovered = "Port dialihkan otomatis dari $oldPort ke $newPort"
        } catch {}
    } elseif ($p.WorkOffline -and ($portConnected -eq $true -or $portConnected -eq $null)) {
        try {
            Set-CimInstance -InputObject $p -Property @{ WorkOffline = $false } -ErrorAction Stop
            $p = Get-CimInstance Win32_Printer -Filter ("Name='" + $name.Replace("'", "''") + "'")
            $autoRecovered = "Mode Offline dinonaktifkan otomatis"
        } catch {}
    }
}

$pOut = $p | Select-Object Name,PortName,PrinterStatus,PrinterState,WorkOffline,Shared,ShareName

@{
    found = $true
    printer = $pOut
    jobs = $jobs
    portConnected = $portConnected
    activeUsbPorts = $activeUsbPorts
    autoRecovered = $autoRecovered
} | ConvertTo-Json -Compress -Depth 4
PS;

    $tmpBase = tempnam(sys_get_temp_dir(), 'ps_health_');
    if ($tmpBase === false) {
        return $default;
    }
    $psFile = $tmpBase . '.ps1';
    @unlink($tmpBase);
    if (file_put_contents($psFile, $psScript) === false) {
        return $default;
    }

    $autoFlag = $autoRecover ? '1' : '0';
    $cmd = sprintf(
        'powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File %s -PrinterName %s -AutoRecover %s',
        escapeshellarg($psFile),
        escapeshellarg($printerName),
        $autoFlag
    );

    $descriptors = [
        0 => ['pipe', 'r'],
        1 => ['pipe', 'w'],
        2 => ['pipe', 'w'],
    ];
    $proc = @proc_open($cmd, $descriptors, $pipes);
    if (!is_resource($proc)) {
        @unlink($psFile);
        return $default;
    }
    fclose($pipes[0]);
    $stdout = stream_get_contents($pipes[1]);
    fclose($pipes[1]);
    fclose($pipes[2]);
    proc_close($proc);
    @unlink($psFile);

    $info = json_decode(trim((string) $stdout), true);
    if (!is_array($info)) {
        return $default;
    }

    if (empty($info['found'])) {
        return [
            'ready' => false,
            'printer_port' => null,
            'printer_status' => 'Tidak Ditemukan',
            'error' => "Printer '$printerName' tidak ditemukan di Windows.",
            'jobs_count' => 0,
            'auto_recovered' => null,
        ];
    }

    $p = $info['printer'] ?? [];
    $jobs = $info['jobs'] ?? [];
    $port = $p['PortName'] ?? '-';
    $shared = (bool) ($p['Shared'] ?? false);
    $workOffline = (bool) ($p['WorkOffline'] ?? false);
    $printerStatus = (int) ($p['PrinterStatus'] ?? 0);
    $printerState = (int) ($p['PrinterState'] ?? 0);
    $portConnected = $info['portConnected'] ?? null;
    $activeUsbPorts = $info['activeUsbPorts'] ?? [];
    $autoRecovered = $info['autoRecovered'] ?? null;

    $errorJobs = [];
    foreach ($jobs as $job) {
        $js = trim((string) (($job['JobStatus'] ?? '') . ' ' . ($job['Status'] ?? '')));
        $jobSize = (int) ($job['Size'] ?? -1);
        if (preg_match('/Error|Offline|Paperout|Paused/i', $js) || ($postPrintCheck && preg_match('/Printing|Retained/i', $js) && $jobSize === 0)) {
            $errorJobs[] = '#' . ($job['JobId'] ?? '?') . " ($js)";
        }
    }

    $activeHint = !empty($activeUsbPorts) ? ' Port USB printer yang aktif: ' . implode(', ', $activeUsbPorts) . '.' : '';

    if (!$shared) {
        return [
            'ready' => false,
            'printer_port' => $port,
            'printer_status' => 'Belum Di-Share',
            'error' => "Printer '$printerName' belum di-Share di Windows Printer Properties (wajib untuk WindowsPrintConnector).",
            'jobs_count' => count($jobs),
            'auto_recovered' => $autoRecovered,
        ];
    }

    if ($workOffline) {
        return [
            'ready' => false,
            'printer_port' => $port,
            'printer_status' => 'Offline',
            'error' => "Printer '$printerName' dalam mode Offline (centang 'Use Printer Offline' aktif).",
            'jobs_count' => count($jobs),
            'auto_recovered' => $autoRecovered,
        ];
    }

    if ($portConnected === false) {
        return [
            'ready' => false,
            'printer_port' => $port,
            'printer_status' => "Port $port Terputus",
            'error' => "Port '$port' pada printer '$printerName' tidak terdeteksi di USB.$activeHint",
            'jobs_count' => count($jobs),
            'auto_recovered' => $autoRecovered,
        ];
    }

    if (!empty($errorJobs)) {
        $prefix = $postPrintCheck
            ? "Job gagal dikirim ke printer '$printerName' (port $port)"
            : "Ada antrian error di printer '$printerName' (port $port)";
        return [
            'ready' => false,
            'printer_port' => $port,
            'printer_status' => 'Error di Antrian',
            'error' => "$prefix: " . implode(', ', $errorJobs) . ". Cek kabel/power/kertas printer dan bersihkan antrian error.$activeHint",
            'jobs_count' => count($jobs),
            'auto_recovered' => $autoRecovered,
        ];
    }

    // PrinterStatus: 1=Other/Error, 6=Stopped, 7=Offline; PrinterState flags: 0x01=Paused, 0x02=Error, 0x10=PaperOut, 0x80=Offline
    $hasErrorFlag = ($printerState & (0x01 | 0x02 | 0x10 | 0x80)) !== 0 || in_array($printerStatus, [1, 6, 7], true);
    if ($hasErrorFlag) {
        return [
            'ready' => false,
            'printer_port' => $port,
            'printer_status' => 'Error',
            'error' => "Printer '$printerName' (port $port) berstatus Error/Offline di Windows (Status=$printerStatus, State=$printerState).$activeHint",
            'jobs_count' => count($jobs),
            'auto_recovered' => $autoRecovered,
        ];
    }

    return [
        'ready' => true,
        'printer_port' => $port,
        'printer_status' => 'Siap (Normal)',
        'error' => null,
        'jobs_count' => count($jobs),
        'auto_recovered' => $autoRecovered,
    ];
}

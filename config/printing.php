<?php

return [
    /*
    |--------------------------------------------------------------------------
    | Printer Name
    |--------------------------------------------------------------------------
    |
    | Nama printer thermal yang terinstall di Windows.
    | Bisa dilihat di Control Panel → Devices and Printers.
    |
    */
    'printer_name' => env('PRINTER_NAME', 'POS58'),

    /*
    |--------------------------------------------------------------------------
    | Poll Interval
    |--------------------------------------------------------------------------
    |
    | Interval polling dalam detik. Print server akan mengecek 
    | antrian print setiap N detik.
    |
    */
    'poll_interval' => env('PRINT_POLL_INTERVAL', 2),
];

import React, { useState, useEffect, useRef } from 'react';
import { API_BASE, authFetch } from '../../config/api';
import Swal from 'sweetalert2';

const bulan = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
const formatIDR = (num) => 'Rp' + parseInt(num || 0).toLocaleString('id-ID');
const parseIDR = (str) => parseInt(String(str).replace(/\D/g, '')) || 0;

function Kasir() {
    const [selectedSantri, setSelectedSantri] = useState(null);
    const [query, setQuery] = useState('');
    const [suggestions, setSuggestions] = useState([]);
    const [showSuggestions, setShowSuggestions] = useState(false);
    const [activeCards, setActiveCards] = useState({});
    const [cardValues, setCardValues] = useState({});

    // Load tagihan settings from API
    const [tagihanSettings, setTagihanSettings] = useState({});
    const [tagihanList, setTagihanList] = useState([]);
    const [settingsLoading, setSettingsLoading] = useState(true);
    
    useEffect(() => {
        const loadSettings = async () => {
            try {
                const res = await authFetch(`${API_BASE}/settings/tagihan`);
                const json = await res.json();
                if (json.success && json.list) {
                    setTagihanSettings(json.data);
                    setTagihanList(json.list);
                }
            } catch (e) { console.error('Failed to load tagihan settings:', e); }
            finally { setSettingsLoading(false); }
        };
        loadSettings();
    }, []);
    
    const [metode, setMetode] = useState('Cash');
    const [showShortcuts, setShowShortcuts] = useState(false);
    const sugRef = useRef(null);
    const searchInputRef = useRef(null);
    
    const activeProducts = tagihanList.filter(p => p.key !== 'syahriyah' && (!tagihanSettings[p.key] || tagihanSettings[p.key].aktif !== false));
    const showSyahriyah = tagihanList.some(p => p.key === 'syahriyah') && (!tagihanSettings['syahriyah'] || tagihanSettings['syahriyah'].aktif !== false);

    useEffect(() => {
        const handler = (e) => { if (sugRef.current && !sugRef.current.contains(e.target)) setShowSuggestions(false); };
        document.addEventListener('click', handler);
        return () => document.removeEventListener('click', handler);
    }, []);

    // Keyboard shortcuts
    useEffect(() => {
        const onKey = (e) => {
            const tag = document.activeElement?.tagName;
            const isInput = tag === 'INPUT' || tag === 'TEXTAREA' || tag === 'SELECT';

            if ((e.ctrlKey && e.key === '/') || (!isInput && e.key === 'F1')) {
                e.preventDefault();
                searchInputRef.current?.focus();
            } else if (e.key === 'Escape') {
                if (showShortcuts) setShowShortcuts(false);
                else { clearSelection(); searchInputRef.current?.blur(); }
            } else if (e.ctrlKey && e.key === 'Enter') {
                e.preventDefault();
                submitTransaction();
            } else if (e.ctrlKey && e.key === 'm') {
                e.preventDefault();
                setMetode(prev => prev === 'Cash' ? 'Transfer' : 'Cash');
            } else if (!isInput && e.key === '?') {
                e.preventDefault();
                setShowShortcuts(prev => !prev);
            }
        };
        document.addEventListener('keydown', onKey);
        return () => document.removeEventListener('keydown', onKey);
    }, [showShortcuts]);

    const searchSantri = async (q) => {
        setQuery(q);
        if (q.length < 1) { setSuggestions([]); setShowSuggestions(false); return; }
        try {
            const res = await authFetch(`${API_BASE}/kasir/search?q=${encodeURIComponent(q)}`);
            const json = await res.json();
            setSuggestions(json.data || []);
            setShowSuggestions(true);
        } catch (e) { console.error(e); }
    };

    const selectSantri = async (s) => {
        setQuery(s.nama);
        setShowSuggestions(false);
        setActiveCards({});
        setCardValues({});

        // Fetch full detail with paid months
        try {
            const res = await authFetch(`${API_BASE}/kasir/detail/${s.id}`);
            const json = await res.json();
            if (json.success && json.data) {
                setSelectedSantri(json.data);
            } else {
                setSelectedSantri(s);
            }
        } catch (e) {
            console.error('Failed to load santri detail:', e);
            setSelectedSantri(s);
        }
    };

    const clearSelection = () => {
        setSelectedSantri(null);
        setQuery('');
        setSuggestions([]);
        setActiveCards({});
        setCardValues({});
    };

    const getTagihan = (key) => selectedSantri ? (selectedSantri[key] || 0) : 0;
    const isLunas = (key) => getTagihan(key) <= 0;

    const toggleCard = (cardKey) => {
        if (!selectedSantri) {
            Swal.fire({ title: 'Pilih Santri', text: 'Pilih nama santri terlebih dahulu sebelum memilih produk.', icon: 'warning', confirmButtonColor: '#16a34a', confirmButtonText: 'OK' });
            return;
        }
        setActiveCards(prev => {
            const next = { ...prev };
            if (next[cardKey]) {
                delete next[cardKey];
                setCardValues(v => { const nv = { ...v }; delete nv[cardKey]; return nv; });
            } else {
                next[cardKey] = true;
                // Auto-fill with tagihan amount for tambahan, or per-bulan for monthly
                const parts = cardKey.split('-');
                if (parts.length === 1) {
                    setCardValues(v => ({ ...v, [cardKey]: getTagihan(cardKey).toLocaleString('id-ID') }));
                } else {
                    const pk = parts[0];
                    const setting = tagihanSettings[pk];
                    let perBulan;
                    if (pk === 'syahriyah' && selectedSantri?.syahriyah_nominal_per_bulan) {
                        // Use the API-calculated nominal (already based on yayasan)
                        perBulan = selectedSantri.syahriyah_nominal_per_bulan;
                    } else if (setting?.is_split_by_yayasan && selectedSantri) {
                        perBulan = (selectedSantri.yayasan?.toLowerCase() === 'simbangkulon')
                            ? (setting.nominal_simbang || 0)
                            : (setting.nominal_non_simbang || 0);
                    } else {
                        perBulan = (setting?.nominal) ? Number(setting.nominal) : (pk === 'syahriyah' ? 200000 : 0);
                    }
                    setCardValues(v => ({ ...v, [cardKey]: perBulan.toLocaleString('id-ID') }));
                }
            }
            return next;
        });
    };

    const updateCardValue = (cardKey, val) => {
        const num = val.replace(/\D/g, '');
        setCardValues(prev => ({ ...prev, [cardKey]: num ? parseInt(num).toLocaleString('id-ID') : '' }));
        if (num && parseInt(num) > 0) setActiveCards(prev => ({ ...prev, [cardKey]: true }));
        else setActiveCards(prev => { const next = { ...prev }; delete next[cardKey]; return next; });
    };

    const getSummaryItems = () => {
        const items = [];
        Object.keys(activeCards).forEach(cardKey => {
            const nominal = parseIDR(cardValues[cardKey] || '0');
            if (nominal <= 0) return;
            const parts = cardKey.split('-');
            let label;
            if (parts.length === 1) {
                label = tagihanList.find(p => p.key === cardKey)?.label || cardKey;
            } else {
                label = `Syahriyah ${bulan[parseInt(parts[1])]}`;
            }
            items.push({ key: cardKey, label, nominal, produk: parts[0], bulan: parts.length > 1 ? parseInt(parts[1]) : null });
        });
        return items;
    };

    const summaryItems = getSummaryItems();
    const total = summaryItems.reduce((s, i) => s + i.nominal, 0);

    // Local print server config
    const PRINT_SERVER_URL = 'http://localhost:9100/print';
    const [lastReceipt, setLastReceipt] = useState(null);
    const [printServerOnline, setPrintServerOnline] = useState(null);
    const [printerReady, setPrinterReady] = useState(null);
    const [printerError, setPrinterError] = useState(null);

    // Check print server status on mount
    useEffect(() => {
        const checkPrintServer = async () => {
            try {
                const res = await fetch('http://localhost:9100/status', { method: 'GET' });
                if (res.ok) {
                    const json = await res.json().catch(() => ({}));
                    setPrintServerOnline(true);
                    setPrinterReady(json.printer_ready ?? true);
                    setPrinterError(json.printer_error ?? null);
                } else {
                    setPrintServerOnline(false);
                    setPrinterReady(false);
                    setPrinterError(null);
                }
            } catch {
                setPrintServerOnline(false);
                setPrinterReady(false);
                setPrinterError(null);
            }
        };
        checkPrintServer();
        const interval = setInterval(checkPrintServer, 30000); // cek tiap 30 detik
        return () => clearInterval(interval);
    }, []);

    const printToLocalServer = async (receiptData) => {
        try {
            const res = await fetch(PRINT_SERVER_URL, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(receiptData),
            });
            const json = await res.json();
            return { success: Boolean(json.success), message: json.message || null };
        } catch (e) {
            console.warn('Local print server tidak tersedia:', e.message);
            return { success: false, message: null };
        }
    };

    const reprintLastReceipt = async () => {
        if (!lastReceipt) {
            Swal.fire({ title: 'Tidak Ada Struk', text: 'Belum ada transaksi untuk dicetak ulang.', icon: 'info', confirmButtonColor: '#16a34a' });
            return;
        }
        const printResult = await printToLocalServer(lastReceipt);
        if (printResult.success) {
            Swal.fire({ title: 'Cetak Ulang Berhasil', text: 'Struk berhasil dicetak ulang.', icon: 'success', confirmButtonColor: '#16a34a', timer: 2000, showConfirmButton: false });
        } else {
            const detail = printResult.message || 'Print server lokal tidak tersedia.<br><small>Pastikan <b>start-print-server.bat</b> sudah dijalankan.</small>';
            Swal.fire({ title: 'Gagal Cetak', html: detail, icon: 'error', confirmButtonColor: '#16a34a' });
        }
    };

    const submitTransaction = async () => {
        if (!selectedSantri) {
            Swal.fire({ title: 'Pilih Santri', text: 'Pilih nama santri terlebih dahulu.', icon: 'warning', confirmButtonColor: '#16a34a', confirmButtonText: 'OK' });
            return;
        }
        if (total <= 0) {
            Swal.fire({ title: 'Total Kosong', text: 'Total pembayaran harus lebih dari 0.', icon: 'warning', confirmButtonColor: '#16a34a', confirmButtonText: 'OK' });
            return;
        }
        try {
            const items = summaryItems.map(i => ({ nama: i.label, key: i.produk, nominal: i.nominal, bulan: i.bulan }));
            const res = await authFetch(`${API_BASE}/kasir/bayar`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ santri_id: selectedSantri.id, items, metode, total })
            });
            const json = await res.json();
            if (json.success) {
                // Simpan receipt data untuk cetak ulang
                const receiptData = json.receipt_data;
                setLastReceipt(receiptData);

                // Cetak ke local print server
                let printStatus = '';
                if (receiptData) {
                    const printResult = await printToLocalServer(receiptData);
                    if (printResult.success) {
                        printStatus = '<p class="text-sm text-green-600 mt-3"><i class="fas fa-check-circle mr-1"></i>Struk berhasil dicetak!</p>';
                    } else if (printResult.message) {
                        printStatus = `<p class="text-sm text-red-600 mt-3"><i class="fas fa-exclamation-triangle mr-1"></i>${printResult.message}</p>`;
                    } else {
                        printStatus = '<p class="text-sm text-orange-500 mt-3"><i class="fas fa-exclamation-triangle mr-1"></i>Print server tidak tersedia. Gunakan tombol "Cetak Ulang" nanti.</p>';
                    }
                }

                Swal.fire({
                    title: '<i class="fas fa-check-circle text-green-500"></i> Transaksi Berhasil!',
                    html: `<div class="text-left p-4 bg-gray-50 rounded-lg mt-3">
                        <div class="flex justify-between py-2 border-b"><span class="text-gray-600">Santri:</span><span class="font-semibold">${selectedSantri.nama}</span></div>
                        <div class="flex justify-between py-2 border-b"><span class="text-gray-600">Lembaga:</span><span class="font-semibold">${selectedSantri.lembaga?.nama || '-'}</span></div>
                        <div class="flex justify-between py-2 border-b"><span class="text-gray-600">Metode:</span><span class="font-semibold">${metode}</span></div>
                        <div class="flex justify-between py-2 text-lg"><span class="text-gray-600 font-semibold">Total:</span><span class="font-bold text-green-600">${formatIDR(total)}</span></div>
                    </div>${printStatus}`,
                    icon: 'success',
                    confirmButtonColor: '#16a34a',
                    confirmButtonText: '<i class="fas fa-check mr-1"></i> Selesai',
                    showDenyButton: true,
                    denyButtonText: '<i class="fas fa-print mr-1"></i> Cetak Ulang',
                    denyButtonColor: '#2563eb',
                }).then(async (result) => {
                    if (result.isDenied && receiptData) {
                        const reprintResult = await printToLocalServer(receiptData);
                        if (!reprintResult.success) {
                            Swal.fire({
                                title: 'Gagal Cetak Ulang',
                                text: reprintResult.message || 'Print server lokal tidak tersedia.',
                                icon: 'error',
                                confirmButtonColor: '#16a34a',
                            });
                        }
                    }
                });
                clearSelection();
            } else {
                Swal.fire({ title: 'Gagal', text: json.message || 'Transaksi gagal', icon: 'error' });
            }
        } catch (e) { Swal.fire({ title: 'Error', text: 'Terjadi kesalahan', icon: 'error' }); }
    };

    const renderProductCard = (key, label, icon, type) => {
        const noSantri = !selectedSantri;
        const lunas = !noSantri && isLunas(key);
        const tagihan = getTagihan(key);
        const cardKey = key;
        const active = activeCards[cardKey];
        const disabled = noSantri || lunas;

        const infoSetting = tagihanSettings[key] || {};

        let defaultNominal = 0;
        if (infoSetting.has_custom_nominal) {
            defaultNominal = (selectedSantri && selectedSantri.kelas === '3') ? (infoSetting.nominal_wisudawan || 0) : (infoSetting.nominal_non_wisudawan || 0);
        } else {
            defaultNominal = infoSetting.nominal || 0;
        }

        return (
            <div key={key}
                role="button"
                tabIndex={disabled ? -1 : 0}
                aria-pressed={!!active}
                aria-disabled={disabled}
                className={`produk-card flex flex-col items-center border rounded-lg p-2.5 transition-all text-center relative focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-green-500
                    ${disabled ? 'bg-gray-100 border-gray-300 opacity-60 cursor-not-allowed' : active ? 'bg-[#dcfce7] border-[#16a34a] shadow-[0_0_0_2px_rgba(22,163,74,0.3)] cursor-pointer' : 'bg-white border-gray-200 hover:border-green-400 hover:bg-green-50 cursor-pointer'}`}
                onClick={() => noSantri ? toggleCard(cardKey) : !lunas && toggleCard(cardKey)}
                onKeyDown={e => {
                    if (e.key === 'Enter' || e.key === ' ') {
                        e.preventDefault();
                        noSantri ? toggleCard(cardKey) : !lunas && toggleCard(cardKey);
                    }
                }}>
                {icon && <i className={`${icon} ${active ? 'text-[#16a34a]' : 'text-gray-500'} text-lg mb-1`} aria-hidden="true"></i>}
                <span className="text-xs font-medium mb-1 text-gray-800">{label}</span>
                <div className={`text-xs font-semibold tagihan-amount ${noSantri ? 'text-gray-500' : lunas ? 'text-green-600' : 'text-red-600'}`}>
                    {noSantri ? '-' : lunas ? 'LUNAS' : formatIDR(type === 'tambahan' ? tagihan : defaultNominal)}
                </div>
                <input type="text" inputMode="numeric"
                    aria-label={`Nominal bayar ${label}`}
                    className="w-full text-center rounded px-1.5 py-1.5 min-h-[38px] bg-gray-100 border border-gray-200 text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-green-500 mt-1.5"
                    placeholder="Bayar" readOnly={!active}
                    value={cardValues[cardKey] || ''}
                    onClick={e => { e.stopPropagation(); if (noSantri) { Swal.fire({ title: 'Pilih Santri', text: 'Pilih nama santri terlebih dahulu.', icon: 'warning', confirmButtonColor: '#16a34a' }); } }}
                    onKeyDown={e => e.stopPropagation()}
                    onChange={e => updateCardValue(cardKey, e.target.value)}
                />
                {lunas && <span className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 -rotate-[15deg] bg-[#16a34a] text-white text-[0.6rem] font-bold px-2 py-0.5 rounded pointer-events-none">LUNAS</span>}
            </div>
        );
    };

    const renderMonthCard = (produkKey, monthIdx) => {
        const noSantri = !selectedSantri;
        const setting = tagihanSettings[produkKey];
        let perBulan;
        if (produkKey === 'syahriyah' && selectedSantri?.syahriyah_nominal_per_bulan) {
            // Use the API-calculated nominal (already based on yayasan)
            perBulan = selectedSantri.syahriyah_nominal_per_bulan;
        } else if (setting?.is_split_by_yayasan && selectedSantri) {
            perBulan = (selectedSantri.yayasan?.toLowerCase() === 'simbangkulon')
                ? (setting.nominal_simbang || 0)
                : (setting.nominal_non_simbang || 0);
        } else {
            perBulan = (setting?.nominal) ? Number(setting.nominal) : (produkKey === 'syahriyah' ? 200000 : 0);
        }
        
        // Check if this specific month is paid from API data
        const bulanData = selectedSantri?.syahriyah_bulan?.[monthIdx];
        const monthLunas = !noSantri && bulanData?.lunas === true;
        const monthSisa = bulanData ? bulanData.sisa : perBulan;
        
        const cardKey = `${produkKey}-${monthIdx}`;
        const active = activeCards[cardKey];
        const disabled = noSantri || monthLunas;

        return (
            <div key={cardKey}
                role="button"
                tabIndex={disabled ? -1 : 0}
                aria-pressed={!!active}
                aria-disabled={disabled}
                className={`produk-card month-card flex flex-col items-center border rounded-lg p-2.5 transition-all text-center relative focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-green-500
                    ${disabled ? 'bg-gray-100 border-gray-300 opacity-60 cursor-not-allowed' : active ? 'bg-[#dcfce7] border-[#16a34a] shadow-[0_0_0_2px_rgba(22,163,74,0.3)] cursor-pointer' : 'bg-white border-gray-200 hover:border-green-400 hover:bg-green-50 cursor-pointer'}`}
                onClick={() => noSantri ? toggleCard(cardKey) : !monthLunas && toggleCard(cardKey)}
                onKeyDown={e => {
                    if (e.key === 'Enter' || e.key === ' ') {
                        e.preventDefault();
                        noSantri ? toggleCard(cardKey) : !monthLunas && toggleCard(cardKey);
                    }
                }}>
                <span className="text-xs font-medium mb-1 text-gray-800">{bulan[monthIdx]}</span>
                <div className={`text-xs font-semibold ${noSantri ? 'text-gray-500' : monthLunas ? 'text-green-600' : 'text-red-600'}`}>
                    {noSantri ? '-' : monthLunas ? 'LUNAS' : formatIDR(monthSisa)}
                </div>
                <input type="text" inputMode="numeric"
                    aria-label={`Nominal syahriyah ${bulan[monthIdx]}`}
                    className="w-full text-center rounded px-1.5 py-1.5 min-h-[38px] bg-gray-100 border border-gray-200 text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-green-500 mt-1.5"
                    placeholder="Bayar" readOnly={!active}
                    value={cardValues[cardKey] || ''}
                    onClick={e => { e.stopPropagation(); if (noSantri) { Swal.fire({ title: 'Pilih Santri', text: 'Pilih nama santri terlebih dahulu.', icon: 'warning', confirmButtonColor: '#16a34a' }); } }}
                    onKeyDown={e => e.stopPropagation()}
                    onChange={e => updateCardValue(cardKey, e.target.value)}
                />
                {monthLunas && <span className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 -rotate-[15deg] bg-[#16a34a] text-white text-[0.6rem] font-bold px-2 py-0.5 rounded pointer-events-none">LUNAS</span>}
            </div>
        );
    };

    if (settingsLoading) {
        return (
            <div className="bg-white rounded-lg shadow p-6 text-center text-gray-400">
                <i className="fas fa-spinner fa-spin mr-2"></i>Memuat data Kasir...
            </div>
        );
    }

    return (
        <>

            {/* ROW 1: Data Santri */}
            <div className="bg-white rounded-lg shadow p-4 mb-4 md:mb-6 relative z-10">
                <div className="grid grid-cols-2 md:grid-cols-12 items-end gap-3 md:gap-4">
                    <div className="col-span-2 md:col-span-5" ref={sugRef}>
                        <label htmlFor="kasir-nama" className="block mb-1 text-xs sm:text-sm font-medium text-gray-700">Nama Santri</label>
                        <div className="relative">
                            <input id="kasir-nama" type="text" value={query} onChange={e => searchSantri(e.target.value)} autoComplete="off"
                                ref={searchInputRef}
                                className="w-full border border-gray-300 rounded-lg px-3 py-2.5 pr-11 text-sm focus:outline-none focus:ring-2 focus:ring-green-500"
                                placeholder="Ketik nama santri..." />
                            {query && (
                                <button type="button" onClick={clearSelection} aria-label="Hapus pilihan santri" className="absolute right-0.5 top-1/2 -translate-y-1/2 w-10 h-10 flex items-center justify-center text-gray-500 hover:text-gray-700 rounded-lg">
                                    <i className="fas fa-times" aria-hidden="true"></i>
                                </button>
                            )}
                            {showSuggestions && (
                                <div className="suggestions-list absolute top-full left-0 right-0 mt-1 bg-white border border-[#d1d5db] rounded-lg max-h-[240px] overflow-y-auto z-50 shadow-lg">
                                    {suggestions.length === 0 ? (
                                        <div className="p-3 text-gray-500 text-center text-sm">Tidak ada hasil ditemukan</div>
                                    ) : suggestions.map(s => (
                                        <button key={s.id} type="button" className="suggestion-item w-full text-left p-3 cursor-pointer border-b border-gray-100 hover:bg-[#dcfce7] last:border-b-0 min-h-[44px] focus-visible:outline-none focus-visible:bg-[#dcfce7]" onClick={() => selectSantri(s)}>
                                            <div className="font-medium text-sm text-gray-800">{s.nama}</div>
                                            <div className="text-xs text-gray-500">{s.lembaga?.nama || '-'} - Kelas {s.kelas || '-'}</div>
                                        </button>
                                    ))}
                                </div>
                            )}
                        </div>
                    </div>
                    <div className="col-span-1 md:col-span-2">
                        <label htmlFor="kasir-kelas" className="block mb-1 text-xs sm:text-sm font-medium text-gray-700">Kelas</label>
                        <input id="kasir-kelas" type="text" value={selectedSantri?.kelas || ''} readOnly className="w-full border border-gray-300 rounded-lg px-3 py-2.5 text-sm bg-gray-50 text-gray-700" />
                    </div>
                    <div className="col-span-1 md:col-span-2">
                        <label htmlFor="kasir-lembaga" className="block mb-1 text-xs sm:text-sm font-medium text-gray-700">Lembaga</label>
                        <input id="kasir-lembaga" type="text" value={selectedSantri?.lembaga?.nama || ''} readOnly className="w-full border border-gray-300 rounded-lg px-3 py-2.5 text-sm bg-gray-50 text-gray-700" />
                    </div>
                    <div className="col-span-2 md:col-span-3">
                        <label htmlFor="kasir-alamat" className="block mb-1 text-xs sm:text-sm font-medium text-gray-700">Alamat</label>
                        <input id="kasir-alamat" type="text" value={selectedSantri?.alamat || ''} readOnly className="w-full border border-gray-300 rounded-lg px-3 py-2.5 text-sm bg-gray-50 text-gray-700" />
                    </div>
                </div>
            </div>

            {/* ROW 2: Three Columns */}
            <div className="grid grid-cols-1 lg:grid-cols-12 gap-4">
                {/* COLUMN 1: Tagihan Tambahan */}
                <div className="lg:col-span-3">
                    <div className="bg-white rounded-lg shadow p-4 h-full">
                        <h2 className="text-base font-semibold text-gray-800 mb-3 pb-2 border-b">
                            <i className="fas fa-receipt mr-2 text-green-600"></i>Tagihan Tambahan
                        </h2>
                        {activeProducts.length === 0 ? (
                            <p className="text-xs text-gray-400 italic mt-4 text-center">Semua tagihan tambahan non-aktif.</p>
                        ) : (
                            <div className="grid grid-cols-2 gap-2">
                                {activeProducts.map(p => renderProductCard(p.key, p.label, p.icon, 'tambahan'))}
                            </div>
                        )}
                    </div>
                </div>

                {/* COLUMN 2: Tagihan Bulanan */}
                <div className="lg:col-span-5">
                    <div className="bg-white rounded-lg shadow p-4 h-full">
                        <h2 className="text-base font-semibold text-gray-800 mb-3 pb-2 border-b">
                            <i className="fas fa-calendar-alt mr-2 text-green-600"></i>Tagihan Syahriyah
                        </h2>
                        {(!showSyahriyah) ? (
                            <p className="text-xs text-gray-400 italic mt-4 text-center">Tagihan bulanan saat ini dinonaktifkan.</p>
                        ) : (
                            <>
                                {showSyahriyah && (
                                    <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 gap-2.5">
                                        {bulan.map((_, idx) => renderMonthCard('syahriyah', idx))}
                                    </div>
                                )}
                            </>
                        )}
                    </div>
                </div>

                {/* COLUMN 3: Ringkasan Pembayaran */}
                <div className="lg:col-span-4">
                    <div className="bg-green-50 rounded-lg shadow p-4 border border-green-200 h-full flex flex-col">
                        <h2 className="text-base font-semibold text-green-800 mb-3 pb-2 border-b border-green-200">
                            <i className="fas fa-calculator mr-2"></i>Ringkasan Pembayaran
                        </h2>
                        <ul className="text-sm text-gray-700 space-y-1 flex-grow overflow-y-auto mb-3" style={{ maxHeight: '200px' }}>
                            {summaryItems.length === 0 ? (
                                <li className="text-gray-400 italic">Pilih produk untuk melihat ringkasan</li>
                            ) : summaryItems.map(i => (
                                <li key={i.key} className="flex justify-between bg-green-100 rounded px-2 py-1">
                                    <span className="truncate mr-2">{i.label}</span>
                                    <span className="font-medium whitespace-nowrap">{formatIDR(i.nominal)}</span>
                                </li>
                            ))}
                        </ul>
                        <div className="border-t border-green-200 pt-3 space-y-3">
                            <div className="flex justify-between text-xl font-bold text-green-800">
                                <span>Total</span>
                                <span>{formatIDR(total)}</span>
                            </div>
                            <div className="flex justify-between text-sm items-center gap-3">
                                <label htmlFor="kasir-metode" className="text-gray-700 font-medium">Metode Pembayaran</label>
                                <select id="kasir-metode" value={metode} onChange={e => setMetode(e.target.value)}
                                    className="border border-gray-300 rounded-lg px-3 py-2 min-h-[44px] text-sm bg-white focus:outline-none focus:ring-2 focus:ring-green-500">
                                    <option value="Cash">Cash</option>
                                    <option value="Transfer">Transfer</option>
                                </select>
                            </div>
                            <button type="button" onClick={submitTransaction}
                                className="w-full py-3.5 min-h-[48px] bg-green-600 text-white rounded-lg text-sm sm:text-base font-semibold hover:bg-green-700 active:bg-green-800 transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-green-500">
                                <i className="fas fa-check-circle mr-2" aria-hidden="true"></i>Selesaikan Transaksi
                            </button>
                            {lastReceipt && (
                                <button type="button" onClick={reprintLastReceipt}
                                    className="w-full py-2 bg-blue-500 text-white rounded-lg text-sm font-medium hover:bg-blue-600 transition-colors">
                                    <i className="fas fa-print mr-2"></i>Cetak Ulang Struk Terakhir
                                </button>
                            )}
                            <div className="flex flex-col items-center justify-center gap-1 text-xs text-gray-500">
                                <div className="flex items-center justify-center gap-2" title={printerError || ''}>
                                    <span className={`inline-block w-2 h-2 rounded-full ${
                                        printServerOnline === true
                                            ? (printerReady === false ? 'bg-amber-500' : 'bg-green-500')
                                            : printServerOnline === false
                                                ? 'bg-red-400'
                                                : 'bg-gray-300'
                                    }`}></span>
                                    <span>
                                        Print Server:{' '}
                                        {printServerOnline === true
                                            ? (printerReady === false ? 'Online (Printer Bermasalah)' : 'Online')
                                            : printServerOnline === false
                                                ? 'Offline'
                                                : 'Mengecek...'}
                                    </span>
                                </div>
                                {printServerOnline === true && printerReady === false && printerError && (
                                    <span className="text-[11px] text-amber-600 text-center leading-tight">{printerError}</span>
                                )}
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            {/* Keyboard Shortcuts Hint (Desktop only) */}
            <button type="button" onClick={() => setShowShortcuts(!showShortcuts)} aria-label="Pintasan keyboard" aria-expanded={showShortcuts} className="hidden md:flex items-center justify-center fixed bottom-4 right-4 w-9 h-9 bg-gray-800 text-white rounded-full text-xs font-bold shadow-lg hover:bg-gray-700 z-40" title="Keyboard Shortcuts (?)">?</button>
            {showShortcuts && (
                <div className="hidden md:block fixed bottom-14 right-4 bg-gray-800 text-white text-xs rounded-xl shadow-2xl p-4 z-50 w-56">
                    <div className="font-semibold mb-2 text-sm">Keyboard Shortcuts</div>
                    <div className="space-y-1.5">
                        <div className="flex justify-between"><span>Cari santri</span><kbd className="bg-gray-700 px-1.5 py-0.5 rounded text-[10px]">Ctrl /</kbd></div>
                        <div className="flex justify-between"><span>Reset</span><kbd className="bg-gray-700 px-1.5 py-0.5 rounded text-[10px]">Esc</kbd></div>
                        <div className="flex justify-between"><span>Bayar</span><kbd className="bg-gray-700 px-1.5 py-0.5 rounded text-[10px]">Ctrl ↵</kbd></div>
                        <div className="flex justify-between"><span>Toggle metode</span><kbd className="bg-gray-700 px-1.5 py-0.5 rounded text-[10px]">Ctrl M</kbd></div>
                        <div className="flex justify-between"><span>Show / hide</span><kbd className="bg-gray-700 px-1.5 py-0.5 rounded text-[10px]">?</kbd></div>
                    </div>
                </div>
            )}


        </>
    );
}

export default Kasir;

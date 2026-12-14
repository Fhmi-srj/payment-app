import React, { useState, useEffect, useRef } from 'react';
import { API_BASE, authFetch } from '../../config/api';
import Modal from '../../components/Modal';
import Pagination, { ITEMS_PER_PAGE_DEFAULT } from '../../components/Pagination';
import { useAuth } from '../../contexts/AuthContext';

const formatIDR = (n) => 'Rp' + parseInt(n || 0).toLocaleString('id-ID');
const BULAN_NAMES = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];

function Tagihan() {
    const { user } = useAuth();
    const [santris, setSantris] = useState([]);
    const [summary, setSummary] = useState(null);
    const [loading, setLoading] = useState(true);
    const [filterLembaga, setFilterLembaga] = useState('');
    const [filterKelas, setFilterKelas] = useState('');
    const [filterStatus, setFilterStatus] = useState('');
    const [search, setSearch] = useState('');
    const [selectedSantri, setSelectedSantri] = useState(null);
    const [detailData, setDetailData] = useState(null);
    const [showDetail, setShowDetail] = useState(false);
    const [detailLoading, setDetailLoading] = useState(false);
    const [tagihanSettings, setTagihanSettings] = useState({});
    const [tagihanList, setTagihanList] = useState([]);
    const [expandSyahriyah, setExpandSyahriyah] = useState(false);
    const [lembagas, setLembagas] = useState([]);

    // Load tagihan settings and lembagas
    useEffect(() => {
        const loadInitialData = async () => {
            try {
                const [settingsRes, lembagasRes] = await Promise.all([
                    authFetch(`${API_BASE}/settings/tagihan`),
                    authFetch(`${API_BASE}/settings/lembaga`)
                ]);
                const [settingsJson, lembagasJson] = await Promise.all([
                    settingsRes.json(),
                    lembagasRes.json()
                ]);
                if (settingsJson.success) {
                    setTagihanSettings(settingsJson.data);
                    setTagihanList(settingsJson.list);
                }
                if (lembagasJson.success) setLembagas(lembagasJson.data);
            } catch (e) { console.error('Failed to load initial data:', e); }
        };
        loadInitialData();
    }, []);

    // Pagination state
    const [currentPage, setCurrentPage] = useState(1);
    const [itemsPerPage, setItemsPerPage] = useState(ITEMS_PER_PAGE_DEFAULT);

    // Print report state
    const [showPrint, setShowPrint] = useState(false);
    const [reportData, setReportData] = useState([]);
    const [reportLoading, setReportLoading] = useState(false);
    const printRef = useRef(null);
    const [showSantriPrint, setShowSantriPrint] = useState(false);
    const santriPrintRef = useRef(null);

    useEffect(() => { loadData(); loadSummary(); }, [filterLembaga, filterKelas, filterStatus, search]);

    // Reset page when filters change
    useEffect(() => { setCurrentPage(1); }, [filterLembaga, filterKelas, filterStatus, search]);

    const loadData = async () => {
        setLoading(true);
        try {
            const p = new URLSearchParams();
            if (filterLembaga) p.append('lembaga', filterLembaga);
            if (filterKelas) p.append('kelas', filterKelas);
            if (filterStatus) p.append('status_bayar', filterStatus);
            if (search) p.append('search', search);
            const res = await authFetch(`${API_BASE}/tagihan?${p}`);
            const json = await res.json();
            if (json.success) setSantris(json.data);
        } catch (e) { console.error(e); }
        finally { setLoading(false); }
    };

    const loadSummary = async () => {
        try {
            const res = await authFetch(`${API_BASE}/tagihan/summary`);
            const json = await res.json();
            if (json.success) setSummary(json.data);
        } catch (e) { console.error(e); }
    };

    const openDetail = async (santri) => {
        setSelectedSantri(santri);
        setDetailData(null);
        setDetailLoading(true);
        setShowDetail(true);
        try {
            const res = await authFetch(`${API_BASE}/tagihan/${santri.id}`);
            const json = await res.json();
            if (json.success) setDetailData(json.data);
        } catch (e) { console.error(e); }
        finally { setDetailLoading(false); }
    };

    const resetFilters = () => {
        setFilterLembaga(''); setFilterKelas(''); setFilterStatus(''); setSearch('');
    };

    const loadReport = async () => {
        setReportLoading(true);
        setShowPrint(true);
        try {
            const p = new URLSearchParams();
            if (filterLembaga) p.append('lembaga', filterLembaga);
            if (filterKelas) p.append('kelas', filterKelas);
            if (filterStatus) p.append('status_bayar', filterStatus);
            if (search) p.append('search', search);
            if (tagihanSettings.syahriyah?.nominal) p.append('nominal_syahriyah', tagihanSettings.syahriyah.nominal);
            const res = await authFetch(`${API_BASE}/tagihan/report?${p}`);
            const json = await res.json();
            if (json.success) setReportData(json.data);
        } catch (e) { console.error(e); }
        finally { setReportLoading(false); }
    };

    const handlePrint = () => {
        const content = printRef.current;
        if (!content) return;
        const win = window.open('', '_blank');
        win.document.write(`
            <html><head><title>Laporan Tagihan Syahriyah</title>
            <style>
                @page { size: landscape; margin: 10mm; }
                body { font-family: Arial, sans-serif; font-size: 10px; margin: 0; padding: 0; }
                table { border-collapse: collapse; width: 100%; }
                thead { display: table-header-group; }
                tfoot { display: table-footer-group; }
                th, td { border: 1px solid #333; padding: 3px 5px; text-align: center; }
                th { background: #166534; color: white; font-size: 9px; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
                td { font-size: 9px; }
                .kop-row td { border: none; padding: 0; }
                .kop-content { text-align: center; padding: 5px 0 8px 0; }
                .kop-content h2 { margin: 2px 0; font-size: 16px; font-weight: 800; color: #166534; }
                .kop-content p { margin: 0; font-size: 9px; color: #555; }
                .kop-line { height: 2px; background: #166534; margin: 6px 0 4px 0; }
                .footer-row td { border: none; padding: 0; }
            </style></head><body>
            ${content.innerHTML}
            </body></html>
        `);
        win.document.close();
        setTimeout(() => { win.print(); win.close(); }, 300);
    };

    const handlePrintSantri = () => {
        const content = santriPrintRef.current;
        if (!content || !detailData) return;
        const win = window.open('', '_blank');
        if (!win) return;
        win.document.write(`
            <html><head><title>Laporan Keuangan Santri - ${detailData.santri.nama}</title>
            <style>
                @page { size: A4 portrait; margin: 12mm; }
                * { box-sizing: border-box; -webkit-print-color-adjust: exact !important; print-color-adjust: exact !important; }
                body { font-family: 'Segoe UI', Arial, sans-serif; font-size: 11px; color: #1f2937; margin: 0; padding: 0; line-height: 1.45; }
                .sr-header { display: flex; align-items: center; justify-content: space-between; border-bottom: 2.5px solid #166534; padding-bottom: 10px; margin-bottom: 12px; gap: 12px; }
                .sr-kop-left { display: flex; align-items: center; gap: 10px; }
                .sr-kop-logo { width: 48px; height: 48px; object-fit: contain; }
                .sr-kop-title { font-size: 14px; font-weight: 800; color: #166534; margin: 0; }
                .sr-kop-sub { font-size: 9.5px; color: #4b5563; margin: 2px 0 0; }
                .sr-doc-badge { text-align: right; }
                .sr-doc-label { font-size: 11px; font-weight: 800; color: #166534; letter-spacing: 0.5px; }
                .sr-doc-date { font-size: 9.5px; color: #6b7280; margin-top: 2px; }
                .sr-info-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 8px; padding: 10px 12px; margin-bottom: 12px; font-size: 10.5px; }
                .sr-info-row { display: flex; margin-bottom: 3px; }
                .sr-info-key { width: 105px; color: #64748b; flex-shrink: 0; }
                .sr-info-val { font-weight: 600; color: #0f172a; }
                .sr-status-box { border-radius: 8px; padding: 10px 14px; margin-bottom: 12px; display: flex; align-items: center; justify-content: space-between; }
                .sr-status-lunas { background: #f0fdf4; border: 1.5px solid #16a34a; color: #166534; }
                .sr-status-nunggak { background: #fef2f2; border: 1.5px solid #dc2626; color: #991b1b; }
                .sr-section-title { font-size: 11px; font-weight: 700; color: #166534; margin: 12px 0 6px; text-transform: uppercase; letter-spacing: 0.4px; }
                table.sr-table { width: 100%; border-collapse: collapse; margin-bottom: 10px; font-size: 10.5px; }
                table.sr-table th { background: #166534; color: #fff; padding: 6px 8px; text-align: left; font-weight: 600; border: 1px solid #166534; }
                table.sr-table td { padding: 5px 8px; border: 1px solid #cbd5e1; }
                table.sr-table tr:nth-child(even) td { background: #f8fafc; }
                .sr-month-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 6px; margin-bottom: 6px; }
                .sr-month-card { border-radius: 6px; padding: 6px 8px; text-align: center; border: 1px solid; font-size: 10px; }
                .sr-month-ok { background: #f0fdf4; border-color: #bbf7d0; color: #166534; }
                .sr-month-due { background: #fef2f2; border-color: #fecaca; color: #b91c1c; }
                .sr-note { background: #fffbeb; border: 1px solid #fde68a; border-radius: 6px; padding: 8px 10px; font-size: 9.5px; color: #92400e; margin-top: 10px; }
                .sr-footer { margin-top: 16px; display: flex; justify-content: flex-end; }
                .sr-sign { width: 190px; text-align: center; font-size: 10.5px; }
                .sr-sign-line { margin-top: 46px; border-bottom: 1px solid #334155; padding-bottom: 3px; font-weight: 700; }
            </style></head><body>
            ${content.innerHTML}
            </body></html>
        `);
        win.document.close();
        setTimeout(() => { win.print(); win.close(); }, 300);
    };


    // Pagination calculations
    const totalPages = Math.ceil(santris.length / itemsPerPage);
    const paginatedSantris = santris.slice(
        (currentPage - 1) * itemsPerPage,
        currentPage * itemsPerPage
    );

    return (
        <>

            {/* Summary Cards */}
            {summary && (
                <div className="grid grid-cols-2 lg:grid-cols-4 gap-3 mb-4">
                    <div className="bg-white rounded-lg shadow p-3 border-l-4 border-blue-500 min-w-0">
                        <div className="text-xs text-gray-600 mb-1">Total Santri Aktif</div>
                        <div className="text-base sm:text-xl font-bold text-gray-800">{summary.total_santri}</div>
                    </div>
                    <div className="bg-white rounded-lg shadow p-3 border-l-4 border-red-500 min-w-0">
                        <div className="text-xs text-gray-600 mb-1">Santri Nunggak</div>
                        <div className="text-base sm:text-xl font-bold text-red-600">{summary.santri_nunggak}</div>
                    </div>
                    <div className="bg-white rounded-lg shadow p-3 border-l-4 border-green-500 min-w-0">
                        <div className="text-xs text-gray-600 mb-1">Santri Lunas</div>
                        <div className="text-base sm:text-xl font-bold text-green-600">{summary.santri_lunas}</div>
                    </div>
                    <div className="bg-white rounded-lg shadow p-3 border-l-4 border-orange-500 min-w-0">
                        <div className="text-xs text-gray-600 mb-1">Total Tunggakan</div>
                        <div className="text-sm sm:text-xl font-bold text-orange-600 break-words">{formatIDR(summary.total_tunggakan)}</div>
                    </div>
                </div>
            )}

            {/* Breakdown per Jenis */}
            {summary && summary.breakdown_jenis && summary.breakdown_jenis.length > 0 && (
                <div className="bg-white rounded-lg shadow p-4 mb-4">
                    <h2 className="text-sm font-semibold text-gray-800 mb-3"><i className="fas fa-chart-pie mr-2 text-green-600" aria-hidden="true"></i>Tunggakan per Jenis</h2>
                    <div className="grid grid-cols-2 md:grid-cols-4 gap-2">
                        {summary.breakdown_jenis.map((b, idx) => (
                            <div key={idx} className="bg-orange-50 rounded-lg p-3 border border-orange-100 min-w-0">
                                <div className="text-xs font-medium text-gray-700 truncate">{b.jenis}</div>
                                <div className="text-xs sm:text-sm font-bold text-orange-600 mt-1 break-words">{formatIDR(b.total_sisa)}</div>
                                <div className="text-[11px] text-gray-500">{b.jumlah_santri} santri</div>
                            </div>
                        ))}
                    </div>
                </div>
            )}

            {/* Filters */}
            <div className="bg-white rounded-lg shadow p-4 mb-4">
                <div className="grid grid-cols-2 md:flex md:flex-wrap items-end gap-3">
                    <div className="col-span-2 md:flex-1 md:min-w-[160px]">
                        <label htmlFor="tagihan-search" className="block mb-1 text-xs font-medium text-gray-700">Cari Santri</label>
                        <input id="tagihan-search" type="text" value={search} onChange={e => setSearch(e.target.value)} placeholder="Nama santri..."
                            className="w-full border border-gray-300 rounded-lg px-3 py-2 min-h-[44px] md:min-h-0 text-sm focus:outline-none focus:ring-2 focus:ring-green-500" />
                    </div>
                    <div className="col-span-1 md:w-36">
                        <label htmlFor="tagihan-lembaga" className="block mb-1 text-xs font-medium text-gray-700">Lembaga</label>
                        <select id="tagihan-lembaga" value={filterLembaga} onChange={e => setFilterLembaga(e.target.value)}
                            className="w-full border border-gray-300 rounded-lg px-3 py-2 min-h-[44px] md:min-h-0 text-sm bg-white focus:outline-none focus:ring-2 focus:ring-green-500">
                            <option value="">Semua</option>
                            {lembagas.map(l => <option key={l.id} value={l.id}>{l.nama}</option>)}
                        </select>
                    </div>
                    <div className="col-span-1 md:w-36">
                        <label htmlFor="tagihan-status" className="block mb-1 text-xs font-medium text-gray-700">Status Bayar</label>
                        <select id="tagihan-status" value={filterStatus} onChange={e => setFilterStatus(e.target.value)}
                            className="w-full border border-gray-300 rounded-lg px-3 py-2 min-h-[44px] md:min-h-0 text-sm bg-white focus:outline-none focus:ring-2 focus:ring-green-500">
                            <option value="">Semua</option>
                            <option value="nunggak">Nunggak</option>
                            <option value="lunas">Lunas</option>
                        </select>
                    </div>
                    <button type="button" onClick={resetFilters} className="col-span-1 md:w-auto px-4 py-2 min-h-[44px] md:min-h-0 border border-gray-300 rounded-lg text-sm text-gray-700 hover:bg-gray-100">
                        <i className="fas fa-undo mr-1" aria-hidden="true"></i>Reset
                    </button>
                    <button type="button" onClick={loadReport} className="col-span-1 md:w-auto px-4 py-2 min-h-[44px] md:min-h-0 bg-green-600 text-white rounded-lg text-sm font-medium hover:bg-green-700 transition-colors">
                        <i className="fas fa-print mr-1" aria-hidden="true"></i>Cetak Laporan
                    </button>
                </div>
            </div>

            {/* List / Table */}
            <div className="bg-white rounded-lg shadow overflow-hidden">
                {/* Mobile Card List */}
                <div className="md:hidden divide-y divide-gray-100">
                    {loading ? (
                        <div className="p-8 text-center text-gray-500 text-sm"><i className="fas fa-spinner fa-spin mr-1" aria-hidden="true"></i>Memuat...</div>
                    ) : paginatedSantris.length === 0 ? (
                        <div className="p-8 text-center text-gray-500 text-sm">
                            <i className="fas fa-inbox text-3xl mb-2 block text-gray-300" aria-hidden="true"></i>Tidak ada data
                        </div>
                    ) : paginatedSantris.map((s) => {
                        const total = Number(s.total_tagihan ?? 0);
                        const lunas = total <= 0;

                        return (
                            <div key={s.id} className="p-3.5 space-y-2.5">
                                <div className="flex items-start justify-between gap-2">
                                    <div className="min-w-0">
                                        <div className="text-sm font-semibold text-gray-800 truncate">{s.nama}</div>
                                        <div className="text-xs text-gray-500">{s.lembaga?.nama || '-'} · Kelas {s.kelas}</div>
                                    </div>
                                    <span className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-[11px] font-semibold shrink-0 ${lunas ? 'bg-green-100 text-green-700' : 'bg-red-100 text-red-700'}`}>
                                        {lunas ? 'Lunas' : 'Nunggak'}
                                    </span>
                                </div>
                                <div className="flex items-center justify-between gap-3">
                                    <span className="text-xs text-gray-500">Total Tagihan</span>
                                    <div className={`text-sm font-bold ${lunas ? 'text-green-600' : 'text-red-600'}`}>
                                        {lunas ? 'LUNAS' : formatIDR(total)}
                                    </div>
                                </div>
                                <button type="button" onClick={() => openDetail(s)}
                                    className="w-full py-2 min-h-[40px] rounded-lg bg-green-50 text-green-700 hover:bg-green-100 text-xs font-semibold">
                                    <i className="fas fa-eye mr-1.5" aria-hidden="true"></i>Lihat Detail Tagihan
                                </button>
                            </div>
                        );
                    })}
                </div>

                {/* Desktop Table */}
                <div className="hidden md:block overflow-x-auto">
                    <table className="w-full text-sm">
                        <thead className="bg-green-50 text-green-800">
                            <tr>
                                <th className="px-4 py-3 text-left font-semibold">No</th>
                                <th className="px-4 py-3 text-left font-semibold">Nama</th>
                                <th className="px-4 py-3 text-left font-semibold">Lembaga</th>
                                <th className="px-4 py-3 text-left font-semibold">Kelas</th>
                                <th className="px-4 py-3 text-right font-semibold">Total Tagihan</th>
                                <th className="px-4 py-3 text-center font-semibold">Status</th>
                                <th className="px-4 py-3 text-center font-semibold">Aksi</th>
                            </tr>
                        </thead>
                        <tbody className="divide-y divide-gray-100">
                            {loading ? (
                                <tr><td colSpan={7} className="px-4 py-8 text-center text-gray-400"><i className="fas fa-spinner fa-spin mr-1"></i>Memuat...</td></tr>
                            ) : paginatedSantris.length === 0 ? (
                                <tr><td colSpan={7} className="px-4 py-8 text-center text-gray-400">
                                    <i className="fas fa-inbox text-3xl mb-2 block"></i>Tidak ada data
                                </td></tr>
                            ) : paginatedSantris.map((s, idx) => {
                                const total = s.total_tagihan;
                                const lunas = total <= 0;

                                return (
                                    <tr key={s.id} className="hover:bg-gray-50">
                                        <td className="px-4 py-3">{(currentPage - 1) * itemsPerPage + idx + 1}</td>
                                        <td className="px-4 py-3 font-medium">{s.nama}</td>
                                        <td className="px-4 py-3">{s.lembaga?.nama || '-'}</td>
                                        <td className="px-4 py-3">{s.kelas}</td>
                                        <td className={`px-4 py-3 text-right font-semibold ${lunas ? 'text-green-600' : 'text-red-600'}`}>
                                            {lunas ? 'LUNAS' : formatIDR(total)}
                                        </td>
                                        <td className="px-4 py-3 text-center">
                                            <span className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-[10px] font-semibold ${lunas ? 'bg-green-100 text-green-700' : 'bg-red-100 text-red-700'}`}>
                                                <span className={`w-1.5 h-1.5 rounded-full ${lunas ? 'bg-green-500' : 'bg-red-500'}`}></span>
                                                {lunas ? 'Lunas' : 'Nunggak'}
                                            </span>
                                        </td>
                                        <td className="px-4 py-3 text-center">
                                            <button onClick={() => openDetail(s)} className="text-green-600 hover:text-green-800 text-xs shadow-sm bg-white border border-green-200 px-2.5 py-1 rounded-md">
                                                <i className="fas fa-eye mr-1"></i>Detail
                                            </button>
                                        </td>
                                    </tr>
                                );
                            })}
                        </tbody>
                    </table>
                </div>
                {!loading && santris.length > 0 && (
                    <Pagination
                        currentPage={currentPage}
                        totalPages={totalPages}
                        onPageChange={setCurrentPage}
                        totalItems={santris.length}
                        itemsPerPage={itemsPerPage}
                        onLimitChange={(limit) => { setItemsPerPage(limit); setCurrentPage(1); }}
                    />
                )}
            </div>

            {/* Detail Modal */}
            <Modal isOpen={showDetail} onClose={() => setShowDetail(false)} maxWidth="max-w-2xl">
                {detailLoading ? (
                    <div className="flex flex-col items-center justify-center p-8 text-gray-500">
                        <i className="fas fa-spinner fa-spin text-2xl mb-2 text-green-600"></i>
                        <span>Memuat detail tagihan...</span>
                    </div>
                ) : detailData ? (
                    <>
                        <div className="p-4 sm:p-5 border-b flex justify-between items-center gap-2 bg-gray-50 rounded-t-xl">
                            <div className="min-w-0">
                                <h3 className="font-semibold text-gray-800 text-base sm:text-lg truncate"><i className="fas fa-user-circle mr-2 text-green-600" aria-hidden="true"></i>{detailData.santri.nama}</h3>
                                <p className="text-xs text-gray-500 mt-0.5">{detailData.santri.lembaga?.nama || '-'} · Kelas {detailData.santri.kelas}</p>
                            </div>
                            <div className="flex items-center gap-2 shrink-0">
                                <button
                                    type="button"
                                    onClick={() => setShowSantriPrint(true)}
                                    className="px-3 py-2 min-h-[40px] bg-green-600 hover:bg-green-700 text-white rounded-lg text-xs sm:text-sm font-medium inline-flex items-center gap-1.5 shadow-sm"
                                >
                                    <i className="fas fa-print" aria-hidden="true"></i>
                                    <span>Cetak Laporan</span>
                                </button>
                                <button
                                    type="button"
                                    onClick={() => setShowDetail(false)}
                                    aria-label="Tutup dialog"
                                    className="w-10 h-10 flex items-center justify-center bg-white rounded-full text-gray-500 hover:text-gray-700 shadow-sm border border-gray-200"
                                >
                                    <i className="fas fa-times" aria-hidden="true"></i>
                                </button>
                            </div>
                        </div>

                        <div className="p-5 bg-white">
                            <h4 className="text-sm font-semibold text-gray-700 mb-3"><i className="fas fa-list-alt mr-2 text-green-600"></i>Detail Tagihan</h4>
                            <div className="space-y-2 mb-6">
                                {detailData.breakdown.map((b, idx) => {
                                    const isSyahriyah = b.field === 'syahriyah';
                                    const bulanBelum = isSyahriyah && b.bulan_detail ? b.bulan_detail.filter(m => !m.lunas).length : 0;
                                    return (
                                        <div key={idx} className="mb-2">
                                            <div 
                                                onClick={() => { if(isSyahriyah && !b.lunas) setExpandSyahriyah(!expandSyahriyah) }} 
                                                className={`flex items-center justify-between p-3 ${isSyahriyah && !b.lunas ? 'cursor-pointer hover:border-red-400' : ''} ${b.lunas ? 'bg-green-50 border border-green-200 rounded-lg' : 'bg-red-50 border border-red-200'}`}
                                                style={{ borderRadius: (isSyahriyah && !b.lunas && expandSyahriyah) ? '0.5rem 0.5rem 0 0' : '0.5rem' }}
                                            >
                                                <div className="flex items-center gap-3">
                                                    <i className={`fas ${b.lunas ? 'fa-check-circle text-green-500' : 'fa-times-circle text-red-500'}`}></i>
                                                    <span className="text-sm font-medium text-gray-700">
                                                        {b.jenis} {isSyahriyah && !b.lunas && bulanBelum > 0 ? <span className="ml-1 text-xs text-red-500 font-normal">({bulanBelum} bln blm lunas)</span> : ''}
                                                    </span>
                                                </div>
                                                <span className={`text-sm font-semibold ${b.lunas ? 'text-green-600' : 'text-red-600'}`}>
                                                    {b.lunas ? 'LUNAS' : formatIDR(b.sisa)}
                                                    {isSyahriyah && !b.lunas && <i className={`fas fa-chevron-${expandSyahriyah ? 'up' : 'down'} ml-3 text-red-400 transition-transform duration-200`}></i>}
                                                </span>
                                            </div>
                                            {isSyahriyah && !b.lunas && expandSyahriyah && b.bulan_detail && (
                                                <div className="bg-[#fff1f2] border border-red-200 border-t-0 p-3 -mt-[1px]" style={{ borderRadius: '0 0 0.5rem 0.5rem' }}>
                                                    <div className="grid grid-cols-3 sm:grid-cols-4 gap-2 mb-3">
                                                        {b.bulan_detail.map((m) => (
                                                            <div key={m.bulan} className={`flex flex-col items-center p-2 rounded-lg border text-xs ${m.lunas ? 'bg-green-50 border-green-200' : 'bg-red-50 border-red-200'}`}>
                                                                <span className={`font-semibold ${m.lunas ? 'text-green-700' : 'text-red-700'}`}>{m.nama.substring(0, 3)}</span>
                                                                <i className={`fas ${m.lunas ? 'fa-check-circle text-green-500' : 'fa-times-circle text-red-400'} text-sm my-0.5`}></i>
                                                                <span className={`text-[10px] ${m.lunas ? 'text-green-600' : 'text-red-600'} font-medium`}>
                                                                    {m.lunas ? 'Lunas' : formatIDR(m.sisa)}
                                                                </span>
                                                            </div>
                                                        ))}
                                                    </div>
                                                    <div className="flex items-start gap-2 text-xs text-gray-500 border-t border-red-200 pt-2">
                                                        <i className="fas fa-info-circle mt-0.5"></i>
                                                        <p>Nominal per bulan: {formatIDR(b.nominal_per_bulan)} · Total sisa: {formatIDR(b.sisa)}</p>
                                                    </div>
                                                </div>
                                            )}
                                        </div>
                                    )
                                })}
                                <div className="flex justify-between p-3 bg-gray-100 rounded-lg mt-2 border-t-2 border-gray-300">
                                    <span className="font-bold text-gray-800">TOTAL TAGIHAN</span>
                                    <span className={`font-bold ${detailData.total_tagihan > 0 ? 'text-red-600' : 'text-green-600'}`}>
                                        {detailData.total_tagihan > 0 ? formatIDR(detailData.total_tagihan) : 'LUNAS'}
                                    </span>
                                </div>
                            </div>

                            <h4 className="text-sm font-semibold text-gray-700 mb-3"><i className="fas fa-history mr-2 text-green-600"></i>Riwayat Pembayaran</h4>
                            {detailData.riwayat.length === 0 ? (
                                <p className="text-xs text-gray-400 italic">Belum ada riwayat pembayaran</p>
                            ) : (
                                <div className="space-y-2">
                                    {detailData.riwayat.map((r, idx) => (
                                        <div key={idx} className="flex items-center justify-between p-3 bg-gray-50 border border-gray-100 rounded-lg">
                                            <div>
                                                <div className="text-xs font-medium text-gray-700">{new Date(r.tanggal).toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' })}</div>
                                                <div className="text-[10px] text-gray-400 mt-0.5">{r.items.map(i => i.nama).join(', ')}</div>
                                            </div>
                                            <div className="text-right">
                                                <div className="text-sm font-semibold text-green-600">{formatIDR(r.total)}</div>
                                                <div className="text-[10px] text-gray-400 mt-0.5">M-Via: {r.metode}</div>
                                            </div>
                                        </div>
                                    ))}
                                </div>
                            )}
                        </div>
                    </>
                ) : null}
            </Modal>

            {/* Print Santri Financial Report Modal (Parent-friendly) */}
            <Modal isOpen={showSantriPrint} onClose={() => setShowSantriPrint(false)} maxWidth="max-w-3xl">
                <div className="p-4 border-b flex flex-wrap justify-between items-center gap-2 bg-gray-50 rounded-t-xl">
                    <h3 className="font-semibold text-gray-800 text-sm sm:text-base">
                        <i className="fas fa-file-invoice mr-2 text-green-600" aria-hidden="true"></i>Laporan Keuangan Wali Santri
                    </h3>
                    <div className="flex items-center gap-2">
                        <button
                            type="button"
                            onClick={handlePrintSantri}
                            className="px-4 py-2 min-h-[40px] bg-green-600 text-white rounded-lg text-xs sm:text-sm font-medium hover:bg-green-700 shadow-sm inline-flex items-center gap-1.5"
                        >
                            <i className="fas fa-print" aria-hidden="true"></i>Cetak / Simpan PDF
                        </button>
                        <button
                            type="button"
                            onClick={() => setShowSantriPrint(false)}
                            aria-label="Tutup dialog"
                            className="w-10 h-10 flex items-center justify-center bg-white rounded-full text-gray-500 hover:text-gray-700 border border-gray-200"
                        >
                            <i className="fas fa-times" aria-hidden="true"></i>
                        </button>
                    </div>
                </div>
                {detailData && (() => {
                    const santri = detailData.santri;
                    const isAllLunas = detailData.total_tagihan <= 0;
                    const syahriyahItem = detailData.breakdown.find(b => b.field === 'syahriyah' && b.bulan_detail);
                    const printDate = new Date().toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' });
                    return (
                        <div className="p-4 sm:p-6 overflow-y-auto bg-white" style={{ maxHeight: '76vh' }}>
                            <div ref={santriPrintRef}>
                                {/* Kop Pondok */}
                                <div className="sr-header flex flex-col sm:flex-row sm:items-center justify-between border-b-2 border-[#166534] pb-3 mb-3 gap-2">
                                    <div className="sr-kop-left flex items-center gap-3">
                                        <img src="/logo pondok.png" alt="Logo Pondok" className="sr-kop-logo w-12 h-12 object-contain shrink-0" />
                                        <div>
                                            <h2 className="sr-kop-title text-sm sm:text-base font-extrabold text-[#166534] leading-tight">PONDOK PESANTREN NURUL HUDA AN-NAJAH</h2>
                                            <p className="sr-kop-sub text-[11px] text-gray-600">Simbangkulon, Pekalongan, Jawa Tengah 51173</p>
                                        </div>
                                    </div>
                                    <div className="sr-doc-badge sm:text-right">
                                        <div className="sr-doc-label text-xs font-extrabold text-[#166534] tracking-wide">LAPORAN KEUANGAN SANTRI</div>
                                        <div className="sr-doc-date text-[11px] text-gray-500">Tanggal Cetak: {printDate}</div>
                                    </div>
                                </div>

                                {/* Identitas Santri & Wali */}
                                <div className="sr-info-grid grid grid-cols-1 sm:grid-cols-2 gap-2 sm:gap-4 bg-slate-50 border border-slate-200 rounded-lg p-3 mb-3 text-xs">
                                    <div className="space-y-1">
                                        <div className="sr-info-row flex"><span className="sr-info-key w-28 text-gray-500 shrink-0">Nama Santri</span><span className="sr-info-val font-semibold text-gray-900">: {santri.nama}</span></div>
                                        <div className="sr-info-row flex"><span className="sr-info-key w-28 text-gray-500 shrink-0">NIS</span><span className="sr-info-val font-semibold text-gray-900">: {santri.nis || '-'}</span></div>
                                        <div className="sr-info-row flex"><span className="sr-info-key w-28 text-gray-500 shrink-0">Lembaga / Kelas</span><span className="sr-info-val font-semibold text-gray-900">: {santri.lembaga?.nama || '-'} · Kelas {santri.kelas || '-'}</span></div>
                                        <div className="sr-info-row flex"><span className="sr-info-key w-28 text-gray-500 shrink-0">Tahun Ajaran</span><span className="sr-info-val font-semibold text-gray-900">: {santri.tahun_ajaran?.nama || '-'}</span></div>
                                    </div>
                                    <div className="space-y-1">
                                        <div className="sr-info-row flex"><span className="sr-info-key w-28 text-gray-500 shrink-0">Nama Ayah / Wali</span><span className="sr-info-val font-semibold text-gray-900">: {santri.ayah || '-'}</span></div>
                                        <div className="sr-info-row flex"><span className="sr-info-key w-28 text-gray-500 shrink-0">Nama Ibu</span><span className="sr-info-val font-semibold text-gray-900">: {santri.ibu || '-'}</span></div>
                                        <div className="sr-info-row flex"><span className="sr-info-key w-28 text-gray-500 shrink-0">Kategori</span><span className="sr-info-val font-semibold text-gray-900">: {santri.yayasan || '-'}</span></div>
                                        <div className="sr-info-row flex"><span className="sr-info-key w-28 text-gray-500 shrink-0">No HP</span><span className="sr-info-val font-semibold text-gray-900">: {santri.no_hp || '-'}</span></div>
                                    </div>
                                </div>

                                {/* Highlight Status Box */}
                                <div className={`sr-status-box rounded-lg px-4 py-3 mb-3 flex flex-wrap items-center justify-between gap-2 border ${isAllLunas ? 'sr-status-lunas bg-green-50 border-green-600 text-green-800' : 'sr-status-nunggak bg-red-50 border-red-600 text-red-900'}`}>
                                    <div>
                                        <div className="text-[11px] uppercase font-bold tracking-wide opacity-80">Ringkasan Status Pembayaran</div>
                                        <div className="text-sm font-bold">{isAllLunas ? 'SELURUH TAGIHAN SUDAH LUNAS' : 'MASIH TERDAPAT SISA TAGIHAN'}</div>
                                    </div>
                                    <div className="text-right">
                                        <div className="text-[11px] opacity-80">Total Sisa Tagihan</div>
                                        <div className="text-lg font-extrabold">{isAllLunas ? 'Rp0 (LUNAS)' : formatIDR(detailData.total_tagihan)}</div>
                                    </div>
                                </div>

                                {/* Tabel Rincian Tagihan */}
                                <div className="sr-section-title text-xs font-bold text-[#166534] uppercase tracking-wide mb-1.5">Rincian Kewajiban Pembayaran</div>
                                <div className="overflow-x-auto mb-3">
                                    <table className="sr-table w-full border-collapse text-[11px] sm:text-xs">
                                        <thead>
                                            <tr className="bg-[#166534] text-white">
                                                <th className="p-1.5 sm:p-2 border border-[#166534] w-7 sm:w-9 text-center">No</th>
                                                <th className="p-1.5 sm:p-2 border border-[#166534] text-left">Pembayaran</th>
                                                <th className="p-1.5 sm:p-2 border border-[#166534] text-center sm:w-28">Status</th>
                                                <th className="p-1.5 sm:p-2 border border-[#166534] text-right sm:w-32">Sisa</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            {detailData.breakdown.map((b, i) => (
                                                <tr key={b.field || i} className={i % 2 === 1 ? 'bg-slate-50' : ''}>
                                                    <td className="p-1.5 sm:p-2 border border-slate-300 text-center">{i + 1}</td>
                                                    <td className="p-1.5 sm:p-2 border border-slate-300 font-medium text-gray-800 whitespace-normal break-words">{b.jenis}</td>
                                                    <td className={`p-1.5 sm:p-2 border border-slate-300 text-center font-semibold whitespace-normal ${b.lunas ? 'text-green-700' : 'text-red-700'}`}>
                                                        {b.lunas ? '✓ Lunas' : 'Belum'}
                                                    </td>
                                                    <td className={`p-1.5 sm:p-2 border border-slate-300 text-right font-semibold ${b.lunas ? 'text-green-700' : 'text-red-700'}`}>
                                                        {b.lunas ? 'Rp0' : formatIDR(b.sisa)}
                                                    </td>
                                                </tr>
                                            ))}
                                            <tr className="bg-slate-100 font-bold">
                                                <td colSpan={3} className="p-1.5 sm:p-2 border border-slate-300 text-right text-gray-900 whitespace-normal">TOTAL SISA YANG PERLU DILUNASI</td>
                                                <td className={`p-1.5 sm:p-2 border border-slate-300 text-right ${isAllLunas ? 'text-green-700' : 'text-red-700'}`}>
                                                    {isAllLunas ? 'LUNAS (Rp0)' : formatIDR(detailData.total_tagihan)}
                                                </td>
                                            </tr>
                                        </tbody>
                                    </table>
                                </div>

                                {/* Grid 12 Bulan Syahriyah */}
                                {syahriyahItem && (
                                    <>
                                        <div className="sr-section-title text-xs font-bold text-[#166534] uppercase tracking-wide mb-1.5">
                                            Status Syahriyah Bulanan (Tarif: {formatIDR(syahriyahItem.nominal_per_bulan)}/bulan)
                                        </div>
                                        <div className="sr-month-grid grid grid-cols-3 sm:grid-cols-4 gap-1.5 mb-3">
                                            {syahriyahItem.bulan_detail.map(m => (
                                                <div key={m.bulan} className={`sr-month-card rounded-md p-2 text-center border text-[11px] ${m.lunas ? 'sr-month-ok bg-green-50 border-green-200 text-green-800' : 'sr-month-due bg-red-50 border-red-200 text-red-700'}`}>
                                                    <div className="font-bold">{m.nama}</div>
                                                    <div className="font-semibold mt-0.5">{m.lunas ? '✓ Lunas' : formatIDR(m.sisa)}</div>
                                                </div>
                                            ))}
                                        </div>
                                    </>
                                )}

                                {/* Riwayat Pembayaran Terakhir */}
                                <div className="sr-section-title text-xs font-bold text-[#166534] uppercase tracking-wide mb-1.5">Riwayat Pembayaran Terakhir</div>
                                {detailData.riwayat.length === 0 ? (
                                    <p className="text-xs text-gray-500 italic mb-3">Belum ada riwayat pembayaran yang tercatat.</p>
                                ) : (
                                    <div className="overflow-x-auto mb-3">
                                        <table className="sr-table w-full border-collapse text-xs">
                                            <thead>
                                                <tr className="bg-[#166534] text-white">
                                                    <th className="p-2 border border-[#166534] text-left w-28">Tanggal</th>
                                                    <th className="p-2 border border-[#166534] text-left">Keterangan Pembayaran</th>
                                                    <th className="p-2 border border-[#166534] text-center w-20">Metode</th>
                                                    <th className="p-2 border border-[#166534] text-right w-28">Jumlah</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                {detailData.riwayat.map((r, idx) => (
                                                    <tr key={idx} className={idx % 2 === 1 ? 'bg-slate-50' : ''}>
                                                        <td className="p-2 border border-slate-300">{new Date(r.tanggal).toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' })}</td>
                                                        <td className="p-2 border border-slate-300">{r.items.map(i => i.nama).join(', ')}</td>
                                                        <td className="p-2 border border-slate-300 text-center">{r.metode}</td>
                                                        <td className="p-2 border border-slate-300 text-right font-semibold text-green-700">{formatIDR(r.total)}</td>
                                                    </tr>
                                                ))}
                                            </tbody>
                                        </table>
                                    </div>
                                )}

                                {/* Catatan Wali Santri & Pengesahan */}
                                <div className="sr-note bg-amber-50 border border-amber-200 rounded-md p-2.5 text-[11px] text-amber-900 mt-2">
                                    <strong>Catatan untuk Orang Tua / Wali Santri:</strong> Apabila terdapat perbedaan data atau pembayaran yang belum tercatat, mohon konfirmasi kepada Bendahara Pondok dengan melampirkan bukti kuitansi pembayaran.
                                </div>
                                <div className="sr-footer mt-5 flex justify-end">
                                    <div className="sr-sign w-48 text-center text-xs text-gray-800">
                                        <div>Simbangkulon, {printDate}</div>
                                        <div className="sr-sign-line mt-12 border-b border-gray-700 pb-1 font-semibold">
                                            {user?.name || 'Bendahara Pondok'}
                                        </div>
                                        <div className="text-[11px] text-gray-500 mt-1">Petugas / Bendahara</div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    );
                })()}
            </Modal>

            {/* Print Report Modal */}
            <Modal isOpen={showPrint} onClose={() => setShowPrint(false)} maxWidth="max-w-7xl">
                <div className="p-4 border-b flex justify-between items-center bg-gray-50 rounded-t-xl">
                    <h3 className="font-semibold text-gray-800"><i className="fas fa-print mr-2 text-green-600"></i>Laporan Tagihan Syahriyah</h3>
                    <div className="flex gap-2">
                        <button onClick={handlePrint} className="px-4 py-2 bg-green-600 text-white rounded-lg text-sm font-medium hover:bg-green-700 shadow-sm flex items-center">
                            <i className="fas fa-print mr-2"></i>Cetak
                        </button>
                        <button onClick={() => setShowPrint(false)} className="w-9 h-9 flex items-center justify-center bg-white rounded-full text-gray-400 hover:text-gray-600 border border-gray-200"><i className="fas fa-times"></i></button>
                    </div>
                </div>
                <div className="p-4 overflow-auto bg-white" style={{ maxHeight: '75vh' }}>
                    {reportLoading ? (
                        <div className="text-center py-12 text-gray-400"><i className="fas fa-spinner fa-spin text-2xl mb-2 text-green-600 block"></i>Memuat data laporan...</div>
                    ) : (
                        <div ref={printRef}>
                            <table style={{ borderCollapse: 'collapse', width: '100%', fontSize: '9px' }}>
                                {/* KOP inside thead — repeats on every printed page */}
                                <thead>
                                    <tr className="kop-row">
                                        <td colSpan={14} style={{ border: 'none', padding: 0 }}>
                                            <div className="kop-content" style={{ textAlign: 'center', padding: '5px 0 8px 0' }}>
                                                <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '12px' }}>
                                                    <img src="/logo pondok.png" alt="Logo" style={{ width: '50px', height: '50px', objectFit: 'contain' }} />
                                                    <div>
                                                        <div style={{ fontSize: '9px', fontWeight: '600', color: '#166534', letterSpacing: '1px' }}>LAPORAN TAGIHAN SYAHRIYAH</div>
                                                        <h2 style={{ fontSize: '14px', fontWeight: '800', color: '#166534', margin: '2px 0' }}>PONDOK PESANTREN NURUL HUDA AN-NAJAH</h2>
                                                        <p style={{ fontSize: '8px', color: '#555', margin: 0 }}>SIMBANGKULON, PEKALONGAN, JAWA TENGAH 51173</p>
                                                    </div>
                                                </div>
                                                <div style={{ height: '2px', background: '#166534', margin: '6px 0 2px 0' }} />
                                            </div>
                                        </td>
                                    </tr>
                                    <tr>
                                        <th style={{ border: '1px solid #333', padding: '4px', background: '#166534', color: '#fff', width: '30px' }}>No</th>
                                        <th style={{ border: '1px solid #333', padding: '4px', background: '#166534', color: '#fff', textAlign: 'left', minWidth: '120px' }}>Nama</th>
                                        {BULAN_NAMES.map((b, i) => (
                                            <th key={i} style={{ border: '1px solid #333', padding: '4px', background: '#166534', color: '#fff', fontSize: '8px', width: '60px' }}>{b.substring(0, 3)}</th>
                                        ))}
                                    </tr>
                                </thead>
                                {/* Footer inside tfoot — appears at bottom of last page */}
                                <tfoot>
                                    <tr className="footer-row">
                                        <td colSpan={14} style={{ border: 'none', padding: 0 }}>
                                            <div style={{ marginTop: '24px', display: 'flex', justifyContent: 'flex-end' }}>
                                                <div style={{ textAlign: 'center', width: '200px' }}>
                                                    <div style={{ fontSize: '10px' }}>Simbangkulon, {new Date().toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' })}</div>
                                                    <div style={{ marginTop: '50px', borderBottom: '1px solid #333', paddingBottom: '3px', fontWeight: '600' }}>
                                                        {user?.name || '...........................'}
                                                    </div>
                                                    <div style={{ fontSize: '9px', color: '#888', marginTop: '2px' }}>Petugas</div>
                                                </div>
                                            </div>
                                        </td>
                                    </tr>
                                </tfoot>
                                <tbody>
                                    {reportData.map((s, idx) => (
                                        <tr key={s.id}>
                                            <td style={{ border: '1px solid #999', padding: '3px', textAlign: 'center' }}>{idx + 1}</td>
                                            <td style={{ border: '1px solid #999', padding: '3px', textAlign: 'left', fontWeight: '500' }}>{s.nama}</td>
                                            {Array.from({ length: 12 }, (_, m) => {
                                                const month = s.months[m];
                                                const isPaid = month && month.sisa <= 0;
                                                return (
                                                    <td key={m} style={{ border: '1px solid #999', padding: '3px', textAlign: 'center', color: isPaid ? '#16a34a' : '#dc2626', fontWeight: isPaid ? 'bold' : 'normal', fontSize: '8px' }}>
                                                        {isPaid ? '✓' : formatIDR(month?.sisa ?? 0)}
                                                    </td>
                                                );
                                            })}
                                        </tr>
                                    ))}
                                </tbody>
                            </table>
                        </div>
                    )}
                </div>
            </Modal>
        </>
    );
}

export default Tagihan;

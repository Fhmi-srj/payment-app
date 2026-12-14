import React, { useState, useEffect, useCallback, useRef } from 'react';
import { createPortal } from 'react-dom';
import { API_BASE, authFetch } from '../../config/api';
import Swal from 'sweetalert2';
import Modal from '../../components/Modal';
import Pagination, { ITEMS_PER_PAGE_DEFAULT } from '../../components/Pagination';

const BULAN_NAMES = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];

function DataInduk() {
    const [data, setData] = useState([]);
    const [search, setSearch] = useState('');
    const [loading, setLoading] = useState(true);
    const [sortCol, setSortCol] = useState(null);
    const [sortDir, setSortDir] = useState('asc');
    const [filterStatus, setFilterStatus] = useState('');
    const [filterLembaga, setFilterLembaga] = useState('');
    const [filterYayasan, setFilterYayasan] = useState('');
    const [filterKelas, setFilterKelas] = useState('');
    const [filterJenisKelamin, setFilterJenisKelamin] = useState('');
    const [lembagas, setLembagas] = useState([]);
    const [tagihanList, setTagihanList] = useState([]);
    const [tagihanSettings, setTagihanSettings] = useState({});
    
    const [showStatusFilter, setShowStatusFilter] = useState(false);
    const [showLembagaFilter, setShowLembagaFilter] = useState(false);
    const [showYayasanFilter, setShowYayasanFilter] = useState(false);
    const [showKelasFilter, setShowKelasFilter] = useState(false);
    const [showJkFilter, setShowJkFilter] = useState(false);
    const [showMobileFilters, setShowMobileFilters] = useState(false);
    const [expandedRows, setExpandedRows] = useState(new Set());
    const [expandSyahriyahCols, setExpandSyahriyahCols] = useState(false);
    const [modalOpen, setModalOpen] = useState(false);
    const [modalMode, setModalMode] = useState('add');
    const [editItem, setEditItem] = useState(null);
    const importRef = useRef(null);
    const [selectedIds, setSelectedIds] = useState(new Set());

    // Pagination state
    const [currentPage, setCurrentPage] = useState(1);
    const [itemsPerPage, setItemsPerPage] = useState(ITEMS_PER_PAGE_DEFAULT);

    const loadData = useCallback(async () => {
        try {
            const params = new URLSearchParams();
            if (search) params.append('search', search);
            if (filterLembaga) params.append('lembaga', filterLembaga);
            if (filterYayasan) params.append('yayasan', filterYayasan);
            if (filterKelas) params.append('kelas', filterKelas);
            if (filterJenisKelamin) params.append('jenis_kelamin', filterJenisKelamin);
            if (filterStatus) params.append('status', filterStatus);
            if (sortCol) { params.append('sort_by', sortCol); params.append('sort_dir', sortDir); }
            if (expandSyahriyahCols) params.append('include_syahriyah_detail', '1');
            const res = await authFetch(`${API_BASE}/santri?${params}`);
            const json = await res.json();
            setData(json.data || []);
        } catch (e) { console.error(e); }
        finally { setLoading(false); }
    }, [search, filterLembaga, filterYayasan, filterKelas, filterJenisKelamin, filterStatus, sortCol, sortDir, expandSyahriyahCols]);

    const fetchInitialData = useCallback(async () => {
        try {
            const [lembagasRes, tagihanRes] = await Promise.all([
                authFetch(`${API_BASE}/settings/lembaga`),
                authFetch(`${API_BASE}/settings/tagihan`),
            ]);
            const [lembagasJson, tagihanJson] = await Promise.all([
                lembagasRes.json(),
                tagihanRes.json()
            ]);
            
            if (lembagasJson.success) setLembagas(lembagasJson.data);
            if (tagihanJson.success) {
                setTagihanSettings(tagihanJson.data);
                setTagihanList(tagihanJson.list);
            }
        } catch (e) { console.error(e); }
    }, []);

    useEffect(() => { loadData(); }, [loadData]);
    useEffect(() => { fetchInitialData(); }, [fetchInitialData]);

    // Reset page when filters change
    useEffect(() => { setCurrentPage(1); }, [search, filterLembaga, filterYayasan, filterKelas, filterJenisKelamin, filterStatus]);

    // Pagination calculations
    const totalPages = Math.ceil(data.length / itemsPerPage);
    const paginatedData = data.slice(
        (currentPage - 1) * itemsPerPage,
        currentPage * itemsPerPage
    );

    const formatRupiah = (num) => num ? 'Rp' + parseInt(num).toLocaleString('id-ID') : '-';

    const handleSort = (col) => {
        if (sortCol === col) setSortDir(d => d === 'asc' ? 'desc' : 'asc');
        else { setSortCol(col); setSortDir('asc'); }
    };

    const sortIcon = (col) => {
        if (sortCol === col) return sortDir === 'asc' ? 'fas fa-sort-up' : 'fas fa-sort-down';
        return 'fas fa-sort';
    };

    const toggleExpand = (idx) => {
        setExpandedRows(prev => {
            const next = new Set(prev);
            next.has(idx) ? next.delete(idx) : next.add(idx);
            return next;
        });
    };

    const openModal = (mode, item = null) => {
        setModalMode(mode);
        const formItem = item ? { ...item } : { lembaga_id: lembagas[0]?.id || '', nama: '', kelas: '', alamat: '', nis: '', ttl: '', jenis_kelamin: '', no_hp: '', tahun_masuk: '', ayah: '', ibu: '', kerja_ayah: '', kerja_ibu: '', yayasan: 'Simbangkulon', status: 'AKTIF' };
        
        // Setup tagihan default or load override
        tagihanList.forEach(t => {
            const setting = tagihanSettings[t.key];
            if (item) {
                // Edit Mode: if custom, use custom_tagihans override if available, else derive default from settings
                if (t.is_custom) {
                    if (item.custom_tagihans && item.custom_tagihans[t.key] !== undefined) {
                        formItem[t.key] = item.custom_tagihans[t.key];
                    } else if (setting) {
                        if (setting.has_custom_nominal) {
                            formItem[t.key] = item.kelas == '3' ? (setting.nominal_wisudawan || 0) : (setting.nominal_non_wisudawan || 0);
                        } else {
                            formItem[t.key] = setting.nominal || 0;
                        }
                    } else {
                        formItem[t.key] = 0;
                    }
                }
            } else {
                // Add Mode: derive all defaults from settings
                if (setting) {
                    if (t.key === 'syahriyah') {
                        formItem[t.key] = (setting.nominal || 0) * 12;
                    } else if (setting.has_custom_nominal) {
                        formItem[t.key] = setting.nominal_non_wisudawan || setting.nominal_wisudawan || 0;
                    } else {
                        formItem[t.key] = setting.nominal || 0;
                    }
                } else {
                    formItem[t.key] = 0;
                }
            }
        });
        
        setEditItem(formItem);
        setModalOpen(true);
    };

    const handleSubmit = async (e) => {
        e.preventDefault();
        const fd = new FormData(e.target);
        const body = {};
        
        const tagihanKeys = tagihanList.map(t => t.key);
        for (const [k, v] of fd.entries()) {
            body[k] = tagihanKeys.includes(k) ? (+v || 0) : v;
        }
        
        try {
            const url = modalMode === 'add' ? `${API_BASE}/santri` : `${API_BASE}/santri/${editItem.id}`;
            const method = modalMode === 'add' ? 'POST' : 'PUT';
            await authFetch(url, { method, headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) });
            setModalOpen(false);
            loadData();
        } catch (e) { console.error(e); }
    };

    const handleDelete = async (item) => {
        const result = await Swal.fire({
            title: 'Hapus Data?', html: `Apakah Anda yakin ingin menghapus data santri <strong>${item.nama}</strong>?`,
            icon: 'warning', showCancelButton: true, confirmButtonColor: '#dc2626', cancelButtonColor: '#6b7280',
            confirmButtonText: '<i class="fas fa-trash-alt mr-1"></i> Ya, Hapus!', cancelButtonText: '<i class="fas fa-times mr-1"></i> Batal', reverseButtons: true
        });
        if (result.isConfirmed) {
            await authFetch(`${API_BASE}/santri/${item.id}`, { method: 'DELETE' });
            loadData();
            Swal.fire({ title: 'Terhapus!', text: 'Data santri berhasil dihapus.', icon: 'success', timer: 1500, showConfirmButton: false });
        }
    };

    const handleImport = async (e) => {
        const file = e.target.files[0];
        if (!file) return;
        const fd = new FormData();
        fd.append('file', file);
        try {
            const res = await authFetch(`${API_BASE}/santri/import`, { method: 'POST', body: fd });
            const json = await res.json();
            Swal.fire({ title: 'Berhasil!', html: `<strong>${json.count || 0}</strong> data santri berhasil diimport.`, icon: 'success', confirmButtonColor: '#16a34a' });
            loadData();
        } catch (e) { Swal.fire({ title: 'Gagal!', text: 'Import gagal.', icon: 'error' }); }
        e.target.value = null;
    };

    const handleExport = () => {
        const token = localStorage.getItem('auth_token');
        const taId = localStorage.getItem('selected_tahun_ajaran_id');
        const params = new URLSearchParams();
        params.append('token', token);
        if (taId) params.append('tahun_ajaran_id', taId);
        if (search) params.append('search', search);
        if (filterLembaga) params.append('lembaga', filterLembaga);
        if (filterYayasan) params.append('yayasan', filterYayasan);
        if (filterKelas) params.append('kelas', filterKelas);
        if (filterJenisKelamin) params.append('jenis_kelamin', filterJenisKelamin);
        if (filterStatus) params.append('status', filterStatus);
        if (sortCol) { params.append('sort_by', sortCol); params.append('sort_dir', sortDir); }
        window.open(`${API_BASE}/santri-export?${params.toString()}`, '_blank');
    };

    // Bulk Actions
    const toggleSelectAll = () => {
        if (selectedIds.size === paginatedData.length) setSelectedIds(new Set());
        else setSelectedIds(new Set(paginatedData.map(d => d.id)));
    };
    const toggleSelectOne = (id) => {
        setSelectedIds(prev => { const next = new Set(prev); next.has(id) ? next.delete(id) : next.add(id); return next; });
    };
    const handleBulkDelete = async () => {
        const count = selectedIds.size;
        const { isConfirmed } = await Swal.fire({ title: `Hapus ${count} santri?`, icon: 'warning', showCancelButton: true, confirmButtonColor: '#dc2626', confirmButtonText: 'Ya, Hapus!' });
        if (!isConfirmed) return;
        try {
            await authFetch(`${API_BASE}/santri/bulk-delete`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ ids: [...selectedIds] }) });
            Swal.fire({ icon: 'success', title: `${count} santri dihapus!`, timer: 1500, showConfirmButton: false });
            setSelectedIds(new Set()); loadData();
        } catch (e) { Swal.fire({ icon: 'error', title: 'Gagal', text: 'Bulk delete gagal' }); }
    };
    const handleBulkStatus = async (status) => {
        try {
            await authFetch(`${API_BASE}/santri/bulk-status`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ ids: [...selectedIds], status }) });
            Swal.fire({ icon: 'success', title: `${selectedIds.size} santri diubah ke ${status}!`, timer: 1500, showConfirmButton: false });
            setSelectedIds(new Set()); loadData();
        } catch (e) { Swal.fire({ icon: 'error', title: 'Gagal', text: 'Bulk update gagal' }); }
    };

    const renderStatusBullet = (status) => {
        if (!status) return '-';
        const isAktif = status.toUpperCase() === 'AKTIF';
        return (
            <span className={`inline-flex items-center gap-1 font-semibold text-[11px] ${isAktif ? 'text-[#16a34a]' : 'text-[#dc2626]'}`}>
                <span className={`w-2 h-2 rounded-full inline-block ${isAktif ? 'bg-[#16a34a]' : 'bg-[#dc2626]'}`}></span>
                {status}
            </span>
        );
    };

    const showSyahriyahFields = tagihanList.some(t => t.key === 'syahriyah');
    const activeFilterCount = [filterLembaga, filterKelas, filterStatus, filterJenisKelamin, filterYayasan].filter(Boolean).length;
    const resetMobileFilters = () => {
        setFilterLembaga('');
        setFilterKelas('');
        setFilterStatus('');
        setFilterJenisKelamin('');
        setFilterYayasan('');
    };

    return (
        <>

            <section className="tab-content flex flex-col flex-grow max-w-full overflow-auto">
                <div className="flex flex-col md:flex-row md:items-center md:justify-between mb-4 gap-3">
                    <div className="flex items-center w-full md:w-1/3 border border-[#d1d5db] rounded-md px-3 py-2 md:py-1.5 min-h-[44px] md:min-h-0 text-[12px] text-[#4a4a4a] bg-white focus-within:ring-1 focus-within:ring-green-400 focus-within:border-green-400">
                        <input type="search" value={search} onChange={e => setSearch(e.target.value)} placeholder="Cari data santri..." aria-label="Cari data santri" className="w-full border-none focus:ring-0 focus:outline-none bg-transparent text-sm md:text-[12px]" />
                    </div>
                    <div className="grid grid-cols-3 md:flex gap-2 w-full md:w-auto">
                        <button type="button" onClick={() => importRef.current?.click()} className="bg-green-700 text-white text-xs font-semibold px-2.5 py-2 md:py-1.5 min-h-[44px] md:min-h-0 rounded-md hover:bg-green-800 transition select-none flex items-center justify-center gap-1.5">
                            <i className="fas fa-file-import" aria-hidden="true"></i><span>Import</span><span className="hidden sm:inline">Excel</span>
                        </button>
                        <button type="button" onClick={handleExport} className="bg-green-700 text-white text-xs font-semibold px-2.5 py-2 md:py-1.5 min-h-[44px] md:min-h-0 rounded-md hover:bg-green-800 transition select-none flex items-center justify-center gap-1.5">
                            <i className="fas fa-file-export" aria-hidden="true"></i><span>Export</span><span className="hidden sm:inline">Excel</span>
                        </button>
                        <button type="button" onClick={() => openModal('add')} className="bg-green-700 text-white text-xs font-semibold px-2.5 py-2 md:py-1.5 min-h-[44px] md:min-h-0 rounded-md hover:bg-green-800 transition select-none flex items-center justify-center gap-1.5">
                            <i className="fas fa-plus" aria-hidden="true"></i><span>Tambah</span><span className="hidden sm:inline">Data</span>
                        </button>
                    </div>
                </div>

                <div className="bg-white rounded-lg shadow overflow-hidden">
                    {/* Mobile Controls & Filter Bar */}
                    <div className="md:hidden p-3 bg-gray-50 border-b border-gray-200 space-y-2.5">
                        <div className="flex items-center justify-between gap-2">
                            <label className="inline-flex items-center gap-2 min-h-[40px] px-1 text-xs font-semibold text-gray-700 cursor-pointer">
                                <input
                                    type="checkbox"
                                    aria-label="Pilih semua santri"
                                    checked={paginatedData.length > 0 && selectedIds.size === paginatedData.length}
                                    onChange={toggleSelectAll}
                                    className="accent-green-600 w-4 h-4"
                                />
                                <span>Pilih Semua</span>
                            </label>
                            <div className="flex items-center gap-2">
                                <button
                                    type="button"
                                    onClick={() => handleSort('nama')}
                                    className="px-3 py-2 min-h-[40px] rounded-lg border border-gray-300 bg-white text-xs font-medium text-gray-700 inline-flex items-center gap-1.5"
                                >
                                    <span>Nama</span>
                                    <i className={`${sortIcon('nama')} text-green-700`} aria-hidden="true"></i>
                                </button>
                                <button
                                    type="button"
                                    onClick={() => setShowMobileFilters(prev => !prev)}
                                    aria-expanded={showMobileFilters}
                                    className={`px-3 py-2 min-h-[40px] rounded-lg border text-xs font-medium inline-flex items-center gap-1.5 ${showMobileFilters || activeFilterCount > 0 ? 'bg-green-50 border-green-400 text-green-800' : 'bg-white border-gray-300 text-gray-700'}`}
                                >
                                    <i className="fas fa-filter" aria-hidden="true"></i>
                                    <span>Filter{activeFilterCount > 0 ? ` (${activeFilterCount})` : ''}</span>
                                </button>
                            </div>
                        </div>

                        {showMobileFilters && (
                            <div className="grid grid-cols-2 gap-2 pt-2 border-t border-gray-200">
                                <div>
                                    <label htmlFor="m-filter-lembaga" className="block text-[11px] font-medium text-gray-600 mb-1">Lembaga</label>
                                    <select id="m-filter-lembaga" value={filterLembaga} onChange={e => setFilterLembaga(e.target.value)}
                                        className="w-full border border-gray-300 rounded-lg px-2.5 py-2 min-h-[40px] text-xs bg-white">
                                        <option value="">Semua</option>
                                        {lembagas.map(opt => <option key={opt.id} value={opt.id}>{opt.nama}</option>)}
                                    </select>
                                </div>
                                <div>
                                    <label htmlFor="m-filter-kelas" className="block text-[11px] font-medium text-gray-600 mb-1">Kelas</label>
                                    <select id="m-filter-kelas" value={filterKelas} onChange={e => setFilterKelas(e.target.value)}
                                        className="w-full border border-gray-300 rounded-lg px-2.5 py-2 min-h-[40px] text-xs bg-white">
                                        <option value="">Semua</option>
                                        <option value="1">1</option>
                                        <option value="2">2</option>
                                        <option value="3">3</option>
                                    </select>
                                </div>
                                <div>
                                    <label htmlFor="m-filter-status" className="block text-[11px] font-medium text-gray-600 mb-1">Status</label>
                                    <select id="m-filter-status" value={filterStatus} onChange={e => setFilterStatus(e.target.value)}
                                        className="w-full border border-gray-300 rounded-lg px-2.5 py-2 min-h-[40px] text-xs bg-white">
                                        <option value="">Semua</option>
                                        <option value="AKTIF">Aktif</option>
                                        <option value="TIDAK AKTIF">Tidak Aktif</option>
                                    </select>
                                </div>
                                <div>
                                    <label htmlFor="m-filter-jk" className="block text-[11px] font-medium text-gray-600 mb-1">Jenis Kelamin</label>
                                    <select id="m-filter-jk" value={filterJenisKelamin} onChange={e => setFilterJenisKelamin(e.target.value)}
                                        className="w-full border border-gray-300 rounded-lg px-2.5 py-2 min-h-[40px] text-xs bg-white">
                                        <option value="">Semua</option>
                                        <option value="Laki-laki">Laki-laki</option>
                                        <option value="Perempuan">Perempuan</option>
                                    </select>
                                </div>
                                <div className={activeFilterCount > 0 ? 'col-span-1' : 'col-span-2'}>
                                    <label htmlFor="m-filter-yayasan" className="block text-[11px] font-medium text-gray-600 mb-1">Yayasan</label>
                                    <select id="m-filter-yayasan" value={filterYayasan} onChange={e => setFilterYayasan(e.target.value)}
                                        className="w-full border border-gray-300 rounded-lg px-2.5 py-2 min-h-[40px] text-xs bg-white">
                                        <option value="">Semua</option>
                                        <option value="Simbangkulon">Simbangkulon</option>
                                        <option value="Non-Simbangkulon">Non-Simbangkulon</option>
                                    </select>
                                </div>
                                {activeFilterCount > 0 && (
                                    <div className="flex items-end">
                                        <button type="button" onClick={resetMobileFilters}
                                            className="w-full py-2 min-h-[40px] rounded-lg border border-red-200 bg-red-50 text-red-700 text-xs font-semibold">
                                            Reset Filter
                                        </button>
                                    </div>
                                )}
                            </div>
                        )}
                    </div>

                    {/* Mobile Card List */}
                    <div className="md:hidden divide-y divide-gray-100">
                        {loading ? (
                            <div className="p-8 text-center text-gray-500 text-sm"><i className="fas fa-spinner fa-spin mr-1" aria-hidden="true"></i>Memuat...</div>
                        ) : paginatedData.length === 0 ? (
                            <div className="p-8 text-center text-gray-500 text-sm">Tidak ada data</div>
                        ) : paginatedData.map((item, idx) => {
                            const isSelected = selectedIds.has(item.id);
                            const isExpanded = expandedRows.has(idx);
                            const isAktif = (item.status || '').toUpperCase() === 'AKTIF';
                            const totalTagihan = tagihanList.reduce((sum, t) => sum + Number(item[t.key] || 0), 0);

                            return (
                                <div key={item.id} className={`p-3.5 space-y-2.5 ${isSelected ? 'bg-green-50/70' : 'bg-white'}`}>
                                    <div className="flex items-start justify-between gap-2">
                                        <div className="flex items-start gap-2.5 min-w-0">
                                            <label className="pt-0.5 cursor-pointer shrink-0">
                                                <input
                                                    type="checkbox"
                                                    aria-label={`Pilih ${item.nama}`}
                                                    checked={isSelected}
                                                    onChange={() => toggleSelectOne(item.id)}
                                                    className="accent-green-600 w-4 h-4"
                                                />
                                            </label>
                                            <div className="min-w-0">
                                                <div className="text-sm font-semibold text-gray-900 break-words leading-snug">
                                                    <span className="text-gray-500 font-normal mr-1.5">{(currentPage - 1) * itemsPerPage + idx + 1}.</span>
                                                    {item.nama}
                                                </div>
                                                <div className="text-xs text-gray-500 mt-0.5">
                                                    {item.lembaga?.nama || '-'} · Kelas {item.kelas || '-'} · {item.jenis_kelamin || '-'}
                                                </div>
                                                <div className="text-xs font-medium text-gray-700 mt-1">
                                                    Tagihan: <span className={totalTagihan > 0 ? 'text-red-600 font-semibold' : 'text-green-700 font-semibold'}>{totalTagihan > 0 ? formatRupiah(totalTagihan) : 'Lunas'}</span>
                                                </div>
                                            </div>
                                        </div>
                                        <span className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-[11px] font-semibold shrink-0 ${isAktif ? 'bg-green-100 text-green-700' : 'bg-red-100 text-red-700'}`}>
                                            {item.status || '-'}
                                        </span>
                                    </div>

                                    <div className="flex items-center gap-2 pt-0.5">
                                        <button
                                            type="button"
                                            onClick={() => toggleExpand(idx)}
                                            aria-expanded={isExpanded}
                                            className="flex-1 py-2 min-h-[40px] rounded-lg bg-gray-100 hover:bg-gray-200 text-gray-700 text-xs font-semibold inline-flex items-center justify-center gap-1.5"
                                        >
                                            <i className={`fas fa-chevron-${isExpanded ? 'up' : 'down'} text-[10px]`} aria-hidden="true"></i>
                                            <span>{isExpanded ? 'Tutup Detail' : 'Detail'}</span>
                                        </button>
                                        <button
                                            type="button"
                                            onClick={() => openModal('edit', item)}
                                            aria-label={`Edit ${item.nama}`}
                                            className="px-3.5 py-2 min-h-[40px] rounded-lg bg-green-50 hover:bg-green-100 text-green-700 text-xs font-semibold inline-flex items-center gap-1"
                                        >
                                            <i className="fas fa-edit" aria-hidden="true"></i><span>Edit</span>
                                        </button>
                                        <button
                                            type="button"
                                            onClick={() => handleDelete(item)}
                                            aria-label={`Hapus ${item.nama}`}
                                            className="px-3.5 py-2 min-h-[40px] rounded-lg bg-red-50 hover:bg-red-100 text-red-600 text-xs font-semibold inline-flex items-center gap-1"
                                        >
                                            <i className="fas fa-trash-alt" aria-hidden="true"></i><span>Hapus</span>
                                        </button>
                                    </div>

                                    {isExpanded && (
                                        <div className="grid grid-cols-2 gap-x-3 gap-y-1.5 p-3 rounded-lg bg-gray-50 border border-gray-200 text-xs text-gray-700">
                                            <div><span className="text-gray-500">NIS:</span> <strong className="font-medium break-words">{item.nis || '-'}</strong></div>
                                            <div><span className="text-gray-500">Yayasan:</span> <strong className="font-medium break-words">{item.yayasan || '-'}</strong></div>
                                            {tagihanList.map(t => (
                                                <div key={t.key}><span className="text-gray-500">{t.label}:</span> <strong className="font-medium">{formatRupiah(item[t.key])}</strong></div>
                                            ))}
                                            <div className="col-span-2 break-words"><span className="text-gray-500">Alamat:</span> <strong className="font-medium">{item.alamat || '-'}</strong></div>
                                            <div className="col-span-2 break-words"><span className="text-gray-500">TTL:</span> <strong className="font-medium">{item.ttl || '-'}</strong></div>
                                            <div><span className="text-gray-500">Agama:</span> <strong className="font-medium">{item.agama || '-'}</strong></div>
                                            <div><span className="text-gray-500">No HP:</span> <strong className="font-medium break-all">{item.no_hp || '-'}</strong></div>
                                            <div><span className="text-gray-500">Th. Masuk:</span> <strong className="font-medium">{item.tahun_masuk || '-'}</strong></div>
                                            <div><span className="text-gray-500">Ayah:</span> <strong className="font-medium break-words">{item.ayah || '-'}</strong></div>
                                            <div><span className="text-gray-500">Ibu:</span> <strong className="font-medium break-words">{item.ibu || '-'}</strong></div>
                                            <div><span className="text-gray-500">Kerja Ayah:</span> <strong className="font-medium break-words">{item.kerja_ayah || '-'}</strong></div>
                                            <div><span className="text-gray-500">Kerja Ibu:</span> <strong className="font-medium break-words">{item.kerja_ibu || '-'}</strong></div>
                                        </div>
                                    )}
                                </div>
                            );
                        })}
                    </div>

                    {/* Desktop Table */}
                    <div className="hidden md:block overflow-x-auto scrollbar-hide max-w-full">
                        <table className="w-full text-[12px] text-[#4a4a4a] border-separate border-spacing-y-[2px] min-w-max" id="table-induk">
                            <thead>
                                <tr className="text-left text-[#6b7280] select-none">
                                    <th className="px-2 py-3 w-8" style={{ position: 'sticky', left: 0, zIndex: 2, background: '#fff' }}><input type="checkbox" aria-label="Pilih semua santri" checked={selectedIds.size > 0 && selectedIds.size === paginatedData.length} onChange={toggleSelectAll} className="accent-green-600 w-4 h-4" /></th>
                                    <th className="select-none px-2 py-3 w-10 whitespace-nowrap" style={{ position: 'sticky', left: 32, zIndex: 2, background: '#fff' }}>No</th>
                                    <th className="sortable select-none cursor-pointer px-3 py-3 whitespace-nowrap" onClick={() => handleSort('nama')} style={{ position: 'sticky', left: 72, zIndex: 2, background: '#fff', borderRight: '2px solid #e5e7eb' }}>
                                        <div className="flex items-center"><span>Nama</span><i className={`${sortIcon('nama')} text-green-700 ml-1`}></i></div>
                                    </th>
                                    <th className="sortable select-none cursor-pointer px-3 py-3 whitespace-nowrap" onClick={() => handleSort('nis')}>
                                        <div className="flex items-center"><span>NIS</span><i className={`${sortIcon('nis')} text-green-700 ml-1`}></i></div>
                                    </th>
                                    <th className="sortable select-none cursor-pointer px-3 py-3 whitespace-nowrap" onClick={() => handleSort('lembaga')}>
                                        <div className="flex items-center select-none">
                                            <span>Lembaga</span>
                                            <i className={`${sortIcon('lembaga')} text-green-700 ml-1`}></i>
                                            <div className="filter-dropdown ml-2 relative inline-block">
                                                <i className="fas fa-filter filter-icon text-[#15803d] cursor-pointer ml-1" onClick={(e) => { e.stopPropagation(); setShowLembagaFilter(!showLembagaFilter); setShowStatusFilter(false); setShowYayasanFilter(false); setShowKelasFilter(false); setShowJkFilter(false); }}></i>
                                                {showLembagaFilter && (
                                                    <div className="absolute bg-white min-w-[120px] shadow-lg p-2 z-50 rounded-md border border-[#d1d5db]" onClick={e => e.stopPropagation()}>
                                                        <label className="flex items-center gap-2 cursor-pointer mb-1 border-b border-gray-100 pb-1">
                                                            <input type="radio" name="filter-lembaga" value="" checked={filterLembaga === ''}
                                                                onChange={() => { setFilterLembaga(''); setShowLembagaFilter(false); }} />
                                                            <span>Semua</span>
                                                        </label>
                                                        {lembagas.map(opt => (
                                                            <label key={opt.id} className="flex items-center gap-2 cursor-pointer mb-1">
                                                                <input type="radio" name="filter-lembaga" value={opt.id} checked={filterLembaga == opt.id}
                                                                    onChange={() => { setFilterLembaga(opt.id); setShowLembagaFilter(false); }} />
                                                                <span>{opt.nama}</span>
                                                            </label>
                                                        ))}
                                                    </div>
                                                )}
                                            </div>
                                        </div>
                                    </th>
                                    <th className="sortable select-none cursor-pointer px-3 py-3 whitespace-nowrap" onClick={() => handleSort('yayasan')}>
                                        <div className="flex items-center select-none">
                                            <span>Yayasan</span>
                                            <i className={`${sortIcon('yayasan')} text-green-700 ml-1`}></i>
                                            <div className="filter-dropdown ml-2 relative inline-block">
                                                <i className="fas fa-filter filter-icon text-[#15803d] cursor-pointer ml-1" onClick={(e) => { e.stopPropagation(); setShowYayasanFilter(!showYayasanFilter); setShowLembagaFilter(false); setShowStatusFilter(false); setShowKelasFilter(false); setShowJkFilter(false); }}></i>
                                                {showYayasanFilter && (
                                                    <div className="absolute bg-white min-w-[150px] shadow-lg p-2 z-50 rounded-md border border-[#d1d5db]" onClick={e => e.stopPropagation()}>
                                                        {[{ label: 'Semua', value: '' }, { label: 'Simbangkulon', value: 'Simbangkulon' }, { label: 'Non Simbangkulon', value: 'Non Simbangkulon' }].map(opt => (
                                                            <label key={opt.value} className="flex items-center gap-2 cursor-pointer mb-1">
                                                                <input type="radio" name="filter-yayasan" value={opt.value} checked={filterYayasan === opt.value}
                                                                    onChange={() => { setFilterYayasan(opt.value); setShowYayasanFilter(false); }} />
                                                                <span>{opt.label}</span>
                                                            </label>
                                                        ))}
                                                    </div>
                                                )}
                                            </div>
                                        </div>
                                    </th>
                                    <th className="sortable select-none cursor-pointer px-3 py-3 whitespace-nowrap" onClick={() => handleSort('kelas')}>
                                            <div className="flex items-center select-none">
                                                <span>Kelas</span>
                                                <i className={`${sortIcon('kelas')} text-green-700 ml-1`}></i>
                                                <div className="filter-dropdown ml-2 relative inline-block">
                                                    <i className="fas fa-filter filter-icon text-[#15803d] cursor-pointer ml-1" onClick={(e) => { e.stopPropagation(); setShowKelasFilter(!showKelasFilter); setShowLembagaFilter(false); setShowYayasanFilter(false); setShowStatusFilter(false); setShowJkFilter(false); }}></i>
                                                    {showKelasFilter && (
                                                        <div className="absolute bg-white min-w-[120px] shadow-lg p-2 z-50 rounded-md border border-[#d1d5db]" onClick={e => e.stopPropagation()}>
                                                            {[{ label: 'Semua', value: '' }, { label: '1', value: '1' }, { label: '2', value: '2' }, { label: '3', value: '3' }].map(opt => (
                                                                <label key={opt.value} className="flex items-center gap-2 cursor-pointer mb-1">
                                                                    <input type="radio" name="filter-kelas" value={opt.value} checked={filterKelas === opt.value}
                                                                        onChange={() => { setFilterKelas(opt.value); setShowKelasFilter(false); }} />
                                                                    <span>{opt.label}</span>
                                                                </label>
                                                            ))}
                                                        </div>
                                                    )}
                                                </div>
                                            </div>
                                        </th>
                                        <th className="sortable select-none cursor-pointer px-3 py-3 whitespace-nowrap" onClick={() => handleSort('jenis_kelamin')}>
                                            <div className="flex items-center select-none">
                                                <span>Jenis Kelamin</span>
                                                <i className={`${sortIcon('jenis_kelamin')} text-green-700 ml-1`}></i>
                                                <div className="filter-dropdown ml-2 relative inline-block">
                                                    <i className="fas fa-filter filter-icon text-[#15803d] cursor-pointer ml-1" onClick={(e) => { e.stopPropagation(); setShowJkFilter(!showJkFilter); setShowKelasFilter(false); setShowLembagaFilter(false); setShowYayasanFilter(false); setShowStatusFilter(false); }}></i>
                                                    {showJkFilter && (
                                                        <div className="absolute bg-white min-w-[120px] shadow-lg p-2 z-50 rounded-md border border-[#d1d5db]" onClick={e => e.stopPropagation()}>
                                                            {[{ label: 'Semua', value: '' }, { label: 'Laki-laki', value: 'Laki-laki' }, { label: 'Perempuan', value: 'Perempuan' }].map(opt => (
                                                                <label key={opt.value} className="flex items-center gap-2 cursor-pointer mb-1">
                                                                    <input type="radio" name="filter-jk" value={opt.value} checked={filterJenisKelamin === opt.value}
                                                                        onChange={() => { setFilterJenisKelamin(opt.value); setShowJkFilter(false); }} />
                                                                    <span>{opt.label}</span>
                                                                </label>
                                                            ))}
                                                        </div>
                                                    )}
                                                </div>
                                            </div>
                                        </th>
                                        {tagihanList.map(t => (
                                            <React.Fragment key={t.key}>
                                                <th className="sortable select-none cursor-pointer px-3 py-3 whitespace-nowrap" onClick={() => t.key === 'syahriyah' ? undefined : handleSort(t.key)}>
                                                    <div className="flex items-center">
                                                        <span>{t.label}</span>
                                                        {t.key !== 'syahriyah' && <i className={`${sortIcon(t.key)} text-green-700 ml-1`}></i>}
                                                        {t.key === 'syahriyah' && (
                                                            <button
                                                                onClick={(e) => { e.stopPropagation(); setExpandSyahriyahCols(!expandSyahriyahCols); }}
                                                                className={`ml-2 px-1.5 py-0.5 rounded text-[10px] font-medium transition-all ${expandSyahriyahCols ? 'bg-green-600 text-white' : 'bg-green-100 text-green-700 hover:bg-green-200'}`}
                                                                title={expandSyahriyahCols ? 'Tutup detail bulan' : 'Lihat detail per bulan'}
                                                            >
                                                                <i className={`fas fa-chevron-${expandSyahriyahCols ? 'left' : 'right'} text-[8px] mr-1`}></i>
                                                                {expandSyahriyahCols ? 'Tutup' : 'Detail'}
                                                            </button>
                                                        )}
                                                    </div>
                                                </th>
                                                {t.key === 'syahriyah' && expandSyahriyahCols && BULAN_NAMES.map((bln, bi) => (
                                                    <th key={`syh-${bi}`} className="px-2 py-3 whitespace-nowrap text-center select-none" style={{ fontSize: '10px', minWidth: '55px' }}>
                                                        {bln}
                                                    </th>
                                                ))}
                                            </React.Fragment>
                                        ))}
                                        <th className="sortable select-none cursor-pointer px-3 py-3 whitespace-nowrap" onClick={() => handleSort('alamat')}><div className="flex items-center"><span>Alamat</span><i className={`${sortIcon('alamat')} text-green-700 ml-1`}></i></div></th>
                                        <th className="sortable select-none cursor-pointer px-3 py-3 whitespace-nowrap" onClick={() => handleSort('ttl')}><div className="flex items-center"><span>TTL</span><i className={`${sortIcon('ttl')} text-green-700 ml-1`}></i></div></th>
                                        <th className="sortable select-none cursor-pointer px-3 py-3 whitespace-nowrap" onClick={() => handleSort('no_hp')}><div className="flex items-center"><span>No HP</span><i className={`${sortIcon('no_hp')} text-green-700 ml-1`}></i></div></th>
                                        <th className="sortable select-none cursor-pointer px-3 py-3 whitespace-nowrap" onClick={() => handleSort('tahun_masuk')}><div className="flex items-center"><span>Tahun Masuk</span><i className={`${sortIcon('tahun_masuk')} text-green-700 ml-1`}></i></div></th>
                                        <th className="sortable select-none cursor-pointer px-3 py-3 whitespace-nowrap" onClick={() => handleSort('ayah')}><div className="flex items-center"><span>Ayah</span><i className={`${sortIcon('ayah')} text-green-700 ml-1`}></i></div></th>
                                        <th className="sortable select-none cursor-pointer px-3 py-3 whitespace-nowrap" onClick={() => handleSort('ibu')}><div className="flex items-center"><span>Ibu</span><i className={`${sortIcon('ibu')} text-green-700 ml-1`}></i></div></th>
                                        <th className="sortable select-none cursor-pointer px-3 py-3 whitespace-nowrap" onClick={() => handleSort('kerja_ayah')}><div className="flex items-center"><span>Kerja Ayah</span><i className={`${sortIcon('kerja_ayah')} text-green-700 ml-1`}></i></div></th>
                                        <th className="sortable select-none cursor-pointer px-3 py-3 whitespace-nowrap" onClick={() => handleSort('kerja_ibu')}><div className="flex items-center"><span>Kerja Ibu</span><i className={`${sortIcon('kerja_ibu')} text-green-700 ml-1`}></i></div></th>
                                    <th className="sortable select-none cursor-pointer px-3 py-3 whitespace-nowrap" onClick={() => handleSort('status')}>
                                        <div className="flex items-center select-none">
                                            <span>Status</span>
                                            <i className={`${sortIcon('status')} text-green-700 ml-1`}></i>
                                            <div className="filter-dropdown ml-2 relative inline-block">
                                                <i className="fas fa-filter filter-icon text-[#15803d] cursor-pointer ml-1" onClick={(e) => { e.stopPropagation(); setShowStatusFilter(!showStatusFilter); setShowLembagaFilter(false); setShowYayasanFilter(false); setShowKelasFilter(false); setShowJkFilter(false); }}></i>
                                                {showStatusFilter && (
                                                    <div className="absolute bg-white min-w-[120px] shadow-lg p-2 z-50 rounded-md border border-[#d1d5db]" onClick={e => e.stopPropagation()}>
                                                        {[{ label: 'Semua', value: '' }, { label: 'Aktif', value: 'AKTIF' }, { label: 'Tidak Aktif', value: 'TIDAK AKTIF' }].map(opt => (
                                                            <label key={opt.value} className="flex items-center gap-2 cursor-pointer mb-1">
                                                                <input type="radio" name="filter-status" value={opt.value} checked={filterStatus === opt.value}
                                                                    onChange={() => { setFilterStatus(opt.value); setShowStatusFilter(false); }} />
                                                                <span>{opt.label}</span>
                                                            </label>
                                                        ))}
                                                    </div>
                                                )}
                                            </div>
                                        </div>
                                    </th>
                                    <th className="text-center select-none px-3 py-3 whitespace-nowrap">Aksi</th>
                                </tr>
                            </thead>
                            <tbody>
                                {loading ? (
                                    <tr><td colSpan={24 + tagihanList.length + (expandSyahriyahCols ? 12 : 0)} className="text-center py-8 text-gray-400">Memuat...</td></tr>
                                ) : paginatedData.length === 0 ? (
                                    <tr><td colSpan={24 + tagihanList.length + (expandSyahriyahCols ? 12 : 0)} className="text-center py-8 text-gray-400">Tidak ada data</td></tr>
                                ) : paginatedData.map((item, idx) => (
                                    <tr key={item.id} className={`hover:bg-green-50 align-top ${selectedIds.has(item.id) ? 'bg-green-100' : 'bg-gray-50'}`}>
                                        <td className="px-2 py-3 align-middle" style={{ position: 'sticky', left: 0, zIndex: 1, background: selectedIds.has(item.id) ? '#dcfce7' : '#f9fafb' }}><input type="checkbox" aria-label={`Pilih ${item.nama}`} checked={selectedIds.has(item.id)} onChange={() => toggleSelectOne(item.id)} className="accent-green-600 w-4 h-4" /></td>
                                        <td className="px-2 py-3 align-middle select-none" style={{ position: 'sticky', left: 32, zIndex: 1, background: selectedIds.has(item.id) ? '#dcfce7' : '#f9fafb' }}>{(currentPage - 1) * itemsPerPage + idx + 1}</td>
                                        <td className="px-3 py-3 align-middle select-none whitespace-nowrap font-medium text-gray-800" style={{ position: 'sticky', left: 72, zIndex: 1, background: selectedIds.has(item.id) ? '#dcfce7' : '#f9fafb', borderRight: '2px solid #e5e7eb' }}>{item.nama}</td>
                                        <td className="px-3 py-3 align-middle select-none whitespace-nowrap">{item.nis || '-'}</td>
                                        <td className="px-3 py-3 align-middle select-none font-medium text-green-700 whitespace-nowrap">{item.lembaga?.nama || '-'}</td>
                                        <td className="px-3 py-3 align-middle select-none whitespace-nowrap">{item.yayasan || '-'}</td>
                                        <td className="px-3 py-3 align-middle select-none whitespace-nowrap text-center font-medium">{item.kelas || '-'}</td>
                                        <td className="px-3 py-3 align-middle select-none whitespace-nowrap text-center">{item.jenis_kelamin || '-'}</td>
                                        {tagihanList.map(t => (
                                            <React.Fragment key={t.key}>
                                                <td className={`px-3 py-3 align-middle select-none text-right font-mono text-[11px] whitespace-nowrap ${!item[t.key] && item[t.key] !== 0 ? 'text-gray-400' : 'text-gray-700 font-semibold'}`}>
                                                    {item[t.key] !== undefined && item[t.key] !== null ? formatRupiah(item[t.key]) : '-'}
                                                </td>
                                                {t.key === 'syahriyah' && expandSyahriyahCols && BULAN_NAMES.map((_, bi) => {
                                                    const bulanData = item.syahriyah_bulan?.[bi];
                                                    const isLunas = bulanData?.lunas;
                                                    return (
                                                        <td key={`syh-${bi}`} className={`px-2 py-3 align-middle text-center text-[10px] font-medium whitespace-nowrap ${isLunas ? 'text-green-600' : 'text-red-500'}`}>
                                                            {bulanData ? (isLunas ? '✓' : formatRupiah(bulanData.sisa)) : '-'}
                                                        </td>
                                                    );
                                                })}
                                            </React.Fragment>
                                        ))}
                                        <td className="px-3 py-3 align-middle select-none" title={item.alamat || ''}>
                                            <div className="max-w-[150px] truncate">{item.alamat || '-'}</div>
                                        </td>
                                        <td className="px-3 py-3 align-middle select-none whitespace-nowrap">{item.ttl || '-'}</td>
                                        <td className="px-3 py-3 align-middle select-none whitespace-nowrap">{item.no_hp || '-'}</td>
                                        <td className="px-3 py-3 align-middle select-none whitespace-nowrap">{item.tahun_masuk || '-'}</td>
                                        <td className="px-3 py-3 align-middle select-none whitespace-nowrap">{item.ayah || '-'}</td>
                                        <td className="px-3 py-3 align-middle select-none whitespace-nowrap">{item.ibu || '-'}</td>
                                        <td className="px-3 py-3 align-middle select-none whitespace-nowrap">{item.kerja_ayah || '-'}</td>
                                        <td className="px-3 py-3 align-middle select-none whitespace-nowrap">{item.kerja_ibu || '-'}</td>
                                        <td className="px-3 py-3 align-middle select-none text-[11px] whitespace-nowrap text-center">{renderStatusBullet(item.status)}</td>
                                        <td className="px-2 py-2 align-middle text-center select-none whitespace-nowrap">
                                            <button type="button" onClick={() => openModal('edit', item)} aria-label={`Edit ${item.nama}`} className="w-9 h-9 inline-flex items-center justify-center rounded-md text-green-700 hover:bg-green-100 hover:text-green-900 mr-1"><i className="fas fa-edit" aria-hidden="true"></i></button>
                                            <button type="button" onClick={() => handleDelete(item)} aria-label={`Hapus ${item.nama}`} className="w-9 h-9 inline-flex items-center justify-center rounded-md text-red-600 hover:bg-red-100 hover:text-red-800"><i className="fas fa-trash-alt" aria-hidden="true"></i></button>
                                        </td>
                                    </tr>
                                ))}
                            </tbody>
                        </table>
                    </div>

                    {/* Pagination Footer */}
                    {!loading && data.length > 0 && (
                        <div className="border-t border-gray-200">
                            <Pagination
                                currentPage={currentPage}
                                totalPages={totalPages}
                                onPageChange={setCurrentPage}
                                totalItems={data.length}
                                itemsPerPage={itemsPerPage}
                                onLimitChange={(limit) => { setItemsPerPage(limit); setCurrentPage(1); }}
                            />
                        </div>
                    )}
                </div>

                {/* Bulk Action Floating Bar */}
                {selectedIds.size > 0 && createPortal(
                    <div className="fixed bottom-20 md:bottom-6 left-1/2 -translate-x-1/2 w-[calc(100vw-2rem)] sm:w-auto max-w-xl bg-gray-800 text-white px-4 py-3 rounded-xl shadow-2xl flex flex-wrap items-center justify-center gap-2 sm:gap-3 z-50 animate-slide-up">
                        <span className="text-xs sm:text-sm font-medium">{selectedIds.size} dipilih</span>
                        <div className="hidden sm:block w-px h-6 bg-gray-600"></div>
                        <button type="button" onClick={() => handleBulkStatus('AKTIF')} className="text-xs bg-green-600 hover:bg-green-700 px-3 py-2 min-h-[38px] rounded-lg transition"><i className="fas fa-check mr-1" aria-hidden="true"></i>Set Aktif</button>
                        <button type="button" onClick={() => handleBulkStatus('TIDAK AKTIF')} className="text-xs bg-amber-600 hover:bg-amber-700 px-3 py-2 min-h-[38px] rounded-lg transition"><i className="fas fa-ban mr-1" aria-hidden="true"></i>Set Nonaktif</button>
                        <button type="button" onClick={handleBulkDelete} className="text-xs bg-red-600 hover:bg-red-700 px-3 py-2 min-h-[38px] rounded-lg transition"><i className="fas fa-trash mr-1" aria-hidden="true"></i>Hapus</button>
                        <button type="button" onClick={() => setSelectedIds(new Set())} className="text-xs text-gray-200 hover:text-white px-2.5 py-2 min-h-[38px] rounded-lg transition"><i className="fas fa-times mr-1" aria-hidden="true"></i>Batal</button>
                    </div>,
                    document.body
                )}
            </section>

            {/* Modal */}
            <Modal
                isOpen={modalOpen}
                onClose={() => setModalOpen(false)}
                centered
                maxWidth="max-w-[335px] sm:max-w-xl"
                dialogClassName="max-h-[72dvh] sm:max-h-[82dvh] flex flex-col overflow-hidden"
            >
                <div className="shrink-0 flex items-center justify-between px-4 py-3 border-b border-gray-100">
                    <h3 className="text-base font-semibold text-[#1f2937] select-none">{modalMode === 'add' ? 'Tambah Data Santri' : 'Ubah Data Santri'}</h3>
                    <button type="button" onClick={() => setModalOpen(false)} aria-label="Tutup dialog" className="w-10 h-10 -mr-2 flex items-center justify-center rounded-full text-gray-500 hover:text-gray-900 hover:bg-gray-100 focus:outline-none focus-visible:ring-2 focus-visible:ring-green-500">
                        <i className="fas fa-times text-sm" aria-hidden="true"></i>
                    </button>
                </div>
                <form onSubmit={handleSubmit} className="flex-1 flex flex-col min-h-0">
                    <div className="flex-1 overflow-y-auto px-4 py-3">
                        <div className="grid grid-cols-2 sm:grid-cols-3 gap-2.5 sm:gap-3">
                            <div>
                                <label className="block font-semibold text-[#1f2937] text-xs mb-1 select-none">Lembaga*</label>
                                <select name="lembaga_id" defaultValue={editItem?.lembaga_id || ''} required className="w-full rounded-md border border-[#d1d5db] px-2.5 py-1.5 min-h-[38px] text-xs focus:outline-none focus:ring-1 focus:ring-green-400">
                                    <option value="" disabled>Pilih Lembaga</option>
                                    {lembagas.map(l => (
                                        <option key={l.id} value={l.id}>{l.nama}</option>
                                    ))}
                                </select>
                            </div>
                            <div>
                                <label className="block font-semibold text-[#1f2937] text-xs mb-1 select-none">Kelas*</label>
                                <input type="text" name="kelas" defaultValue={editItem?.kelas || ''} required className="w-full rounded-md border border-[#d1d5db] px-2.5 py-1.5 min-h-[38px] text-xs focus:outline-none focus:ring-1 focus:ring-green-400" />
                            </div>
                            <div className="col-span-2 sm:col-span-1">
                                <label className="block font-semibold text-[#1f2937] text-xs mb-1 select-none">Nama Lengkap*</label>
                                <input type="text" name="nama" defaultValue={editItem?.nama || ''} required className="w-full rounded-md border border-[#d1d5db] px-2.5 py-1.5 min-h-[38px] text-xs focus:outline-none focus:ring-1 focus:ring-green-400" />
                            </div>
                            <div className="col-span-2 sm:col-span-3">
                                <label className="block font-semibold text-[#1f2937] text-xs mb-1 select-none">Alamat</label>
                                <textarea name="alamat" rows={2} defaultValue={editItem?.alamat || ''} className="w-full rounded-md border border-[#d1d5db] px-2.5 py-1.5 text-xs focus:outline-none focus:ring-1 focus:ring-green-400"></textarea>
                            </div>
                            {tagihanList.map(t => (
                                <div key={t.key}>
                                    <label className="block font-semibold text-[#1f2937] text-xs mb-1 select-none">
                                        {t.label}
                                        {t.is_custom && <span className="ml-1 text-[9px] bg-green-100 text-green-700 px-1 py-[1px] rounded">Custom</span>}
                                    </label>
                                    <input type="number" name={t.key} defaultValue={editItem?.[t.key] || 0} className="w-full rounded-md border border-[#d1d5db] px-2.5 py-1.5 min-h-[38px] text-xs focus:outline-none focus:ring-1 focus:ring-green-400" />
                                </div>
                            ))}
                            <div>
                                <label className="block font-semibold text-[#1f2937] text-xs mb-1 select-none">NIS</label>
                                <input type="text" name="nis" defaultValue={editItem?.nis || ''} className="w-full rounded-md border border-[#d1d5db] px-2.5 py-1.5 min-h-[38px] text-xs focus:outline-none focus:ring-1 focus:ring-green-400" />
                            </div>
                            <div className="col-span-2 sm:col-span-1">
                                <label className="block font-semibold text-[#1f2937] text-xs mb-1 select-none">TTL</label>
                                <input type="text" name="ttl" defaultValue={editItem?.ttl || ''} className="w-full rounded-md border border-[#d1d5db] px-2.5 py-1.5 min-h-[38px] text-xs focus:outline-none focus:ring-1 focus:ring-green-400" />
                            </div>
                            <div>
                                <label className="block font-semibold text-[#1f2937] text-xs mb-1 select-none">Jenis Kelamin</label>
                                <select name="jenis_kelamin" defaultValue={editItem?.jenis_kelamin || ''} className="w-full rounded-md border border-[#d1d5db] px-2.5 py-1.5 min-h-[38px] text-xs focus:outline-none focus:ring-1 focus:ring-green-400">
                                    <option value="">-</option>
                                    <option value="Laki-laki">Laki-laki</option>
                                    <option value="Perempuan">Perempuan</option>
                                </select>
                            </div>
                            <div>
                                <label className="block font-semibold text-[#1f2937] text-xs mb-1 select-none">No HP</label>
                                <input type="text" name="no_hp" defaultValue={editItem?.no_hp || ''} className="w-full rounded-md border border-[#d1d5db] px-2.5 py-1.5 min-h-[38px] text-xs focus:outline-none focus:ring-1 focus:ring-green-400" />
                            </div>
                            <div>
                                <label className="block font-semibold text-[#1f2937] text-xs mb-1 select-none">Tahun Masuk</label>
                                <input type="text" name="tahun_masuk" defaultValue={editItem?.tahun_masuk || ''} className="w-full rounded-md border border-[#d1d5db] px-2.5 py-1.5 min-h-[38px] text-xs focus:outline-none focus:ring-1 focus:ring-green-400" />
                            </div>
                            <div>
                                <label className="block font-semibold text-[#1f2937] text-xs mb-1 select-none">Ayah</label>
                                <input type="text" name="ayah" defaultValue={editItem?.ayah || ''} className="w-full rounded-md border border-[#d1d5db] px-2.5 py-1.5 min-h-[38px] text-xs focus:outline-none focus:ring-1 focus:ring-green-400" />
                            </div>
                            <div>
                                <label className="block font-semibold text-[#1f2937] text-xs mb-1 select-none">Ibu</label>
                                <input type="text" name="ibu" defaultValue={editItem?.ibu || ''} className="w-full rounded-md border border-[#d1d5db] px-2.5 py-1.5 min-h-[38px] text-xs focus:outline-none focus:ring-1 focus:ring-green-400" />
                            </div>
                            <div>
                                <label className="block font-semibold text-[#1f2937] text-xs mb-1 select-none">Kerja Ayah</label>
                                <input type="text" name="kerja_ayah" defaultValue={editItem?.kerja_ayah || ''} className="w-full rounded-md border border-[#d1d5db] px-2.5 py-1.5 min-h-[38px] text-xs focus:outline-none focus:ring-1 focus:ring-green-400" />
                            </div>
                            <div>
                                <label className="block font-semibold text-[#1f2937] text-xs mb-1 select-none">Kerja Ibu</label>
                                <input type="text" name="kerja_ibu" defaultValue={editItem?.kerja_ibu || ''} className="w-full rounded-md border border-[#d1d5db] px-2.5 py-1.5 min-h-[38px] text-xs focus:outline-none focus:ring-1 focus:ring-green-400" />
                            </div>
                            <div>
                                <label className="block font-semibold text-[#1f2937] text-xs mb-1 select-none">Yayasan</label>
                                <select name="yayasan" defaultValue={editItem?.yayasan || 'Simbangkulon'} className="w-full rounded-md border border-[#d1d5db] px-2.5 py-1.5 min-h-[38px] text-xs focus:outline-none focus:ring-1 focus:ring-green-400">
                                    <option value="Simbangkulon">Simbangkulon</option>
                                    <option value="Non Simbangkulon">Non Simbangkulon</option>
                                </select>
                            </div>
                            <div>
                                <label className="block font-semibold text-[#1f2937] text-xs mb-1 select-none">Status</label>
                                <select name="status" defaultValue={editItem?.status || 'AKTIF'} className="w-full rounded-md border border-[#d1d5db] px-2.5 py-1.5 min-h-[38px] text-xs focus:outline-none focus:ring-1 focus:ring-green-400">
                                    <option value="AKTIF">Aktif</option>
                                    <option value="TIDAK AKTIF">Tidak Aktif</option>
                                </select>
                            </div>
                        </div>
                    </div>
                    <div className="shrink-0 flex justify-end gap-2 px-4 py-3 border-t border-gray-100 bg-gray-50/70">
                        <button type="button" onClick={() => setModalOpen(false)} className="px-4 py-2 min-h-[40px] text-xs font-medium rounded-lg border border-green-600 text-green-700 hover:bg-green-100 focus:outline-none focus:ring-2 focus:ring-green-400">Batal</button>
                        <button type="submit" className="px-4 py-2 min-h-[40px] text-xs font-medium rounded-lg bg-green-700 text-white hover:bg-green-800 focus:outline-none focus:ring-2 focus:ring-green-400">Simpan</button>
                    </div>
                </form>
            </Modal>

            <input type="file" accept=".xlsx,.xls" className="hidden" ref={importRef} onChange={handleImport} />
        </>
    );
}

export default DataInduk;

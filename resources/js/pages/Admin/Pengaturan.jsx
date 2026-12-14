import React, { useState, useEffect } from 'react';
import { createPortal } from 'react-dom';
import { API_BASE, authFetch } from '../../config/api';
import { useTahunAjaran } from '../../contexts/TahunAjaranContext';
import Swal from 'sweetalert2';

function Pengaturan() {
    const [activeTab, setActiveTab] = useState('tahun-ajaran');

    return (
        <>

            {/* Tab Navigation */}
            <div className="flex gap-1 mb-4 bg-white rounded-lg shadow p-1 overflow-x-auto scrollbar-hide">
                {[
                    { key: 'tahun-ajaran', label: 'Tahun Ajaran', icon: 'fas fa-calendar' },
                    { key: 'profil', label: 'Profil Pondok', icon: 'fas fa-mosque' },
                    { key: 'tagihan', label: 'Jenis Tagihan', icon: 'fas fa-list' },
                    { key: 'lembaga', label: 'Lembaga', icon: 'fas fa-building' },
                ].map(tab => (
                    <button key={tab.key} type="button" onClick={() => setActiveTab(tab.key)}
                        className={`flex-1 flex items-center justify-center gap-2 px-3 sm:px-4 py-2.5 min-h-[44px] rounded-lg text-xs sm:text-sm font-medium transition-all whitespace-nowrap ${activeTab === tab.key ? 'bg-green-600 text-white shadow-md' : 'text-gray-600 hover:text-gray-800 hover:bg-gray-50'}`}>
                        <i className={tab.icon} aria-hidden="true"></i>{tab.label}
                    </button>
                ))}
            </div>

            {/* Tab Content */}
            {activeTab === 'tahun-ajaran' && <TahunAjaranTab />}
            {activeTab === 'profil' && <ProfilPondok />}
            {activeTab === 'tagihan' && <JenisTagihan />}
            {activeTab === 'lembaga' && <DaftarLembaga />}
        </>
    );
}

function TahunAjaranTab() {
    const { tahunAjarans, fetchAll } = useTahunAjaran();
    const [namaBaru, setNamaBaru] = useState('');
    const [adding, setAdding] = useState(false);

    const handleAdd = async () => {
        if (!namaBaru.trim()) return;
        setAdding(true);
        try {
            const res = await authFetch(`${API_BASE}/tahun-ajaran`, {
                method: 'POST', headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ nama: namaBaru.trim() }),
            });
            const json = await res.json();
            if (json.success) {
                Swal.fire({ icon: 'success', title: 'Berhasil!', text: json.message, timer: 1500, showConfirmButton: false });
                setNamaBaru('');
                fetchAll();
            } else {
                Swal.fire({ icon: 'error', title: 'Gagal', text: json.message || 'Gagal menambahkan' });
            }
        } catch (e) { Swal.fire({ icon: 'error', title: 'Error', text: 'Gagal menambahkan tahun ajaran' }); }
        finally { setAdding(false); }
    };

    const handleSetActive = async (id) => {
        const { isConfirmed } = await Swal.fire({
            title: 'Aktifkan Tahun Ajaran?', text: 'Tahun ajaran lain akan dinonaktifkan.',
            icon: 'question', showCancelButton: true, confirmButtonColor: '#16a34a', confirmButtonText: 'Ya, Aktifkan',
        });
        if (!isConfirmed) return;
        try {
            const res = await authFetch(`${API_BASE}/tahun-ajaran/${id}/set-active`, { method: 'POST' });
            const json = await res.json();
            if (json.success) {
                Swal.fire({ icon: 'success', title: 'Berhasil!', text: json.message, timer: 1500, showConfirmButton: false });
                fetchAll();
            }
        } catch (e) { Swal.fire({ icon: 'error', title: 'Error', text: 'Gagal mengaktifkan' }); }
    };

    const handleMigrate = async (targetId, targetNama) => {
        const options = {};
        tahunAjarans.forEach(t => {
            if (t.id !== targetId) options[t.id] = t.nama;
        });

        if (Object.keys(options).length === 0) {
            Swal.fire({ icon: 'info', text: 'Tidak ada tahun ajaran lain untuk ditarik datanya.' });
            return;
        }

        const { value: sourceId } = await Swal.fire({
            title: `Tarik & Naik Kelaskan Santri ke ${targetNama}`,
            text: 'Santri (Kelas 1 & 2) dari tahun ajaran sumber akan disalin ke tahun ini dan otomatis dinaikkelaskan. Tagihannya juga direset dari awal.',
            input: 'select',
            inputOptions: options,
            inputPlaceholder: 'Pilih Tahun Ajaran Sumber...',
            showCancelButton: true,
            confirmButtonColor: '#3b82f6',
            confirmButtonText: '<i class="fas fa-file-import"></i> Mulai Tarik Data',
            inputValidator: (value) => {
                if (!value) return 'Anda harus memilih tahun ajaran sumber!'
            }
        });

        if (sourceId) {
            Swal.fire({ title: 'Memproses...', text: 'Tunggu sebentar ya.', allowOutsideClick: false, didOpen: () => Swal.showLoading() });
            try {
                const res = await authFetch(`${API_BASE}/tahun-ajaran/${targetId}/migrate-santri`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ from_tahun_ajaran_id: sourceId })
                });
                const json = await res.json();
                if (json.success) {
                    Swal.fire({ icon: 'success', title: 'Berhasil!', text: json.message });
                    fetchAll();
                } else {
                    Swal.fire({ icon: 'error', title: 'Gagal', text: json.message });
                }
            } catch (e) { Swal.fire({ icon: 'error', title: 'Error', text: 'Gagal memigrasi data' }); }
        }
    };

    const handleDelete = async (id) => {
        const { isConfirmed } = await Swal.fire({
            title: 'Hapus Tahun Ajaran?', text: 'Data terkait tetap tersimpan.',
            icon: 'warning', showCancelButton: true, confirmButtonColor: '#ef4444', confirmButtonText: 'Ya, Hapus',
        });
        if (!isConfirmed) return;
        try {
            const res = await authFetch(`${API_BASE}/tahun-ajaran/${id}`, { method: 'DELETE' });
            const json = await res.json();
            if (json.success) {
                Swal.fire({ icon: 'success', title: 'Dihapus!', timer: 1500, showConfirmButton: false });
                fetchAll();
            } else {
                Swal.fire({ icon: 'error', title: 'Gagal', text: json.message });
            }
        } catch (e) { Swal.fire({ icon: 'error', title: 'Error', text: 'Gagal menghapus' }); }
    };

    return (
        <div className="bg-white rounded-lg shadow p-6">
            <h2 className="text-sm font-semibold text-gray-800 mb-4"><i className="fas fa-calendar mr-2 text-green-600"></i>Manajemen Tahun Ajaran</h2>
            <p className="text-xs text-gray-500 mb-4">Kelola tahun ajaran untuk memisahkan data santri dan transaksi per periode.</p>

            {/* Add Form */}
            <div className="flex gap-2 mb-6">
                <input type="text" value={namaBaru} onChange={e => setNamaBaru(e.target.value)}
                    placeholder="Contoh: 2024/2025" className="flex-1 border border-gray-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-green-500" />
                <button onClick={handleAdd} disabled={adding} className="px-4 py-2 bg-green-600 text-white rounded-lg text-sm hover:bg-green-700 disabled:opacity-50">
                    <i className="fas fa-plus mr-1"></i>Tambah
                </button>
            </div>

            {/* List */}
            <div className="space-y-2">
                {tahunAjarans.length === 0 ? (
                    <p className="text-center text-gray-400 text-sm py-8">Belum ada tahun ajaran. Tambahkan yang pertama!</p>
                ) : tahunAjarans.map(ta => (
                    <div key={ta.id} className={`flex items-center justify-between p-4 rounded-lg border ${ta.is_active ? 'bg-green-50 border-green-300' : 'bg-gray-50 border-gray-200'}`}>
                        <div className="flex items-center gap-3">
                            <div className={`w-10 h-10 rounded-lg flex items-center justify-center ${ta.is_active ? 'bg-green-200' : 'bg-gray-200'}`}>
                                <i className={`fas fa-calendar-alt ${ta.is_active ? 'text-green-700' : 'text-gray-500'}`}></i>
                            </div>
                            <div>
                                <div className="text-sm font-medium text-gray-800">{ta.nama}</div>
                                {ta.is_active && (
                                    <span className="inline-flex items-center px-2 py-0.5 rounded-full text-[10px] font-semibold bg-green-100 text-green-700 mt-0.5">
                                        <i className="fas fa-check-circle mr-1 text-[8px]"></i>Aktif
                                    </span>
                                )}
                            </div>
                        </div>
                        <div className="flex gap-2">
                            <button onClick={() => handleMigrate(ta.id, ta.nama)} className="px-3 py-1.5 bg-blue-100 text-blue-700 text-xs rounded-lg hover:bg-blue-200" title="Tarik Data & Naik Kelas">
                                <i className="fas fa-file-import mr-1"></i>Tarik Data
                            </button>
                            {!ta.is_active && (
                                <>
                                    <button onClick={() => handleSetActive(ta.id)} className="px-3 py-1.5 bg-green-100 text-green-700 text-xs rounded-lg hover:bg-green-200" title="Aktifkan">
                                        <i className="fas fa-check mr-1"></i>Aktifkan
                                    </button>
                                    <button onClick={() => handleDelete(ta.id)} className="px-3 py-1.5 bg-red-100 text-red-700 text-xs rounded-lg hover:bg-red-200" title="Hapus">
                                        <i className="fas fa-trash"></i>
                                    </button>
                                </>
                            )}
                        </div>
                    </div>
                ))}
            </div>
        </div>
    );
}

function ProfilPondok() {
    const [profil, setProfil] = useState({
        nama_pondok: 'Pondok Pesantren Nurul Huda An-Najjah',
        alamat: '', telepon: '', email: '', nama_pimpinan: '',
    });
    const [saved, setSaved] = useState(false);

    useEffect(() => {
        const savedProfil = localStorage.getItem('profil_pondok');
        if (savedProfil) setProfil(JSON.parse(savedProfil));
    }, []);

    const handleSave = () => {
        localStorage.setItem('profil_pondok', JSON.stringify(profil));
        setSaved(true);
        Swal.fire({ icon: 'success', title: 'Profil disimpan!', timer: 1500, showConfirmButton: false });
        setTimeout(() => setSaved(false), 2000);
    };

    return (
        <div className="bg-white rounded-lg shadow p-6">
            <h2 className="text-sm font-semibold text-gray-800 mb-4"><i className="fas fa-mosque mr-2 text-green-600"></i>Profil Pondok Pesantren</h2>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">Nama Pondok</label>
                    <input type="text" value={profil.nama_pondok} onChange={e => setProfil({ ...profil, nama_pondok: e.target.value })}
                        className="w-full border border-gray-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-green-500" />
                </div>
                <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">Nama Pimpinan</label>
                    <input type="text" value={profil.nama_pimpinan} onChange={e => setProfil({ ...profil, nama_pimpinan: e.target.value })}
                        className="w-full border border-gray-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-green-500" />
                </div>
                <div className="md:col-span-2">
                    <label className="block text-sm font-medium text-gray-700 mb-1">Alamat</label>
                    <textarea value={profil.alamat} onChange={e => setProfil({ ...profil, alamat: e.target.value })}
                        className="w-full border border-gray-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-green-500" rows={2} />
                </div>
                <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">Telepon</label>
                    <input type="text" value={profil.telepon} onChange={e => setProfil({ ...profil, telepon: e.target.value })}
                        className="w-full border border-gray-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-green-500" />
                </div>
                <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">Email</label>
                    <input type="email" value={profil.email} onChange={e => setProfil({ ...profil, email: e.target.value })}
                        className="w-full border border-gray-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-green-500" />
                </div>
            </div>
            <div className="flex justify-end mt-6">
                <button onClick={handleSave} className="px-4 py-2 bg-green-600 text-white rounded-lg text-sm hover:bg-green-700 shadow">
                    <i className="fas fa-save mr-1"></i>Simpan Profil
                </button>
            </div>
        </div>
    );
}

function JenisTagihan() {
    const [tagihanSettings, setTagihanSettings] = useState({});
    const [tagihanList, setTagihanList] = useState([]);
    const [loading, setLoading] = useState(true);
    
    // Modal state for saving changes
    const [showSaveModal, setShowSaveModal] = useState(false);
    const [modalTab, setModalTab] = useState('keep'); // 'keep' or 'reset'
    const [isSaving, setIsSaving] = useState(false);

    // Modal state for form
    const [formModal, setFormModal] = useState({ open: false, mode: 'add', id: null });
    const [formData, setFormData] = useState({
        label: '',
        icon: 'fas fa-money-bill-wave',
        has_custom_nominal: false,
        nominal: 0,
        nominal_wisudawan: 0,
        nominal_non_wisudawan: 0,
        is_split_by_yayasan: false,
        nominal_simbang: 0,
        nominal_non_simbang: 0
    });

    const loadSettings = async () => {
        try {
            const res = await authFetch(`${API_BASE}/settings/tagihan`);
            const json = await res.json();
            if (json.success && json.list) {
                setTagihanSettings(json.data);
                setTagihanList(json.list);
            }
        } catch (e) { console.error('Failed to load tagihan settings:', e); }
        finally { setLoading(false); }
    };

    useEffect(() => {
        loadSettings();
    }, []);

    const handleChange = (key, field, value) => {
        setTagihanSettings(prev => ({
            ...prev,
            [key]: {
                ...prev[key],
                [field]: value
            }
        }));
    };

    const handleSaveClick = () => {
        setShowSaveModal(true);
        setModalTab('keep'); // Default safe option
    };

    const handleProceedSave = async () => {
        setIsSaving(true);
        const updateMode = modalTab;
        
        try {
            const saveRes = await authFetch(`${API_BASE}/settings/tagihan`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ settings: tagihanSettings, update_mode: updateMode })
            });
            const saveJson = await saveRes.json();
            if (!saveJson.success) {
                Swal.fire('Gagal', saveJson.message || 'Gagal menyimpan pengaturan', 'error');
                setIsSaving(false);
                return;
            }

            const syncRes = await authFetch(`${API_BASE}/santri/bulk-tagihan`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ settings: tagihanSettings, update_mode: updateMode })
            });

            const syncJson = await syncRes.json();
            if (syncJson.success) {
                setShowSaveModal(false);
                Swal.fire({ 
                    icon: 'success', 
                    title: 'Berhasil!', 
                    text: `Nominal berhasil disimpan dan disinkronisasi ke seluruh santri (Mode: ${updateMode === 'reset' ? 'Reset Data' : 'Penyesuaian'}).`, 
                    timer: 2500, 
                    showConfirmButton: false 
                });
                loadSettings();
            } else {
                Swal.fire('Gagal', syncJson.message || 'Gagal menyinkronisasi tagihan', 'error');
            }
        } catch (error) {
            Swal.fire('Error', 'Terjadi kesalahan koneksi ke server', 'error');
        } finally {
            setIsSaving(false);
        }
    };

    const openFormModal = (mode, item = null) => {
        if (mode === 'edit' && item) {
            setFormData({
                label: item.label || '',
                icon: item.icon || 'fas fa-money-bill-wave',
                has_custom_nominal: item.has_custom_nominal || false,
                nominal: item.nominal || 0,
                nominal_wisudawan: item.nominal_wisudawan || 0,
                nominal_non_wisudawan: item.nominal_non_wisudawan || 0,
                is_split_by_yayasan: item.is_split_by_yayasan || false,
                nominal_simbang: item.nominal_simbang || 0,
                nominal_non_simbang: item.nominal_non_simbang || 0
            });
            setFormModal({ open: true, mode, id: item.id });
        } else {
            setFormData({
                label: '',
                icon: 'fas fa-money-bill-wave',
                has_custom_nominal: false,
                nominal: 0,
                nominal_wisudawan: 0,
                nominal_non_wisudawan: 0,
                is_split_by_yayasan: false,
                nominal_simbang: 0,
                nominal_non_simbang: 0
            });
            setFormModal({ open: true, mode, id: null });
        }
    };

    const handleFormSubmit = async (e) => {
        e.preventDefault();
        
        try {
            let res;
            if (formModal.mode === 'add') {
                res = await authFetch(`${API_BASE}/settings/tagihan/create`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(formData)
                });
            } else {
                res = await authFetch(`${API_BASE}/settings/tagihan/${formModal.id}`, {
                    method: 'PUT',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(formData)
                });
            }
            
            const json = await res.json();
            if (json.success) {
                Swal.fire({ icon: 'success', title: 'Berhasil!', text: json.message, timer: 1500, showConfirmButton: false });
                setFormModal({ open: false, mode: 'add', id: null });
                loadSettings();
            } else {
                Swal.fire('Gagal', json.message, 'error');
            }
        } catch (error) {
            Swal.fire('Error', 'Terjadi kesalahan koneksi', 'error');
        }
    };

    if (loading) {
        return (
            <div className="bg-white rounded-lg shadow p-6 text-center text-gray-400">
                <i className="fas fa-spinner fa-spin mr-2"></i>Memuat pengaturan tagihan...
            </div>
        );
    }

    return (
        <div className="bg-white rounded-lg shadow p-6 relative">
            <div className="flex flex-col md:flex-row md:items-center justify-between mb-4 gap-3">
                <div>
                    <h2 className="text-sm font-semibold text-gray-800"><i className="fas fa-list mr-2 text-green-600"></i>Jenis & Nominal Default Tagihan</h2>
                    <p className="text-xs text-gray-500 mt-1">Kelola jenis tagihan beserta nominal default yang berlaku untuk santri aktif.</p>
                </div>
                <button onClick={() => openFormModal('add')} className="px-3 py-2 bg-green-600 text-white rounded-lg text-xs font-semibold hover:bg-green-700 shadow whitespace-nowrap">
                    <i className="fas fa-plus mr-1"></i> Tambah Jenis
                </button>
            </div>
            
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-6">
                {tagihanList.map(item => {
                    const setting = { aktif: true, ...tagihanSettings[item.key] };
                    return (
                        <div key={item.key} className={`flex flex-col gap-3 p-4 rounded-lg border transition-colors relative group ${setting.aktif ? 'bg-gray-50 border-gray-200 hover:border-green-300' : 'bg-gray-100 border-gray-200 opacity-60'}`}>
                            
                            {item.is_custom && (
                                <button onClick={() => openFormModal('edit', item)} className="absolute top-3 inset-x-1/2 left-auto right-[3.5rem] w-7 h-7 bg-white border border-gray-200 text-gray-600 rounded-md opacity-0 group-hover:opacity-100 transition-opacity flex items-center justify-center hover:bg-gray-50" title="Edit Jenis Tagihan">
                                    <i className="fas fa-edit text-xs"></i>
                                </button>
                            )}

                            <div className="flex items-center justify-between">
                                <div className="flex items-center gap-3">
                                    <div className={`w-10 h-10 rounded-lg flex items-center justify-center ${setting.aktif ? 'bg-green-100' : 'bg-gray-200'}`}>
                                        <i className={`${item.icon || 'fas fa-money-bill-wave'} ${setting.aktif ? 'text-green-600' : 'text-gray-400'}`}></i>
                                    </div>
                                    <div>
                                        <div className={`text-sm font-medium ${setting.aktif ? 'text-gray-700' : 'text-gray-500'}`}>
                                            {item.label}
                                            {item.is_custom && <span className="ml-2 inline-flex items-center px-1.5 py-0.5 rounded text-[9px] font-semibold bg-blue-100 text-blue-700">Custom</span>}
                                        </div>
                                        <div className="text-[10px] text-gray-400">Sistem Key: {item.key}</div>
                                    </div>
                                </div>
                                <label className="relative inline-flex items-center cursor-pointer">
                                    <input type="checkbox" checked={setting.aktif} onChange={(e) => handleChange(item.key, 'aktif', e.target.checked)} className="sr-only peer" />
                                    <div className="w-9 h-5 bg-gray-300 rounded-full peer peer-checked:bg-green-500 after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:rounded-full after:h-4 after:w-4 after:transition-all peer-checked:after:translate-x-4"></div>
                                </label>
                            </div>
                            <div>
                                {item.is_split_by_yayasan ? (
                                    <div className="grid grid-cols-1 gap-2">
                                        <div>
                                            <label className="block text-xs font-medium text-gray-600 mb-1">Nominal Simbang (Rp)</label>
                                            <input 
                                                type="number" 
                                                value={setting.nominal_simbang || ''} 
                                                onChange={(e) => handleChange(item.key, 'nominal_simbang', e.target.value)}
                                                disabled={!setting.aktif}
                                                className={`w-full border border-gray-300 rounded-md px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-green-500 ${!setting.aktif ? 'bg-gray-100' : 'bg-white'}`}
                                                placeholder="Contoh nominal simbang"
                                            />
                                        </div>
                                        <div>
                                            <label className="block text-xs font-medium text-gray-600 mb-1">Nominal Non-Simbang (Rp)</label>
                                            <input 
                                                type="number" 
                                                value={setting.nominal_non_simbang || ''} 
                                                onChange={(e) => handleChange(item.key, 'nominal_non_simbang', e.target.value)}
                                                disabled={!setting.aktif}
                                                className={`w-full border border-gray-300 rounded-md px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-green-500 ${!setting.aktif ? 'bg-gray-100' : 'bg-white'}`}
                                                placeholder="Contoh nominal non-simbang"
                                            />
                                        </div>
                                    </div>
                                ) : item.has_custom_nominal ? (
                                    <div className="grid grid-cols-1 gap-2">
                                        <div>
                                            <label className="block text-xs font-medium text-gray-600 mb-1">Nominal Wisudawan (Kelas 3) (Rp)</label>
                                            <input 
                                                type="number" 
                                                value={setting.nominal_wisudawan || ''} 
                                                onChange={(e) => handleChange(item.key, 'nominal_wisudawan', e.target.value)}
                                                disabled={!setting.aktif}
                                                className={`w-full border border-gray-300 rounded-md px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-green-500 ${!setting.aktif ? 'bg-gray-100' : 'bg-white'}`}
                                                placeholder="Contoh haflah kelas 3"
                                            />
                                        </div>
                                        <div>
                                            <label className="block text-xs font-medium text-gray-600 mb-1">Nominal Non-Wisudawan (Kelas 1 & 2) (Rp)</label>
                                            <input 
                                                type="number" 
                                                value={setting.nominal_non_wisudawan || ''} 
                                                onChange={(e) => handleChange(item.key, 'nominal_non_wisudawan', e.target.value)}
                                                disabled={!setting.aktif}
                                                className={`w-full border border-gray-300 rounded-md px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-green-500 ${!setting.aktif ? 'bg-gray-100' : 'bg-white'}`}
                                                placeholder="Contoh haflah kelas 1 & 2"
                                            />
                                        </div>
                                    </div>
                                ) : (
                                    <>
                                        <label className="block text-xs font-medium text-gray-600 mb-1">Nominal Default (Rp)</label>
                                        <input 
                                            type="number" 
                                            value={setting.nominal || ''} 
                                            onChange={(e) => handleChange(item.key, 'nominal', e.target.value)}
                                            disabled={!setting.aktif}
                                            className={`w-full border border-gray-300 rounded-md px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-green-500 ${!setting.aktif ? 'bg-gray-100' : 'bg-white'}`}
                                            placeholder={`Contoh nominal ${item.label?.toLowerCase()}`}
                                        />
                                    </>
                                )}
                            </div>
                        </div>
                    );
                })}
            </div>
            
            <div className="flex justify-end p-4 bg-green-50 border border-green-100 rounded-lg">
                <div className="flex items-center gap-4">
                    <span className="text-xs text-green-700 hidden md:block">Anda perlu menyimpan manual jika ada perubahan nominal.</span>
                    <button onClick={handleSaveClick} className="px-5 py-2.5 bg-green-600 text-white rounded-lg text-sm font-medium hover:bg-green-700 shadow-md flex items-center transition">
                        <i className="fas fa-save mr-2"></i>Simpan Perubahan
                    </button>
                </div>
            </div>

            {/* Modal Tambah/Edit Jenis */}
            {formModal.open && createPortal(
                <div className="fixed inset-0 z-[99999] flex items-center justify-center bg-gray-900/60 p-4">
                    <div className="bg-white rounded-xl shadow-xl w-full max-w-md animate-fade-in-up">
                        <div className="px-6 py-4 border-b flex justify-between items-center">
                            <h3 className="font-bold text-gray-800">{formModal.mode === 'add' ? 'Tambah Jenis Tagihan' : 'Edit Jenis Tagihan'}</h3>
                            <button type="button" onClick={() => setFormModal({ open: false, mode: 'add', id: null })} className="text-gray-400 hover:text-gray-600">
                                <i className="fas fa-times"></i>
                            </button>
                        </div>
                        <form onSubmit={handleFormSubmit}>
                            <div className="p-6 space-y-4">
                                <div>
                                    <label className="block text-sm font-medium text-gray-700 mb-1">Label Tagihan</label>
                                    <input type="text" value={formData.label} onChange={(e) => setFormData({...formData, label: e.target.value})} required placeholder="Cth: Uang Makan" className="w-full border border-gray-300 rounded-lg px-3 py-2 text-sm outline-none focus:border-green-500 focus:ring-1 focus:ring-green-500" />
                                </div>
                                <div>
                                    <label className="block text-sm font-medium text-gray-700 mb-2">Pilih Ikon Tagihan</label>
                                    <div className="grid grid-cols-6 sm:grid-cols-8 gap-2 bg-gray-50 p-3 rounded-lg border border-gray-200 h-32 overflow-y-auto mb-2">
                                        {[
                                            'fas fa-money-bill-wave', 'fas fa-money-bill', 'fas fa-money-check-alt', 'fas fa-coins', 'fas fa-wallet', 'fas fa-receipt',
                                            'fas fa-book', 'fas fa-quran', 'fas fa-tshirt', 'fas fa-bus', 'fas fa-id-card', 'fas fa-school',
                                            'fas fa-graduation-cap', 'fas fa-star', 'fas fa-file-signature', 'fas fa-calendar-alt', 'fas fa-laptop', 
                                            'fas fa-futbol', 'fas fa-utensils', 'fas fa-bed', 'fas fa-building', 'fas fa-mosque'
                                        ].map(iconClass => (
                                            <button 
                                                key={iconClass} 
                                                type="button" 
                                                onClick={() => setFormData({...formData, icon: iconClass})}
                                                className={`aspect-square flex items-center justify-center rounded-lg border transition-all ${formData.icon === iconClass ? 'bg-green-100 border-green-500 text-green-700 shadow-sm scale-110' : 'bg-white border-gray-200 text-gray-500 hover:bg-gray-100'}`}
                                            >
                                                <i className={`${iconClass} text-lg`}></i>
                                            </button>
                                        ))}
                                    </div>
                                    <div className="flex gap-2">
                                        <div className="w-10 h-10 shrink-0 bg-green-50 rounded border border-green-200 flex items-center justify-center">
                                            <i className={`${formData.icon || 'fas fa-money-bill-wave'} text-green-600 text-lg`}></i>
                                        </div>
                                        <input type="text" value={formData.icon} onChange={(e) => setFormData({...formData, icon: e.target.value})} placeholder="Atau ketik class manual manual..." className="flex-1 border border-gray-300 rounded-lg px-3 py-2 text-sm outline-none focus:border-green-500 focus:ring-1 focus:ring-green-500" />
                                    </div>
                                    <p className="text-[10px] text-gray-500 mt-1">Anda dapat memilih ikon dari kotak di atas atau mengisi menggunakan class FontAwesome 5 secara manual.</p>
                                </div>
                                <div className="pt-2">
                                    <label className="flex items-center gap-2 cursor-pointer mb-2">
                                        <input type="checkbox" checked={formData.has_custom_nominal} onChange={(e) => setFormData({...formData, has_custom_nominal: e.target.checked})} className="accent-green-600" />
                                        <span className="text-sm font-medium text-gray-700">Terapkan Nominal Berbeda (Sesuai Kelas)</span>
                                    </label>
                                </div>
                                
                                {formData.has_custom_nominal ? (
                                    <div className="grid grid-cols-2 gap-3 p-3 bg-gray-50 rounded border border-gray-200">
                                        <div>
                                            <label className="block text-xs text-gray-600 mb-1">Nominal Kelas 3</label>
                                            <input type="number" min="0" value={formData.nominal_wisudawan} onChange={(e) => setFormData({...formData, nominal_wisudawan: parseInt(e.target.value) || 0})} className="w-full border border-gray-300 rounded px-2 py-1.5 text-sm outline-none focus:border-green-500 focus:ring-1 focus:ring-green-500" />
                                        </div>
                                        <div>
                                            <label className="block text-xs text-gray-600 mb-1">Nominal Kelas 1 & 2</label>
                                            <input type="number" min="0" value={formData.nominal_non_wisudawan} onChange={(e) => setFormData({...formData, nominal_non_wisudawan: parseInt(e.target.value) || 0})} className="w-full border border-gray-300 rounded px-2 py-1.5 text-sm outline-none focus:border-green-500 focus:ring-1 focus:ring-green-500" />
                                        </div>
                                    </div>
                                ) : (
                                    <div className="p-3 bg-gray-50 rounded border border-gray-200">
                                        <label className="block text-xs text-gray-600 mb-1">Tagihan Default</label>
                                        <input type="number" min="0" value={formData.nominal} onChange={(e) => setFormData({...formData, nominal: parseInt(e.target.value) || 0})} className="w-full border border-gray-300 rounded px-2 py-1.5 text-sm outline-none focus:border-green-500 focus:ring-1 focus:ring-green-500" />
                                    </div>
                                )}
                            </div>
                            <div className="px-6 py-4 border-t bg-gray-50 flex justify-end gap-2">
                                <button type="button" onClick={() => setFormModal({ open: false, mode: 'add', id: null })} className="px-4 py-2 border border-gray-300 rounded text-sm text-gray-700 hover:bg-gray-100 transition">Batal</button>
                                <button type="submit" className="px-4 py-2 bg-green-600 text-white rounded text-sm hover:bg-green-700 transition font-medium">Simpan</button>
                            </div>
                        </form>
                    </div>
                </div>,
                document.body
            )}

            {/* Custom Modal with Tabs */}
            {showSaveModal && createPortal(
                <div className="fixed inset-0 z-[99999] flex items-center justify-center bg-gray-900/40 backdrop-blur-sm p-4">
                    <div className="bg-white rounded-xl shadow-[0_0_40px_rgba(0,0,0,0.1)] border border-gray-200 w-full max-w-xl overflow-hidden animate-fade-in-up">
                        <div className="px-6 py-4 border-b flex justify-between items-center bg-gray-50">
                            <div>
                                <h3 className="text-lg font-bold text-gray-800">Terapkan Pembaruan Nominal?</h3>
                                <p className="text-xs text-gray-500 mt-0.5">Pilih metode penerapan ke data santri</p>
                            </div>
                            <button onClick={() => setShowSaveModal(false)} className="text-gray-400 hover:text-gray-600 transition-colors w-8 h-8 flex items-center justify-center rounded-full hover:bg-gray-200">
                                <i className="fas fa-times"></i>
                            </button>
                        </div>
                        
                        <div className="p-6">
                            
                            <div className="flex border-b border-gray-200 mb-5 relative">
                                <button 
                                    onClick={() => setModalTab('keep')}
                                    className={`flex-1 py-3 text-sm font-semibold border-b-2 transition-all duration-200 relative ${modalTab === 'keep' ? 'border-green-600 text-green-700 bg-green-50/50' : 'border-transparent text-gray-500 hover:text-gray-700 hover:bg-gray-50'}`}>
                                    <i className="fas fa-shield-alt mr-2"></i>Opsi 1: Penyesuaian (Aman)
                                </button>
                                <button 
                                    onClick={() => setModalTab('reset')}
                                    className={`flex-1 py-3 text-sm font-semibold border-b-2 transition-all duration-200 relative ${modalTab === 'reset' ? 'border-red-600 text-red-700 bg-red-50/50' : 'border-transparent text-gray-500 hover:text-gray-700 hover:bg-gray-50'}`}>
                                    <i className="fas fa-history mr-2"></i>Opsi 2: Reset Data
                                </button>
                            </div>

                            <div className={`p-4 rounded-lg border shadow-sm min-h-[140px] transition-all duration-300 ${modalTab === 'keep' ? 'bg-green-50/50 border-green-100' : 'bg-red-50/50 border-red-100'}`}>
                                {modalTab === 'keep' ? (
                                    <div className="text-sm text-gray-600 leading-relaxed">
                                        <div className="flex items-start gap-3">
                                            <div className="mt-0.5 w-8 h-8 shrink-0 bg-green-100 text-green-600 rounded-full flex items-center justify-center">
                                                <i className="fas fa-check"></i>
                                            </div>
                                            <div>
                                                <p className="font-bold text-gray-800 mb-1">Pertahankan Riwayat Transaksi</p>
                                                <p>Sistem akan memperbarui nominal baru ke semua santri namun <strong>menjaga agar riwayat lama mereka tidak terganggu</strong>.</p>
                                                <div className="mt-3 p-3 bg-white rounded border border-green-200 text-green-800 text-xs shadow-sm">
                                                    <i className="fas fa-info-circle mr-1"></i> Jika harga naik, santri yang pernah melakukan pembayaran akan dijamin terkunci sisa hutangnya berkat fitur <em>Pemutihan Sistem</em> otomatis.
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                ) : (
                                    <div className="text-sm text-gray-600 leading-relaxed">
                                        <div className="flex items-start gap-3">
                                            <div className="mt-0.5 w-8 h-8 shrink-0 bg-red-100 text-red-600 rounded-full flex items-center justify-center">
                                                <i className="fas fa-exclamation-triangle"></i>
                                            </div>
                                            <div>
                                                <p className="font-bold text-gray-800 mb-1">Hapus Riwayat & Tulis Ulang Target</p>
                                                <p>Sistem akan <strong>menghapus seluruh item transaksi ini</strong> dari data santri dan me-reset persentase tagihan mereka kembali ke mentah dengan nominal terbaru.</p>
                                                <div className="mt-3 p-3 bg-white rounded border border-red-200 text-red-800 text-xs shadow-sm font-medium">
                                                    <i className="fas fa-hand-paper mr-1"></i> Peringatan: Santri yang bersetatus Lunas bisa menjadi Nunggak kembali. Sangat disarankan hanya digunakan pada awal Tahun Ajaran Baru.
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                )}
                            </div>
                        </div>

                        <div className="px-6 py-4 bg-gray-50 border-t border-gray-200 flex justify-end gap-3 items-center">
                            <button onClick={() => setShowSaveModal(false)} className="px-5 py-2.5 bg-white border border-gray-300 font-medium text-gray-700 rounded-lg text-sm hover:bg-gray-100 transition-colors">Batal</button>
                            <button disabled={isSaving} onClick={handleProceedSave} className={`px-5 py-2.5 text-white font-medium rounded-lg text-sm flex items-center shadow-md transition-all duration-200 ${modalTab === 'keep' ? 'bg-green-600 hover:bg-green-700 shadow-green-600/30' : 'bg-red-600 hover:bg-red-700 shadow-red-600/30'} disabled:opacity-70 disabled:shadow-none`}>
                                {isSaving ? <i className="fas fa-spinner fa-spin mr-2"></i> : <i className="fas fa-paper-plane mr-2"></i>}
                                {isSaving ? 'Menyimpan...' : (modalTab === 'keep' ? 'Terapkan Penyesuaian' : 'Mengerti, Lakukan Reset')}
                            </button>
                        </div>
                    </div>
                </div>,
                document.body
            )}
        </div>
    );
}

function DaftarLembaga() {
    const [lembagas, setLembagas] = useState([]);
    const [loading, setLoading] = useState(true);
    const [namaBaru, setNamaBaru] = useState('');
    const [adding, setAdding] = useState(false);

    const fetchLembagas = async () => {
        try {
            const res = await authFetch(`${API_BASE}/settings/lembaga`);
            const json = await res.json();
            if (json.success) setLembagas(json.data);
        } catch (e) { console.error(e); }
        finally { setLoading(false); }
    };

    useEffect(() => { fetchLembagas(); }, []);

    const handleAdd = async () => {
        if (!namaBaru.trim()) return;
        setAdding(true);
        try {
            const res = await authFetch(`${API_BASE}/settings/lembaga`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ nama: namaBaru.trim() }),
            });
            const json = await res.json();
            if (json.success) {
                Swal.fire({ icon: 'success', title: 'Berhasil!', text: json.message, timer: 1500, showConfirmButton: false });
                setNamaBaru('');
                fetchLembagas();
            } else {
                Swal.fire({ icon: 'error', title: 'Gagal', text: json.message });
            }
        } catch (e) { Swal.fire({ icon: 'error', title: 'Error', text: 'Gagal menambahkan' }); }
        finally { setAdding(false); }
    };

    const handleEdit = async (lembaga) => {
        const { value: nama } = await Swal.fire({
            title: 'Edit Nama Lembaga',
            input: 'text',
            inputLabel: 'Nama Baru',
            inputValue: lembaga.nama,
            showCancelButton: true,
            inputValidator: (value) => {
                if (!value) return 'Nama tidak boleh kosong!';
            },
            confirmButtonColor: '#16a34a',
            confirmButtonText: 'Simpan',
        });

        if (nama && nama !== lembaga.nama) {
            try {
                const res = await authFetch(`${API_BASE}/settings/lembaga/${lembaga.id}`, {
                    method: 'PUT',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ nama: nama.trim() }),
                });
                const json = await res.json();
                if (json.success) {
                    Swal.fire({ icon: 'success', title: 'Berhasil!', text: json.message, timer: 1500, showConfirmButton: false });
                    fetchLembagas();
                } else {
                    Swal.fire({ icon: 'error', title: 'Gagal', text: json.message });
                }
            } catch (e) { Swal.fire({ icon: 'error', title: 'Error', text: 'Gagal memperbarui' }); }
        }
    };

    const handleDelete = async (id) => {
        const { isConfirmed } = await Swal.fire({
            title: 'Hapus Lembaga?',
            text: 'Tindakan ini tidak dapat dibatalkan dan gagal jika ada santri terkait.',
            icon: 'warning',
            showCancelButton: true,
            confirmButtonColor: '#ef4444',
            confirmButtonText: 'Ya, Hapus',
        });
        if (!isConfirmed) return;

        try {
            const res = await authFetch(`${API_BASE}/settings/lembaga/${id}`, { method: 'DELETE' });
            const json = await res.json();
            if (json.success) {
                Swal.fire({ icon: 'success', title: 'Dihapus!', text: json.message, timer: 1500, showConfirmButton: false });
                fetchLembagas();
            } else {
                Swal.fire({ icon: 'error', title: 'Gagal', text: json.message });
            }
        } catch (e) {
            Swal.fire({ icon: 'error', title: 'Error', text: 'Gagal menghapus' });
        }
    };

    return (
        <div className="bg-white rounded-lg shadow p-6">
            <h2 className="text-sm font-semibold text-gray-800 mb-4"><i className="fas fa-building mr-2 text-green-600"></i>Lembaga Terdaftar</h2>
            <p className="text-xs text-gray-500 mb-4">Kelola daftar lembaga yang tersedia di sistem.</p>

            {/* Form Tambah */}
            <div className="flex gap-2 mb-6">
                <input type="text" value={namaBaru} onChange={e => setNamaBaru(e.target.value)}
                    placeholder="Nama Lembaga (Contoh: SMP)" className="flex-1 border border-gray-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-green-500" />
                <button onClick={handleAdd} disabled={adding || !namaBaru.trim()} className="px-4 py-2 bg-green-600 text-white rounded-lg text-sm hover:bg-green-700 disabled:opacity-50">
                    <i className="fas fa-plus mr-1"></i>Tambah
                </button>
            </div>

            {loading ? (
                <div className="text-center py-8 text-gray-400 text-sm"><i className="fas fa-spinner fa-spin mr-2"></i>Memuat...</div>
            ) : (
                <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
                    {lembagas.length === 0 ? (
                        <p className="col-span-2 text-center text-gray-400 py-8">Belum ada lembaga terdaftar.</p>
                    ) : lembagas.map(lembaga => (
                        <div key={lembaga.id} className="flex items-center justify-between p-4 bg-gray-50 rounded-lg border border-gray-200 hover:border-green-300 transition-colors">
                            <div className="flex items-center gap-3">
                                <div className="w-10 h-10 bg-blue-100 rounded-lg flex items-center justify-center">
                                    <i className="fas fa-building text-blue-600"></i>
                                </div>
                                <div className="text-sm font-medium text-gray-700">{lembaga.nama}</div>
                            </div>
                            <div className="flex gap-2">
                                <button onClick={() => handleEdit(lembaga)} className="w-8 h-8 flex items-center justify-center rounded-lg bg-blue-50 text-blue-600 hover:bg-blue-100 transition-colors" title="Edit">
                                    <i className="fas fa-edit text-xs"></i>
                                </button>
                                <button onClick={() => handleDelete(lembaga.id)} className="w-8 h-8 flex items-center justify-center rounded-lg bg-red-50 text-red-600 hover:bg-red-100 transition-colors" title="Hapus">
                                    <i className="fas fa-trash-alt text-xs"></i>
                                </button>
                            </div>
                        </div>
                    ))}
                </div>
            )}
        </div>
    );
}

export default Pengaturan;

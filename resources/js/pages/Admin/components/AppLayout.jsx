import React, { useState, useRef, useEffect } from 'react';
import { Outlet, useNavigate, useLocation, NavLink } from 'react-router-dom';
import Swal from 'sweetalert2';
import { useAuth } from '../../../contexts/AuthContext';
import { useTahunAjaran } from '../../../contexts/TahunAjaranContext';
import Sidebar, { navItems } from '../../../components/Sidebar';

const baseMobileNavItems = [
    { to: '/dashboard', label: 'Beranda', icon: 'fas fa-home' },
    { to: '/tagihan', label: 'Tagihan', icon: 'fas fa-file-invoice-dollar' },
    { to: '/kasir', label: 'Kasir', icon: 'fas fa-cash-register', center: true },
    { to: '/riwayat', label: 'Riwayat', icon: 'fas fa-history' },
];
const primaryMobilePaths = new Set(baseMobileNavItems.map(item => item.to));

function MobileTahunAjaranSelector() {
    const { tahunAjarans, selectedId, selectTahunAjaran, loading } = useTahunAjaran();
    if (loading || tahunAjarans.length === 0) return null;
    const active = tahunAjarans.find(t => String(t.id) === String(selectedId));
    return (
        <div className="px-4 py-2.5 border-b border-gray-100">
            <label htmlFor="mobile-ta-select" className="text-[11px] text-gray-500 font-medium uppercase tracking-wider mb-1 block">Tahun Ajaran</label>
            <select id="mobile-ta-select" value={selectedId || ''} onChange={e => selectTahunAjaran(e.target.value)}
                className="w-full text-sm font-semibold text-gray-800 bg-transparent border-none p-0 py-1 focus:outline-none focus-visible:ring-2 focus-visible:ring-green-500 rounded cursor-pointer">
                {tahunAjarans.map(t => (
                    <option key={t.id} value={t.id}>{t.nama}{t.is_active ? ' (Aktif)' : ''}</option>
                ))}
            </select>
        </div>
    );
}

function AppLayout() {
    const [profileOpen, setProfileOpen] = useState(false);
    const [moreOpen, setMoreOpen] = useState(false);
    const [moreVisible, setMoreVisible] = useState(false);
    const [moreAnimating, setMoreAnimating] = useState(false);
    const [dragY, setDragY] = useState(0);
    const [isDragging, setIsDragging] = useState(false);
    const { user, logout } = useAuth();
    const { loading: taLoading } = useTahunAjaran();
    const navigate = useNavigate();
    const location = useLocation();
    const dropdownRef = useRef(null);
    const moreBtnRef = useRef(null);
    const dragStartY = useRef(null);
    const dragMoved = useRef(false);
    const [deferredPrompt, setDeferredPrompt] = useState(null);
    const [showInstallModal, setShowInstallModal] = useState(false);

    const isAdmin = user?.role === 'admin';
    const moreItems = navItems.filter(
        item => (!item.roles || item.roles.includes(user?.role)) && !primaryMobilePaths.has(item.to)
    );
    const isMoreActive = moreItems.some(
        item => location.pathname === item.to || location.pathname.startsWith(`${item.to}/`)
    );

    const handleLogout = async () => {
        setProfileOpen(false);
        const { isConfirmed } = await Swal.fire({
            title: 'Keluar dari Aplikasi?',
            text: 'Anda yakin ingin mengakhiri sesi saat ini?',
            icon: 'question',
            showCancelButton: true,
            confirmButtonColor: '#dc2626',
            cancelButtonColor: '#6b7280',
            confirmButtonText: 'Ya, Keluar',
            cancelButtonText: 'Batal',
        });
        if (!isConfirmed) return;

        const ok = await logout();
        navigate('/login');
        if (!ok) {
            Swal.fire({
                toast: true,
                position: 'top-end',
                icon: 'error',
                title: 'Gagal keluar dari server',
                showConfirmButton: false,
                timer: 2500,
                timerProgressBar: true,
            });
        }
    };

    // Close dropdown on outside click
    useEffect(() => {
        const handler = (e) => {
            if (dropdownRef.current && !dropdownRef.current.contains(e.target)) {
                setProfileOpen(false);
            }
        };
        document.addEventListener('mousedown', handler);
        return () => document.removeEventListener('mousedown', handler);
    }, []);

    const closeMore = (restoreFocus = false) => {
        setMoreOpen(false);
        if (restoreFocus) {
            setTimeout(() => moreBtnRef.current?.focus(), 260);
        }
    };

    // Animate bottom sheet slide-in / slide-out
    useEffect(() => {
        if (moreOpen) {
            setDragY(0);
            setIsDragging(false);
            setMoreVisible(true);
            let raf2;
            const raf1 = requestAnimationFrame(() => {
                raf2 = requestAnimationFrame(() => setMoreAnimating(true));
            });
            return () => {
                cancelAnimationFrame(raf1);
                if (raf2) cancelAnimationFrame(raf2);
            };
        } else if (moreVisible) {
            setMoreAnimating(false);
            const timer = setTimeout(() => {
                setMoreVisible(false);
                setDragY(0);
                setIsDragging(false);
            }, 260);
            return () => clearTimeout(timer);
        }
    }, [moreOpen]);

    // Close dropdown and bottom sheet on route change
    useEffect(() => {
        setProfileOpen(false);
        setMoreOpen(false);
    }, [location.pathname]);

    // Close bottom sheet on Escape and restore focus to trigger
    useEffect(() => {
        if (!moreOpen) return;
        const onKeyDown = (e) => {
            if (e.key === 'Escape') {
                closeMore(true);
            }
        };
        document.addEventListener('keydown', onKeyDown);
        return () => document.removeEventListener('keydown', onKeyDown);
    }, [moreOpen]);

    const handleDragStart = (e) => {
        dragStartY.current = e.clientY;
        dragMoved.current = false;
        setIsDragging(true);
        e.currentTarget.setPointerCapture?.(e.pointerId);
    };

    const handleDragMove = (e) => {
        if (dragStartY.current === null) return;
        const delta = Math.max(0, e.clientY - dragStartY.current);
        if (delta > 6) dragMoved.current = true;
        setDragY(delta);
    };

    const handleDragEnd = () => {
        if (dragStartY.current === null) return;
        const shouldClose = dragY > 60;
        dragStartY.current = null;
        setIsDragging(false);
        if (shouldClose) {
            closeMore(true);
        } else {
            setDragY(0);
        }
    };

    // PWA Install Logic
    useEffect(() => {
        const handler = (e) => {
            e.preventDefault();
            setDeferredPrompt(e);

            const isDismissed = sessionStorage.getItem('pwa_install_dismissed');
            if (!isDismissed) {
                setTimeout(() => setShowInstallModal(true), 500);
            }
        };

        window.addEventListener('beforeinstallprompt', handler);
        return () => window.removeEventListener('beforeinstallprompt', handler);
    }, []);

    const handleInstallClick = async () => {
        if (!deferredPrompt) return;
        setShowInstallModal(false);
        deferredPrompt.prompt();
        await deferredPrompt.userChoice;
        setDeferredPrompt(null);
    };

    const dismissModal = () => {
        setShowInstallModal(false);
        sessionStorage.setItem('pwa_install_dismissed', 'true');
    };

    return (
        <div className="min-h-screen flex flex-col bg-gray-50">
            {/* ====== MOBILE HEADER ====== */}
            <header className="md:hidden sticky top-0 z-40 bg-white shadow-sm">
                <div className="flex items-center justify-between px-4 py-3">
                    <div className="flex items-center gap-2.5">
                        <img alt="Logo" className="w-8 h-8 rounded-lg" src="/logo pondok.png" />
                        <div>
                            <span className="font-bold text-green-800 text-sm block leading-tight">NURUL HUDA</span>
                            <span className="text-[11px] text-green-700 font-medium">Sistem Pembayaran Pondok</span>
                        </div>
                    </div>
                    <div className="relative" ref={dropdownRef}>
                        <button
                            type="button"
                            onClick={() => {
                                setMoreOpen(false);
                                setProfileOpen(!profileOpen);
                            }}
                            aria-label="Menu profil pengguna"
                            aria-expanded={profileOpen}
                            className="w-11 h-11 rounded-full bg-green-100 flex items-center justify-center text-green-700 hover:bg-green-200 transition-colors border-2 border-green-300 cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-green-500"
                        >
                            <i className="fas fa-user text-sm" aria-hidden="true"></i>
                        </button>

                        {/* Profile Dropdown */}
                        {profileOpen && (
                            <div className="absolute right-0 top-12 w-60 bg-white rounded-xl shadow-xl border border-gray-100 overflow-hidden z-50 animate-fade-in">
                                {/* User info */}
                                <div className="px-4 py-3 bg-gradient-to-r from-green-600 to-green-700">
                                    <div className="flex items-center gap-3">
                                        <div className="w-10 h-10 rounded-full bg-white/20 flex items-center justify-center">
                                            <i className="fas fa-user text-white"></i>
                                        </div>
                                        <div>
                                            <div className="text-white font-semibold text-sm truncate">{user?.name}</div>
                                            <span className="inline-flex items-center gap-1 px-1.5 py-0.5 rounded text-[9px] font-semibold bg-white/20 text-white mt-0.5">
                                                <i className={`fas ${user?.role === 'admin' ? 'fa-shield-alt' : 'fa-user-tie'} text-[8px]`}></i>
                                                {user?.role === 'admin' ? 'Admin' : 'Tata Usaha'}
                                            </span>
                                        </div>
                                    </div>
                                </div>

                                {/* Profil link */}
                                <button onClick={() => { navigate('/profil'); setProfileOpen(false); }}
                                    className="flex items-center gap-3 w-full px-4 py-3 text-sm text-gray-700 hover:bg-gray-50 transition-colors border-b border-gray-100">
                                    <i className="fas fa-user-circle text-green-600 w-5 text-center"></i>
                                    <span>Profil</span>
                                </button>

                                {/* Tahun Ajaran */}
                                <MobileTahunAjaranSelector />

                                {/* Logout */}
                                <button onClick={handleLogout}
                                    className="flex items-center gap-3 w-full px-4 py-3 text-sm text-red-600 hover:bg-red-50 transition-colors">
                                    <i className="fas fa-sign-out-alt w-5 text-center"></i>
                                    <span>Keluar</span>
                                </button>
                            </div>
                        )}
                    </div>
                </div>
            </header>

            {/* ====== DESKTOP SIDEBAR ====== */}
            <Sidebar
                user={user}
                onLogout={handleLogout}
            />

            {/* ====== MAIN CONTENT ====== */}
            <main className="flex-1 md:ml-[220px] overflow-y-auto p-4 pb-24 md:pb-4">
                <div key={location.pathname} className="page-enter flex flex-col flex-1">
                    {taLoading ? (
                        <div className="p-8 text-center text-gray-500 text-sm">
                            <i className="fas fa-spinner fa-spin mr-1" aria-hidden="true"></i>Memuat tahun ajaran...
                        </div>
                    ) : <Outlet />}
                </div>
            </main>

            {/* ====== MOBILE BOTTOM NAVBAR ====== */}
            <nav aria-label="Navigasi mobile" className="md:hidden fixed bottom-0 left-0 right-0 z-40 bg-white border-t border-gray-200 shadow-[0_-2px_10px_rgba(0,0,0,0.06)]">
                <div className="flex items-end justify-around px-1 pt-1 pb-[max(0.5rem,env(safe-area-inset-bottom))]">
                    {baseMobileNavItems.map(item => (
                        <NavLink key={item.to} to={item.to}
                            className={({ isActive }) => `flex flex-col items-center justify-center ${item.center ? '-mt-4' : 'py-1.5 min-h-[44px]'} min-w-[56px] transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-green-500 rounded-lg ${isActive && !item.center ? 'text-green-600' : !item.center ? 'text-gray-500' : ''}`}
                        >
                            {({ isActive }) => item.center ? (
                                /* Center elevated button */
                                <>
                                    <div className={`w-12 h-12 rounded-full flex items-center justify-center shadow-lg transition-all ${isActive ? 'bg-green-600 scale-110' : 'bg-green-500'}`}>
                                        <i className={`${item.icon} text-white text-lg`} aria-hidden="true"></i>
                                    </div>
                                    <span className={`text-[11px] mt-1 font-medium ${isActive ? 'text-green-600' : 'text-gray-500'}`}>{item.label}</span>
                                </>
                            ) : (
                                /* Normal nav items */
                                <>
                                    <i className={`${item.icon} text-[16px] ${isActive ? 'text-green-600' : 'text-gray-500'}`} aria-hidden="true"></i>
                                    <span className={`text-[11px] mt-0.5 font-medium ${isActive ? 'text-green-600' : 'text-gray-500'}`}>{item.label}</span>
                                    {isActive && <div className="w-4 h-0.5 bg-green-600 rounded-full mt-0.5"></div>}
                                </>
                            )}
                        </NavLink>
                    ))}

                    {isAdmin ? (
                        <button
                            ref={moreBtnRef}
                            type="button"
                            onClick={() => {
                                setProfileOpen(false);
                                setMoreOpen(prev => !prev);
                            }}
                            aria-expanded={moreOpen}
                            aria-controls="mobile-more-menu"
                            className={`flex flex-col items-center py-1.5 min-w-[56px] min-h-[44px] justify-center cursor-pointer transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-green-500 rounded-lg ${moreOpen || isMoreActive ? 'text-green-600' : 'text-gray-500'}`}
                        >
                            <i className={`fas fa-th-large text-[16px] ${moreOpen || isMoreActive ? 'text-green-600' : 'text-gray-500'}`} aria-hidden="true"></i>
                            <span className={`text-[11px] mt-0.5 font-medium ${moreOpen || isMoreActive ? 'text-green-600' : 'text-gray-500'}`}>Lainnya</span>
                            {(moreOpen || isMoreActive) && <div className="w-4 h-0.5 bg-green-600 rounded-full mt-0.5"></div>}
                        </button>
                    ) : (
                        <NavLink to="/cetak"
                            className={({ isActive }) => `flex flex-col items-center justify-center py-1.5 min-w-[56px] min-h-[44px] transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-green-500 rounded-lg ${isActive ? 'text-green-600' : 'text-gray-500'}`}
                        >
                            {({ isActive }) => (
                                <>
                                    <i className={`fas fa-print text-[16px] ${isActive ? 'text-green-600' : 'text-gray-500'}`} aria-hidden="true"></i>
                                    <span className={`text-[11px] mt-0.5 font-medium ${isActive ? 'text-green-600' : 'text-gray-500'}`}>Cetak</span>
                                    {isActive && <div className="w-4 h-0.5 bg-green-600 rounded-full mt-0.5"></div>}
                                </>
                            )}
                        </NavLink>
                    )}
                </div>
            </nav>

            {/* ====== MOBILE MORE BOTTOM SHEET (ADMIN) ====== */}
            {isAdmin && moreVisible && (
                <div className="md:hidden fixed inset-0 z-50 flex flex-col justify-end">
                    <div
                        className={`fixed inset-0 bg-black/40 transition-opacity duration-250 motion-reduce:transition-none ${moreAnimating ? 'opacity-100' : 'opacity-0'}`}
                        onClick={() => closeMore(true)}
                        aria-hidden="true"
                    />
                    <div
                        id="mobile-more-menu"
                        role="dialog"
                        aria-modal="true"
                        aria-label="Menu lainnya"
                        style={{
                            transform: moreAnimating ? `translateY(${dragY}px)` : 'translateY(100%)',
                            transition: isDragging ? 'none' : 'transform 260ms cubic-bezier(0.22, 1, 0.36, 1)',
                        }}
                        className="relative z-10 bg-white rounded-t-3xl shadow-[0_-10px_35px_rgba(0,0,0,0.16)] border-t border-gray-100 px-4 pt-1 pb-[max(1.25rem,env(safe-area-inset-bottom))] motion-reduce:transition-none"
                    >
                        <button
                            type="button"
                            onPointerDown={handleDragStart}
                            onPointerMove={handleDragMove}
                            onPointerUp={handleDragEnd}
                            onPointerCancel={handleDragEnd}
                            onClick={() => {
                                if (!dragMoved.current) closeMore(true);
                            }}
                            aria-label="Tarik ke bawah atau tekan untuk menutup menu lainnya"
                            className="w-full py-3 flex items-center justify-center touch-none cursor-grab active:cursor-grabbing focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-green-500 rounded-xl"
                        >
                            <span className="w-12 h-1.5 bg-gray-300 rounded-full block" aria-hidden="true" />
                        </button>
                        <div className="mb-3 px-0.5">
                            <span className="text-sm font-bold text-gray-800">Menu Lainnya</span>
                        </div>
                        <div className="grid grid-cols-2 gap-2.5">
                            {moreItems.map(item => (
                                <NavLink
                                    key={item.to}
                                    to={item.to}
                                    onClick={() => closeMore(false)}
                                    className={({ isActive }) =>
                                        `flex items-center gap-3 px-3.5 py-3 min-h-[52px] rounded-xl border text-left transition-colors cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-green-500 ${
                                            isActive
                                                ? 'bg-green-50 border-green-300 text-green-800 font-semibold'
                                                : 'bg-gray-50 border-gray-200 text-gray-700 hover:bg-gray-100 active:bg-gray-200'
                                        }`
                                    }
                                >
                                    {({ isActive }) => (
                                        <>
                                            <span className={`w-9 h-9 rounded-lg flex items-center justify-center shrink-0 ${isActive ? 'bg-green-600 text-white' : 'bg-white text-green-700 border border-gray-200'}`}>
                                                <i className={`${item.icon} text-sm`} aria-hidden="true"></i>
                                            </span>
                                            <span className="text-xs leading-tight break-words">{item.label}</span>
                                        </>
                                    )}
                                </NavLink>
                            ))}
                        </div>
                    </div>
                </div>
            )}

            {/* PWA Install Modal */}
            {showInstallModal && (
                <div className="fixed inset-x-0 bottom-0 z-[100] px-4 pb-20 md:pb-8 lg:hidden animate-in slide-in-from-bottom duration-500">
                    <div className="bg-white rounded-[32px] shadow-[0_-10px_40px_-15px_rgba(0,0,0,0.2)] border border-gray-100 p-6 flex flex-col gap-6 ring-1 ring-black/5 modal-pop-in">
                        <div className="flex items-start justify-between">
                            <div className="flex gap-4 items-center">
                                <div className="w-14 h-14 bg-green-50 rounded-2xl flex items-center justify-center shrink-0 border border-green-100/50">
                                    <i className="fas fa-mobile-alt text-green-600 text-xl"></i>
                                </div>
                                <div className="flex-1 min-w-0">
                                    <h3 className="text-gray-900 font-bold text-lg leading-tight">Pasang Aplikasi</h3>
                                    <p className="text-gray-500 text-[13px] mt-1 leading-relaxed">
                                        Pasang di layar utama HP Anda untuk akses lebih cepat dan pengalaman yang lebih lancar.
                                    </p>
                                </div>
                            </div>
                            <button
                                onClick={dismissModal}
                                className="w-8 h-8 flex items-center justify-center text-gray-400 hover:text-gray-600 transition-colors shrink-0"
                            >
                                <i className="fas fa-times"></i>
                            </button>
                        </div>

                        <div className="flex gap-3">
                            <button
                                onClick={dismissModal}
                                className="flex-1 py-3.5 px-4 rounded-xl text-[12px] font-bold text-gray-400 border border-gray-200 hover:bg-gray-50 transition-all uppercase tracking-wider"
                            >
                                Nanti Saja
                            </button>
                            <button
                                onClick={handleInstallClick}
                                className="flex-1 py-3.5 px-4 rounded-xl text-[12px] font-bold text-white bg-slate-900 shadow-lg shadow-slate-200 flex items-center justify-center gap-2 hover:bg-slate-800 transition-all uppercase tracking-wider"
                            >
                                <i className="fas fa-download text-[11px]"></i>
                                Install
                            </button>
                        </div>
                    </div>
                </div>
            )}
        </div>
    );
}

export default AppLayout;

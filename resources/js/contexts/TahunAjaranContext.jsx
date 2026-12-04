import React, { createContext, useContext, useState, useEffect } from 'react';
import { API_BASE, authFetch } from '../config/api';

const TahunAjaranContext = createContext();

export function TahunAjaranProvider({ children }) {
    const [tahunAjarans, setTahunAjarans] = useState([]);
    const [activeTahunAjaran, setActiveTahunAjaran] = useState(null);
    const [selectedId, setSelectedId] = useState(null);
    const [loading, setLoading] = useState(true);

    const fetchAll = async () => {
        try {
            const res = await authFetch(`${API_BASE}/tahun-ajaran`);
            const json = await res.json();
            if (json.success) {
                setTahunAjarans(json.data || []);
                const savedId = localStorage.getItem('selected_tahun_ajaran_id');
                let active = null;
                
                if (savedId) {
                    active = (json.data || []).find(t => t.id === parseInt(savedId));
                }
                
                if (!active) {
                    active = (json.data || []).find(t => t.is_active);
                }

                if (active) {
                    setActiveTahunAjaran(active);
                    setSelectedId(active.id);
                    localStorage.setItem('selected_tahun_ajaran_id', active.id);
                }
            }
        } catch (e) { console.error(e); }
        finally { setLoading(false); }
    };

    useEffect(() => { fetchAll(); }, []);

    const selectTahunAjaran = (id) => {
        setSelectedId(id);
        localStorage.setItem('selected_tahun_ajaran_id', id);
        const found = tahunAjarans.find(t => t.id === parseInt(id));
        if (found) setActiveTahunAjaran(found);
        
        // Reload page to apply changes across the app immediately
        window.location.reload();
    };

    return (
        <TahunAjaranContext.Provider value={{
            tahunAjarans, activeTahunAjaran, selectedId,
            selectTahunAjaran, fetchAll, loading,
        }}>
            {children}
        </TahunAjaranContext.Provider>
    );
}

export function useTahunAjaran() {
    return useContext(TahunAjaranContext);
}

export default TahunAjaranContext;

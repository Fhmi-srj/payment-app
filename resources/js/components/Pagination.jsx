import React from 'react';

const ITEMS_PER_PAGE_DEFAULT = 10;

function Pagination({ currentPage, totalPages, onPageChange, totalItems, itemsPerPage, onLimitChange }) {
    if (totalItems === 0) return null;

    const startItem = (currentPage - 1) * itemsPerPage + 1;
    const endItem = Math.min(currentPage * itemsPerPage, totalItems);

    const getPageNumbers = () => {
        const pages = [];
        const maxVisible = 5;
        if (totalPages <= maxVisible) {
            for (let i = 1; i <= totalPages; i++) pages.push(i);
        } else {
            if (currentPage <= 3) {
                for (let i = 1; i <= 4; i++) pages.push(i);
                pages.push('...');
                pages.push(totalPages);
            } else if (currentPage >= totalPages - 2) {
                pages.push(1);
                pages.push('...');
                for (let i = totalPages - 3; i <= totalPages; i++) pages.push(i);
            } else {
                pages.push(1);
                pages.push('...');
                for (let i = currentPage - 1; i <= currentPage + 1; i++) pages.push(i);
                pages.push('...');
                pages.push(totalPages);
            }
        }
        return pages;
    };

    return (
        <div className="flex flex-col md:flex-row items-center justify-between gap-3 px-4 py-3 border-t border-gray-200 bg-gray-50/50">
            <div className="flex flex-wrap items-center justify-center gap-2 sm:gap-3 text-xs text-gray-600">
                <span>Menampilkan <strong className="text-gray-800">{startItem}-{endItem}</strong> dari <strong className="text-green-700">{totalItems}</strong> data</span>
                <span className="hidden sm:inline text-gray-300" aria-hidden="true">|</span>
                <label className="flex items-center gap-1.5">
                    <span>Tampilkan:</span>
                    <select
                        value={itemsPerPage}
                        onChange={(e) => onLimitChange(Number(e.target.value))}
                        className="border border-gray-300 rounded-md px-2 py-1 min-h-[36px] md:min-h-0 text-xs text-gray-700 bg-white focus:outline-none focus-visible:ring-2 focus-visible:ring-green-500"
                    >
                        {[10, 20, 50, 100].map(n => (
                            <option key={n} value={n}>{n} Baris</option>
                        ))}
                    </select>
                </label>
            </div>
            <div className="flex flex-wrap items-center justify-center gap-1.5">
                <button
                    type="button"
                    aria-label="Halaman sebelumnya"
                    onClick={() => onPageChange(Math.max(1, currentPage - 1))}
                    disabled={currentPage === 1}
                    className={`min-w-[44px] h-11 md:min-w-[34px] md:h-8 flex items-center justify-center rounded-lg text-xs transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-green-500 ${currentPage === 1 ? 'bg-gray-100 text-gray-400 cursor-not-allowed' : 'bg-white border border-gray-300 text-gray-700 hover:bg-green-600 hover:text-white hover:border-green-600'}`}
                >
                    <i className="fas fa-chevron-left text-[10px]" aria-hidden="true"></i>
                </button>
                {getPageNumbers().map((page, idx) => (
                    <button
                        key={idx}
                        type="button"
                        onClick={() => typeof page === 'number' && onPageChange(page)}
                        disabled={page === '...'}
                        aria-current={page === currentPage ? 'page' : undefined}
                        className={`min-w-[40px] h-11 md:min-w-[32px] md:h-8 px-2 flex items-center justify-center rounded-lg text-xs font-semibold transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-green-500 ${page === currentPage
                            ? 'bg-green-600 text-white shadow-sm'
                            : page === '...'
                                ? 'text-gray-500 cursor-default min-w-[24px]'
                                : 'bg-white border border-gray-300 text-gray-700 hover:bg-green-50'
                            }`}
                    >
                        {page}
                    </button>
                ))}
                <button
                    type="button"
                    aria-label="Halaman berikutnya"
                    onClick={() => onPageChange(Math.min(totalPages, currentPage + 1))}
                    disabled={currentPage === totalPages || totalPages === 0}
                    className={`min-w-[44px] h-11 md:min-w-[34px] md:h-8 flex items-center justify-center rounded-lg text-xs transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-green-500 ${currentPage === totalPages || totalPages === 0 ? 'bg-gray-100 text-gray-400 cursor-not-allowed' : 'bg-white border border-gray-300 text-gray-700 hover:bg-green-600 hover:text-white hover:border-green-600'}`}
                >
                    <i className="fas fa-chevron-right text-[10px]" aria-hidden="true"></i>
                </button>
            </div>
        </div>
    );
}

export { ITEMS_PER_PAGE_DEFAULT };
export default Pagination;

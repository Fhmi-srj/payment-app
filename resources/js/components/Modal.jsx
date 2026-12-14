import React, { useState, useEffect, useCallback } from 'react';
import ReactDOM from 'react-dom';

/**
 * Shared Modal component rendered via React Portal (outside component tree).
 * Features smooth pop-in and pop-out animations.
 *
 * @param {boolean} isOpen - Whether the modal is visible
 * @param {function} onClose - Called when backdrop is clicked or close is triggered
 * @param {string} [maxWidth='max-w-lg'] - Tailwind max-width class
 * @param {React.ReactNode} children - Modal content
 */
function Modal({ isOpen, onClose, children, maxWidth = 'max-w-lg', centered = false, dialogClassName = '' }) {
    const [visible, setVisible] = useState(false);
    const [animating, setAnimating] = useState(false);

    useEffect(() => {
        if (isOpen) {
            setVisible(true);
            requestAnimationFrame(() => setAnimating(true));
        } else if (visible) {
            // Trigger close animation
            setAnimating(false);
            const timer = setTimeout(() => setVisible(false), 250);
            return () => clearTimeout(timer);
        }
    }, [isOpen]);

    const handleClose = useCallback(() => {
        setAnimating(false);
        setTimeout(() => {
            onClose();
        }, 250);
    }, [onClose]);

    useEffect(() => {
        if (!isOpen) return;
        const onKeyDown = (e) => {
            if (e.key === 'Escape') handleClose();
        };
        document.addEventListener('keydown', onKeyDown);
        return () => document.removeEventListener('keydown', onKeyDown);
    }, [isOpen, handleClose]);

    if (!visible) return null;

    return ReactDOM.createPortal(
        <div
            className={`modal-portal-overlay fixed inset-0 z-[100] flex ${centered ? 'items-center p-4' : 'items-end sm:items-center p-0 sm:p-4'} justify-center transition-all duration-250 ${animating ? 'bg-black/50 opacity-100' : 'bg-black/0 opacity-0'}`}
            style={{ transitionDuration: '250ms' }}
            onClick={handleClose}
        >
            <div
                role="dialog"
                aria-modal="true"
                className={`bg-white ${centered ? 'rounded-xl' : 'rounded-t-2xl sm:rounded-xl pb-[max(0.5rem,env(safe-area-inset-bottom))] sm:pb-0'} ${maxWidth} w-full ${dialogClassName || 'max-h-[90dvh] overflow-y-auto'} shadow-2xl transition-all ${animating ? 'modal-pop-in' : 'modal-pop-out'}`}
                onClick={e => e.stopPropagation()}
            >
                {children}
            </div>
        </div>,
        document.body
    );
}

export default Modal;

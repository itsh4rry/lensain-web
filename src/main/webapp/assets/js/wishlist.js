(function () {
    const STORAGE_KEY = 'lensainWishlistSkus';

    function loadSkus() {
        try {
            const raw = localStorage.getItem(STORAGE_KEY);
            const parsed = raw ? JSON.parse(raw) : [];
            if (!Array.isArray(parsed)) return [];
            return Array.from(new Set(parsed.filter(x => typeof x === 'string' && x.trim()).map(x => x.trim().toUpperCase())));
        } catch (e) {
            return [];
        }
    }

    function saveSkus(list) {
        try {
            localStorage.setItem(STORAGE_KEY, JSON.stringify(list));
        } catch (e) {}
    }

    function hasSku(sku) {
        if (!sku) return false;
        return loadSkus().includes(sku.trim().toUpperCase());
    }

    function toggleSku(sku) {
        if (!sku) return false;
        const normalized = sku.trim().toUpperCase();
        const list = loadSkus();
        const idx = list.indexOf(normalized);
        let saved;
        if (idx >= 0) {
            list.splice(idx, 1);
            saved = false;
        } else {
            list.push(normalized);
            saved = true;
        }
        saveSkus(list);
        syncUI();
        window.dispatchEvent(new CustomEvent('lensain:wishlist-changed', { detail: { skus: list, sku: normalized, saved } }));
        return saved;
    }

    function syncUI() {
        const list = loadSkus();
        document.querySelectorAll('[data-wishlist-count]').forEach(el => {
            el.textContent = String(list.length);
            el.style.display = list.length > 0 ? 'grid' : 'none';
        });
        document.querySelectorAll('[data-wishlist-btn]').forEach(btn => {
            const sku = (btn.getAttribute('data-wishlist-sku') || '').trim().toUpperCase();
            const active = sku && list.includes(sku);
            btn.classList.toggle('is-saved', active);
            btn.setAttribute('aria-pressed', active ? 'true' : 'false');
            const label = btn.querySelector('[data-wishlist-label]');
            if (label) {
                label.textContent = active ? 'Tersimpan di Favorit' : 'Simpan ke Favorit';
            }
        });
    }

    document.addEventListener('click', function (e) {
        const btn = e.target.closest('[data-wishlist-btn]');
        if (!btn) return;
        e.preventDefault();
        e.stopPropagation();
        const sku = btn.getAttribute('data-wishlist-sku');
        if (sku) toggleSku(sku);
    });

    window.LensaWishlist = {
        getAll: loadSkus,
        has: hasSku,
        toggle: toggleSku,
        sync: syncUI
    };

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', syncUI);
    } else {
        syncUI();
    }
})();

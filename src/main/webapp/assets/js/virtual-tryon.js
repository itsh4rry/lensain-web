(function () {
    const modal = document.getElementById('vtoModal');
    if (!modal) return;

    const backdrop = document.getElementById('vtoBackdrop');
    const closeBtn = document.getElementById('vtoCloseBtn');
    const canvas = document.getElementById('vtoCanvas');
    const ctx = canvas.getContext('2d');
    const video = document.getElementById('vtoVideo');
    const photoInput = document.getElementById('vtoPhotoInput');
    const uploadTriggerBtn = document.getElementById('vtoUploadTriggerBtn');
    const statusPill = document.getElementById('vtoStatusPill');
    const facePresetsWrap = document.getElementById('vtoFacePresets');
    const frameListEl = document.getElementById('vtoFrameList');
    const searchInput = document.getElementById('vtoSearchInput');

    const refImgEl = document.getElementById('vtoRefImg');
    const refLabelEl = document.getElementById('vtoRefLabel');
    const hudSku = document.getElementById('vtoHudSku');
    const hudName = document.getElementById('vtoHudName');
    const hudSpec = document.getElementById('vtoHudSpec');
    const selectedPriceEl = document.getElementById('vtoSelectedPrice');
    const detailLinkEl = document.getElementById('vtoDetailLink');
    const fitStatusEl = document.getElementById('vtoFitStatus');
    const fitDescEl = document.getElementById('vtoFitDesc');

    const scaleSlider = document.getElementById('vtoScale');
    const offsetYSlider = document.getElementById('vtoOffsetY');
    const rotateSlider = document.getElementById('vtoRotate');
    const tintSlider = document.getElementById('vtoTint');
    const scaleVal = document.getElementById('vtoScaleVal');
    const offsetYVal = document.getElementById('vtoOffsetYVal');
    const rotateVal = document.getElementById('vtoRotateVal');
    const tintVal = document.getElementById('vtoTintVal');
    const resetPosBtn = document.getElementById('vtoResetPosBtn');
    const snapBtn = document.getElementById('vtoSnapBtn');

    const scriptEl = document.querySelector('script[src*="virtual-tryon.js"]');
    const contextPath = scriptEl ? scriptEl.getAttribute('src').split('/assets/')[0] : '';

    // Procedural textures (Tortoise, Honey Amber, Carbon Fiber)
    function createTortoisePattern(c1, c2, c3) {
        const pCanvas = document.createElement('canvas');
        pCanvas.width = 64;
        pCanvas.height = 64;
        const pCtx = pCanvas.getContext('2d');
        pCtx.fillStyle = c1;
        pCtx.fillRect(0, 0, 64, 64);
        const blobs = [
            [12, 14, 16, 10, 0.4, c2], [44, 18, 18, 12, -0.3, c3],
            [26, 42, 20, 11, 0.2, c2], [52, 48, 15, 9, 0.6, c3],
            [10, 52, 14, 10, -0.5, c3], [32, 20, 12, 8, 0.1, c2]
        ];
        blobs.forEach(([x, y, rx, ry, rot, col]) => {
            pCtx.save();
            pCtx.translate(x, y);
            pCtx.rotate(rot);
            const g = pCtx.createRadialGradient(0, 0, 1, 0, 0, rx);
            g.addColorStop(0, col);
            g.addColorStop(1, 'rgba(0,0,0,0)');
            pCtx.fillStyle = g;
            pCtx.beginPath();
            pCtx.ellipse(0, 0, rx, ry, 0, 0, Math.PI * 2);
            pCtx.fill();
            pCtx.restore();
        });
        return ctx.createPattern(pCanvas, 'repeat');
    }

    function createCarbonPattern() {
        const pCanvas = document.createElement('canvas');
        pCanvas.width = 12;
        pCanvas.height = 12;
        const pCtx = pCanvas.getContext('2d');
        pCtx.fillStyle = '#15181b';
        pCtx.fillRect(0, 0, 12, 12);
        pCtx.fillStyle = '#282d33';
        pCtx.fillRect(0, 0, 6, 6);
        pCtx.fillRect(6, 6, 6, 6);
        pCtx.strokeStyle = 'rgba(255,255,255,0.07)';
        pCtx.lineWidth = 1;
        pCtx.beginPath();
        pCtx.moveTo(0, 6); pCtx.lineTo(6, 0);
        pCtx.moveTo(6, 12); pCtx.lineTo(12, 6);
        pCtx.stroke();
        return ctx.createPattern(pCanvas, 'repeat');
    }

    const darkTortoisePattern = createTortoisePattern('#261409', '#8c4914', '#d4872c');
    const honeyTortoisePattern = createTortoisePattern('#5c2f0c', '#b8681e', '#f0a848');
    const carbonWeavePattern = createCarbonPattern();

    // 16 Koleksi Produk Lensa.in dengan parameter visual 1:1 sesuai foto produk asli
    const DEFAULT_FRAMES = [
        {
            id: 1, sku: 'LEN-UNI-001', title: 'Astra Classic Black', shape: 'Rectangle', color: 'Black', material: 'Acetate', lens: 'Single Vision / Clear', priceLabel: 'Rp 450.000',
            img: contextPath + '/uploads/products/astra-classic-black.png',
            styleType: 'acetate-gloss', primaryHex: '#101210', highlightHex: 'rgba(255,255,255,0.34)', pinHex: '#d8dee4',
            rimWidth: 9.2, lensW: 108, lensH: 78, bridgeHalf: 18, defaultTint: 6, lensHue: 'clear', doubleBridge: false, keyhole: true, nosePads: false, rivetType: 'double-dot'
        },
        {
            id: 2, sku: 'LEN-WOM-002', title: 'Luna Soft Gold', shape: 'Round', color: 'Soft Gold', material: 'Metal', lens: 'Anti-Reflective', priceLabel: 'Rp 520.000',
            img: contextPath + '/uploads/products/luna-soft-gold.png',
            styleType: 'metal-gold', primaryHex: '#dfb77c', highlightHex: '#fff2d6', pinHex: '#e6c387',
            rimWidth: 3.4, lensW: 96, lensH: 92, bridgeHalf: 19, defaultTint: 5, lensHue: 'clear', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'sleek-lug'
        },
        {
            id: 3, sku: 'LEN-SUN-003', title: 'Solstice Olive', shape: 'Aviator', color: 'Olive', material: 'Acetate & Metal', lens: 'UV400 Polarized', priceLabel: 'Rp 580.000',
            img: contextPath + '/uploads/products/solstice-olive.png',
            styleType: 'acetate-translucent-olive', primaryHex: 'rgba(84, 98, 44, 0.86)', highlightHex: 'rgba(215, 230, 140, 0.42)', pinHex: '#d8b467',
            rimWidth: 6.2, lensW: 108, lensH: 90, bridgeHalf: 18, defaultTint: 32, lensHue: 'olive', doubleBridge: true, keyhole: false, nosePads: true, rivetType: 'double-dot'
        },
        {
            id: 4, sku: 'LEN-WOM-004', title: 'Velvet Noir Cat-Eye', shape: 'Cat-Eye', color: 'Black Gold', material: 'Premium Acetate', lens: 'Blue Light / Clear', priceLabel: 'Rp 495.000',
            img: contextPath + '/uploads/products/velvet-noir-cateye.png',
            styleType: 'acetate-gloss', primaryHex: '#111214', highlightHex: 'rgba(255,255,255,0.36)', pinHex: '#e5c168',
            rimWidth: 8.6, lensW: 108, lensH: 76, bridgeHalf: 18, defaultTint: 10, lensHue: 'bluelight', doubleBridge: false, keyhole: false, nosePads: false, rivetType: 'gold-bar'
        },
        {
            id: 5, sku: 'LEN-MEN-005', title: 'Orion Titanium Slate', shape: 'Square', color: 'Gunmetal', material: 'Titanium', lens: 'Blue Light Shield', priceLabel: 'Rp 640.000',
            img: contextPath + '/uploads/products/orion-titanium-slate.png',
            styleType: 'metal-gunmetal', primaryHex: '#525860', highlightHex: '#b4bcc4', pinHex: '#9aa2ab',
            rimWidth: 3.8, lensW: 110, lensH: 76, bridgeHalf: 19, defaultTint: 12, lensHue: 'bluelight', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'sleek-lug'
        },
        {
            id: 6, sku: 'LEN-BLU-006', title: 'Aether Cyber Clear', shape: 'Geometric', color: 'Crystal Clear', material: 'Crystal Acetate', lens: 'Blue Light Filter', priceLabel: 'Rp 475.000',
            img: contextPath + '/uploads/products/aether-cyber-clear.png',
            styleType: 'acetate-crystal', primaryHex: 'rgba(232, 242, 248, 0.52)', highlightHex: 'rgba(255, 255, 255, 0.85)', pinHex: '#cfd8e0',
            rimWidth: 7.8, lensW: 104, lensH: 82, bridgeHalf: 18, defaultTint: 16, lensHue: 'bluelight', doubleBridge: false, keyhole: true, nosePads: true, rivetType: 'double-dot'
        },
        {
            id: 7, sku: 'LEN-UNI-007', title: 'Havana Heritage Brow', shape: 'Browline', color: 'Tortoise', material: 'Acetate & Stainless', lens: 'Single Vision / Minus', priceLabel: 'Rp 535.000',
            img: contextPath + '/uploads/products/havana-heritage-brow.png',
            styleType: 'browline-tortoise', primaryHex: '#4e2c14', highlightHex: '#d4dce4', pinHex: '#dde3e8',
            rimWidth: 7.6, lensW: 106, lensH: 78, bridgeHalf: 19, defaultTint: 7, lensHue: 'clear', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'silver-wing'
        },
        {
            id: 8, sku: 'LEN-SUN-008', title: 'Eclipse Matte Onyx', shape: 'Wayfarer', color: 'Matte Black', material: 'Matte Acetate', lens: 'Polarized Smoke', priceLabel: 'Rp 560.000',
            img: contextPath + '/uploads/products/eclipse-matte-onyx.png',
            styleType: 'acetate-matte', primaryHex: '#181a18', highlightHex: 'rgba(255,255,255,0.16)', pinHex: '#c2c8ce',
            rimWidth: 9.8, lensW: 110, lensH: 80, bridgeHalf: 18, defaultTint: 74, lensHue: 'smoke', doubleBridge: false, keyhole: false, nosePads: false, rivetType: 'silver-wing'
        },
        {
            id: 9, sku: 'LEN-WOM-009', title: 'Celeste Rose Quartz', shape: 'Oval', color: 'Rose Gold', material: 'Stainless Metal', lens: 'Photochromic / Clear', priceLabel: 'Rp 510.000',
            img: contextPath + '/uploads/products/celeste-rose-quartz.png',
            styleType: 'metal-rosegold', primaryHex: '#d89684', highlightHex: '#ffe2d8', pinHex: '#eab2a2',
            rimWidth: 3.3, lensW: 102, lensH: 74, bridgeHalf: 19, defaultTint: 14, lensHue: 'rose', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'sleek-lug'
        },
        {
            id: 10, sku: 'LEN-MEN-010', title: 'Vortex Carbon Navigator', shape: 'Navigator', color: 'Carbon Black', material: 'Carbon & Titanium', lens: 'Blue Light Pro', priceLabel: 'Rp 685.000',
            img: contextPath + '/uploads/products/vortex-carbon-navigator.png',
            styleType: 'carbon-titanium', primaryHex: '#1e2226', highlightHex: '#8a929a', pinHex: '#c6ff00',
            rimWidth: 5.4, lensW: 110, lensH: 86, bridgeHalf: 18, defaultTint: 15, lensHue: 'bluelight', doubleBridge: true, keyhole: false, nosePads: true, rivetType: 'neon-bar'
        },
        {
            id: 11, sku: 'LEN-BLU-011', title: 'Cyberia Neon Hexa', shape: 'Hexagonal', color: 'Matte Obsidian', material: 'Titanium Alloy', lens: 'Blue Light Gaming Shield', priceLabel: 'Rp 620.000',
            img: contextPath + '/uploads/products/cyberia-neon-hexa.png',
            styleType: 'metal-obsidian', primaryHex: '#181c20', highlightHex: '#6c747c', pinHex: '#c6ff00',
            rimWidth: 4.0, lensW: 104, lensH: 80, bridgeHalf: 19, defaultTint: 18, lensHue: 'bluelight', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'neon-bar'
        },
        {
            id: 12, sku: 'LEN-SUN-012', title: 'Zenith Emerald Aviator', shape: 'Aviator', color: 'Gold Emerald', material: 'Gold Plated Metal', lens: 'UV400 Polarized Green', priceLabel: 'Rp 660.000',
            img: contextPath + '/uploads/products/zenith-emerald-aviator.png',
            styleType: 'metal-gold', primaryHex: '#d6ac4c', highlightHex: '#fff3c4', pinHex: '#f0ce78',
            rimWidth: 3.6, lensW: 110, lensH: 92, bridgeHalf: 18, defaultTint: 68, lensHue: 'emerald', doubleBridge: true, keyhole: false, nosePads: true, rivetType: 'sleek-lug'
        },
        {
            id: 13, sku: 'LEN-UNI-013', title: 'Kyoto Rimless Pure', shape: 'Rimless', color: 'Brushed Silver', material: 'Pure Titanium', lens: 'Anti-Reflective Ultra Thin', priceLabel: 'Rp 710.000',
            img: contextPath + '/uploads/products/kyoto-rimless-pure.png',
            styleType: 'rimless-silver', primaryHex: '#d0d7de', highlightHex: '#ffffff', pinHex: '#e2e8f0',
            rimWidth: 1.5, lensW: 106, lensH: 72, bridgeHalf: 19, defaultTint: 5, lensHue: 'clear', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'rimless-mount'
        },
        {
            id: 15, sku: 'LEN-SUN-015', title: 'Apex Stealth Visor', shape: 'Shield', color: 'Matte Gunmetal', material: 'TR90 & Titanium', lens: 'UV400 Mirror Smoke', priceLabel: 'Rp 695.000',
            img: contextPath + '/uploads/products/apex-stealth-visor.png',
            styleType: 'shield-visor', primaryHex: '#282d33', highlightHex: '#8c96a0', pinHex: '#c6ff00',
            rimWidth: 6.5, lensW: 112, lensH: 86, bridgeHalf: 16, defaultTint: 76, lensHue: 'smoke-mirror', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'neon-bar'
        },
        {
            id: 16, sku: 'LEN-UNI-016', title: 'Nordic Amber Round', shape: 'Round', color: 'Honey Tortoise', material: 'Bio-Acetate', lens: 'Single Vision / Minus', priceLabel: 'Rp 465.000',
            img: contextPath + '/uploads/products/nordic-amber-round.png',
            styleType: 'acetate-honey-tortoise', primaryHex: '#8c4c18', highlightHex: 'rgba(255, 225, 170, 0.45)', pinHex: '#d8dee4',
            rimWidth: 7.4, lensW: 96, lensH: 90, bridgeHalf: 19, defaultTint: 8, lensHue: 'amber', doubleBridge: false, keyhole: true, nosePads: false, rivetType: 'double-dot'
        },
        {
            id: 17, sku: 'LEN-MEN-017', title: 'Sovereign Half-Rim Noir', shape: 'Half-Rim', color: 'Black Chrome', material: 'Stainless & Acetate', lens: 'Blue Light / Clear', priceLabel: 'Rp 525.000',
            img: contextPath + '/uploads/products/sovereign-halfrim-noir.png',
            styleType: 'halfrim-noir', primaryHex: '#151719', highlightHex: '#d4dce4', pinHex: '#d0d7de',
            rimWidth: 6.8, lensW: 108, lensH: 74, bridgeHalf: 19, defaultTint: 11, lensHue: 'bluelight', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'silver-wing'
        },
        {
            id: 101, sku: 'LEN-LUX-101', title: 'Monarch 24K Navigator', shape: 'Navigator', color: 'Brushed 24K Gold', material: '24K Gold & Beta-Titanium', lens: 'Zeiss PhotoFusion X Blue', priceLabel: 'Rp 1.850.000',
            img: contextPath + '/uploads/products/monarch-24k-navigator.png',
            styleType: 'metal-gold', primaryHex: '#dfb14b', highlightHex: '#fff5ce', pinHex: '#f4d378',
            rimWidth: 4.4, lensW: 110, lensH: 86, bridgeHalf: 18, defaultTint: 16, lensHue: 'bluelight', doubleBridge: true, keyhole: false, nosePads: true, rivetType: 'gold-bar'
        },
        {
            id: 102, sku: 'LEN-LUX-102', title: 'Valiant Forged Carbon', shape: 'Square', color: 'Matte Carbon Black', material: 'Forged Carbon & Titanium', lens: 'Ultra-HD Blue Light Pro', priceLabel: 'Rp 1.680.000',
            img: contextPath + '/uploads/products/valiant-forged-carbon.png',
            styleType: 'carbon-titanium', primaryHex: '#1b1f23', highlightHex: '#8d969f', pinHex: '#d8dee4',
            rimWidth: 7.4, lensW: 110, lensH: 78, bridgeHalf: 18, defaultTint: 14, lensHue: 'bluelight', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'silver-wing'
        },
        {
            id: 103, sku: 'LEN-LUX-103', title: 'Regent Platinum Brow', shape: 'Browline', color: 'Black Platinum', material: 'Japanese Acetate & Platinum', lens: 'Sapphire Anti-Reflective', priceLabel: 'Rp 1.450.000',
            img: contextPath + '/uploads/products/regent-platinum-brow.png',
            styleType: 'halfrim-noir', primaryHex: '#121417', highlightHex: '#e6ecf2', pinHex: '#eef3f8',
            rimWidth: 7.4, lensW: 106, lensH: 78, bridgeHalf: 19, defaultTint: 8, lensHue: 'clear', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'silver-wing'
        },
        {
            id: 104, sku: 'LEN-LUX-104', title: 'Imperial Horn Rectangle', shape: 'Rectangle', color: 'Dark Espresso Tortoise', material: 'Buffalo Horn & Titanium', lens: 'High-Index 1.74 Clear', priceLabel: 'Rp 1.950.000',
            img: contextPath + '/uploads/products/imperial-horn-rectangle.png',
            styleType: 'browline-tortoise', primaryHex: '#3c2110', highlightHex: '#e0b878', pinHex: '#e6c387',
            rimWidth: 8.6, lensW: 108, lensH: 76, bridgeHalf: 18, defaultTint: 6, lensHue: 'amber', doubleBridge: false, keyhole: true, nosePads: false, rivetType: 'gold-bar'
        },
        {
            id: 105, sku: 'LEN-LUX-105', title: 'Aurelia Diamond Cat-Eye', shape: 'Cat-Eye', color: 'Obsidian Gold', material: 'Mazzucchelli Acetate & 18K Gold', lens: 'Crystal Anti-Glare Blue', priceLabel: 'Rp 1.590.000',
            img: contextPath + '/uploads/products/aurelia-diamond-cateye.png',
            styleType: 'acetate-gloss', primaryHex: '#0f1013', highlightHex: 'rgba(255,255,255,0.4)', pinHex: '#ecc86b',
            rimWidth: 8.4, lensW: 108, lensH: 78, bridgeHalf: 18, defaultTint: 12, lensHue: 'bluelight', doubleBridge: false, keyhole: false, nosePads: false, rivetType: 'gold-bar'
        },
        {
            id: 106, sku: 'LEN-LUX-106', title: 'Seraphina Rose Butterfly', shape: 'Butterfly', color: 'Champagne Rose Gold', material: '18K Rose Gold Titanium', lens: 'Gradient Rose UV400', priceLabel: 'Rp 1.750.000',
            img: contextPath + '/uploads/products/seraphina-rose-butterfly.png',
            styleType: 'metal-rosegold', primaryHex: '#dfa08c', highlightHex: '#ffebe2', pinHex: '#f2bfa8',
            rimWidth: 3.6, lensW: 112, lensH: 88, bridgeHalf: 18, defaultTint: 38, lensHue: 'rose', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'sleek-lug'
        },
        {
            id: 107, sku: 'LEN-LUX-107', title: 'Lumiere Pearl Oval', shape: 'Oval', color: 'Ivory Pearl Gold', material: 'Japanese Titanium & Mother-of-Pearl', lens: 'Photochromic Soft Rose', priceLabel: 'Rp 1.490.000',
            img: contextPath + '/uploads/products/lumiere-pearl-oval.png',
            styleType: 'metal-gold', primaryHex: '#e6caa0', highlightHex: '#fff9eb', pinHex: '#f5e6c8',
            rimWidth: 3.2, lensW: 102, lensH: 76, bridgeHalf: 19, defaultTint: 16, lensHue: 'rose', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'sleek-lug'
        },
        {
            id: 108, sku: 'LEN-LUX-108', title: 'Empress Emerald Hexa', shape: 'Hexagonal', color: 'Emerald Gold', material: '18K Gold & Japanese Acetate', lens: 'Blue Light Diamond Coat', priceLabel: 'Rp 1.380.000',
            img: contextPath + '/uploads/products/empress-emerald-hexa.png',
            styleType: 'metal-gold', primaryHex: '#255a44', highlightHex: '#f0cf7b', pinHex: '#e6c36e',
            rimWidth: 5.0, lensW: 104, lensH: 82, bridgeHalf: 19, defaultTint: 15, lensHue: 'bluelight', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'gold-bar'
        },
        {
            id: 109, sku: 'LEN-LUX-109', title: 'Kyoto Gold Rimless', shape: 'Rimless', color: 'Champagne Gold', material: 'Solid Beta-Titanium & 18K Gold', lens: '1.74 Ultra-Thin Anti-Reflective', priceLabel: 'Rp 1.920.000',
            img: contextPath + '/uploads/products/kyoto-gold-rimless.png',
            styleType: 'rimless-silver', primaryHex: '#e2c179', highlightHex: '#fff6d8', pinHex: '#ecd08c',
            rimWidth: 1.6, lensW: 106, lensH: 74, bridgeHalf: 19, defaultTint: 6, lensHue: 'clear', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'rimless-mount'
        },
        {
            id: 110, sku: 'LEN-LUX-110', title: 'Artisan Crown Panto', shape: 'Round', color: 'Smoked Amber Tortoise', material: 'Takiron Japanese Acetate', lens: 'Single Vision Aspheric Clear', priceLabel: 'Rp 1.290.000',
            img: contextPath + '/uploads/products/artisan-crown-panto.png',
            styleType: 'acetate-honey-tortoise', primaryHex: '#6c3a14', highlightHex: 'rgba(255, 220, 155, 0.45)', pinHex: '#e5c168',
            rimWidth: 7.8, lensW: 98, lensH: 90, bridgeHalf: 19, defaultTint: 8, lensHue: 'amber', doubleBridge: false, keyhole: true, nosePads: false, rivetType: 'double-dot'
        },
        {
            id: 111, sku: 'LEN-LUX-111', title: 'Obsidian Architect Geo', shape: 'Geometric', color: 'Brushed Gunmetal', material: 'CNC Milled Titanium', lens: 'Blue Light & Anti-Glare Pro', priceLabel: 'Rp 1.550.000',
            img: contextPath + '/uploads/products/obsidian-architect-geo.png',
            styleType: 'metal-gunmetal', primaryHex: '#464d55', highlightHex: '#c2cbd4', pinHex: '#9aa4ae',
            rimWidth: 4.4, lensW: 106, lensH: 82, bridgeHalf: 19, defaultTint: 15, lensHue: 'bluelight', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'sleek-lug'
        },
        {
            id: 112, sku: 'LEN-LUX-112', title: 'Solaris Titanium Aviator', shape: 'Aviator', color: 'Matte Black Gold', material: 'Aerospace Titanium & 24K Trim', lens: 'Polarized Mineral Glass UV400', priceLabel: 'Rp 1.890.000',
            img: contextPath + '/uploads/products/solaris-titanium-aviator.png',
            styleType: 'metal-obsidian', primaryHex: '#1a1d20', highlightHex: '#e6c36e', pinHex: '#e6c36e',
            rimWidth: 4.2, lensW: 112, lensH: 92, bridgeHalf: 18, defaultTint: 74, lensHue: 'smoke', doubleBridge: true, keyhole: false, nosePads: true, rivetType: 'gold-bar'
        },
        {
            id: 113, sku: 'LEN-LUX-113', title: 'Monaco Chrome Wayfarer', shape: 'Wayfarer', color: 'Jet Black Silver', material: 'Italian Acetate & Palladium', lens: 'Polarized Mirror Silver UV400', priceLabel: 'Rp 1.350.000',
            img: contextPath + '/uploads/products/monaco-chrome-wayfarer.png',
            styleType: 'acetate-gloss', primaryHex: '#101214', highlightHex: 'rgba(255,255,255,0.42)', pinHex: '#dfe6ed',
            rimWidth: 9.4, lensW: 110, lensH: 82, bridgeHalf: 18, defaultTint: 76, lensHue: 'smoke-mirror', doubleBridge: false, keyhole: false, nosePads: false, rivetType: 'silver-wing'
        },
        {
            id: 114, sku: 'LEN-LUX-114', title: 'Phantom Stealth Shield', shape: 'Shield', color: 'Obsidian Chrome', material: 'Monoblock Titanium & Carbon', lens: 'Photochromic Polarized Smoke', priceLabel: 'Rp 1.980.000',
            img: contextPath + '/uploads/products/phantom-stealth-shield.png',
            styleType: 'shield-visor', primaryHex: '#1d2228', highlightHex: '#c8d2dc', pinHex: '#e0e8f0',
            rimWidth: 6.4, lensW: 114, lensH: 88, bridgeHalf: 16, defaultTint: 78, lensHue: 'smoke-mirror', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'silver-wing'
        },
        {
            id: 115, sku: 'LEN-LUX-115', title: 'Aether Crystal Titanium', shape: 'Half-Rim', color: 'Crystal Clear Silver', material: 'Crystal Acetate & Pure Titanium', lens: 'Digital Blue Light 420nm Pro', priceLabel: 'Rp 1.150.000',
            img: contextPath + '/uploads/products/aether-crystal-titanium.png',
            styleType: 'acetate-crystal', primaryHex: 'rgba(232, 242, 248, 0.56)', highlightHex: '#ffffff', pinHex: '#dce4ec',
            rimWidth: 6.4, lensW: 108, lensH: 76, bridgeHalf: 19, defaultTint: 16, lensHue: 'bluelight', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'sleek-lug'
        },
        {
            id: 201, sku: 'LEN-LTD-201', title: 'Sovereign Damascus Navigator', shape: 'Navigator', color: 'Damascus Gold', material: 'Damascus Titanium & 24K Gold', lens: 'Zeiss DriveSafe PhotoFusion', priceLabel: 'Rp 3.450.000',
            img: contextPath + '/uploads/products/sovereign-damascus-navigator.png',
            styleType: 'metal-gold', primaryHex: '#c89b3c', highlightHex: '#fff3c4', pinHex: '#f4d378',
            rimWidth: 4.8, lensW: 112, lensH: 88, bridgeHalf: 18, defaultTint: 18, lensHue: 'amber', doubleBridge: true, keyhole: false, nosePads: true, rivetType: 'gold-bar'
        },
        {
            id: 202, sku: 'LEN-LTD-202', title: 'Kronos Meteorite Square', shape: 'Square', color: 'Obsidian Meteorite', material: 'Meteorite Titanium & Carbon', lens: 'Sapphire Blue Light 420nm', priceLabel: 'Rp 3.150.000',
            img: contextPath + '/uploads/products/kronos-meteorite-square.png',
            styleType: 'carbon-titanium', primaryHex: '#171a1f', highlightHex: '#aeb8c2', pinHex: '#f4d378',
            rimWidth: 7.6, lensW: 112, lensH: 78, bridgeHalf: 18, defaultTint: 16, lensHue: 'bluelight', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'gold-bar'
        },
        {
            id: 203, sku: 'LEN-LTD-203', title: 'Shogun Hinoki Browline', shape: 'Browline', color: 'Walnut Gold', material: 'Japanese Hinoki Wood & Gold', lens: 'High-Index 1.76 Anti-Reflective', priceLabel: 'Rp 2.890.000',
            img: contextPath + '/uploads/products/shogun-hinoki-browline.png',
            styleType: 'browline-tortoise', primaryHex: '#5a3316', highlightHex: '#f0cf7b', pinHex: '#e6c36e',
            rimWidth: 7.6, lensW: 108, lensH: 78, bridgeHalf: 19, defaultTint: 8, lensHue: 'amber', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'gold-bar'
        },
        {
            id: 204, sku: 'LEN-LTD-204', title: 'Vanguard Palladium Rect', shape: 'Rectangle', color: 'Graphite Palladium', material: 'Solid Palladium & Buffalo Horn', lens: 'Zeiss ClearView Platinum', priceLabel: 'Rp 3.650.000',
            img: contextPath + '/uploads/products/vanguard-palladium-rect.png',
            styleType: 'metal-gunmetal', primaryHex: '#3c434a', highlightHex: '#eef4fa', pinHex: '#dce4ec',
            rimWidth: 8.2, lensW: 110, lensH: 76, bridgeHalf: 18, defaultTint: 6, lensHue: 'clear', doubleBridge: false, keyhole: true, nosePads: false, rivetType: 'silver-wing'
        },
        {
            id: 205, sku: 'LEN-LTD-205', title: 'Cleopatra Ruby Cat-Eye', shape: 'Cat-Eye', color: 'Velvet Ruby Gold', material: '24K Gold & Ruby Enamel Acetate', lens: 'Diamond Coat Blue Light', priceLabel: 'Rp 2.950.000',
            img: contextPath + '/uploads/products/cleopatra-ruby-cateye.png',
            styleType: 'acetate-gloss', primaryHex: '#4f121e', highlightHex: '#ffd1d9', pinHex: '#f0ce78',
            rimWidth: 8.6, lensW: 108, lensH: 78, bridgeHalf: 18, defaultTint: 14, lensHue: 'rose', doubleBridge: false, keyhole: false, nosePads: false, rivetType: 'gold-bar'
        },
        {
            id: 206, sku: 'LEN-LTD-206', title: 'Aphrodite Aurora Butterfly', shape: 'Butterfly', color: 'Aurora Rose Pearl', material: '18K Rose Gold & Mother-of-Pearl', lens: 'Gradient Amethyst UV400', priceLabel: 'Rp 3.250.000',
            img: contextPath + '/uploads/products/aphrodite-aurora-butterfly.png',
            styleType: 'metal-rosegold', primaryHex: '#e2a3b4', highlightHex: '#fff0f5', pinHex: '#f5ccd8',
            rimWidth: 3.8, lensW: 114, lensH: 90, bridgeHalf: 18, defaultTint: 42, lensHue: 'rose', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'sleek-lug'
        },
        {
            id: 207, sku: 'LEN-LTD-207', title: 'Celestia Diamond Oval', shape: 'Oval', color: 'Starlight Silver', material: '18K White Gold & Crystal Trim', lens: 'Photochromic Pearl Rose', priceLabel: 'Rp 3.550.000',
            img: contextPath + '/uploads/products/celestia-diamond-oval.png',
            styleType: 'rimless-silver', primaryHex: '#e4eaf0', highlightHex: '#ffffff', pinHex: '#ffffff',
            rimWidth: 3.2, lensW: 102, lensH: 76, bridgeHalf: 19, defaultTint: 15, lensHue: 'rose', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'sleek-lug'
        },
        {
            id: 208, sku: 'LEN-LTD-208', title: 'Verona Jade Hexa', shape: 'Hexagonal', color: 'Imperial Jade Gold', material: 'Imperial Jade Acetate & 24K Gold', lens: 'Crystal Anti-Glare Blue', priceLabel: 'Rp 2.750.000',
            img: contextPath + '/uploads/products/verona-jade-hexa.png',
            styleType: 'metal-gold', primaryHex: '#1f6e52', highlightHex: '#f4d378', pinHex: '#ecc86b',
            rimWidth: 5.2, lensW: 104, lensH: 82, bridgeHalf: 19, defaultTint: 16, lensHue: 'emerald', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'gold-bar'
        },
        {
            id: 209, sku: 'LEN-LTD-209', title: 'Edo Masterpiece Rimless', shape: 'Rimless', color: 'Imperial Champagne', material: 'Hand-Engraved 24K Gold Titanium', lens: '1.76 Diamond-Cut Ultra-Thin', priceLabel: 'Rp 3.850.000',
            img: contextPath + '/uploads/products/edo-masterpiece-rimless.png',
            styleType: 'rimless-silver', primaryHex: '#ecc978', highlightHex: '#fff9e0', pinHex: '#f4d378',
            rimWidth: 1.6, lensW: 108, lensH: 74, bridgeHalf: 19, defaultTint: 6, lensHue: 'clear', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'rimless-mount'
        },
        {
            id: 210, sku: 'LEN-LTD-210', title: 'Heritage Tortoise Crown', shape: 'Round', color: 'Cognac Tortoise Gold', material: 'Vintage 1960s Celluloid & 18K Gold', lens: 'Barberini Crystal Aspheric', priceLabel: 'Rp 2.650.000',
            img: contextPath + '/uploads/products/heritage-tortoise-crown.png',
            styleType: 'acetate-honey-tortoise', primaryHex: '#7a3e10', highlightHex: '#f5d28c', pinHex: '#f0ce78',
            rimWidth: 8.0, lensW: 98, lensH: 92, bridgeHalf: 19, defaultTint: 10, lensHue: 'amber', doubleBridge: false, keyhole: true, nosePads: false, rivetType: 'double-dot'
        },
        {
            id: 211, sku: 'LEN-LTD-211', title: 'Bauhaus Titanium Sculpt', shape: 'Geometric', color: 'Liquid Platinum', material: '3D-Printed Aerospace Titanium', lens: 'Zeiss DuraVision BlueProtect', priceLabel: 'Rp 2.980.000',
            img: contextPath + '/uploads/products/bauhaus-titanium-sculpt.png',
            styleType: 'metal-gunmetal', primaryHex: '#cfd7df', highlightHex: '#ffffff', pinHex: '#e6eef5',
            rimWidth: 4.4, lensW: 106, lensH: 82, bridgeHalf: 19, defaultTint: 15, lensHue: 'bluelight', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'sleek-lug'
        },
        {
            id: 212, sku: 'LEN-LTD-212', title: 'Helios 24K Gold Aviator', shape: 'Aviator', color: '24K Gold Amber', material: '24K Gold Plated Titanium', lens: 'Barberini Polarized Mineral UV400', priceLabel: 'Rp 3.750.000',
            img: contextPath + '/uploads/products/helios-24k-gold-aviator.png',
            styleType: 'metal-gold', primaryHex: '#e8bc4c', highlightHex: '#fff7d1', pinHex: '#f5d378',
            rimWidth: 4.0, lensW: 112, lensH: 94, bridgeHalf: 18, defaultTint: 66, lensHue: 'amber', doubleBridge: true, keyhole: false, nosePads: true, rivetType: 'gold-bar'
        },
        {
            id: 213, sku: 'LEN-LTD-213', title: 'Riviera Cobalt Wayfarer', shape: 'Wayfarer', color: 'Midnight Cobalt', material: 'Mazzucchelli Acetate & Platinum', lens: 'Polarized Cobalt Mirror UV400', priceLabel: 'Rp 2.490.000',
            img: contextPath + '/uploads/products/riviera-cobalt-wayfarer.png',
            styleType: 'acetate-gloss', primaryHex: '#101c30', highlightHex: '#9ac5ff', pinHex: '#dfe8f2',
            rimWidth: 9.6, lensW: 110, lensH: 82, bridgeHalf: 18, defaultTint: 76, lensHue: 'bluelight', doubleBridge: false, keyhole: false, nosePads: false, rivetType: 'silver-wing'
        },
        {
            id: 214, sku: 'LEN-LTD-214', title: 'Hyperion Carbon Shield', shape: 'Shield', color: 'Carbon Gold Mirror', material: 'F1 Autoclave Carbon & 24K Gold', lens: 'Photochromic 24K Mirror UV400', priceLabel: 'Rp 3.950.000',
            img: contextPath + '/uploads/products/hyperion-carbon-shield.png',
            styleType: 'shield-visor', primaryHex: '#1b1d20', highlightHex: '#f4d378', pinHex: '#f4d378',
            rimWidth: 6.6, lensW: 114, lensH: 88, bridgeHalf: 16, defaultTint: 78, lensHue: 'amber', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'gold-bar'
        },
        {
            id: 215, sku: 'LEN-LTD-215', title: 'Aethelgard Crystal Half-Rim', shape: 'Half-Rim', color: 'Ice Crystal Platinum', material: 'Sapphire-Cut Crystal & Platinum', lens: 'Zeiss Digital BlueGuard 420nm', priceLabel: 'Rp 2.350.000',
            img: contextPath + '/uploads/products/aethelgard-crystal-halfrim.png',
            styleType: 'acetate-crystal', primaryHex: 'rgba(225, 240, 255, 0.58)', highlightHex: '#ffffff', pinHex: '#e6eff8',
            rimWidth: 6.4, lensW: 108, lensH: 76, bridgeHalf: 19, defaultTint: 16, lensHue: 'bluelight', doubleBridge: false, keyhole: false, nosePads: true, rivetType: 'silver-wing'
        }
    ];

    let frames = [...DEFAULT_FRAMES];
    let selectedFrame = frames[0];
    let activeMode = 'camera';
    let activeAvatarFace = 'oval';
    let cameraStream = null;
    let uploadedImg = null;
    let animFrameId = null;

    let userOffsetX = 0;
    let userOffsetY = 0;
    let userScale = 1.0;
    let userRotateDeg = 0;
    let customTint = null;

    // 3D Face Tracking State (x, y, eyeDist, angle, yaw)
    let trackedPose = { x: 480, y: 292, eyeDist: 146, angle: 0, yaw: 0 };
    let nativeFaceDetector = null;
    if ('FaceDetector' in window) {
        try {
            nativeFaceDetector = new window.FaceDetector({ fastMode: true, maxDetectedFaces: 1 });
        } catch (e) {}
    }
    let lastDetectTime = 0;

    function syncFramesFromDOM() {
        const domCards = document.querySelectorAll('.eyewear-card[data-sku]');
        if (!domCards.length) return;
        const bySku = new Map(DEFAULT_FRAMES.map(f => [f.sku, f]));
        domCards.forEach(card => {
            if (card.dataset.accessory === 'true') return;
            const sku = card.dataset.sku;
            const existing = bySku.get(sku);
            if (existing) {
                existing.id = card.dataset.id || existing.id;
                existing.url = card.dataset.url || (contextPath + '/product-detail?id=' + existing.id);
                if (card.dataset.img) existing.img = card.dataset.img;
                if (card.dataset.priceLabel) existing.priceLabel = card.dataset.priceLabel;
            }
        });
        frames = Array.from(bySku.values());
    }

    function renderFrameList(filterText) {
        const q = (filterText || '').trim().toLowerCase();
        const filtered = frames.filter(f =>
            !q ||
            f.title.toLowerCase().includes(q) ||
            f.shape.toLowerCase().includes(q) ||
            f.color.toLowerCase().includes(q) ||
            f.lens.toLowerCase().includes(q)
        );
        frameListEl.innerHTML = filtered.map(f => {
            const isAct = selectedFrame && selectedFrame.sku === f.sku;
            return '<button type="button" class="vto-frame-item ' + (isAct ? 'active' : '') + '" data-sku="' + f.sku + '">' +
                '<img class="vto-frame-thumb" src="' + f.img + '" alt="' + f.title + '" loading="lazy">' +
                '<div class="vto-frame-meta">' +
                    '<strong>' + f.title + '</strong>' +
                    '<small>' + f.shape + ' · ' + f.color + '</small>' +
                    '<em>' + f.priceLabel + '</em>' +
                '</div>' +
            '</button>';
        }).join('');

        frameListEl.querySelectorAll('.vto-frame-item').forEach(btn => {
            btn.addEventListener('click', () => {
                const found = frames.find(item => item.sku === btn.dataset.sku);
                if (found) selectFrame(found);
            });
        });
    }

    function updateFitAnalysis() {
        if (!selectedFrame) return;
        const shape = (selectedFrame.shape || '').toLowerCase();
        const faceNames = { oval: 'Wajah Oval', round: 'Wajah Bulat', square: 'Wajah Kotak', heart: 'Wajah Hati' };
        const face = activeAvatarFace || 'oval';
        let pct = 95;
        let note = 'Detail ' + selectedFrame.material + ' (' + selectedFrame.color + ') dengan lensa ' + selectedFrame.lens + ' dirender 1:1 sesuai spesifikasi produk asli.';

        if (face === 'round') {
            if (['rectangle', 'square', 'hexagonal', 'geometric', 'navigator', 'cat-eye', 'wayfarer', 'half-rim'].some(k => shape.includes(k))) {
                pct = 97;
                note = 'Sudut tegas pada frame ' + selectedFrame.shape + ' (' + selectedFrame.color + ') menyeimbangkan kontur pipi pada wajah bulat.';
            } else {
                pct = 84;
            }
        } else if (face === 'square') {
            if (['round', 'oval', 'aviator', 'rimless', 'cat-eye'].some(k => shape.includes(k))) {
                pct = 97;
                note = 'Garis lengkung organik ' + selectedFrame.title + ' memperhalus rahang tegas dengan sangat proporsional.';
            } else {
                pct = 86;
            }
        }
        fitStatusEl.textContent = 'Kesesuaian Visual (' + faceNames[face] + '): ' + pct + '% Match';
        fitDescEl.textContent = note;
    }

    function selectFrame(frame) {
        selectedFrame = frame;
        customTint = null;
        if (tintSlider) {
            tintSlider.value = String(frame.defaultTint || 10);
            tintVal.textContent = 'Asli (' + (frame.defaultTint || 10) + '%)';
        }
        hudSku.textContent = frame.sku + ' · ' + frame.material.toUpperCase();
        hudName.textContent = frame.title;
        hudSpec.textContent = frame.shape + ' · ' + frame.color + ' · ' + frame.lens;
        selectedPriceEl.textContent = frame.priceLabel;
        detailLinkEl.href = frame.url || (contextPath + '/product-detail?sku=' + encodeURIComponent(frame.sku));
        if (refImgEl) refImgEl.src = frame.img;
        if (refLabelEl) refLabelEl.textContent = frame.title;
        updateFitAnalysis();
        renderFrameList(searchInput ? searchInput.value : '');
    }

    async function startCamera() {
        stopCamera();
        statusPill.innerHTML = '<i></i> Mengaktifkan kamera…';
        try {
            cameraStream = await navigator.mediaDevices.getUserMedia({
                video: { facingMode: 'user', width: { ideal: 960 }, height: { ideal: 640 } },
                audio: false
            });
            video.srcObject = cameraStream;
            await video.play();
            statusPill.innerHTML = '<i></i> Kamera Live Aktif · 1:1 Frame Render';
        } catch (err) {
            setMode('avatar');
            statusPill.innerHTML = '<i></i> Mode Simulasi Wajah Studio';
        }
    }

    function stopCamera() {
        if (cameraStream) {
            cameraStream.getTracks().forEach(t => t.stop());
            cameraStream = null;
        }
    }

    function setMode(mode) {
        activeMode = mode;
        document.querySelectorAll('.vto-mode-tab').forEach(tab => {
            tab.classList.toggle('active', tab.dataset.vtoMode === mode);
        });
        facePresetsWrap.hidden = (mode !== 'avatar');
        uploadTriggerBtn.hidden = (mode !== 'photo');

        if (mode === 'camera') {
            startCamera();
        } else {
            stopCamera();
            if (mode === 'avatar') {
                statusPill.innerHTML = '<i></i> Mode Simulasi Wajah (' + activeAvatarFace.toUpperCase() + ')';
            } else if (mode === 'photo') {
                statusPill.innerHTML = '<i></i> Mode Foto Unggahan';
                if (!uploadedImg) photoInput.click();
            }
        }
    }

    // Gambar potret model studio realistis untuk 4 bentuk wajah
    function drawStudioAvatar(w, h, faceType) {
        const bgGrad = ctx.createRadialGradient(w * 0.5, h * 0.42, 30, w * 0.5, h * 0.5, w * 0.68);
        bgGrad.addColorStop(0, '#232a1c');
        bgGrad.addColorStop(0.55, '#131710');
        bgGrad.addColorStop(1, '#090b07');
        ctx.fillStyle = bgGrad;
        ctx.fillRect(0, 0, w, h);

        const cx = w * 0.5;
        const cy = h * 0.47;

        ctx.save();
        // Bahu & Leher dengan pencahayaan studio lembut
        const neckGrad = ctx.createLinearGradient(cx - 80, cy + 100, cx + 80, h);
        neckGrad.addColorStop(0, '#22271d');
        neckGrad.addColorStop(1, '#12150f');
        ctx.fillStyle = neckGrad;
        ctx.strokeStyle = 'rgba(236, 241, 220, 0.16)';
        ctx.lineWidth = 2;
        ctx.beginPath();
        ctx.moveTo(cx - 54, cy + 122);
        ctx.lineTo(cx - 60, cy + 190);
        ctx.quadraticCurveTo(cx - 195, cy + 212, cx - 240, h);
        ctx.lineTo(cx + 240, h);
        ctx.quadraticCurveTo(cx + 195, cy + 212, cx + 60, cy + 190);
        ctx.lineTo(cx + 54, cy + 122);
        ctx.closePath();
        ctx.fill();
        ctx.stroke();

        // Bayangan bawah dagu
        ctx.fillStyle = 'rgba(0, 0, 0, 0.36)';
        ctx.beginPath();
        ctx.ellipse(cx, cy + 148, 52, 18, 0, 0, Math.PI * 2);
        ctx.fill();

        // Kontur Wajah 3D Shaded
        const faceGrad = ctx.createRadialGradient(cx - 28, cy - 35, 18, cx, cy, 175);
        faceGrad.addColorStop(0, '#384030');
        faceGrad.addColorStop(0.65, '#262c20');
        faceGrad.addColorStop(1, '#191d14');
        ctx.fillStyle = faceGrad;
        ctx.strokeStyle = 'rgba(198, 255, 0, 0.36)';
        ctx.lineWidth = 2;

        ctx.beginPath();
        if (faceType === 'round') {
            ctx.ellipse(cx, cy, 136, 145, 0, 0, Math.PI * 2);
        } else if (faceType === 'square') {
            ctx.moveTo(cx - 128, cy - 95);
            ctx.quadraticCurveTo(cx - 128, cy - 152, cx, cy - 152);
            ctx.quadraticCurveTo(cx + 128, cy - 152, cx + 128, cy - 95);
            ctx.lineTo(cx + 124, cy + 86);
            ctx.quadraticCurveTo(cx + 120, cy + 144, cx + 60, cy + 152);
            ctx.lineTo(cx - 60, cy + 152);
            ctx.quadraticCurveTo(cx - 120, cy + 144, cx - 124, cy + 86);
            ctx.closePath();
        } else if (faceType === 'heart') {
            ctx.moveTo(cx, cy + 158);
            ctx.bezierCurveTo(cx - 75, cy + 135, cx - 135, cy + 40, cx - 132, cy - 65);
            ctx.bezierCurveTo(cx - 126, cy - 142, cx - 40, cy - 156, cx, cy - 134);
            ctx.bezierCurveTo(cx + 40, cy - 156, cx + 126, cy - 142, cx + 132, cy - 65);
            ctx.bezierCurveTo(cx + 135, cy + 40, cx + 75, cy + 135, cx, cy + 158);
            ctx.closePath();
        } else {
            ctx.ellipse(cx, cy, 120, 155, 0, 0, Math.PI * 2);
        }
        ctx.fill();
        ctx.stroke();

        const eyeY = cy - 18;
        const eyeXOffset = 62;

        // Alis
        ctx.strokeStyle = 'rgba(236, 241, 220, 0.42)';
        ctx.lineWidth = 3.2;
        ctx.lineCap = 'round';
        [-1, 1].forEach(dir => {
            ctx.beginPath();
            ctx.moveTo(cx + dir * (eyeXOffset - 32), eyeY - 22);
            ctx.quadraticCurveTo(cx + dir * eyeXOffset, eyeY - 34, cx + dir * (eyeXOffset + 36), eyeY - 20);
            ctx.stroke();
        });

        // Mata & Iris detail
        [-1, 1].forEach(dir => {
            const ex = cx + dir * eyeXOffset;
            ctx.fillStyle = 'rgba(240, 244, 236, 0.14)';
            ctx.strokeStyle = 'rgba(236, 241, 220, 0.55)';
            ctx.lineWidth = 1.8;
            ctx.beginPath();
            ctx.ellipse(ex, eyeY, 23, 10.5, 0, 0, Math.PI * 2);
            ctx.fill();
            ctx.stroke();

            ctx.fillStyle = 'rgba(198, 255, 0, 0.35)';
            ctx.beginPath();
            ctx.arc(ex, eyeY, 8, 0, Math.PI * 2);
            ctx.fill();

            ctx.fillStyle = '#0e110c';
            ctx.beginPath();
            ctx.arc(ex, eyeY, 3.8, 0, Math.PI * 2);
            ctx.fill();

            ctx.fillStyle = '#ffffff';
            ctx.beginPath();
            ctx.arc(ex - 2.6, eyeY - 2.6, 2.1, 0, Math.PI * 2);
            ctx.fill();
        });

        // Batang Hidung 3D
        ctx.strokeStyle = 'rgba(236, 241, 220, 0.28)';
        ctx.lineWidth = 2;
        ctx.beginPath();
        ctx.moveTo(cx - 5, eyeY - 4);
        ctx.lineTo(cx - 10, cy + 42);
        ctx.quadraticCurveTo(cx, cy + 51, cx + 10, cy + 42);
        ctx.stroke();

        // Bibir
        ctx.strokeStyle = 'rgba(236, 241, 220, 0.3)';
        ctx.beginPath();
        ctx.moveTo(cx - 32, cy + 88);
        ctx.quadraticCurveTo(cx, cy + 96, cx + 32, cy + 88);
        ctx.stroke();
        ctx.restore();

        trackedPose = { x: cx, y: eyeY, eyeDist: eyeXOffset * 2, angle: 0, yaw: 0 };
    }

    // Pembuat kontur presisi untuk setiap bentuk lensa
    function traceLensPath(ctx, side, cx, cy, w, h, frame) {
        const s = (frame.shape || '').toLowerCase();
        const hw = w / 2;
        const hh = h / 2;
        ctx.beginPath();

        if (s.includes('round')) {
            // Bulat penuh namun sedikit pipih di bagian atas-dalam seperti Luna Soft Gold & Nordic Amber
            ctx.ellipse(cx, cy, hw * 0.96, hh * 0.95, 0, 0, Math.PI * 2);
        } else if (s.includes('oval') || s.includes('rimless')) {
            const rx = hw * 0.98;
            const ry = hh * (s.includes('rimless') ? 0.78 : 0.84);
            if (s.includes('rimless')) {
                ctx.roundRect(cx - rx, cy - ry, rx * 2, ry * 2, 16);
            } else {
                ctx.ellipse(cx, cy, rx, ry, 0, 0, Math.PI * 2);
            }
        } else if (s.includes('hexagonal') || s.includes('geometric')) {
            const cutY = s.includes('hexagonal') ? 0.16 : 0.22;
            const pts = [
                [cx - hw * 0.72, cy - hh * 0.92],
                [cx + hw * 0.72, cy - hh * 0.92],
                [cx + hw * 1.02, cy - hh * cutY],
                [cx + hw * 0.80, cy + hh * 0.90],
                [cx - hw * 0.80, cy + hh * 0.90],
                [cx - hw * 1.02, cy - hh * cutY]
            ];
            ctx.moveTo(pts[0][0], pts[0][1]);
            for (let i = 1; i < pts.length; i++) ctx.lineTo(pts[i][0], pts[i][1]);
            ctx.closePath();
        } else if (s.includes('cat-eye')) {
            const out = side; // -1 kiri, +1 kanan
            const innerX = cx - out * hw * 0.92;
            const outerX = cx + out * hw * 1.08;
            ctx.moveTo(innerX, cy - hh * 0.34);
            ctx.bezierCurveTo(cx - out * hw * 0.28, cy - hh * 0.92, cx + out * hw * 0.48, cy - hh * 1.12, outerX, cy - hh * 0.94);
            ctx.bezierCurveTo(outerX + out * 7, cy + hh * 0.12, cx + out * hw * 0.66, cy + hh * 0.92, cx, cy + hh * 0.92);
            ctx.bezierCurveTo(cx - out * hw * 0.66, cy + hh * 0.92, innerX, cy + hh * 0.44, innerX, cy - hh * 0.34);
            ctx.closePath();
        } else if (s.includes('aviator') || s.includes('navigator')) {
            const out = side;
            const isNav = s.includes('navigator');
            const topY = cy - hh * 0.86;
            const botY = cy + hh * (isNav ? 0.92 : 1.02);
            const innerX = cx - out * hw * 0.90;
            const outerX = cx + out * hw * 1.02;

            ctx.moveTo(innerX, topY + 8);
            ctx.quadraticCurveTo(cx, topY - 4, outerX, topY + 10);
            if (isNav) {
                // Navigator lebih tegas menyudut di bawah
                ctx.lineTo(outerX - out * 4, cy + hh * 0.55);
                ctx.quadraticCurveTo(outerX - out * 12, botY, cx + out * hw * 0.15, botY);
                ctx.lineTo(cx - out * hw * 0.55, botY - 4);
                ctx.quadraticCurveTo(innerX, cy + hh * 0.5, innerX, topY + 8);
            } else {
                // Aviator teardrop klasik (Solstice Olive & Zenith Emerald)
                ctx.bezierCurveTo(outerX + out * 6, cy + hh * 0.32, cx + out * hw * 0.58, botY, cx + out * hw * 0.08, botY);
                ctx.bezierCurveTo(cx - out * hw * 0.65, botY - 4, innerX - out * 4, cy + hh * 0.25, innerX, topY + 8);
            }
            ctx.closePath();
        } else {
            // Wellington / Rectangle / Square / Wayfarer / Browline / Half-Rim
            const out = side;
            const topW = hw * 1.02;
            const botW = hw * (s.includes('wayfarer') || s.includes('browline') ? 0.88 : 0.94);
            const topY = cy - hh * 0.86;
            const botY = cy + hh * 0.88;
            const r = s.includes('square') ? 9 : 14;

            ctx.moveTo(cx - topW + r, topY);
            ctx.lineTo(cx + topW - r, topY);
            ctx.quadraticCurveTo(cx + topW, topY, cx + topW, topY + r);
            ctx.lineTo(cx + botW, botY - r);
            ctx.quadraticCurveTo(cx + botW, botY, cx + botW - r, botY);
            ctx.lineTo(cx - botW + r, botY);
            ctx.quadraticCurveTo(cx - botW, botY, cx - botW, botY - r);
            ctx.lineTo(cx - topW, topY + r);
            ctx.quadraticCurveTo(cx - topW, topY, cx - topW + r, topY);
            ctx.closePath();
        }
    }

    // Material Shader (Metallic Gold/Gunmetal/RoseGold/Silver, Tortoise, Carbon, Crystal, Gloss/Matte Acetate)
    function getFrameStrokeStyle(ctx, x, y, w, h, frame) {
        const st = frame.styleType || 'acetate-gloss';
        if (st === 'browline-tortoise') return darkTortoisePattern || frame.primaryHex;
        if (st === 'acetate-honey-tortoise') return honeyTortoisePattern || frame.primaryHex;
        if (st === 'carbon-titanium') return carbonWeavePattern || frame.primaryHex;

        if (st.startsWith('metal-') || st === 'rimless-silver') {
            const g = ctx.createLinearGradient(x - w / 2, y - h / 2, x + w / 2, y + h / 2);
            if (st === 'metal-gold') {
                g.addColorStop(0, '#9e7332');
                g.addColorStop(0.28, '#f6de9e');
                g.addColorStop(0.52, '#c89b4b');
                g.addColorStop(0.78, '#fff1c8');
                g.addColorStop(1, '#8c6224');
            } else if (st === 'metal-rosegold') {
                g.addColorStop(0, '#a66352');
                g.addColorStop(0.3, '#f9d4c8');
                g.addColorStop(0.55, '#cf8876');
                g.addColorStop(0.8, '#ffe6de');
                g.addColorStop(1, '#945242');
            } else if (st === 'metal-gunmetal') {
                g.addColorStop(0, '#32373d');
                g.addColorStop(0.32, '#8b949e');
                g.addColorStop(0.58, '#495057');
                g.addColorStop(0.85, '#adb5bd');
                g.addColorStop(1, '#2b3035');
            } else if (st === 'rimless-silver') {
                g.addColorStop(0, '#8d96a0');
                g.addColorStop(0.45, '#f8fafc');
                g.addColorStop(1, '#9aa4ae');
            } else {
                g.addColorStop(0, '#14171a');
                g.addColorStop(0.5, '#343a40');
                g.addColorStop(1, '#101214');
            }
            return g;
        }
        return frame.primaryHex;
    }

    function getLensFillStyle(ctx, x, y, w, h, frame, tintPct) {
        const alpha = Math.min(0.88, Math.max(0.05, tintPct / 100));
        const g = ctx.createLinearGradient(x, y - h / 2, x, y + h / 2);
        const hue = frame.lensHue || 'clear';

        if (hue === 'emerald') {
            g.addColorStop(0, 'rgba(12, 62, 42, ' + Math.min(0.9, alpha + 0.16) + ')');
            g.addColorStop(0.6, 'rgba(18, 82, 56, ' + alpha + ')');
            g.addColorStop(1, 'rgba(10, 44, 30, ' + (alpha * 0.82) + ')');
        } else if (hue === 'olive') {
            g.addColorStop(0, 'rgba(68, 82, 36, ' + (alpha + 0.1) + ')');
            g.addColorStop(1, 'rgba(38, 46, 20, ' + (alpha * 0.78) + ')');
        } else if (hue === 'smoke' || hue === 'smoke-mirror') {
            g.addColorStop(0, 'rgba(14, 18, 22, ' + Math.min(0.92, alpha + 0.15) + ')');
            g.addColorStop(0.55, 'rgba(28, 33, 38, ' + alpha + ')');
            g.addColorStop(1, 'rgba(16, 19, 22, ' + (alpha * 0.82) + ')');
        } else if (hue === 'rose') {
            g.addColorStop(0, 'rgba(224, 152, 138, ' + (alpha + 0.06) + ')');
            g.addColorStop(1, 'rgba(160, 96, 84, ' + (alpha * 0.7) + ')');
        } else if (hue === 'amber') {
            g.addColorStop(0, 'rgba(205, 140, 65, ' + (alpha + 0.05) + ')');
            g.addColorStop(1, 'rgba(140, 88, 32, ' + (alpha * 0.65) + ')');
        } else if (hue === 'bluelight') {
            g.addColorStop(0, 'rgba(100, 190, 255, ' + Math.max(0.13, alpha) + ')');
            g.addColorStop(0.5, 'rgba(140, 120, 255, ' + Math.max(0.09, alpha * 0.75) + ')');
            g.addColorStop(1, 'rgba(198, 255, 0, ' + Math.max(0.04, alpha * 0.4) + ')');
        } else {
            g.addColorStop(0, 'rgba(225, 242, 255, ' + Math.max(0.08, alpha) + ')');
            g.addColorStop(1, 'rgba(185, 210, 225, ' + Math.max(0.04, alpha * 0.6) + ')');
        }
        return g;
    }

    function drawPhotorealisticEyewear(frame) {
        if (!frame) return;

        const baseX = trackedPose.x + userOffsetX;
        const baseY = trackedPose.y + userOffsetY;
        const scale = (trackedPose.eyeDist / 120) * userScale;
        const angleRad = trackedPose.angle + (userRotateDeg * Math.PI / 180);

        const shape = (frame.shape || '').toLowerCase();
        const st = frame.styleType || 'acetate-gloss';
        const lensW = frame.lensW || 106;
        const lensH = frame.lensH || 78;
        const bridgeHalf = frame.bridgeHalf || 18;
        const leftCx = -(bridgeHalf + lensW / 2);
        const rightCx = (bridgeHalf + lensW / 2);
        const tintPct = customTint !== null ? customTint : (frame.defaultTint || 10);

        ctx.save();
        ctx.translate(baseX, baseY);
        ctx.rotate(angleRad);
        ctx.scale(scale, scale);

        // 0. GAGANG KACAMATA (TEMPLE ARMS) KIRI & KANAN DENGAN PERSPEKTIF KEDALAMAN
        const outerEdge = rightCx + lensW / 2;
        ctx.save();
        ctx.lineCap = 'round';
        ctx.lineWidth = Math.max(3.5, (frame.rimWidth || 5) * 0.65);
        ctx.strokeStyle = (st === 'browline-tortoise' || st === 'halfrim-noir') ? frame.highlightHex : getFrameStrokeStyle(ctx, 0, 0, 240, 90, frame);
        ctx.shadowColor = 'rgba(0,0,0,0.4)';
        ctx.shadowBlur = 8;
        [-1, 1].forEach(dir => {
            ctx.beginPath();
            ctx.moveTo(dir * (outerEdge - 4), -lensH * 0.22);
            ctx.quadraticCurveTo(dir * (outerEdge + 18), -lensH * 0.28, dir * (outerEdge + 26), -lensH * 0.12);
            ctx.stroke();
        });
        ctx.restore();

        // 1. DROP SHADOW REALISTIS DI WAJAH & HIDUNG
        ctx.shadowColor = 'rgba(0, 0, 0, 0.48)';
        ctx.shadowBlur = 14;
        ctx.shadowOffsetY = 7;

        // 2. KASUS KHUSUS: APEX STEALTH VISOR (SHIELD MONO-LENS)
        if (st === 'shield-visor' || shape.includes('shield')) {
            const totalW = (rightCx + lensW / 2) - (leftCx - lensW / 2) + 14;
            ctx.beginPath();
            ctx.moveTo(-totalW / 2, -lensH * 0.48);
            ctx.lineTo(totalW / 2, -lensH * 0.48);
            ctx.quadraticCurveTo(totalW / 2 + 7, lensH * 0.34, totalW * 0.30, lensH * 0.48);
            ctx.lineTo(15, lensH * 0.20);
            ctx.quadraticCurveTo(0, lensH * 0.02, -15, lensH * 0.20);
            ctx.lineTo(-totalW * 0.30, lensH * 0.48);
            ctx.quadraticCurveTo(-totalW / 2 - 7, lensH * 0.34, -totalW / 2, -lensH * 0.48);
            ctx.closePath();

            ctx.fillStyle = getLensFillStyle(ctx, 0, 0, totalW, lensH, frame, tintPct);
            ctx.fill();

            // Mirror smoke reflection band
            ctx.save();
            ctx.clip();
            const mGrad = ctx.createLinearGradient(-totalW / 2, -lensH / 2, totalW / 3, lensH / 2);
            mGrad.addColorStop(0, 'rgba(255,255,255,0)');
            mGrad.addColorStop(0.38, 'rgba(210,230,245,0.28)');
            mGrad.addColorStop(0.5, 'rgba(255,255,255,0.06)');
            mGrad.addColorStop(1, 'rgba(255,255,255,0)');
            ctx.fillStyle = mGrad;
            ctx.fillRect(-totalW, -lensH, totalW * 2, lensH * 2);
            ctx.restore();

            ctx.lineWidth = 4.5;
            ctx.strokeStyle = '#282d33';
            ctx.stroke();

            // Top Flat Titanium Brow Bar
            ctx.lineWidth = 8.5;
            ctx.strokeStyle = getFrameStrokeStyle(ctx, 0, -lensH * 0.48, totalW, 12, { styleType: 'metal-gunmetal' });
            ctx.beginPath();
            ctx.moveTo(-totalW / 2 - 2, -lensH * 0.48);
            ctx.lineTo(totalW / 2 + 2, -lensH * 0.48);
            ctx.stroke();

            // Center Bridge Clasp
            ctx.fillStyle = '#1b1f24';
            ctx.fillRect(-14, -lensH * 0.53, 28, 11);
            ctx.fillStyle = '#c6ff00';
            ctx.fillRect(-9, -lensH * 0.49, 18, 2.5);
            ctx.restore();
            return;
        }

        // 3. NOSE PADS (BANTALAN HIDUNG SILIKON & TANGKAI METAL)
        if (frame.nosePads) {
            ctx.save();
            ctx.shadowBlur = 3;
            [-1, 1].forEach(dir => {
                // Tangkai nose pad metal
                ctx.strokeStyle = frame.pinHex || '#d4af37';
                ctx.lineWidth = 1.6;
                ctx.beginPath();
                ctx.moveTo(dir * (bridgeHalf + 2), -4);
                ctx.quadraticCurveTo(dir * (bridgeHalf - 4), 0, dir * (bridgeHalf - 4), 7);
                ctx.stroke();

                // Bantalan silikon bening keemasan
                ctx.fillStyle = 'rgba(244, 240, 225, 0.58)';
                ctx.strokeStyle = 'rgba(200, 185, 145, 0.7)';
                ctx.lineWidth = 1;
                ctx.beginPath();
                ctx.ellipse(dir * (bridgeHalf - 4), 8, 3.6, 8.2, dir * 0.25, 0, Math.PI * 2);
                ctx.fill();
                ctx.stroke();
            });
            ctx.restore();
        }

        // 4. RENDER KEDUA LENSA & BINGKAI UTAMA
        [[-1, leftCx], [1, rightCx]].forEach(([side, lx]) => {
            // A. Lensa & Coating Refleksi
            traceLensPath(ctx, side, lx, 0, lensW, lensH, frame);
            ctx.fillStyle = getLensFillStyle(ctx, lx, 0, lensW, lensH, frame, tintPct);
            ctx.fill();

            ctx.save();
            ctx.clip();
            // Pita pantulan cahaya studio kurva ganda seperti foto produk asli
            const glint1 = ctx.createLinearGradient(lx - lensW * 0.45, -lensH * 0.5, lx + lensW * 0.25, lensH * 0.45);
            glint1.addColorStop(0, 'rgba(255,255,255,0)');
            glint1.addColorStop(0.42, frame.lensHue === 'bluelight' ? 'rgba(135, 225, 255, 0.32)' : 'rgba(255, 255, 255, 0.26)');
            glint1.addColorStop(0.52, 'rgba(255, 255, 255, 0.05)');
            glint1.addColorStop(0.60, frame.lensHue === 'bluelight' ? 'rgba(175, 140, 255, 0.18)' : 'rgba(255, 255, 255, 0.12)');
            glint1.addColorStop(1, 'rgba(255,255,255,0)');
            ctx.fillStyle = glint1;
            ctx.fillRect(lx - lensW, -lensH, lensW * 2, lensH * 2);
            ctx.restore();

            // B. Bingkai Lensa Berdasarkan styleType Spesifik Produk
            if (st === 'rimless-silver') {
                // Kyoto Rimless Pure: tepi kaca poles berlian tanpa frame tebal
                traceLensPath(ctx, side, lx, 0, lensW, lensH, frame);
                ctx.lineWidth = 1.6;
                ctx.strokeStyle = 'rgba(240, 248, 255, 0.55)';
                ctx.stroke();

                // 2 baut kompresi titanium bor di sisi dalam & luar lensa
                const innerMountX = lx - side * (lensW * 0.42);
                const outerMountX = lx + side * (lensW * 0.42);
                ctx.strokeStyle = '#dce2e8';
                ctx.lineWidth = 2.6;
                ctx.beginPath();
                ctx.moveTo(innerMountX - side * 8, -lensH * 0.14);
                ctx.lineTo(innerMountX + side * 6, -lensH * 0.14);
                ctx.moveTo(outerMountX - side * 6, -lensH * 0.18);
                ctx.lineTo(outerMountX + side * 12, -lensH * 0.18);
                ctx.stroke();

                ctx.fillStyle = '#ffffff';
                ctx.beginPath();
                ctx.arc(innerMountX + side * 5, -lensH * 0.14, 2.2, 0, Math.PI * 2);
                ctx.arc(outerMountX - side * 4, -lensH * 0.18, 2.2, 0, Math.PI * 2);
                ctx.fill();
            } else if (st === 'browline-tortoise' || st === 'halfrim-noir') {
                // Havana Heritage Brow & Sovereign Half-Rim Noir
                // 1) Rim bawah tipis (metal silver untuk Browline, nylon halus untuk Half-Rim)
                traceLensPath(ctx, side, lx, 0, lensW, lensH, frame);
                ctx.lineWidth = st === 'browline-tortoise' ? 2.6 : 1.5;
                ctx.strokeStyle = st === 'browline-tortoise' ? '#d4dce4' : 'rgba(220, 230, 240, 0.48)';
                ctx.stroke();

                // 2) Alis atas tebal (Tortoiseshell atau Matte Black)
                ctx.save();
                ctx.beginPath();
                ctx.rect(lx - lensW, -lensH, lensW * 2, lensH * 0.54);
                ctx.clip();
                traceLensPath(ctx, side, lx, 0, lensW, lensH, frame);
                ctx.lineWidth = (frame.rimWidth || 7.2) * 1.45;
                ctx.strokeStyle = getFrameStrokeStyle(ctx, lx, 0, lensW, lensH, frame);
                ctx.stroke();

                // Highlight bevel atas
                ctx.lineWidth = 1.4;
                ctx.strokeStyle = 'rgba(255, 255, 255, 0.25)';
                ctx.stroke();
                ctx.restore();
            } else {
                // Full-Rim Acetate / Metal / Carbon / Crystal
                traceLensPath(ctx, side, lx, 0, lensW, lensH, frame);
                ctx.lineWidth = frame.rimWidth || 6;
                ctx.strokeStyle = getFrameStrokeStyle(ctx, lx, 0, lensW, lensH, frame);
                ctx.stroke();

                // Inner chamfer / bevel highlight agar terlihat 3D seperti produk asli
                ctx.save();
                ctx.shadowColor = 'transparent';
                traceLensPath(ctx, side, lx, -0.8, lensW - 2, lensH - 2, frame);
                ctx.lineWidth = st === 'acetate-crystal' ? 2.2 : 1.3;
                ctx.strokeStyle = frame.highlightHex || 'rgba(255,255,255,0.28)';
                ctx.stroke();
                ctx.restore();
            }

            // C. Endpiece Lug (Bahu Sudut Luar Frame) & Rivet Pin Asli
            const lugX = lx + side * (lensW * 0.49);
            const lugY = -lensH * 0.25;
            ctx.save();
            ctx.shadowColor = 'transparent';

            if (frame.rivetType === 'double-dot') {
                // 2 pin bulat metalik seperti Astra Classic Black, Solstice Olive, Nordic Amber
                ctx.fillStyle = frame.pinHex || '#e2e8f0';
                ctx.beginPath();
                ctx.arc(lugX - side * 2, lugY, 2.3, 0, Math.PI * 2);
                ctx.arc(lugX - side * 7.5, lugY, 2.1, 0, Math.PI * 2);
                ctx.fill();
            } else if (frame.rivetType === 'gold-bar' || frame.rivetType === 'silver-wing' || frame.rivetType === 'neon-bar') {
                // Plakat engsel persegi panjang (Velvet Noir Cat-Eye, Eclipse Matte, Cyberia Hexa)
                ctx.fillStyle = frame.pinHex || '#e3be68';
                ctx.fillRect(Math.min(lugX, lugX - side * 10), lugY - 2, 10, 4);
            } else if (frame.rivetType === 'sleek-lug') {
                // Lug metal tipis (Luna Soft Gold, Orion Titanium, Celeste Rose)
                ctx.fillStyle = frame.pinHex || '#f3d8a0';
                ctx.fillRect(Math.min(lugX + side * 4, lugX - side * 4), lugY - 2.2, 8, 4.4);
            }
            ctx.restore();
        });

        // 5. JEMBATAN HIDUNG (BRIDGE & DOUBLE BRIDGE) SESUAI PRODUK ASLI
        ctx.save();
        ctx.shadowBlur = 4;
        ctx.lineCap = 'round';

        if (st === 'browline-tortoise' || st === 'halfrim-noir' || st === 'rimless-silver') {
            // Jembatan logam krom/perak melengkung
            ctx.lineWidth = 3.6;
            ctx.strokeStyle = '#dce4ec';
            ctx.beginPath();
            ctx.moveTo(-bridgeHalf - 2, -lensH * 0.14);
            ctx.quadraticCurveTo(0, -lensH * 0.26, bridgeHalf + 2, -lensH * 0.14);
            ctx.stroke();
        } else if (frame.keyhole) {
            // Keyhole bridge khas Astra Classic Black & Nordic Amber Round
            ctx.lineWidth = (frame.rimWidth || 7) * 0.88;
            ctx.strokeStyle = getFrameStrokeStyle(ctx, 0, -lensH * 0.2, 44, 24, frame);
            ctx.beginPath();
            ctx.moveTo(-bridgeHalf - 3, -lensH * 0.12);
            ctx.bezierCurveTo(-bridgeHalf * 0.6, -lensH * 0.34, bridgeHalf * 0.6, -lensH * 0.34, bridgeHalf + 3, -lensH * 0.12);
            ctx.stroke();
        } else {
            ctx.lineWidth = Math.max(3.2, (frame.rimWidth || 5) * 0.75);
            ctx.strokeStyle = getFrameStrokeStyle(ctx, 0, -lensH * 0.2, 44, 20, frame);
            ctx.beginPath();
            ctx.moveTo(-bridgeHalf - 2, -lensH * 0.15);
            ctx.quadraticCurveTo(0, -lensH * 0.28, bridgeHalf + 2, -lensH * 0.15);
            ctx.stroke();
        }

        // Top Double Bridge Bar (Solstice Olive, Vortex Carbon Navigator, Zenith Emerald Aviator)
        if (frame.doubleBridge) {
            ctx.lineWidth = st === 'acetate-translucent-olive' ? 2.8 : 3.2;
            ctx.strokeStyle = st === 'acetate-translucent-olive' ? '#d4b263' : getFrameStrokeStyle(ctx, 0, -lensH * 0.4, 56, 10, frame);
            ctx.beginPath();
            ctx.moveTo(-bridgeHalf - 14, -lensH * 0.40);
            ctx.lineTo(bridgeHalf + 14, -lensH * 0.40);
            ctx.stroke();
        }
        ctx.restore();

        ctx.restore();
    }

    async function detectFaceIfPossible() {
        if (!nativeFaceDetector || activeMode !== 'camera' || video.readyState < 2) return;
        const now = performance.now();
        if (now - lastDetectTime < 120) return;
        lastDetectTime = now;

        try {
            const faces = await nativeFaceDetector.detect(video);
            if (faces && faces.length > 0) {
                const f = faces[0];
                const box = f.boundingBox;
                const scaleX = canvas.width / video.videoWidth;
                const scaleY = canvas.height / video.videoHeight;

                const mirroredCenterX = canvas.width - ((box.x + box.width / 2) * scaleX);
                const targetY = (box.y + box.height * 0.39) * scaleY;
                const targetDist = box.width * scaleX * 0.44;

                trackedPose.x += (mirroredCenterX - trackedPose.x) * 0.35;
                trackedPose.y += (targetY - trackedPose.y) * 0.35;
                trackedPose.eyeDist += (targetDist - trackedPose.eyeDist) * 0.35;
            }
        } catch (e) {}
    }

    function renderLoop() {
        if (modal.hidden) return;
        const w = canvas.width;
        const h = canvas.height;
        ctx.clearRect(0, 0, w, h);

        if (activeMode === 'camera' && cameraStream && video.readyState >= 2) {
            ctx.save();
            ctx.translate(w, 0);
            ctx.scale(-1, 1);
            const vw = video.videoWidth || 960;
            const vh = video.videoHeight || 640;
            const scale = Math.max(w / vw, h / vh);
            const dw = vw * scale;
            const dh = vh * scale;
            ctx.drawImage(video, (w - dw) / 2, (h - dh) / 2, dw, dh);
            ctx.restore();

            ctx.save();
            ctx.strokeStyle = 'rgba(198, 255, 0, 0.2)';
            ctx.setLineDash([6, 6]);
            ctx.lineWidth = 1.4;
            ctx.beginPath();
            ctx.ellipse(w / 2, h * 0.48, 136, 176, 0, 0, Math.PI * 2);
            ctx.stroke();
            ctx.restore();

            if (!nativeFaceDetector) {
                trackedPose = { x: w * 0.5, y: h * 0.44, eyeDist: 148, angle: 0, yaw: 0 };
            } else {
                detectFaceIfPossible();
            }
        } else if (activeMode === 'photo' && uploadedImg) {
            const iw = uploadedImg.width;
            const ih = uploadedImg.height;
            const scale = Math.min(w / iw, h / ih);
            const dw = iw * scale;
            const dh = ih * scale;
            ctx.fillStyle = '#0c0e0a';
            ctx.fillRect(0, 0, w, h);
            ctx.drawImage(uploadedImg, (w - dw) / 2, (h - dh) / 2, dw, dh);
            trackedPose = { x: w * 0.5, y: h * 0.44, eyeDist: 146, angle: 0, yaw: 0 };
        } else {
            drawStudioAvatar(w, h, activeAvatarFace);
        }

        drawPhotorealisticEyewear(selectedFrame);
        animFrameId = requestAnimationFrame(renderLoop);
    }

    // Drag & Drop Kacamata langsung pada Canvas
    let isDragging = false;
    let dragStart = { x: 0, y: 0, ox: 0, oy: 0 };

    function getCanvasPoint(e) {
        const rect = canvas.getBoundingClientRect();
        const clientX = e.touches ? e.touches[0].clientX : e.clientX;
        const clientY = e.touches ? e.touches[0].clientY : e.clientY;
        return {
            x: (clientX - rect.left) * (canvas.width / rect.width),
            y: (clientY - rect.top) * (canvas.height / rect.height)
        };
    }

    canvas.addEventListener('pointerdown', e => {
        isDragging = true;
        const pt = getCanvasPoint(e);
        dragStart = { x: pt.x, y: pt.y, ox: userOffsetX, oy: userOffsetY };
        canvas.setPointerCapture(e.pointerId);
    });

    canvas.addEventListener('pointermove', e => {
        if (!isDragging) return;
        const pt = getCanvasPoint(e);
        userOffsetX = dragStart.ox + (pt.x - dragStart.x);
        userOffsetY = Math.max(-140, Math.min(140, dragStart.oy + (pt.y - dragStart.y)));
        if (offsetYSlider) {
            offsetYSlider.value = String(Math.round(userOffsetY));
            offsetYVal.textContent = String(Math.round(userOffsetY));
        }
    });

    canvas.addEventListener('pointerup', () => { isDragging = false; });

    if (scaleSlider) {
        scaleSlider.addEventListener('input', () => {
            userScale = parseFloat(scaleSlider.value) / 100;
            scaleVal.textContent = scaleSlider.value + '%';
        });
    }
    if (offsetYSlider) {
        offsetYSlider.addEventListener('input', () => {
            userOffsetY = parseFloat(offsetYSlider.value);
            offsetYVal.textContent = offsetYSlider.value;
        });
    }
    if (rotateSlider) {
        rotateSlider.addEventListener('input', () => {
            userRotateDeg = parseFloat(rotateSlider.value);
            rotateVal.textContent = rotateSlider.value + '°';
        });
    }
    if (tintSlider) {
        tintSlider.addEventListener('input', () => {
            customTint = parseFloat(tintSlider.value);
            tintVal.textContent = tintSlider.value + '%';
        });
    }

    if (resetPosBtn) {
        resetPosBtn.addEventListener('click', () => {
            userOffsetX = 0;
            userOffsetY = 0;
            userScale = 1.0;
            userRotateDeg = 0;
            customTint = null;
            if (scaleSlider) { scaleSlider.value = '100'; scaleVal.textContent = '100%'; }
            if (offsetYSlider) { offsetYSlider.value = '0'; offsetYVal.textContent = '0'; }
            if (rotateSlider) { rotateSlider.value = '0'; rotateVal.textContent = '0°'; }
            if (tintSlider && selectedFrame) {
                tintSlider.value = String(selectedFrame.defaultTint || 10);
                tintVal.textContent = 'Asli (' + (selectedFrame.defaultTint || 10) + '%)';
            }
        });
    }

    if (snapBtn) {
        snapBtn.addEventListener('click', () => {
            const out = document.createElement('canvas');
            out.width = canvas.width;
            out.height = canvas.height;
            const octx = out.getContext('2d');
            octx.drawImage(canvas, 0, 0);

            octx.fillStyle = 'rgba(12, 15, 10, 0.85)';
            octx.fillRect(20, out.height - 68, 370, 48);
            octx.strokeStyle = '#c6ff00';
            octx.lineWidth = 2;
            octx.strokeRect(20, out.height - 68, 370, 48);
            octx.fillStyle = '#c6ff00';
            octx.font = '800 12px Manrope, sans-serif';
            octx.fillText('LENSA.IN 1:1 VIRTUAL TRY-ON', 34, out.height - 46);
            octx.fillStyle = '#f4f5ed';
            octx.font = '700 14px "DM Sans", sans-serif';
            octx.fillText((selectedFrame ? selectedFrame.title + ' · ' + selectedFrame.color : 'Eyewear'), 34, out.height - 28);

            const link = document.createElement('a');
            link.download = 'lensain-tryon-' + (selectedFrame ? selectedFrame.sku.toLowerCase() : 'frame') + '.png';
            link.href = out.toDataURL('image/png');
            link.click();
        });
    }

    document.querySelectorAll('.vto-mode-tab').forEach(tab => {
        tab.addEventListener('click', () => setMode(tab.dataset.vtoMode));
    });

    document.querySelectorAll('.vto-face-btn').forEach(btn => {
        btn.addEventListener('click', () => {
            document.querySelectorAll('.vto-face-btn').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            activeAvatarFace = btn.dataset.face || 'oval';
            statusPill.innerHTML = '<i></i> Mode Simulasi Wajah (' + activeAvatarFace.toUpperCase() + ')';
            updateFitAnalysis();
        });
    });

    if (uploadTriggerBtn) {
        uploadTriggerBtn.addEventListener('click', () => photoInput.click());
    }

    if (photoInput) {
        photoInput.addEventListener('change', () => {
            const file = photoInput.files && photoInput.files[0];
            if (!file) return;
            const reader = new FileReader();
            reader.onload = function (ev) {
                const img = new Image();
                img.onload = function () {
                    uploadedImg = img;
                    userOffsetX = 0;
                    userOffsetY = 0;
                };
                img.src = ev.target.result;
            };
            reader.readAsDataURL(file);
        });
    }

    if (searchInput) {
        searchInput.addEventListener('input', () => renderFrameList(searchInput.value));
    }

    function openTryOn(options) {
        syncFramesFromDOM();
        if (options && options.sku) {
            const match = frames.find(f => f.sku.toLowerCase() === options.sku.toLowerCase());
            if (match) selectedFrame = match;
        } else if (options && options.title) {
            const match = frames.find(f => f.title.toLowerCase() === options.title.toLowerCase());
            if (match) selectedFrame = match;
        }
        modal.hidden = false;
        document.body.style.overflow = 'hidden';
        selectFrame(selectedFrame || frames[0]);
        setMode(activeMode);
        if (animFrameId) cancelAnimationFrame(animFrameId);
        animFrameId = requestAnimationFrame(renderLoop);
    }

    function closeTryOn() {
        modal.hidden = true;
        document.body.style.overflow = '';
        stopCamera();
        if (animFrameId) {
            cancelAnimationFrame(animFrameId);
            animFrameId = null;
        }
    }

    closeBtn.addEventListener('click', closeTryOn);
    backdrop.addEventListener('click', closeTryOn);
    document.addEventListener('keydown', e => {
        if (e.key === 'Escape' && !modal.hidden) closeTryOn();
    });

    window.openLensaTryOn = openTryOn;
    document.addEventListener('click', e => {
        const trigger = e.target.closest('[data-open-tryon]');
        if (!trigger) return;
        e.preventDefault();
        openTryOn({
            sku: trigger.getAttribute('data-tryon-sku') || '',
            title: trigger.getAttribute('data-tryon-title') || ''
        });
    });
})();

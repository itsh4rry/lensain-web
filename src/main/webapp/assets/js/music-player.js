(function () {
    const root = document.getElementById('global-music');
    const audio = document.getElementById('lensain-audio');
    if (!root || !audio) return;

    const KEY_ACTIVE = 'lensainMp3Active';
    const KEY_TIME = 'lensainMp3Time';
    const KEY_SAVED_AT = 'lensainMp3SavedAt';
    const KEY_VOLUME = 'lensainMp3Volume';
    const KEY_MUTED = 'lensainMp3Muted';
    const KEY_PANEL = 'lensainMp3PanelOpen';

    const launcher = document.getElementById('music-launcher');
    const quickToggle = document.getElementById('music-quick-toggle');
    const panel = document.getElementById('music-panel');
    const closeButton = document.getElementById('music-close');
    const toggleButton = document.getElementById('music-toggle');
    const toggleText = document.getElementById('music-toggle-text');
    const dockSub = document.getElementById('music-dock-sub');
    const status = document.getElementById('music-status');
    const seekInput = document.getElementById('music-seek');
    const currentTimeEl = document.getElementById('music-current-time');
    const durationEl = document.getElementById('music-duration');
    const volumeInput = document.getElementById('music-volume');
    const muteButton = document.getElementById('music-mute');

    let isSeeking = false;
    let timeRestored = false;

    function formatTime(sec) {
        if (!Number.isFinite(sec) || sec < 0) return '0:00';
        const total = Math.floor(sec);
        const m = Math.floor(total / 60);
        const s = total % 60;
        return m + ':' + (s < 10 ? '0' : '') + s;
    }

    function setRangeFill(input, percent) {
        if (!input) return;
        const clamped = Math.min(100, Math.max(0, Number.isFinite(percent) ? percent : 0));
        input.style.setProperty('--range-progress', clamped + '%');
    }

    function setPanelOpen(open) {
        panel.hidden = !open;
        launcher.setAttribute('aria-expanded', open ? 'true' : 'false');
        launcher.setAttribute('aria-label', open ? 'Tutup panel pemutar musik' : 'Buka panel pemutar musik');
        try {
            sessionStorage.setItem(KEY_PANEL, open ? 'true' : 'false');
        } catch (e) {}
    }

    function setPlayingState(isPlaying) {
        root.classList.toggle('is-playing', isPlaying);
        if (toggleText) {
            toggleText.textContent = isPlaying ? 'Jeda' : 'Putar';
        }
        if (dockSub) {
            dockSub.textContent = isPlaying ? 'Sedang diputar' : 'Dijeda';
        }
    }

    function setMutedState(muted) {
        audio.muted = muted;
        root.classList.toggle('is-muted', muted || audio.volume === 0);
        try {
            localStorage.setItem(KEY_MUTED, muted ? 'true' : 'false');
        } catch (e) {}
    }

    function shouldAutoPlay() {
        try {
            const saved = sessionStorage.getItem(KEY_ACTIVE) ?? localStorage.getItem(KEY_ACTIVE);
            return saved === null ? true : saved === 'true';
        } catch (e) {
            return true;
        }
    }

    function setActivePreference(active) {
        try {
            sessionStorage.setItem(KEY_ACTIVE, active ? 'true' : 'false');
            localStorage.setItem(KEY_ACTIVE, active ? 'true' : 'false');
        } catch (e) {}
    }

    function savePlaybackPosition() {
        try {
            if (timeRestored && Number.isFinite(audio.currentTime) && audio.currentTime > 0) {
                const now = String(Date.now());
                const t = String(audio.currentTime);
                sessionStorage.setItem(KEY_TIME, t);
                sessionStorage.setItem(KEY_SAVED_AT, now);
                localStorage.setItem(KEY_TIME, t);
                localStorage.setItem(KEY_SAVED_AT, now);
            }
        } catch (e) {}
    }

    function restorePlaybackPosition() {
        if (timeRestored) return;
        if (audio.readyState < 1) return;
        try {
            const rawTime = sessionStorage.getItem(KEY_TIME) ?? localStorage.getItem(KEY_TIME);
            const rawSavedAt = sessionStorage.getItem(KEY_SAVED_AT) ?? localStorage.getItem(KEY_SAVED_AT);
            if (rawTime !== null) {
                let targetTime = parseFloat(rawTime);
                if (Number.isFinite(targetTime) && targetTime >= 0) {
                    if (shouldAutoPlay() && rawSavedAt !== null) {
                        const elapsedSec = (Date.now() - parseInt(rawSavedAt, 10)) / 1000;
                        if (elapsedSec > 0 && elapsedSec < 4) {
                            targetTime += elapsedSec;
                        }
                    }
                    if (Number.isFinite(audio.duration) && audio.duration > 0) {
                        targetTime = targetTime % audio.duration;
                    }
                    audio.currentTime = targetTime;
                }
            }
            timeRestored = true;
        } catch (e) {
            timeRestored = true;
        }
    }

    function updateProgressUI() {
        if (!currentTimeEl || !durationEl || !seekInput) return;
        const dur = audio.duration;
        const cur = audio.currentTime;
        currentTimeEl.textContent = formatTime(cur);
        if (Number.isFinite(dur) && dur > 0) {
            durationEl.textContent = formatTime(dur);
            if (!isSeeking) {
                const pct = (cur / dur) * 100;
                seekInput.value = String(pct);
                setRangeFill(seekInput, pct);
            }
        }
    }

    function tryPlay() {
        if (audio.readyState >= 1) {
            restorePlaybackPosition();
        }
        try {
            const playPromise = audio.play();
            if (playPromise && typeof playPromise.then === 'function') {
                playPromise.then(function () {
                    if (audio.readyState >= 1) {
                        restorePlaybackPosition();
                    }
                    setPlayingState(true);
                    setActivePreference(true);
                    status.textContent = 'Musik mengalir otomatis antar halaman.';
                    removeUnlockListeners();
                }).catch(function () {
                    setPlayingState(false);
                    if (dockSub) dockSub.textContent = 'Ketuk untuk putar';
                    status.textContent = 'Ketuk tombol Putar untuk memulai musik.';
                    addUnlockListeners();
                });
            }
        } catch (e) {
            setPlayingState(false);
            status.textContent = 'Ketuk tombol Putar untuk memulai musik.';
            addUnlockListeners();
        }
    }

    function togglePlayPause() {
        if (audio.paused) {
            setActivePreference(true);
            tryPlay();
        } else {
            savePlaybackPosition();
            audio.pause();
            setActivePreference(false);
            setPlayingState(false);
            status.textContent = 'Musik dijeda.';
        }
    }

    function unlockOnInteraction(event) {
        if (event && event.target) {
            if ((toggleButton && toggleButton.contains(event.target)) ||
                (quickToggle && quickToggle.contains(event.target))) {
                return;
            }
        }
        if (shouldAutoPlay() && audio.paused) {
            tryPlay();
        } else if (!audio.paused) {
            removeUnlockListeners();
        }
    }

    function addUnlockListeners() {
        document.addEventListener('pointerdown', unlockOnInteraction, { capture: true, passive: true });
        document.addEventListener('keydown', unlockOnInteraction, { capture: true, passive: true });
        document.addEventListener('click', unlockOnInteraction, { capture: true, passive: true });
    }

    function removeUnlockListeners() {
        document.removeEventListener('pointerdown', unlockOnInteraction, { capture: true });
        document.removeEventListener('keydown', unlockOnInteraction, { capture: true });
        document.removeEventListener('click', unlockOnInteraction, { capture: true });
    }

    // Restore volume & mute state
    try {
        const savedVol = localStorage.getItem(KEY_VOLUME);
        const vol = savedVol !== null ? Math.min(1, Math.max(0, parseFloat(savedVol))) : 0.7;
        audio.volume = Number.isFinite(vol) ? vol : 0.7;
        if (volumeInput) {
            volumeInput.value = String(audio.volume);
            setRangeFill(volumeInput, audio.volume * 100);
        }
        const savedMuted = localStorage.getItem(KEY_MUTED) === 'true';
        setMutedState(savedMuted);
    } catch (e) {
        audio.volume = 0.7;
        setRangeFill(volumeInput, 70);
    }

    // Restore panel open state
    try {
        if (sessionStorage.getItem(KEY_PANEL) === 'true') {
            setPanelOpen(true);
        }
    } catch (e) {}

    // Audio event listeners
    audio.addEventListener('loadedmetadata', function () {
        restorePlaybackPosition();
        updateProgressUI();
        if (shouldAutoPlay() && audio.paused) {
            tryPlay();
        }
    });

    audio.addEventListener('canplay', function () {
        restorePlaybackPosition();
        updateProgressUI();
    });

    audio.addEventListener('timeupdate', function () {
        updateProgressUI();
        savePlaybackPosition();
    });

    audio.addEventListener('play', function () {
        setPlayingState(true);
        status.textContent = 'Musik mengalir otomatis antar halaman.';
    });

    audio.addEventListener('pause', function () {
        setPlayingState(false);
        savePlaybackPosition();
    });

    audio.addEventListener('error', function () {
        status.textContent = 'File musik tidak dapat dimuat.';
    });

    window.addEventListener('pagehide', savePlaybackPosition);
    window.addEventListener('beforeunload', savePlaybackPosition);
    document.addEventListener('visibilitychange', function () {
        if (document.visibilityState === 'hidden') {
            savePlaybackPosition();
        }
    });

    // UI Controls
    launcher.addEventListener('click', function () {
        const willOpen = panel.hidden;
        setPanelOpen(willOpen);
        if (shouldAutoPlay() && audio.paused) {
            tryPlay();
        }
    });

    if (quickToggle) {
        quickToggle.addEventListener('click', function (e) {
            e.stopPropagation();
            togglePlayPause();
        });
    }

    closeButton.addEventListener('click', function () {
        setPanelOpen(false);
    });

    toggleButton.addEventListener('click', togglePlayPause);

    if (muteButton) {
        muteButton.addEventListener('click', function () {
            setMutedState(!audio.muted);
        });
    }

    if (seekInput) {
        seekInput.addEventListener('input', function () {
            isSeeking = true;
            const pct = parseFloat(seekInput.value);
            setRangeFill(seekInput, pct);
            if (Number.isFinite(audio.duration) && audio.duration > 0) {
                const target = (pct / 100) * audio.duration;
                currentTimeEl.textContent = formatTime(target);
            }
        });

        seekInput.addEventListener('change', function () {
            if (Number.isFinite(audio.duration) && audio.duration > 0) {
                const pct = parseFloat(seekInput.value);
                setRangeFill(seekInput, pct);
                audio.currentTime = (pct / 100) * audio.duration;
                timeRestored = true;
                savePlaybackPosition();
            }
            isSeeking = false;
        });
    }

    if (volumeInput) {
        volumeInput.addEventListener('input', function () {
            const v = Math.min(1, Math.max(0, parseFloat(volumeInput.value)));
            if (Number.isFinite(v)) {
                audio.volume = v;
                setRangeFill(volumeInput, v * 100);
                if (v > 0 && audio.muted) {
                    setMutedState(false);
                } else {
                    root.classList.toggle('is-muted', audio.muted || v === 0);
                }
                try {
                    localStorage.setItem(KEY_VOLUME, String(v));
                } catch (e) {}
            }
        });
    }

    if (audio.readyState >= 1) {
        restorePlaybackPosition();
        updateProgressUI();
    }
    if (shouldAutoPlay()) {
        tryPlay();
    } else {
        setPlayingState(false);
        status.textContent = 'Musik dijeda.';
    }
})();

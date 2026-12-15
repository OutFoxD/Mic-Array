"""
Kosten/Nutzen-Modell Mic-Array-Pucks für Meetingräume (15 / 30 Personen).

Pro Sitzplatz und Oktavband (250 Hz .. 8 kHz, SII-Gewichte):
  Nutzsignal  = Direktschall des Sprechers (ANSI S3.5 'normal', 1 m, seitlich abgewandt)
  Störung     = später Nachhall (>50 ms, diffus) + Raumgeräusch (NC-Kurve, diffus)
                + Mic-Eigenrauschen (weiß) + Fehlanpassung der Mics (weiß, ~ Signal)
Beamformer: MVDR pro Gerät auf den Sprecher gerichtet (Server-seitig, Rohkanäle werden ja gestreamt),
diffuses Feld = sphärisch isotrop (sinc-Kohärenz). Pro Sprecher wird das beste Gerät genommen (Automix).
Ergebnis: bandgewichteter Störabstand D/(R+N) in dB und SII-artiger Index.
"""
import numpy as np, itertools, json, sys

C = 343.0
BANDS = np.array([250, 500, 1000, 2000, 4000, 8000.0])
SII_W = np.array([0.0617, 0.1671, 0.2373, 0.2648, 0.2142, 0.0549]); SII_W /= SII_W.sum()
# ANSI S3.5 Sprachspektrum 'normal' (Spektrumpegel dB/Hz, 1 m) -> Oktavbandpegel
SPEECH_SPEC = np.array([34.75, 34.27, 25.01, 17.32, 9.33, 1.13])
SPEECH_BAND = SPEECH_SPEC + 10*np.log10(0.7071*BANDS)
TALKER_OFFAXIS = np.array([0, 0, -1, -2, -4, -5.0])      # Sprecher schaut über den Tisch, nicht zum Puck
TALKER_DI = np.array([1, 1.5, 2, 3, 4.5, 5.5])           # Bündelung Mund (für Gesamtleistung -> Nachhall)
NC = {"NC30": np.array([41, 35, 31, 29, 28, 27.0]), "NC35": np.array([45, 40, 36, 34, 33, 32.0])}
T60_SHAPE = np.array([1.25, 1.1, 1.0, 0.95, 0.9, 0.8])

A_W = {31.5: -39.4, 63: -26.2, 125: -16.1, 250: -8.6, 500: -3.2, 1000: 0, 2000: 1.2, 4000: 1.0, 8000: -1.1, 16000: -6.6}
def self_noise_bands(ein_dba):
    fc = np.array(list(A_W)); aw = np.array(list(A_W.values()))
    tot0 = 10*np.log10(np.sum(10**((10*np.log10(0.7071*fc) + aw)/10)))   # N0 = 0 dB/Hz
    n0 = ein_dba - tot0
    return n0 + 10*np.log10(0.7071*BANDS)

MICS = {  # EIN dBA, Restfehler nach Kalibrierung (Amplitude/Phase, relativ), Schnittstelle
    "INMP441":  dict(ein=33.0, eps=0.12, iface="I2S", max_per_esp=4, cost_mic=2.5, cost_fix=0.0),
    "EPOS":     dict(ein=29.0, eps=0.06, iface="-", max_per_esp=99, cost_mic=0, cost_fix=0),   # Annahme
    "IM69D120": dict(ein=25.0, eps=0.06, iface="PDM", max_per_esp=8, cost_mic=2.2, cost_fix=12.0),  # + Mic-Ring-Platine
}
DEVICE_BASE_COST = 38.0     # ESP32-S3, 2x18650, Halter+BMS, Lader, Buck-Boost, USB, BMI160, LEDs, SD, Filament, Schrauben

def geometry(n_mics, radius):
    if n_mics == 3:
        ang = np.radians([0, 100, 220]); r = np.full(3, radius)
    elif n_mics == 7:      # 6 im Kreis + 1 Mitte
        ang = np.radians(np.r_[np.arange(6)*60.0, 0]); r = np.r_[np.full(6, radius), 0]
    else:
        ang = np.radians(np.arange(n_mics)*360.0/n_mics); r = np.full(n_mics, radius)
    return np.stack([r*np.cos(ang), r*np.sin(ang), np.zeros(n_mics)], 1)

def room(n_people):
    if n_people == 15:
        L, W, Hm, V, T60 = 4.8, 1.4, 0.35, 7.5*5*3, 0.6
        side = 6; pitch = 0.75; ends = [(+1, 2), (-1, 1)]
    else:
        L, W, Hm, V, T60 = 8.4, 1.6, 0.35, 11*7*3, 0.7
        side = 13; pitch = 0.65; ends = [(+1, 2), (-1, 2)]
    seats = []
    xs = (np.arange(side) - (side-1)/2) * pitch
    for sy in (-1, 1):
        for x in xs: seats.append((x, sy*(W/2 + 0.30), Hm))
    for sx, n in ends:
        ys = (np.arange(n) - (n-1)/2) * 0.7
        for y in ys: seats.append((sx*(L/2 + 0.35), y, Hm))
    return dict(L=L, W=W, V=V, T60=T60*T60_SHAPE, seats=np.array(seats))

def device_positions(n_dev, L):
    return np.array([(-L/2 + (i+0.5)*L/n_dev, 0.0, 0.0) for i in range(n_dev)])

def band_freqs(fc, n=5):
    return fc * 2**np.linspace(-0.5, 0.5, n)

def eval_config(n_people, n_dev, n_mics, radius, mic, noise="NC35", talker_db=0.0, geoms=None, devs=None):
    rm = room(n_people); seats = rm["seats"]
    if devs is None: devs = device_positions(n_dev, rm["L"])
    if geoms is None: geoms = [geometry(n_mics, radius)] * len(devs)
    m = MICS[mic]
    A = 0.161 * rm["V"] / rm["T60"]                                 # Sabine-Absorptionsfläche je Band
    late_frac = np.exp(-13.8 * 0.05 / rm["T60"])                    # Energieanteil nach 50 ms
    Lw = SPEECH_BAND + talker_db + 10*np.log10(4*np.pi) - TALKER_DI # Schallleistung des Sprechers
    L_rev = Lw + 10*np.log10(4/A)                                   # diffuses Nachhallfeld im Raum
    L_late = L_rev + 10*np.log10(late_frac)
    L_amb = NC[noise]; L_self = self_noise_bands(m["ein"])
    p = lambda L: 10**(L/10)
    best = np.full(len(seats), -np.inf); best_noise = np.full(len(seats), -np.inf)
    sii = np.zeros(len(seats)); best_dev = np.zeros(len(seats), int); dist = np.zeros(len(seats))
    for s, seat in enumerate(seats):
        for di, dv in enumerate(devs):
            P = geoms[di]; M = len(P)
            dmat = np.linalg.norm(P[:, None, :] - P[None, :, :], axis=2)
            v = seat - dv; r = np.linalg.norm(v); u = v / r
            L_dir = SPEECH_BAND + talker_db + TALKER_OFFAXIS - 20*np.log10(r)
            snr_b = np.zeros(len(BANDS)); snrn_b = np.zeros(len(BANDS))
            for b, fc in enumerate(BANDS):
                S = p(L_dir[b]); sl = p(L_late[b]); sa = p(L_amb[b]); ss = p(L_self[b])
                serr = m["eps"]**2 * (S + p(L_rev[b]) + sa)
                out_tot = out_noise = 0.0
                fs = band_freqs(fc)
                for f in fs:
                    k = 2*np.pi*f/C
                    G = np.sinc(k*dmat/np.pi)
                    d = np.exp(1j*k*(P @ u))
                    R = G*(sl + sa) + np.eye(M)*(ss + serr)
                    Ri_d = np.linalg.solve(R, d)
                    w = Ri_d / (d.conj() @ Ri_d)
                    wGw = np.real(w.conj() @ G @ w); ww = np.real(w.conj() @ w)
                    out_tot += wGw*(sl + sa) + ww*(ss + serr)
                    out_noise += wGw*sa + ww*ss
                out_tot /= len(fs); out_noise /= len(fs)
                snr_b[b] = 10*np.log10(S/out_tot); snrn_b[b] = 10*np.log10(S/out_noise)
            eff = 10*np.log10(np.sum(SII_W * 10**(np.clip(snr_b, -15, 30)/10)))   # bandgewichtet (Leistung)
            if eff > best[s]:
                best[s] = eff; best_dev[s] = di; dist[s] = r
                best_noise[s] = 10*np.log10(np.sum(SII_W * 10**(np.clip(snrn_b, -15, 40)/10)))
                sii[s] = np.sum(SII_W * np.clip((snr_b + 15)/30, 0, 1))
    # Winkelabstand benachbarter Sprecher, gesehen vom zuständigen Gerät (Sprecherzuordnung per DOA)
    min_sep = 360.0
    for di, dv in enumerate(devs):
        idx = np.where(best_dev == di)[0]
        if len(idx) < 2: continue
        az = np.sort(np.degrees(np.arctan2(seats[idx, 1]-dv[1], seats[idx, 0]-dv[0])) % 360)
        gaps = np.diff(np.r_[az, az[0]+360]); min_sep = min(min_sep, gaps.min())
    cost = n_dev * (DEVICE_BASE_COST + m["cost_fix"] + n_mics*m["cost_mic"] + (4 if radius > 60 else 0))
    return dict(people=n_people, dev=n_dev, mics=n_mics, radius_mm=round(radius*1000), mic=mic, noise=noise,
                worst=float(best.min()), p10=float(np.percentile(best, 10)), median=float(np.median(best)),
                worst_noise_snr=float(best_noise.min()), sii_worst=float(sii.min()), sii_med=float(np.median(sii)),
                max_dist=float(dist.max()), min_sep_deg=float(min_sep), cost=round(cost))

def epos(n_people, ext=0):
    rm = room(n_people)
    t = np.radians(np.arange(6)*60.0 + 30)
    base = np.stack([0.120*np.cos(t), 0.040*np.sin(t), np.zeros(6)], 1)    # 6 Mics auf 316x119-mm-Oval (Annahme)
    extg = geometry(4, 0.030)
    geoms = [base]; devs = [(0, 0, 0)]
    if ext >= 1: geoms.append(extg); devs.append((-rm["L"]/3, 0, 0))
    if ext >= 2: geoms.append(extg); devs.append((+rm["L"]/3, 0, 0))
    r = eval_config(n_people, len(devs), 6, 0.12, "EPOS", geoms=geoms, devs=np.array(devs, float))
    r.update(mic="EPOS", label=f"EPOS EXPAND 80" + (f" + {ext} Mic" if ext else ""), cost=None)
    return r

if __name__ == "__main__":
    res = []
    for people in (15, 30):
        for ext in (0, 1, 2): res.append(epos(people, ext))
    for people in (15, 30):
        for n_dev, n_mics, radius, mic in itertools.product((1, 2, 3, 4), (3, 4, 6, 7, 8), (0.035, 0.045, 0.060, 0.080), ("INMP441", "IM69D120")):
            if n_mics > MICS[mic]["max_per_esp"]: continue
            if n_mics in (7,) and radius < 0.045: continue
            for noise in ("NC35",):
                res.append(eval_config(people, n_dev, n_mics, radius, mic, noise))
        print("done", people, file=sys.stderr)
    json.dump(res, open("/home/claude/sim/results.json", "w"), indent=0)
    print(len(res))

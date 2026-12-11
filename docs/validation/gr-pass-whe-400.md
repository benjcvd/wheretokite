# Greece: pins, water zone, winds (WHE-400, 11 Dec 2026)

Scope: the 38 `GR.csv` rows (22 live, 16 more Pro). Windy / Windguru sweeps were done in WHE-201 and WHE-254 (50 markers, 18 matched or added, the rest left out with reasons in [gr-islands.md](gr-islands.md) and [gr-mainland.md](gr-mainland.md)); not redone.

## Fixed

| Spot | Problem | Fix |
|---|---|---|
| Nafplio (Karathona) | Hint said SE, so the build snapped the pin onto a ~50 m islet in the bay, 500 m from the beach; the zone was a tiny ring around it. Checked on the OpenStreetMap map (islet in the water, beach on the east shore of the bay). | The beach faces **west** into the bay. Hint now `W`: pin on the beach (37.5422, 22.8230, 30 m from the shore), zone follows 1.5 km of real shore, 0 flags in the audit. Notes unchanged (sources already there). Note: the app's direction before the fix was 97° (E), now 254° (WSW). |
| Golden Beach, Paros | Note said the meltemi is side-shore. | Spot guide ([surf-magazin Paros](https://www.surf-magazin.de/en/spots-and-areas/international/greece/windsurfing-on-paros-old-spots-in-new-splendour)) and a windsurf session report say it blows mostly offshore (flat, shallow). The pin faces S, so the engine already treats N as offshore; the note now says so, with a rescue-plan warning. Pin on the beach (30 m). Tier stays Pro. |

## Checked, left as is

- **Pins**: all 38 sit 0–81 m from the shore (most under 35 m); none in the sea or a harbour after the Nafplio fix. Apple Maps direction check agrees on 38 of 38.
- **Water zone**: `docs/water-zone-audit.py` flags 11 spots, all for one small spike (a jetty, gravel cape or river mouth: Fanes, Drepano, Astros, Elafonisi, Pounta, Kouremenos, Monolithos, Korfos, Kalafati, Lavrio, Vouliagmeni). None is a hairpin crossing land or a short/self-crossing line; the blue zone still hugs the shore. No picture needed, nothing odd left.
- **Winds**: N meltemi spots face N to NW (Marmari, Psalidi, Mastichari, Kremasti, Theologos, Pounta, Mikri Vigla, Amoudara): side- or onshore, right. East-facing ones (Kouremenos, Monolithos, Keros, Kalafati, Loutsa) get the meltemi side-offshore, as their notes say; Kalafati has the overland-wind ring set (N and W). Thermal / south spots (Epanomi, Raches, Anavyssos, Mavrovouni) face S, consistent with their sources.
- **Bans**: none encoded; no official source found. Unchanged.

## Not done / open
- Pins not re-checked on satellite one by one, only the odd ones (Nafplio, Golden Beach) on the OpenStreetMap map; web research limited to one search.
- Kalafati and Schinias remain single-source / contradictory on wind (already in the notes).

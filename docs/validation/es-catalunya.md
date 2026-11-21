# Validation: Catalonia (es-catalunya)

Card WHE-247, 21 Nov 2026. Method: [validation README](../../tools/spots/validation/README.md).
Past work, not redone: sector, pin and ban checks in [`TO_CONFIRM.md`](../../tools/spots/TO_CONFIRM.md#catalunya-catalan-rows-of-escsv)
(WHE-2, WHE-59, WHE-64, WHE-66, WHE-83, 27 Oct–2 Nov), the 70-spot Spain archive of WHE-213 (16 Nov).
This pass: Windy read again (both ways), a fresh source check on the spots whose rules matter most, one spot added.
14 web searches. **Pins were not re-judged**: they wait for the pin fix WHE-245 (about 30 spots sit 100–270 m inland, listed in `docs/validation/pins-cat-med.md`).

## Spots (33 rows: 10 free, 9 Pro, 14 archived)

| Spot | Verdict | Why / sources |
|---|---|---|
| Sant Pere Pescador (free) | ok | Several schools on the beach (Escuela Española KiteSurf, Kite Experience, Sant Pere Kite: [Yumping](https://www.yumping.com/en/kitesurfing/escuela-espanola-kitesurf-sant-pere-pescador--e19665057)); school page says the zone has run since 2005, high season June–September (La Ballena Alegre). 2026 council page not read: the Catalan water agency profile points to ca.santpere.cat/la-platja.html. Pin 270 m inland: WHE-245. |
| Empuriabrava – La Rubina (Pro) | ok | Zone near Roses; council allowed controlled kiting from 2005 ([bibgirona.cat](https://bibgirona.cat/assets/documents/000/028/767/4-1116927210-20050524.pdf)); same beach Windy calls "Roses". |
| L'Estartit – Gola del Ter (free) | ok (earlier) | Kite concession at La Pletera, sources in TO_CONFIRM. Pin 150 m inland: WHE-245. |
| Pals (free) | ok (earlier) | Tourist office restricts kites 1 Jun–30 Sep. |
| Platja d'Aro (Pro) | ok, one source | Spot guide: garbí cross-shore, quieter by the Ridaura mouth ([guide](https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/platja-d-aro-costa-brava-barcelona-spain.html)). No school or zone on the beach (searched again). Stays Pro, ban 1 Jun–30 Sep kept (worst case). |
| Malgrat de Mar – La Pomareda (Pro) | ok | Municipal kite zone, authorised 1 Jun–30 Sep, 30 m safety distance from the channel ([council normativa](https://issuu.com/ajmalgrat/docs/normativa_zona_kitesurf_ang), undated); Club Esportiu de Kitesurf Malgrat on the council's club grants list; Kite & Paddelsurf Center school ([Yumping](https://www.yumping.com/en/water-sports/kite-paddelsurf-center-catalunya--e19679852)). New 2026 beach ordinance (BOP) not read in full. |
| Vilassar de Mar, Montgat, Badalona (Pro) | ok (earlier) | No kite zone; Pro on Windy 4–5 stars. Vilassar guide page: garbí works at Premià's Llevant beach next door. |
| Barcelona – Nova Mar Bella (Pro) | ok | City page: kiting banned in the bathing zones 1 Jun–30 Sep, and in boat channels ([barcelona.cat](https://barcelona.cat/en/what-to-do-in-bcn/bathing-and-beaches/sport-beach/surfing)). Ban encoded. |
| Castelldefels (free) | ok (earlier), hours unconfirmed | Weekday 15–19 h zone from WHE-66. Searched the council again: no 2026 page found; hours must be re-checked each spring. |
| Segur de Calafell, Cambrils (free) | ok (earlier) | No summer zone found (WHE-2); ban kept. |
| L'Hospitalet de l'Infant (Pro) | ok | Guide says kiting is banned in high season and the council opened a marked zone on the Arenal beach (undated, [salou.com](https://www.salou.com/en_GB/news/art/council-enables-area-practice-kite-beach-el-arenal-lhospitalet)); 2025 council pages mention no kite zone. Ban kept. |
| Riumar, El Trabucador, Eucaliptus, Sant Carles de la Ràpita (free) | ok | Ebre Surfers school at Riumar and Trabucador ([CheckYeti](https://www.checkyeti.com/en/d/3662/27872)); 3Cat: Riumar gets the morning mestral, Trabucador the afternoon garbí ([3Cat](https://www.3cat.cat/3catinfo/la-barra-del-trabucador-un-paradis-per-surfejar-i-gaudir-de-la-posta-de-sol/noticia/3366781/)). No official summer rule found (searched again); notes say check the signs. |
| Sant Antoni de Calonge (**added**, Pro) | added | Windy 5 stars. Beach `osm:r8277307`, faces 141°, Apple Maps agrees. Spot guide: freeride in light garbí, cross-onshore when it backs south, beach-break above 15 kt ([guide](https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/sant-antoni-costa-brava-barcelona-spain.html)). No school or zone found; ban 1 Jun–30 Sep like its neighbours. 4 km from La Fosca (archived). |
| 14 archived rows | unchanged | Torredembarra; La Pineda; Palamós (La Fosca); Calafell; Salou (Platja de Llevant); L'Almadrava (Vandellòs); L'Ampolla (Platja de l'Arenal); Punta del Fangar (Ebro delta); Vilanova i la Geltrú (La Farola); Creixell; Altafulla; Barcelona – Barceloneta; Sant Martí d'Empúries; L'Escala (Platja dels Riells). Archived by WHE-213 (Lead). See the question below. |

## Windy, both ways (hovered as a visitor, 21 Nov)

33 Catalan kite markers: 8 in the Gulf of Roses to Palamós, 10 from Blanes to Vilanova, 4 around Calafell,
11 from Salou to the Ebro delta. Same 33 as the 1 Nov read (WHE-83). Matched to a row of ours: 30. Added: 1. Left out: 2.

| Windy marker (stars) | Ours |
|---|---|
| Roses (5) | Empuriabrava – La Rubina |
| St. Pere Pescador, Sant Martí d'Empúries, Riells, L'Estartit, Pals, Platja d'Aro (5) | same names (Sant Martí and L'Escala archived) |
| **Sant Antoni (5)** | **added (Pro)**, Sant Antoni de Calonge |
| Blanes (5) | **left out**: the spot guide's Blanes page says the beach is only good for a quick windsurf, kite sessions are better next door; 1.5 km from Malgrat – La Pomareda |
| Malgrat (5) | Malgrat de Mar – La Pomareda |
| Premià (5), Vilassar (5) | Vilassar de Mar; **Premià left out**: same beach, Llevant beach 884 m from Vilassar (the pipeline flags it) |
| Montgat, Badalona, Mar Bella, Barceloneta, Castelldefels, Vilanova | match (Barceloneta and Vilanova archived) |
| Segur de Calafell, Calafell, Creixell, Altafulla | match (last three archived) |
| La Pineda, Salou | match (both archived) |
| Cambrils, L'Hospitalet de l'Infant | match |
| L'Almadrava (3), L'Ampolla (3), Punta del Fangar (1) | match (all archived) |
| Riumar, Playa del Trabucador, Trabucador | Riumar, El Trabucador, Eucaliptus (the two Trabucador markers are one water) |
| St. Carles de la Ràpita | match |

Ours not on Windy: Platja dels Eucaliptus (same water as the Trabucador markers). Roses Pueblo (guide: "only for diehards",
windsurf scene) has no Windy marker of its own and was not added.

**Gap:** none; Windy has 33 and we cover all 33 places (19 active, 14 archived). The real question is the archived ones.

## For Ben
The 14 archived rows include places Windy rates 4–5 stars and that sit on the Barcelona–Tarragona coast riders know:
Salou (5), L'Escala (5), Sant Martí d'Empúries (5), Barceloneta (5), Palamós – La Fosca (5, you made it Pro on 2 Nov),
Calafell (4), Altafulla (4), La Pineda (4). They were archived on 16 Nov as "doubtful secondary" spots, mostly because
no school or zone was found and a summer ban applies. Under the 4 Nov rule Windy-rated markers come in as Pro. Do you want any back?

# Spots to confirm locally

Questions the curation agents could not settle from the web or the maps. Answer what you
know; fixes go in the country CSV (see README.md), then rebuild. Remove a line once settled.

Wave 2 (Italy, Adriatic, Greece, Black Sea, Cyprus, Nordics, Baltics, Central Europe) was
curated **without web verification** (knowledge + OpenStreetMap + Apple Maps checks): a
second pass with web research is worth doing.

## France — Channel / Atlantic (FR-atlantic.csv)
- Oléron – La Perroche: summer ban reported by guides only (WHE-110, 2026-11-05), no town order found; kept in notes, not encoded.
- Charente-Maritime (WHE-110): Ré tip and Oléron west-coast wave spots on Windy (Lizay, Baleines, Grignon, Les Palles, Grand Village, Côte Sauvage) left out: only surf sources, see docs/validation/fr-charente.md. Oléron – Gatseau is thin (one directory listing).
- Gironde (WHE-109, settled 4 Nov, worst case): La Hume stays closed Oct–Nov (town order cited
  by the school, text not found); Le Bétey stays closed Jul–Aug (State guide: only the Andernos
  kite channel in season); Les Arbousiers closed before 19:00 in Jul–Aug (State guide, 2020);
  Claouey: archived then, back as Pro in WHE-599.
- French Atlantic, Basque coast to the Loire: re-reviewed 25 Dec 2026 (WHE-599), see
  [report](../../docs/validation/complete-fr-southwest.md). It replaces the older Hendaye, Hourtin, Claouey,
  Grand Crohot, Montalivet and Barbâtre lines in this file. Settled: Hourtin's kite zone is open all year (State order 2014, art. 3-8);
  Hendaye closed 1 May-8 Nov (order 2026-DAGR-0390); Les Sables-d'Olonne banned all year.
  Assumed, worst case: Les Sableaux closed 15 May-15 Sept (club says "to be confirmed");
  Châtelaillon closed before 19:00 from 15 June to 15 Sept (order quoted by a guide, text not found).

- Cotentin west (WHE-116): no municipal or préfecture kite order found for any of the 7 spots, so no `banned` rule is encoded; Vauville (dune nature reserve), Utah Beach (shellfish beds) and Agon / Jullouville summer limits are worded in `notes` with "check the town hall". Jonville / Réville, once left out as uncertain, is now in as Pro (Windy marker, 3 stars, one tourist-guide source): the pin is the OSM beach "Plage de la Vierge" (Réville village beach, faces SSW; hint corrected E → S in WHE-542, because the E hint made the build snap the pin 900 m west onto a creek-mouth spit), to be checked by a local. See docs/validation/fr-cotentin.md.

- Côte d'Opale north (WHE-119, 2026-11-05): Dunkerque summer kite zone (500 m west of Terminus post, 1 Jul–31 Aug) is from a local guide only, prefectoral text not found: kept in notes. Gravelines PFP rules come from the 2024 mayor's order (check 2026). Les Hemmes de Marck pin is still a hamlet node (Apple direction disagrees; OSM N kept). Dunkerque Digue du Braek (Windy 1 star, port sea wall) left out: no OSM element for the riding place. Calais – Blériot-Plage has thin kite sources.
- Hillion – Bon Abri: limits of the Baie de Saint-Brieuc nature reserve for kites.
- Settled (WHE-108, worst case, see [report](../../docs/validation/fr-basque-landes.md#calls-made-under-the-2-nov-rule-look-it-up-else-assume-the-worst)):
  Anglet – La Madrague no kiting during lifeguard hours 13 Jun–15 Sep (kite order 2023/592 not online);
  Contis archived (one source).
  Soustons lake not added (association says kiting too dangerous).
- Lac du Der, Lac d'Orient, Lac de Madine: club rules (KDA, AWA / Flysurf10, AKL).
- La Baule: settled 2026-11-05 (WHE-111): Plage Benoît stays (flat banks at low to mid tide, rideevolve guide); summer access is only the K13 channel at the Pornichet border (Pornichet order ARR2026-212), so the summer ban stays. The La Baule 2016 order was a 404: find the current one if possible.
- Pays de la Loire / Vendée (WHE-111): 12 Windy markers left out, see docs/validation/fr-loire.md. Revive if a school page names the beach: Barbâtre (Noirmoutier), Les Générelles (La Tranche), Les Conches, Sauveterre. Archived: Notre-Dame-de-Monts. Summer rules for Fromentine, La Tranche, Pen Bron and Saint-Brevin come from guides only: no order found.

- Lac du Der, Lac d'Orient, Lac de Madine: club rules (KDA, AWA / Flysurf10, AKL). Lac du Der checked in WHE-120 (2026-11-05): the 15 Jun-15 Sep red zone comes from a club Facebook snippet only, no RPP or town text found; kept in notes, not encoded.
- La Baule: main launch at Plage Benoît, or nearer the Le Pouliguen étier?
- Weak pins (snapped from a village / street): Landéda – Sainte-Marguerite, Cherbourg – Collignon, Jullouville,
  Les Arbousiers (bus stop beside the beach; Navarrosse fixed in WHE-108).

- La Baule: main launch at Plage Benoît, or nearer the Le Pouliguen étier?
- Weak pins (snapped from a village / street): Landéda – Sainte-Marguerite, Cherbourg – Collignon, Jullouville,
  Les Arbousiers.
- Normandy to Dunkirk (WHE-601, 2026-12-25), all settled, see docs/validation/complete-fr-channel.md. The pins of Hemmes de Marck, Pointe aux Oies, Cayeux and eight others are now on the beach. Worst-case calls: Barfleur, Hatainville, La Mondrée and Audresselles are `archived` (only offshore winds or "bravest only" described); Mers-les-Bains and Mont-Saint-Michel left out. Summer closures at Urville, Cabourg, Houlgate, Asnelles and Trouville come from guides only: a line in `before_you_go`, no `banned`. This replaces the older lines on Wimereux town, Ambleteuse, Audresselles, Jonville and the weak pins of this coast.
- Côte d'Opale south / Baie de Somme (WHE-118, 2026-11-05): summer kite zones at Berck, Le Touquet, Hardelot, Cayeux come from FFVL sheets and guides only, no arrêté found, so none is encoded in `banned` (docs/validation/fr-opale-s.md). Wimereux town beach, Ambleteuse, Audresselles, Baie de la Canche and Hourdel left out (same shores as spots we have, or no launch).
- Ouistreham Riva-Bella: separate spot from Merville. Settled 2026-11-06 (WHE-117): 5 km apart, other water, own school (La Clinique de la Planche), low tide only.
- Left out as uncertain: Les Sables-d'Olonne, Jonville / Réville, Saint-Germain-sur-Ay,
  Locmariaquer, Le Rohu, Kerguelen, La Palue, Dunkerque Digue du Break, Cap-Ferret ocean
  beaches, Capbreton / Hossegor, Moisson-Lavacourt.

## France — Mediterranean (FR-mediterranean.csv)
- Settled (WHE-598, 25 Dec, [report](../../docs/validation/complete-fr-med.md)): Pont des Basses now sits by its own car park;
  Marseillan (Maldormir) moved off the canal; Carteau, Pinarellu and Les Aresquiers re-pinned. Left-out markers of WHE-95, 103
  and 104 rechecked: most are now Pro. Reported summer closures with no official text (Figari, Pampelonne, Gigaro, Bodri,
  Plage d'Argent, Richelieu, La Ciotat – Grande Plage) are "Before you go" lines, not bans.
- Still open: La Nautique (no mapped launch outside the marina) and Lac de Jouarres (build pins it on the canal), both archived;
  Lac du Der's 2018 police rules not readable, so the red-zone closure stays a warning.
- Bonifacio – Balistra: still kited since the school closed in 2023? Settled 2026-11-05 (WHE-104): Windy marker (4 stars) and unplug-kitesurf.com page still list it, stays Pro; school closure not confirmed either way.
- Corsica (WHE-104, 2026-11-05): Figari bay "closed to kites in summer" (vvanat.fr, single blog) and Lozari "no kiting in summer" (kite-and-windsurfing-guide.com) have no official text: kept in notes, no ban encoded. 16 Windy-only Corsica markers (Palombaggia, Tizzano, Propriano, Macinaggio, Saleccia, L'Ostriconi...) not added yet, no kite source found: see docs/validation/fr-corse.md.
- Weak pins (bus stop / place node): Narbonne – La Nautique and Ganguise re-pinned (WHE-95).
  Settled 2026-11-05 (WHE-97): Carnon – Petit Travers now sits on the OSM kite-zone area; L'Espiguette stays on the
  restaurant node at the main car park (the beach polygons are long relations with centres 1.5 km away).
- Camargue and Provence (WHE-102, 2026-11-05): the summer bans on Marseille – Pointe Rouge and Fos – Le Cavaou
  (about 15 Jun–15 Sep) have no official text I could find (a blog cites a 2020 prefectoral order for Marseille, a
  kite guide says Cavaou's signs show no dates). Worst case applied: bans stay, wording in notes says unconfirmed.
  Saintes-Maries Plage Est restored as Pro. Left out: Saintes-Maries "Wave" (west of the harbour, no source names
  the beach), Les Renaires (Côte Bleue rocks, no source), Plage Olga (town beach on the Carteau bay).
- Montpellier coast (WHE-97, 2026-11-05): Le Boucanet's 1 Jun–15 Sep closure and the 2014 La Grande-Motte order
  (n°156) come from guides only, no official page found: kept in notes, no ban encoded. Palavas-les-Flots, Étang du
  Ponant and Étang de l'Or (Windy markers) left out, reasons in docs/validation/fr-montpellier.md.
- Settled (WHE-96, 3 Nov, [report](../../docs/validation/fr-thau.md)): Marseillan stays at Maldormir
  (the launch the spot guides name). Frontignan – Étang d'Ingril archived: free kiting suspended,
  schools only (Hérault Tourisme; ActuNautique June 2026; earlier order premar 318/2023).
- Frontignan sea side / Les Aresquiers: added as Pro (WHE-125, Windy rule). Position of the official kite zone (Aresquiers end vs west end of Frontignan-Plage) still unsettled; note tells riders to check the town's beach rules.
- Sète – La Corniche (Windy marker): added as Pro once the build kept different-water spots apart (WHE-127).
- Mèze – La Pinède: the school is at Le Taurus / Plage du Thalassa; "La Pinède" is unconfirmed. Not renamed (id).
- Leucate, not added (no reliable OSM position, possibly duplicates): La Mine (likely = Le Goulet),
  Les Pilotis (Port Leucate?), the west shore of the Étang de Leucate near Salses.
- Not added as duplicate: Argelès-Plage (= Le Racou).
- Pin check (WHE-59): Parc des Dosses on the beach, direction matches.
- Le Barcarès Les 3 Colonnes: pin on the beach element, 680 m from an old community GPS (7 years). Same beach, left as is.
- Leucate Le Goulet: pin is the spot's camper-van car park, about 200 m from the lagoon. No beach or kite feature is
  mapped on that shore, so nothing better to point at; the forecast grid is kilometres wide, so it reads the same wind.

### Narbonne to Agde, settled without Ben (WHE-95, 2026-11-04, rule of 2 Nov)
- Lac de la Ganguise: archived. VNF says a prefectoral decree bans kitesurfing on the lake.
- Sérignan – La Grande Maïre: archived. No kite school or kite guide found, not on Windy.
- Gruissan – Les Chalets: Étang du Grazel side removed (kiting reported banned by town decree; text not found).
- Narbonne – La Nautique: harbour-node pin kept (no beach mapped nearer; same forecast cell).
- Not added: Cap d'Agde Richelieu (4 km from La Tamarissière), Lac de Jouarres (minor lake).
- Report: [fr-narbonne](../../docs/validation/fr-narbonne.md).
- Étang de La Palme pin checked (WHE-296, 2 Dec): `osm:n4299104622` ("Kitesurf Spot La Palme") is on the sandy dyke between the lagoon (west, shore about 40 m) and the salt pans (east). That matches the launch the tourist leaflet describes (strip between the salt works and the lagoon, launch straight from the water; [leaflet](https://crtlr.media.tourinsoft.eu/upload/Les-Sports-de-glisse---Les-spots-de-La-Palme.pdf), [Unplug](https://www.unplug-kitesurf.com/spots/etang-de-la-palme-france)). Kept. It can look inland on a base map that draws the salt pans as land. Plage du Rouet (`r16197672`) is the sea beach east of the lagoon, not an option. W hint kept: lagoon lies west of the dyke, Apple Maps agrees.

## Spain outside Catalonia / Portugal (ES.csv, PT.csv)
- Mar Menor: rules after the lagoon's environmental crisis.
- **Fuerteventura – Sotavento (WHE-578, 23 Dec, settled by Ben)**: confirmed on OSM ("Laguna de Sotavento" NW of the bar) and by two sources (kite-and-windsurfing-guide.com: small lagoon fills at high tide, kite teaching area; sportif.travel Risco del Paso guide: sheltered shallow lagoon only at certain times, sandbank divides lagoon and open sea). Row is now two-sided: ocean side (SE, 131°) and lagoon side (NW, 310°). No tide rule: `tide` is per spot, so it would zero the ocean side at low tide; the dry-lagoon case is covered by a "Before you go" line only. Open: per-side tide rule needs code (card for the Lead). Picture: docs/review/whe-578/sotavento-lagoon.jpg.
- **Dakhla PK25 (WHE-578, 23 Dec)**: left unchanged. The row is on the spit tip; the camps' lagoon is on its west side (W, 266°) and the sources (kite-and-windsurfing-guide.com: lagoon, cross-offshore, Speed Spot offshore at low tide; a second guide calls the lagoon wind side-shore from NE) name no other launch shore. The east side is a small inlet with no source naming it as a launch. Speed Spot warning kept. Picture: docs/review/whe-578/dakhla-pk25.jpg.
- Mallorca – Pollença: zone at Can Cullerassa? Settled 2026-11-03 (WHE-94): no kite-zone source for it (only a windsurf beach), pin stays on Sa Marina. Details in docs/validation/es-balears.md.
- Embalse de La Loteta: settled 2026-12-25 (WHE-594). Pin moved to the club's south launch; archived while the reservoir is at 5.8 %. Set the tier back at about half full.
- Huelva summer zones. Settled 2026-11-05 (WHE-101): no source for any Huelva kite zone or summer dates (the old Casita Azul "restricted from 15 Jun" claim was unsourced and is removed); notes say keep clear of bathers, no `banned`. Details in docs/validation/es-huelva.md.
- **Spain gap pass vs Windy (WHE-92, settled without Ben)**: El Cotillo stays out (retry 6 Nov: La Concha pin faces SW, so N/NE winds would be offshore; no safe pin for the kite area). Not added, unclear = no: Zahara de los Atunes,
  Conil, Cullera, Zarautz / Basque coast, Formentera (Ses Illetes closed May-Oct per spain.info), Ibiza Cala Martina (Nov-May only),
  Fornells (5 km from Cala Tirant), Mazarrón / Cabo de Palos / Águilas. Sources and reasons: docs/ES_COVERAGE_GAPS.md.
- **Canaries second look (WHE-133, 6 Nov, settled without Ben)**: Ketchup, Güímar (Puerto de Güímar), La Santa and La Garita (Arrieta, Lanzarote) stay out: only one kite guide each (kite-and-windsurfing-guide.com), no school or town page naming them as kite spots; Güímar is a 35 km fallback with a tight launch, La Santa is a surf break with a lagoon for beginners, La Garita is an exposed beach with a surf point (best surf wind W). Maspalomas / Faro stays out: the same guide says police have stopped kiters inflating there and windsurf is the only officially allowed sport; no official text found. Unclear = no. El Cotillo: see WHE-92 above. Details in docs/validation/es-canarias.md.
- **Canaries third pass (WHE-589, 24 Dec, settled without Ben)**: El Cotillo added as Pro (La Concha / Los Lagos, kitejungle + kite-and-windsurfing-guide + fuerteventuraplayas, IKO schools teach there). Maspalomas, Güímar, La Santa, La Garita, Ketchup: final no (reasons in [the report](../../docs/validation/es-canarias.md#third-pass-whe-589-24-dec)). Pozo Izquierdo: the Santa Lucía beach ordinance makes the bay windsurf-only in 10 kt or more and allows kitesurf in the Salinas zone, so the earlier hearsay was half right; not `banned`. Costa Teguise: Teguise beach ordinance (press summary, 2012) says no kitesurf at Los Charcos; hedged in Before-you-go, not `banned` (no official text read). La Palma, La Gomera, El Hierro: no Windy kite markers. Satellite look at every pin still open.
- Left out (Ibiza and Formentera re-checked 2026-11-03, WHE-94: kiting Nov–May only, no school, Ses Illetes banned May–Oct, stays out): Ibiza, Basque Country, Embalse del Ebro, Lo Pagán, El Saler, Patacona, Cullera,
  Fornells, El Cotillo.
- **Algarve validation (WHE-168, 14 Nov, settled without Ben)**: Alvor pin stays on the lagoon (schools use a boat to a lagoon sandbar or a boardwalk from the car park; no source for the "sandspit by the dunes"). Ria Formosa: no `banned` (ICNF zoning table unreadable, old navy ban undated): notes tell riders to ask the Capitania de Faro / ICNF. Praia de Faro moved to Pro (no kite school, one lagoon-side source). Added Pro: Altura, Monte Gordo, Sagres Tonel and Martinhal, Carrapateira Bordeira and Amado. Left out (no kite source, unclear = no): Cordoama, Luz, Praia da Rocha, Praia de Alvor, Salgados, Albufeira, Vila Real de Santo António, Vale Figueiras, Ferragudo (sheltered, poor water, no safe pin), Culatra, Armona, Santa Luzia. Details in docs/validation/pt-algarve.md.
- Portugal pass (2026-10-22), still open:
  - Porto Santo: really famous for kiting? Pinned on Praia da Fontinha (middle of the 9 km
    beach); no source says where people launch.
  - Alvor: launch on the inner east shore facing W (pinned, 1 km W of the village) or on the
    sandspit across the mouth?
  - Ria Formosa (Faro, Fuseta, Cabanas): is the old navy kite ban (press, ~2008) still in force,
    and is there an official kite zone today? Nothing official found, so no `banned`.
  - Lagoa de Óbidos: pinned on the sailing club, not the summer kite zone. Fine?
  - Martinhal (flat but offshore in the usual N wind) and Tróia / Comporta (one weak source):
    worth a row? Left out. Azores, Madeira main island, Foz do Arelho (= Óbidos), Figueira da
    Foz, São Martinho: left out, no kite reputation found.
  - Windy cross-check (2026-10-22) added Alcochete and Manta Rota (basic), Matosinhos and Santa
    Cruz (pro). Alcochete: is `not-low` right on the Tagus flats? Matosinhos: official summer
    ban dates? Santa Cruz: launch pinned at Praia do Mirante, right? Windy also lists Figueira
    da Foz, Carcavelos, Sesimbra, Tróia, Vila Nova de Milfontes (mostly surf; left out).

- **Portugal third pass (WHE-591, 24 Dec, settled without Ben)**: details in docs/validation/pt-pass3.md. Tróia added as Pro (Bico das Lulas, Atlantic side; two guides, no named school). Ponta dos Corvos and Figueira da Foz final no (one guide each; Figueira is a surf break). Óbidos: only official text is Peniche edital 301/2011 (open-sea navigation banned, season editais promised); no kite ban text, no `banned`. Murtosa re-pinned on Cais do Bico marina.

- **Portugal north and centre validation (WHE-166, 12 Nov, settled without Ben)**: details in docs/validation/pt-north-centro.md.
  Aveiro – Praia da Barra archived (no kite source). Matosinhos and Óbidos summer bans stay in notes only: two guides each, no
  Capitania or câmara text found. Baleal: guides' "Baleal Bay" is the south bay, our pin is the north side; kept, no source says it
  fails. Left out: Espinho and Figueira da Foz (cannot pin one beach), Afife, Maceda, Pedrógão, Nazaré Norte (surf).
  Added as Pro: Foz do Douro, Âncora, Furadouro, Estacas (Costa Nova ria), Praia da Vieira.

## Catalunya (Catalan rows of ES.csv)

### Settled without Ben (WHE-2, 2026-11-02, rule of 2 Nov: look online, else assume the worst)
- **Summer bans**: all stay. No town page, Capitania notice or beach plan shows an authorised summer kite zone at
  Sant Carles de la Ràpita, Segur de Calafell or Cambrils (searched in Catalan and Spanish; only school listings and
  forecast pages). Roses: the summer zone is La Rubina (Castelló d'Empúries), already in the catalogue with no ban
  (council allowed controlled kiting there from 2005, bibgirona.cat press archive; kite-and-windsurfing-guide "Rubina").
- **Torredembarra**: archived. No school, club, marked zone or Windy kite marker (WHE-83); the only trace is a
  user-made forecast point on windy.app. Creixell (3 km) and Altafulla (4 km) cover the same beach and winds.
- **El Prat, Can Camins**: not added. Only swimming/windsurf listings (wildopenwater.com) and a sailing club forecast
  point; no kite school, zone or rider report found.
- **Punta del Fangar**: pin kept (sea side + bay side, directions agree). No school or zone found (schools ride at
  Trabucador / Punta de la Banya, terresdelebre.travel); the app note now says so.
- **Badalona**: pin verified on the beach Platja Pont del Petroli (`osm:r2154291`, 41 m from the old pin), now
  locked to that element instead of a name search. No kite-specific source for the pier itself.
- **Sant Pere / Empuriabrava / L'Estartit in Tramontana (WHE-64)**: sectors unchanged. Windsurf guides say
  Tramontana is side-shore at Sant Pere and ridden by experienced riders (surf-magazin.de "Sant Pere Pescador",
  waterwind.it "San Pere Pescador"); no kite school or kite source says NNW (side-off) is ridden. N already counts as
  cross-shore on Sant Pere's east-facing beach; widening the sector would score side-off gusts as rideable.
  Empuriabrava (faces SSE) and L'Estartit stay side-off in N/NNW.

### Barcelona → Ebro delta check (WHE-66, 2026-11-01)
- **Castelldefels**: the council's summer zone is open weekdays 15–19 h only (2026), closed weekends and holidays.
  The app now scores 0 outside 15–19 h from 1 Jun to 30 Sep, but it can't block weekends yet (code card for the Lead).
  Hours were 16–20 h in 2024: re-check each spring.
- **Ebro delta (Riumar, Trabucador, Eucaliptus)**: no official summer rule found (no council, park or Capitania page),
  only schools ("signposted zones, no restrictions") and one guide saying Riumar is closed to kites in summer.
  No ban encoded; notes say "check the signs". Do you know if Riumar is ridable in July–August? (a) yes, leave as is
  (recommended if you've seen kiters there in summer); (b) add the 1 Jun–30 Sep ban.
- **L'Hospitalet de l'Infant**: the council once opened a marked kite zone on Platja de l'Arenal (undated article,
  https://www.cambrils.com/es_ES/noticia/arte/ayuntamiento-habilita-zona-practica-kitesurf-playa-arenal-lhospitalet).
  Summer ban kept until a current official page says it still runs.
- Not added: Cubelles / Cunit (under 5 km from Segur de Calafell, same beach and winds), Garraf (small cove, no kite
  reputation found), Sitges (no school or zone found). Tell me if any of them deserves its own row.

### Full validation (WHE-246 / WHE-247, 21 Nov 2026, settled without Ben): docs/validation/es-catalunya.md
- **2026 summer zones**: a school-side guide ([wearerbels.com](https://wearerbels.com/zonas-kite-catalunya.html)) lists the only legal summer kite zones: La Rubina, Sant Pere (two channels), L'Estartit, Malgrat, Castelldefels, and Riumar + El Trabucador as open all year. No official text found; used as a second source only, so every summer ban stays as is.
- **Riumar summer question** (above): answered by that guide and the schools, no seasonal ban; kept without ban, notes say check the signs.
- **Windy Pro additions** (4 Nov rule): Blanes – s'Abanell and Sant Antoni de Calonge added (one guide each, no school). Premià not added: same beach as Vilassar (884 m).
- **Archived in bulk on 16 Nov (WHE-213) and now back to Pro** because each has a kite spot page or school listing and a Windy marker: Palamós (Ben, 2 Nov), Sant Martí d'Empúries, L'Escala, Calafell, Creixell, Altafulla, Vilanova, L'Ampolla, L'Almadrava, Salou, La Pineda (the build decides which survive the 2 km rule). Stay archived: Torredembarra, Barceloneta, Punta del Fangar.
- **Do you know**: Blanes, Sant Antoni and the revived Maresme / Tarragona beaches are off-season only (summer ban). If you'd rather keep thin spots out of the app, say so and I archive them again.

### Complete review (WHE-594, 25 Dec 2026, settled without Ben): docs/validation/complete-es-catalunya.md
- **Palamós**: La Fosca (a cove with moorings) archived, replaced by Platja Gran (guide, 2021 Formula Kite regatta, lets-kite, Windy). Same summer ban. This follows your 2 Nov call to keep Palamós.
- **Re-pinned on open sand**: L'Hospitalet, La Pineda, Badalona, Calonge, Sant Martí d'Empúries, La Rubina.
- **Castelldefels**: also closed 14 Aug and 19-30 Sep (Mojokite's 2026 notice). Dates change every year: re-check each spring.
- **La Estanca de Alcañiz** added as Pro (cierzo; two sources plus the Ebro water authority's 2026 rules).
- **Not added, unclear = no**: Roses town, Santa Margarita, El Riuet (nature park), Port Olímpic, Miami Platja, Caspe, Yesa.

### Checked, for the record
- Settled (Ben, 2026-11-02): Palamós (La Fosca) moved to pro, not archived. El Trabucador (mid-bar pin) and the
  Sant Pere Pescador pin both stay as they are (WHE-59).
- Not added as duplicates (< 2 km, same beach and direction): Blanes – S'Abanell (= Malgrat – La Pomareda, Tordera
  mouth), Roses town beach (2 km from Empuriabrava – La Rubina).
- Pin check (WHE-59, 2026-10-27 and 31, OSM reverse lookups; Overpass down): Sant Martí d'Empúries, L'Escala, Pals,
  Riumar, L'Ampolla, Punta del Fangar all on the beach or promenade, 14-80 m from the water, directions match.
- Platja dels Eucaliptus: was a mapper's point 270 m inland (campsite); now on the beach sand area `osm:r14500385`,
  90 m from the water, same direction (151°).
- L'Estartit pin moved from the kite school's shop (a street 270 m inland) to the beach `osm:r1692854`, centre at
  La Pletera, where the kite concession is.

## Catalonia vs Windy (WHE-83, 2026-11-01)
Windy kite layer read as a visitor (names and stars only, no pins copied): 33 Catalan markers. We have 32 rows.
Every Windy name maps to one of our spots except Blanes, Premià and Sant Antoni, which failed the two-source bar.
**Nothing added.** Stars are Windy's "popularity", not a kite source.

| Windy name (stars) | Our spot (tier) | Verdict |
|---|---|---|
| Roses (5) | Empuriabrava – La Rubina (pro) | Same place: the official zone near Roses is La Rubina (kite-and-windsurfing-guide "Rubina"; Yumping school listings). Not added. |
| St. Pere Pescador (5) | Sant Pere Pescador (basic) | Match |
| Sant Martí d'Empúries (5) | Sant Martí d'Empúries (pro) | Match |
| Playa de Riells (5) | L'Escala (Platja dels Riells) (pro) | Match |
| L'Estartit (5) | L'Estartit – Gola del Ter (basic) | Match |
| Pals (5) | Pals (basic) | Match |
| Sant Antoni (5) | Palamós (La Fosca) (pro), ~4 km | Same bay. One kite source only (kite-and-windsurfing-guide: Sant Antoni beach, best in light garbí). Not added (settled, Ben 2026-11-02). |
| Platja d'Aro (5) | Platja d'Aro (pro) | Match |
| Blanes (5) | Malgrat de Mar – La Pomareda (pro) | Re-checked: no school, club or zone in Blanes itself; the school and municipal zone are in Malgrat, across the Tordera mouth. Still a duplicate. |
| Malgrat (5) | Malgrat de Mar – La Pomareda (pro) | Match |
| Vilassar de Mar (5) | Vilassar de Mar (pro) | Match |
| Premia (5) | Vilassar de Mar (pro), ~2 km | Next-door beach, no kite school or zone found. Not added. |
| Montgat (4) | Montgat (pro) | Match |
| Badalona (5) | Badalona (pro) | Match |
| Mar Bella (5) | Barcelona – Nova Mar Bella (pro) | Match |
| Barceloneta (5) | Barcelona – Barceloneta (pro) | Match |
| Castelldefels (5) | Castelldefels (basic) | Match |
| Vilanova (4) | Vilanova i la Geltrú (La Farola) (pro) | Match |
| Segur de Calafell (5) | Segur de Calafell (basic) | Match |
| Calafell (4) | Calafell (pro) | Match |
| Creixell (3) | Creixell (pro) | Match |
| Altafulla (4) | Altafulla (pro) | Match |
| La Pineda (4) | La Pineda (pro) | Match |
| Salou (5) | Salou (Platja de Llevant) (pro) | Match |
| Cambrils (5) | Cambrils (Platja del Regueral) (basic) | Match |
| L'Hospitalet de l'Infant (5) | L'Hospitalet de l'Infant (pro) | Match |
| L'Almadrava (3) | L'Almadrava (Vandellòs) (pro) | Match |
| L'Ampolla (3) | L'Ampolla (Platja de l'Arenal) (pro) | Match |
| Punta del Fangar (1) | Punta del Fangar (pro) | Match |
| Riumar (5) | Riumar (basic) | Match |
| Playa del Trabucador (5), root of the bar | Platja dels Eucaliptus (basic) | Match (schools teach at the root) |
| Trabucador (4), mid-bar | El Trabucador (basic) | Match |
| St. Carles de la Ràpita (5) | Sant Carles de la Ràpita (basic) | Match |
| (none) | Torredembarra (archived) | Ours only. Archived in WHE-2: no kite source, 3–4 km from Creixell and Altafulla. |

Questions:
- **Palamós bay**: settled (Ben, 2026-11-02): La Fosca stays, moved to pro. Sant Antoni de Calonge not added.
- **La Rubina**: it's the official summer zone kiters call "Roses", and it works in easterlies when Sant Pere is
  side-off. Promote it from pro to free? (recommended: yes)
- Sources: https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/rubina-costa-brava-barcelona-spain.html,
  https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/sant-antoni-costa-brava-barcelona-spain.html,
  https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/palamos-costa-brava-barcelona-spain.html,
  https://en.yumping.com/water-sports/kite-paddelsurf-center-catalunya--e19679852

## Morocco (MA.csv)
- Lassarga: our row is the lagoon shore, but guides describe "La Sarga" as an Atlantic wave
  spot. Which one do kiters mean?
- Moulay Bousselham and Oualidia (added as pro, sources are blogs and rentals): basic? Neither
  coast has a basic spot. Oualidia: tide window? One source says SE wind is best.
- Point de l'Or (Dakhla): worth a row? Only OSM match is a peak at El Argoub: launch unknown.
- Tahaddart (Tangier), Agadir beach: one weak source each, left out. Tarfaya, Imsouane, Lalla
  Takerkoust: no kite source found.
- Speed Spot proper (low tide only, ~5–10 km from the PK25 camps): its own row with
  `tide=low`, or keep it in the PK25 notes?

## UK / Ireland (GB.csv, IE.csv)
- Weymouth – Portland Harbour: pinned at Hamm Beach facing N into the harbour; right launch?
- Exmouth: Duck Pond (estuary) side faces NW, seafront SW — correct?
- South-west England (WHE-188, 2026-11-16): Gwithian keeps its mid-July to early-September 10:00-18:00 ban with no official page behind it (worst case; Kernow club only says stay out of summer swim and surf zones). Saunton ban removed, guides describe a marked summer kite area. Exmouth Duck Pond: wildlife refuge 15 Sep-31 Dec, no page says whether kiting is excluded, notes only. Brean archived (no kitesurf source).
- Calshot: faces E across Southampton Water?
- Achill – Keel Lough side; Lady's Island Lake direction (no hint).
- Ireland coverage check (2026-10-22): Windy's map shows no kite spots in Ireland, so no
  benchmark there. Independent sources agree with our list. To add when OSM is reachable:
  Ballynamona (East Cork, E winds; ballycotton.ie + unplug-kitesurf), probably as pro.
- England south coast pass (WHE-187, 2026-11-16, settled without Ben, no official kite text beyond the notes in GB.csv): Seasalter tide: Kitesurf Centre / Unplug guides say low water is best (sandbanks shelter the flats), our row says mid to high; kept as is with the conflict in notes, not safe to flip without a local. Calshot: no source found this pass, row kept as before. Studland Knoll Beach stays archived (NT permit by email, £5; no kite-zone text found). West Wittering and Pevensey stay archived. Dymchurch: Windguru has an unnamed flagged point (TheFluffyCloud), one guide lists it; no school or town source, not added.
- Wales pass (WHE-189, 2026-11-17, settled without Ben): no `banned` encoded, no official kite text found. Kinmel Bay / West Shore: the Conwy permit (about £35 a year or £5 a day) comes from a local guide and a Daily Post proposal, no council page; softened to "reported" in notes. Black Rock Sands: Gwynedd's 2019 beach guide bans power kites and land kiting Mar–Nov, a spot site says kitesurfing is allowed: kept, with the conflict in notes. Llanddwyn: no school, no NRW kite rule found, row stays Pro. Hell's Mouth, Freshwater West, Llangennith: no kite school found (surf schools only), Pro with one local guide each, kept. Windguru has no kite-tagged markers in the zone: nothing added.
- East England pass (WHE-190, 2026-11-17, settled without Ben): no `banned` encoded, no official kite text found. Shoebury, Cleethorpes and Kessingland "designated / zoned / council-approved" wording comes from guides and an old Waveney approval, softened in notes. Sea Palling has no kite school or rule source beyond the reefs: kept free, second pass welcome. Brancaster NT launch zone confirmed on the NT page.
- Scotland pass (WHE-192, 2026-11-18, settled without Ben): no `banned` encoded. Lossiemouth East Beach and Dunnet Bay moved free → Pro: only a visitor review / one guide mention kiting, no kite school. Leven: faces SE so SW–W is offshore, safety note added (2019 fatality in a westerly at Largo Bay). Nairn: no school based there, mobile schools only. Windguru has no kite-tagged markers in the zone: nothing added. Tiree: The Loch and The Green are Windguru points, not added (no local kite source).
- Ireland west pass (WHE-194, 2026-11-21, settled without Ben): no `banned` encoded. Rosses Point: a guide says Sligo bylaws bar kiting in the lifeguarded area June–September; no council page, notes only. Silverstrand tide set to not-high (IKSA guide via its forum: kiteable about 3 h either side of low water). Inch and Killahoey moved free → Pro (one or no kite source). Lissadell (IKSA + guide) and Dunmoran Strand archived: pin unchecked / one guide only. IKSA beach-guide pages returned 404 when opened. Windguru has no kite-tagged markers seen in the zone.
- Ireland east and south pass (WHE-193, 2026-11-21, settled without Ben, partial): no `banned` encoded. Dollymount: IKSA code (2008) and car ban reported, no council kite page. Tramore moved free → Pro (no kite school or source). Ballynamona added archived (guides only, no local source). Lady's Island: May rock injury noted. Northern Ireland spots not re-verified; Windguru has no kite-tagged markers seen on the Dublin–Wexford coast.
- Pins from village / bay names: Walney Island, Kinmel Bay, Fraserburgh, Machrihanish,
  Balephuil, Ballyholme, Cranfield, Mulranny, Portnoo (Narin), Culdaff.

## Netherlands / Belgium / Germany (NL.csv, BE.csv, DE.csv)
- Vrouwenpolder: pin is a node on the Veerse Gatdam (water both sides); Apple Maps check disagrees with hint NW. Kept: guides ride both sides (WHE-179).
- Lelystad – Bataviastrand: maps say it faces NE, NKV safe winds suggest W (hint empty).
- Dümmer, Brombachsee: exact launch; Brombachsee season.
- Holnis: which side the zone faces. Pelzerhaken: launch (pinned east side).
- Baltic SH pass (WHE-176, 2026-11-14, settled without Ben): no official kite text found for any spot, so no `banned`.
  Heiligenhafen: shop guide says Steinwarder is banned and only Graswarder (east of the pier) is allowed, another guide shows a
  marked zone at east Steinwarder; kept free with the conflict in notes ("experienced only", replaces the old "beginner zone").
  Wulfener Hals: one guide says kiting only 18:00–10:00 (camping runs the bay), kept with a note. Laboe: harbour-front beach closed
  in the bathing season per Surf magazine, kept with a note. Fehmarn Strandsatzung 2026 (fehmarn.de PDF) not read: worth a look.
- Salzhaff – Pepelow: computed NNW, check against the launch shore. Wustrow Bodden side (SSE).

## Italy / Adriatic / Malta (IT.csv, HR.csv, ME.csv, MT.csv)
- Lake Como: no row any more (Colico pin faced N, the Breva would read offshore). Add the
  real launch (Dervio? Gera Lario? Domaso?) if you know it.
- Pins from town / area names: Viganj, Pakoštane, Gizzeria, Torre Canne, Margherita di
  Savoia, Talamone, Rosolina Mare, Premantura.
- Porto Pollo: pinned on the Porto Liscia kite zone (west), not the windsurf bay.
- Sardinia Windy cross-check (2026-10-24): added Punta Trettu (basic) and Rena Majore (pro).
  Is Punta Trettu well enough known to stay basic next to Porto Botte (about 10 km apart, both
  flat)? Trettu pin is the cape, hint NNE (sheltered shore). Left out: Porto Ferro (Alghero;
  wave-surf school, conflicting kite sources), Capo Mannu (in the Putzu Idu notes), Isola Rossa,
  San Pietro, Vecchie Saline, Pula (no kite source checked), Punta Tretu summer fee: ok to mention?
- Sicily (2026-10-24): Windy shows no kite spots in Sicily (not even the Stagnone), so
  no benchmark. Added Santa Maria del Focallo (basic; 5 guides + 2 schools). Not added: Agnone
  Bagni (flat east coast, Etna Kite School; no OSM beach found), Puzziteddu / Granitola and
  Manfria (Gela): one guide each. Add any of them?
- Croatia / Malta pass (2026-10-27): added Bol (Brač) as pro (4 guides + 2 schools; strong gusty maestral, launch
  restricted near Zlatni Rat in peak season; pin is the Zlatni Rat beach, riders launch 1–2 km away): ok as pro, or
  basic? Pakoštane stays archived (no source found). Malta: Golden Bay is called the top spot by some guides and
  Mellieħa by others; summer swimming-zone closure of all beaches is only in guides, no Transport Malta page found,
  so no ban encoded. Golden Bay added as pro (you said yes; Bol stays pro).
- Southern Italy validation (WHE-170, 2026-11-14, report docs/validation/it-south.md): settled without Ben. Stagnone stays
  free with a note: kiting inside the reserve is contested (Legambiente, tp24.it 7 Nov 2026, reading the Natura 2000
  measures for ITA010001 and the 2000 reserve decree; school summaries of harbour-office ordinance 1/2019 limit sailing to
  about 200 m), but I found no official text banning it, so no `banned`. If the Marsala harbour office or the Region
  publishes a ban, archive or ban it. The unsourced "kite corridors only" wording at Porto Cesareo and Torre Canne was
  replaced by "check the local rules". Added 8 Pro spots from Windy (Pellaro, Vieste Spiaggia Lunga, San Foca, Alimini,
  Apani, Capo Peloro, Gallipoli Lido Pizzo, Marina di Lesina Acquarotta). Open for a second pass: Steccato di Cutro (no OSM
  element found), Marina di Lizzano / Chiatona, Gabella, Capo Rizzuto, Capo Peloro launch pin, San Foca corridor pin.
- Left out: Slovenia, Albania, Campania, Lazio, Liguria, Friuli, Chia, Trasimeno, Follonica,
  Bol (now added as pro, see below).

## Greece / Black Sea / Cyprus (GR.csv, BG.csv, RO.csv, CY.csv)
- Pounta (Paros): pinned on the village, not the beach. No OSM beach element at the kite
  spot (checked 2026-10-26: nearest ones are Psaraliki, 1.5 km west): is there a better pin?
- Cyclades pass (2026-10-26): Mikri Vigla (now on its beach element), Pounta and Korfos
  re-checked against 3 to 9 independent guides and schools each; notes rewritten from them.
  Kite judgement for you: Mikri Vigla "some experience needed" (narrow beach, rocky cape) ok?
- Mamaia Nord: pinned on a beach venue (Plaja Curacao).
- Dodecanese pass (2026-10-27): Prasonisi, Marmari, Afiartis checked against 5 to 10 guides and
  schools each; notes rewritten. Open for you:
  - Karpathos (settled 2026-12-19, WHE-56): no official ban found (no town hall or port
    authority notice). Sportif (windsurf holiday operator, sportif.travel Afiartis page) says
    kiting is not allowed in the three bays during windsurf-centre hours (9:00–19:00, May to
    mid-October) for safety. karpathosinfo.com calls Agrilaopotamos "the most known and best
    kitesurf spot in Karpathos", with a kite club and rental behind the beach. Decision: no
    `banned` (not official); Afiartis stays with the caveat in its notes; Agrilaopotamos added
    as its own spot (osm:w273492959). Safe either way for riders.
  - Prasonisi: one local site says kiting is banned on the flat (lagoon) side, but the schools
    teach there. Which side is it allowed on today?
  - Marmari: the permitted kite zone moved downwind to a narrow beach with trees; our pin is on
    the long beach. OK?
- Left out: Lesvos, Naxos Laguna, Drepano, other Crete spots.
- Greek islands validation against Windguru (WHE-173, 2026-11-14, [report](../../docs/validation/gr-islands.md)): notes of Theologos, Golden Beach, Keros and Kouremenos rewritten from schools and guides. Air Riders (Windguru marker, Ialysos, Rhodes; trains at Kremasti beach) not added: only a booking-site source and no OSM beach tied to Kremasti (Overpass was down). Revisit with a school page. Kouremenos is now described by guides as a top Greek kite beach with two kite schools; kept basic.

## Nordics (DK.csv, NO.csv, SE.csv, FI.csv)
- Sjællands Odde: launch on the Sejerø Bugt (south) side, or the north side?
- Sønderby (Juelsminde): exact launch; computed facing SE.
- Helsinki – Aurinkolahti: established kite spot, or mostly windsurf / bathing?
- Öland – Böda: which beach (pin is a guess). Kalajoki: no beach in OSM, name search.
- Lista: one pin for a peninsula with several launches; SW hint.
- Rømø Lakolk / Sønderstrand: is `not-low` right, or do the low-tide lagoons work?
- Left out: Iceland, Ystad, Hanko, Gothenburg area.

## Baltics / Poland / Central Europe (EE, LV, LT, PL, AT, CH, CZ, HU, DE Bavarian lakes)
- Czarnocin (Szczecin Lagoon): really an established spot?
- Nové Mlýny: settled 21 Nov (WHE-199): Pasohlávky is the upper-reservoir side with the big campsite; two tourism pages name kiting there, no school or official zone found. Kept free.
- Urnersee – Flüelen: settled 21 Nov (WHE-199): NO. Strandbad Flüelen and Gruonbachstrand are ban zones in the Uri regulation 50.2115; the only legal launch is Isleten (closed 15 Jun–31 Aug). Flüelen archived, Isleten added (pin = OSM car park of the Seegarten Isleten, Overpass was down: re-pin on a beach or kite feature when possible).
- Chałupy, Kuźnica: exact kite-camp beaches (pins are the villages).
- Liepāja: pin is the town centre, moved to the beach by the build.
- Neusiedl am See: settled 21 Nov (WHE-199): no source for a kite zone at the Seebad; kept as Pro on one 2017 guide. Siófok: archived (no kite source for Ezüstpart, a windsurf guide says kiting is prohibited there); Hungary now has no active spot. Open: a Balaton launch with a school (Zamárdi, Balatonfenyves) or Lake Velence. Yvonand: archived (no source says kiting is allowed; south shore is a reserve with a 50 m closed strip).
- Left out: Walchensee, Kochelsee, Ammersee, Lipno (kite rules unclear), Slovakia, Slovenia.

## Settled: Tarifa levante (WHE-85, 3 Nov, no change to the catalogue)
- Balneario faces WSW (250°, Apple Maps agrees), so levante (E) is **straight offshore** there. Schools describe
  it exactly so: "Levante spot, offshore wind, experts only" (kitefuntarifa.com Balneario page; alexpastorkiteclub.com
  Tarifa guide; iksurfmag.com Tarifa guide). So the offshore rule is right to score it 0 for normal riders: the
  geometry is correct, the riders who use it in levante are experts accepting offshore.
- Los Lances / Valdevaqueros: guides call levante side-offshore / "works with both winds"; Los Lances is 227°,
  Valdevaqueros 214° from OSM coastline (agrees). Not changed: no official or first-hand source to widen them.
- Faking it with a wide `sector` would make levante look safe for everyone; refused (worst case = offshore stays 0).
- Real fix would be a scoring decision (e.g. an expert-only offshore allowance), not a catalogue one: card for the Lead.

## Northern and central Italy, lakes (WHE-171, settled without Ben, 2026-11-14, rule of 2 Nov)
- Rosolina Mare moved from basic to Pro: the only sources say the kite corridor belongs to the school and free-riders outside it risk
  fines (one current school page, one 2008 page). If a town or port-authority page shows an open kite beach, move it back to basic.
- Garda: only Campione and Navene (our Malcesine) are regulated kite beaches; Torbole / Riva (Trentino) are restricted, Toscolano not
  added. No official text found, so no `banned` rule encoded.
- Marina di Grosseto is pinned on the Le Marze beach next to the Oasi San Felice, not on the exact school launch: worth a look on satellite.
- Left out for lack of a local source (second pass, one card per coast): Liguria (Voltri, Sestri, Loano, Andora...), Romagna (Cervia,
  Cesenatico, Marina di Ravenna, Riccione), Marche (Porto Sant'Elpidio has no OSM beach, Numana, Portonovo is windsurf), Tuscany south
  (Castiglione, Baratti, Donoratico, Punta Ala banned on some beaches per one guide), Veneto (Punta Sabbioni, Cortellazzo, Bibione),
  Friuli (Marina Julia / Monfalcone, Barcola). Windy markers and reasons in docs/validation/it-north-centre.md.

## Liguria, Tuscany, Romagna, Marche second pass (WHE-252, settled without Ben, 2026-11-21, rule of 2 Nov)
- Added as Pro (8): Andora, Diano Marina, Arma di Taggia, Imperia (Spiaggia d'Oro), Voltri, Marina di Ravenna (Porto Corsini), Castiglione della Pescaia, Porto Potenza. Sources in docs/validation/it-north-pass2.md.
- Weakest (spot-guide mentions only, no school): Porto Potenza, Imperia, Arma di Taggia, Diano Marina. No official kite-zone text found for any, so no ban encoded; Marina Romea (next to Ravenna) has a summer corridor rule, not checked for Marina di Ravenna.
- Left out: Loano (school at the port only), Sestri Levante, Noli, Ventimiglia, San Remo, Cesenatico and Cervia (no OSM element for the launch), Feniglia (nature reserve, one guide), Marche beyond Porto Potenza.

## Gap pass Italy / Greece / Germany (WHE-91, settled without Ben, 2026-11-03)
- Added: Kos – Psalidi (GR, basic; sportif.travel Kos Kitesurf Centre + greeka/Kos guides), Prerow (DE, pro; visit-mv.com
  Kiteschule Darss + Surfspot Prerow; 8 km from Zingst; Nordstrand lies in the national park, zoning not checked).
- Not added (worst case, sources too thin): Eckernförde (only a tourism page), Puzziteddu IT (only a promotional listing, no school
  on site found), Kos – Kefalos/Kohilari (kite school mention but no OSM beach reachable; revisit), Torre Mozza IT, Torbole (Garda kite limits).
- Windy's lists were not re-browsed this run; the larger gap (IT 7%, GR 10%) needs a Chrome pass per country, one card each.

## Settled: Murcia, Almería, Granada (WHE-98, 3 Nov, rule of 2 Nov)
- **El Zapillo summer ban (15 Jun–15 Sep)**: no official text found (town hall, beach ordinance, BOP searched). Worst case applies: ban stays, notes say the source is missing. If a local school or the Almería bando shows kiting is allowed, lift it.
- **Los Nietos / Roquetas summer rules**: no kite-specific rule found. Roquetas ordinance art. 12 bans sail craft only inside buoyed bathing zones; notes updated.

## Roussillon / Leucate (WHE-67), settled 2 Nov 2026
- Leucate – Le Goulet: archived. Leucate tourist office (en.tourisme-leucate.com, "Leucate top spots") lists Le Goulet for windsurf / wingfoil / SUP only; its 2024-25 guide puts the free kite zone at Coussoules (KSL). Blogs mention a kite sector towards Île de la Rascasse, unconfirmed → worst case.
- Coussoules: kite zone secured by KSL by the old lifeguard post, windsurf zone upwind; La Franqui cliff-side exit channel closed to kites (OT guide 2025-26 and spot map 2026-27). No dated ban encoded (no official text found).
- Canet / Saint-Cyprien: no source found for the "municipal decree May–Sept" wording; notes now only say a kite area is signed (Pont des Basses; Saint-Cyprien north beach, per tourisme-saint-cyprien.com and tourisme-pyreneesorientales.com). Check with the town halls if a dated ban is wanted.
- Not re-verified: Argelès Le Racou, Torreilles, La Palme, Port-la-Nouvelle, Barcarès (3 Colonnes / Dosses) kept as they were.
- WHE-67 second pass (3 Nov 2026), settled: Argelès – Le Racou and Torreilles – Le Blockhaus archived (no school or official kite-zone page; worst case). Not added: Argelès Plage, Les Pilotis (Leucate Plage), La Mine (windsurf / SUP per the tourist office). Parc des Dosses kept pro; Ben may want it basic now that Le Goulet is archived (the only flat-water Tramontane spot in the area).

## South Brittany: Lorient to Quiberon, Morbihan (WHE-112), settled 5 Nov 2026
- Penvins tide: sources disagree (Penvins guide and Parcs & Loisirs: best around low tide, avoid the last 2 h of the flood because of shorebreak; other guides: flat and safe at high tide). Worst case applied: no tide window (the old `not-low` removed), both views in the notes.
- Penthièvre / Saint-Pierre-Quiberon: no official text found for the 29 May–11 Sep bay-side ban (school and guide blogs only), so it stays in notes, not in `banned`. On 14 April 2026 the mayor said she is considering a kite ban on some beaches from summer 2026 (ici.fr, franceinfo): no decree found. Re-check before the summer.
- Carnac: "kiting banned in summer in the whole commune except Carnac Evasion members" comes from a guide, no decree found. Not encoded; Carnac spots not added.
- WHE-131 (5 Nov): under the 1 km rule, added as Pro Carnac Grande Plage, Saint-Colomban, Mané Guen, Sainte-Barbe, Larmor-Plage – Toulhars and Hossegor – Plage Sud (docs/validation/fr-atlantic-1km-pass.md). Carnac summer ban stays in notes (guide only). The line below is superseded.
- (superseded) Not added because the build rejects spots under 2 km apart (kept the ones we already had): Kerhostin / Port d'Orange (0.6 km from Penthièvre), Sainte-Barbe (1.8 km from Kerhillio), Mané Guen (1.9 km from Les Sables Blancs, but on the ocean side of the isthmus), Saint-Colomban (1.9 km from Les Sables Blancs), Carnac Grande Plage (1.6 km from Men Du, summer ban). Ben may want Mané Guen or Saint-Colomban to replace Les Sables Blancs; that needs a rule decision.
- Not added, no local source found (worst case): Île d'Arz, Golfe du Morbihan, Saint-Pierre (Locmariaquer), Govelins, Roaliguen, Le Chel, Damgan (beach not identifiable).

## Brittany complete review (WHE-600), settled 25 Dec 2026
- Report: `docs/validation/complete-fr-bretagne.md`. It supersedes the "not added" lists of WHE-112, 113 and 114: Damgan, Landrézac, Tresmeur (Windy's Trezmeur), Goas Treiz, Trestraou, Trestel, Nantouar, Corn ar Gazel, Val-André, Binic and Bréhec now have a source and are Pro. Les Rosaires, Le Vougot, Blancs Sablons and Fort-Bloqué are back.
- Still no town text for the summer rules of Carnac, Penthièvre (bay side), Val-André, Saint-Cast and Brest – Moulin Blanc: warnings only, except the Brest closure, kept as the worst case. Re-check Penthièvre before summer 2027.
- Not added: Île Grande and Cap Fréhel (launch unclear), Le Prat and Béliard (no beach in OSM), Sillon du Talbert (boulders, no launch named).

## Var and Côte d'Azur (WHE-103, 2026-11-05), settled without Ben (rule of 2 Nov)
- Six-Fours – Le Brusc: the 1 Jun–30 Sep ban stays (kiteforum: no kite while the lifeguard post runs; another guide: officially banned all year, tolerated off season). No town or préfecture text found, worst case kept.
- Added as Pro from Windy: Les Lecques (Saint-Cyr tourist office listing, open 16 Oct–14 Mar) and Cabasson (Bormes tourism listing, open 1 Oct–31 May). Both seasonal bans come from those listings only; no wind or level text found for Les Lecques.
- Left out for lack of a local kite source (worst case, not added): Bandol, La Coudoulière, Brutal Beach, Les Sablettes, Gigaro, Pampelonne, La Nartelle / La Tour / Plage des Éléphants (Sainte-Maxime), Port Miramar. Le Lavandou: a campsite page says kiting is banned all year at Saint-Clair, Le Lavandou and La Favière. Details in docs/validation/fr-var.md.

## Settled: Tarifa, the Strait and Málaga (WHE-99, 5 Nov, rule of 2 Nov)
- Tarifa Balneario and Bolonia: the 15 Jun–15 Sep ban has no official source (no Ayuntamiento de Tarifa text found; schools and
  guides only say "strict in summer" and "winter only" for Bolonia). Worst case: ban kept as encoded, notes say the source is missing.
- Tarifa Los Lances: the "15 Jun–15 Sep" dates were removed from the note (no source); marked summer zones stay in the note, no ban encoded.
- Málaga Los Álamos: Aena restricted kiting at Guadalmar in 2015 (plane accident, Euro Weekly News); schools work there today but I
  found no official text on the current zone. Kept as a free spot with the warning in the note.
- Palmones: sources disagree on summer; one school says allowed in marked zones. No ban encoded.
- Windy-only Costa del Sol markers left out for lack of any local source or pinnable beach: Estepona town, Sotogrande, Chilches,
  Torrox, Playa del Chanquete (a follow-up with school pages could add them).

## Settled: Cádiz coast (WHE-100, 5 Nov, rule of 2 Nov)
- Summer kite bans at La Barrosa / Sancti Petri, El Palmar, Rota (all three beaches) and the reserved summer area at Caños de Meca come only from spot guides and school pages; no town or Costas text found. Rule applied: `banned` stays empty (no official source), the notes say to treat summer as closed or ask a school. Details in `docs/validation/es-cadiz.md`.
- Windy markers left out: Buzo (no OSM beach fits, sources don't say which beach), Cádiz city (no kite source), Barbate (surf listings only), Sanlúcar de Barrameda (OSM has only unnamed beaches there, can't tell which one kiters use).

## South Finistère, Crozon to Bénodet (WHE-113), settled 5 Nov 2026
- Letty lagoon: settled 6 Nov (WHE-132). Pinned on the UCPA Bénodet-Glénan centre (OSM node, north shore, where riders launch); it now faces SSE, so southerly winds score as onshore. Apple Maps agrees.
- Summer rules, none found in an official text, so notes only, `banned` empty: Île-Tudy midday ban (reported, lifeguards 13:00 to 19:00 in July and August), Le Ster ban in summer thermal winds and Kersidan ban in high summer (both from the kite guide), La Torche signs. Worst case for riders: obey the signs.
- Not added: La Palue (surf beach, one blog line on kites), Saint-Tugen (surf), Audierne (beach cannot be told apart), Pointe Saint-Gilles (no source), Glénan (boat access).

## North Finistère and Brest (WHE-114), settled 5 Nov 2026
- Brest – Moulin Blanc: the summer closure (1 Jul–31 Aug 09:00–19:00) in `banned` has no source we could find; the Brittany tourist office page only lists lifeguards 13–19 h, and a kite guide mentions a "kite channel in summer". Worst case kept (ban stays). If a Brest or Le Relecq-Kerhuon text shows a kite channel, the ban could become a corridor rule.
- Landéda – Sainte-Marguerite: sources disagree on the tide (flat at low tide vs. navigable only about 2 h either side of high water). No tide window set; both views in the notes. Local check welcome.
- Summer swimming zones at Dossen (1 Jun–15 Sep), Sainte-Marguerite south (1 Jul–30 Aug) and Blancs Sablons west (1 Jul–31 Aug) come from one blog (vvanat.fr), no town text found. In notes only, not in `banned`.
- Left out of the catalogue, no local kite source or nothing to pin: Les Amiets, Boutrouilles, Île de Vierge, Trez Hir, Saint-Jean-du-Doigt, Trezmeur, Grève Rose, Kernisi (no launch place), Térénez and Île Grande (no beach in OSM).

## Sardinia validation (WHE-169, 14 Nov 2026, settled without Ben)
- Windy 29 markers vs ours: 9 added as Pro (Petrol Beach, La Caletta, Villasimius – Campulongu, Capo Mannu, Porto Pino,
  Chia, Vignola Mare, Valledoria – La Foce, Funtana Meiga). Table in `docs/validation/it-sardegna.md`.
- No ban encoded anywhere: Porto Pollo order 38/2016 covers the bay, not the Porto Liscia pin; Poetto 15 Jun–15 Sep
  and Porto Pino summer rules come from school pages only (worst case kept in notes).
- Second look later: Alghero, Mari Ermi, Geremeas, Isola Rossa; Platamona pin on a beach way.

## Morocco validation pass (WHE-172, 2026-11-14), settled with the rule of 2 Nov
- Added as pro: Tangier – Achakar (Cap Spartel), Agadir – Bay, Taghazout (Windy 5/3/4 stars; sources are a school page and directories, no local club).
- Left out, 19 Windy markers (surf breaks, 1-star markers, Rabat–Casablanca–El Jadida beaches): no kite school or club found. Worst case assumed. Revisit Salé, Bouznika, El Jadida/Azemmour (Haouzia) with a local source.
- Agadir Bay: no marked kite zone and crowded in July–August; no ban encoded (no official text found).

## Rügen, Mecklenburg, Bavarian lakes (WHE-178), settled 14 Nov 2026
- No official kite-zone text found for any of the 16 spots, so no `banned` rule encoded; summer swim zones (Warnemünde) in notes only.
- Chiemsee – Chieming: no new source; kept Pro (old KBC source). Kreptitz not added (kiting prohibited per one listing).
- Not added, no Windguru marker: Born, Dierhagen, Loissin, Boiensdorf (school on site each). Add if wanted.
- Southern Italy second pass (WHE-253, 2026-11-21, docs/validation/it-south.md): settled without Ben. Added Gabella (Crotone) and
  Steccato di Cutro as Pro (schools on site, two sources each). Left out Le Castella, Capo Bianco, Sellia Marina, Chiatona and
  Marina di Lizzano: no school or club page naming a kite launch / wind. Steccato and Gabella pins are the nearest cached beach
  elements (Overpass down): check launch on satellite when it recovers.

## Sweden and Norway (WHE-196, 21 Nov 2026) — settled, worst case
- Skanör and Kämpinge archived: Falsterbohalvöns havsområde reserve bans kitesurfing all year in marked zones (Länsstyrelsen Skåne), Skanör-Höll bans it in all its marine parts. Maps 1a–1f not read past the overview; revive if a zone map shows open water at the pin.
- Jæren (Sola, Borestranda, Brusand, Hellestø): `11-01..03-31` encoded from Statsforvalteren i Rogaland (bird-protection areas, 1 Nov–31 Mar). Beach list and Byberg come from a tourism page; read the Lovdata regulation (2003-12-12-16750) to confirm. Orrestranda archived: not on the list of kite beaches.

## Leucate deep check (WHE-298), settled 3 Dec 2026
- Parc des Dosses (WHE-572, confirmed by Ben 24 Dec): re-pinned on the south shore (`w63248394`, 192°), where SurfOne and the parking are; tramontane offshore. Replaces the 23 Nov pin. Why: docs/validation/fr-leucate.md.
- Added Port-Leucate – Aqualand (Pro, Windy ★4, Leucate OT map 2026-27). La Corrège (Port-Leucate lagoon) closed to kites per the same map.
- Cap Coudalère (Windy ★4, UCPA base) not added: windsurf-first, no wind direction or public kite launch sourced. Worst case. Revive if a school page or UCPA kite page gives the launch and winds.
- Étang de La Palme: pin kept, hint WNW (Ben, 23 Nov); marin offshore.
- Not read: Leucate beach-police order A2024-008 beyond page 1 (scanned). No kite ban encoded.
- La Palme direction (WHE-298, 3 Dec): local shore at the pin faces 296° (WNW); build gives 267° because ORIENT_WINDOW (400 m) averages the bend of the dyke. Needs a build change (card shore-direction-override for the Lead), not a CSV edit.
- Hungary (WHE-408, 11 Dec): Balatonfenyves and Velencei-tó Gárdony added as Pro (kiteforum + Windsurf Magazine guide; IKO school True Surfers). Siófok stays archived. Open: Siófok Szabadifürdő, Balatonvilágos, Badacsony, Keszthely are Windy markers with no kite source found; not added.

## Mexico check (WHE-445, 11 Dec 2026), settled, worst case
- The 5 spots (La Ventana, Holbox, Isla Blanca, Progreso, El Cuyo) rebuild with no PROBLEMS; Apple Maps agrees on every beach direction. No change.
- **Los Barriles** (East Cape, IKO school Kiteboarding Baja, ExotiKite since 1998; windy.app lists it): real kite spot, but OSM has only a town node there (no beach, no kite feature), and Overpass was down on 11 Dec so a snapped pin could not be checked. Not added; retry when Overpass is back, pin from the town node and check it lands on the east-facing shore.
- **Sisal, Tulum, Cozumel** (kitejungle / iksurfmag guides): no OSM beach found (Tulum only a residential area). Not added (no pin). Mahahual: no kite source found.

### Poland (WHE-472, 11 Dec)
- Hel (town, Windy 4 stars) and Gdynia (Windy 5 stars): not added. No local source for Hel besides a guide pointing to the Baltic-side tip in NW–N wind; nothing found on kite rules on Gdynia beaches. Worst case assumed. Revisit with a school page or city rule.
- Baltic coast west of Łeba (Ustka, Darłowo, Rowy markers on Windy): not examined yet.
- Dębki and Łeba (WHE-26, 19 Dec): both now sourced twice (kite-and-windsurfing-guide, Unplug for Dębki, Baltic Dreams / Univ. of Gdańsk for Łeba) and reworded as wave spots, W to NW wind, no school on site. No ban found. Unchecked still: EE, LV, LT, AT, CH, CZ, HU, Bavarian lakes (already sourced in earlier passes, WHE-388/428/434/378).

## Switzerland (WHE-501, 2026-12-11)
- Silvaplana and Isleten re-checked, no change. No Swiss spot added: Lake Neuchâtel (La Tène, Yvonand), Lake Geneva, Walensee and Maggiore have no school or club source naming a launch. Cantons Neuchâtel (2003 order), Fribourg and Vaud (2023 kite regulation) allow kiting under conditions: reading the Vaud PDF could reveal a legal launch. See docs/validation/ch-all.md.

## Colombia (WHE-369, 12 Dec 2026), settled, worst case
- CO.csv: Cabo de la Vela, Mayapo, La Boquilla (Cartagena), Lago Calima (Darién), all basic. Two sources each (IKO / school pages, kiteguide.com, kitetrip-planner.com, unplug-kitesurf.com, windsurfingcolombia.com). Windy kite markers seen as a visitor 12 Dec 2026 along the Caribbean coast (Barranquilla-Cartagena and Riohacha-Guajira areas); not itemised, not copied.
- Pins: Cabo de la Vela beach faces SSW (bay), so the NE trade is offshore there; Mayapo pin is the OSM Popoya beach in the Mayapo area (no OSM beach at the village); La Boquilla pin is the sea beach (faces WNW, NE wind is side-offshore; the lagoon behind is also ridden); Lago Calima pin is the OSM hamlet La Playa on the north shore (Apple Maps check "disagrees": it does not draw the reservoir shore, OSM water polygon used).
- Not added (worst case, one source or no OSM beach): Santa Verónica / Salinas del Rey (Atlántico, season Dec-May, a strong candidate for Pro), Punta Gallinas (4x4 camp only), Riohacha town beach, Santa Marta.
- For the Lead (pipeline code, not mine): add `"CO"` anchors to `ANCHORS_BY_COUNTRY` in `tools/build_spots.py` (Bogotá 4.711,-74.072; Medellín 6.244,-75.581; Cali 3.452,-76.532; Barranquilla 10.964,-74.796; Cartagena 10.391,-75.479), otherwise all four spots are flagged `access: ferry` and hidden. App side: Colombia needs checking in the regions list and the forecast models outside Europe.

## Réunion (WHE-531, 12 Dec 2026), settled, worst case: no spot added
- No `RE` file created. Searches found kiting talked about at Saint-Leu (lagoon, narrow take-off, "confirmed riders"), Étang-Salé (Kite Paradise, status unconfirmed) and the Saline lagoon at Saint-Paul (nautical base), but no spot has two independent current sources (a guide says Kite Surf Réunion has been dormant since 2015; another page says there is no kite club on the island).
- Shark risk governs everything: prefectoral orders restrict bathing and nautical activities in the 300 m coastal strip, with exemptions for the lagoon and monitored zones; Saint-Paul took a municipal order in Dec 2025 banning bathing and nautical activities across the whole lagoon (reunion.gouv.fr 2023-02-10 communiqué; mairie-saintpaul.re AM2512091436). No official kite zone list found. Worst case assumed: not rideable, not added.
- Revisit with a school page or FFV/commune kite zone for Saint-Leu / Étang-Salé / Saline. If added later: `RE` needs anchors in `ANCHORS_BY_COUNTRY` (Saint-Denis -20.879,55.448) and app forecast coverage (the Réunion spots are French, so check the `FR` country code vs `RE` in the build).

## India (WHE-410, 12 Dec 2026) — settled without Ben
- Added: Morjim (Goa, basic). Sources: IKO centre Kitesurfing Goa (ikointl.com/school/india/morjim), wannakitesurf Morjim page, LBB and indiasomeday Goa guides.
- Not added: Rameswaram (Swami's Bay / Kundukal). Two sources (iksurfmag, kiterr, dtnext) agree it is India's best-known kite area, but OSM has no beach element there (Nominatim finds nothing for Kundukal; only Agni Teertham n13478821913 and w975136480 exist, unconfirmed as the riding place). Worst case: not added. Retry when an OSM element or an official/school pin exists. Permits needed via the local school.
- Not added: Mandvi (Kutch; kite-flying only in sources), Covelong (no kite source), Dwarka/Bluebell (no second source), Arambol/Ashwem/Mandrem (within ~10 km of Morjim, no distinct conditions found). Windy not browsed.

## Bosnia and Herzegovina (WHE-354, 12 Dec 2026), settled, worst case: no spot added
- No `BA` file created. Two searches (IKO, Windfinder, kite guides, Neum / Buško jezero / Livno / Jablanica) found no kite school, club or spot in Bosnia and Herzegovina. The only hits are in neighbouring Croatia (Neretva delta, Viganj, already covered in `HR.csv`) and Montenegro (Ulcinj).
- Neum (the country's 20 km coast) has no kite source. Revisit if a school or club page appears.

## Dominica (WHE-381, 12 Dec 2026), settled, worst case: no spot added
- No `DM` file created. Two searches (kite schools, Portsmouth / Cabrits / Anse du Mai) found no kite school, club or guide for Dominica the island. Results were all Dominican Republic (Cabarete, already in `DO.csv`).
- Only trace: a kite-spot atlas lists one unnamed-detail spot ("Syndicate", no conditions), and Windy.app shows a Portsmouth forecast marker. Windfinder has Portsmouth / Prince Rupert Bay as a wind spot. One weak source, no school: not enough. Revisit if a school or club page appears.

## Guatemala (WHE-402, 12 Dec 2026), settled, worst case: no spot added
- No `GT` file created. Two searches (Monterrico, Sipacate, Lake Atitlán, Izabal, Río Dulce, Livingston, IKO) found no kite school, club or guide in Guatemala.
- Only trace: a spot directory lists Lago Atitlán / Isla de los Gatos (intermediate, choppy, rocky shore with no beach, hard to launch and land, south wind Oct to Dec) and says the country has one school, unnamed. One weak source, no usable launch: not enough. Windfinder only has generic wind stations (Río Dulce, Livingston). Revisit if a school or club page appears.

## El Salvador (WHE-385, 12 Dec 2026), settled, worst case: no spot added
- No `SV` file created. Four searches (English and Spanish: kite schools, IKO, Costa del Sol, Los Cóbanos, El Zonte, Jiquilisco, Golfo de Fonseca, Coatepeque, Ilopango) found no kite school, club or kite spot guide in El Salvador. Hits are surf (El Tunco, El Zonte, El Sunzal) and e-foil at Coatepeque. "San Salvador kitesurfing" on iksurfmag is in the Bahamas. A surf-forecast user rating gives El Zonte 1/5 for kite.
- Windfinder lists wind stations (El Zonte, Lago Ilopango, La Unión) but that is not kite evidence. Windy not browsed. Revisit if a school or club page appears.

## Laos (WHE-427, 12 Dec 2026), settled, worst case: no spot added
- No `LA` file created. Two searches (kite schools on the Mekong, Don Det, Vientiane, Nam Ngum lake; IKO centres, kite spots, wind season) found no kite school, club or guide in Laos. Results were all Vietnam (Mui Ne) and Thailand (Hua Hin).
- Landlocked, weak monsoon winds. Only trace: Windfinder lists generic wind stations (Luang Prabang, Vang Vieng, Pha Tak Suea, Ban Houayxay) with no kite info. Not enough. Revisit if a school or club page appears.

## Lebanon (WHE-429, 12 Dec 2026), settled, worst case: no spot added
- No `LB` file created. Two searches plus three pages read found one kite school, [Lebanon by Kite](https://bam.agendaculturel.com/explore/outdoor-activities/lebanon-by-kite) (founded 2012, Tyre to Tripoli depending on wind, main season May to Sept/Oct), but it names no beach ("a small beach just before Tripoli"). No IKO centre found.
- Colonel (south of Batroun): only a contributor-edited windsurf page (wannakitesurf: experts, reef and rocks, SW thermal May to Aug, wave spot). Not a kite source. Tyre, Tripoli Canaria, Palm Island appear only in a 2014 kite-flying (not kitesurf) article. Sur / Jiyeh guides warn of rocks and offshore wind.
- One school with no named spot, plus windsurf and kite-flying pages: not enough for a pin on a beach. Windy not browsed. Revisit if the school names its launch beach or a second kite source appears (Colonel, Tripoli and Tyre are the candidates).

## Moldova (WHE-447, 12 Dec 2026), settled, worst case: no spot added
- No `MD` file created. Two searches (kite schools and clubs at Cuciurgan, Costești, Dubăsari lakes, Chișinău; IKO centres, spot guides) found no kite school, club or guide in Moldova. Only generic Windfinder/Windy forecast pages and Romanian Black Sea spots (Mamaia, Kazeboo). Landlocked: no sea, only reservoirs, no known kite scene. Not added.

## Micronesia (WHE-446, 13 Dec 2026), settled, worst case: no spot added
- No `FM` file created. One search: no kite school, club or IKO centre in the Federated States of Micronesia (Pohnpei, Chuuk, Yap, Kosrae). [Pohnpei Adventure](https://www.pohnpei-adventure.com/?p=769) says hardly any kiters come because there are no beaches to launch from (kiters launch from boats). [Visit Micronesia](https://visit-micronesia.fm/?p=657) calls kiting a niche, Oct to Mar, boat access only. Windfinder has wind stations only.
- Not enough for a pin on a beach. Windy not browsed. Revisit if a school or a named launch beach appears.
- Guam (US territory, not part of the country) has a school and spots listed by [Unplug](https://www.unplug-kitesurf.com/spots/piti-guam) (Piti, intermediate, high tide) and kiteforum (Tumon Bay, Jeff's Pirate Cove). Not checked here: it needs its own card if Ben wants it.

## Luxembourg (WHE-435, 12 Dec 2026), settled, worst case: no spot added
- No `LU` file created. Two searches (Lac de la Haute-Sûre, Remerschen, Echternach; kite schools and clubs) found no kite school, club or spot guide in Luxembourg. Official tourism pages ([visitluxembourg.com](https://visitluxembourg.com/get-to-know-luxembourg/water-sports-on-the-reservoir-and-moselle), [transports.public.lu](https://transports.public.lu/en/transporter/transports-fluviaux/infrastructures/lac-haute-sure.html)) list windsurfing and sailing on the Haute-Sûre reservoir outside the 5 km dam zone, never kitesurfing. It is the national drinking-water reservoir, so restrictions likely.
- Landlocked, inland, no famous spot. Windy not browsed. Revisit if a school or club page appears.

## Maldives (WHE-439, 12 Dec 2026), settled, worst case: no spot added
- No `MV` file created. Two searches. Kiting here is resort-based: flat lagoons at resort islands (Kuredu, Olhuveli, Kuramathi, Anantara Dhigu, Centara Ras Fushi), reachable by guests or charter boat only. [Kitejungle](https://kitejungle.com/kite-places/maldives) lists no kite school and says a special permit or local kite organisation membership may be needed (Himmafushi). [Unplug Kitesurf](https://www.unplug-kitesurf.com/spots/olhuveli-island-maldives) and [Dreaming of Maldives](https://www.dreamingofmaldives.com/kuramathi-maldives-a-paradise-for-water-sports-launches-kiteboarding-and-jet-surfing/) are resort pages.
- Resort-only or permit spots are not for a travelling kiter who turns up (README: paid/permit spots are archived). Local islands (Thulusdhoo, Himmafushi, Maafushi) have only single mentions. Seasons also disagree between sources (May-Oct SW vs Dec-Feb NE).
- Windy not browsed. Revisit if an independent school or public kite beach with a named launch appears (Hulhumalé, Thulusdhoo are candidates).

## Monaco (WHE-448, 12 Dec 2026), settled, worst case: no spot added
- No `MC` file created. Two searches found no kite school, club, IKO centre or spot guide in Monaco. Only boat-rental listings (GetMyBoat, generic text) and wakesurf; the nearest schools are in Cannes / Mandelieu, about 20 km away and already French Riviera territory.
- Larvotto (the only real beach) is a small artificial beach, swimming area with a marine reserve in front ([arrêté ministériel 2025-515](https://leap.unep.org/en/countries/mc/national-legislation/arrete-ministeriel-ndeg-2025-515-du-24-septembre-2025-instituant)); one beach directory lists a "zone kitesurf" but it is a commercial listing, not a source. No official kite rule found. Windy not browsed.
- 2 km of coast, no kite community: nothing worth a pin. Revisit only if a school or official kite zone appears.

## North Macedonia (WHE-462, 12 Dec 2026), settled, worst case: no spot added
- No `MK` file created. Two searches (Ohrid and Prespa kite schools; Dojran kite club, IKO centres) found no kite school, club or IKO centre in North Macedonia. Lake Ohrid results are sailing, wake, SUP and paragliding only; Dojran appears only as a generic Windfinder forecast page. The nearest kite school found is KiteEra in Durrës, Albania. Landlocked, no known kite scene. Windy not browsed. Not added.

## Palau (WHE-466, 12 Dec 2026), settled, worst case: no spot added
- No `PW` file created. Three searches (kite schools, rentals, lessons; Koror, Babeldaob, Rock Islands) found no kite school, club, IKO centre or spot guide in Palau. Results were only generic [Windfinder](https://www.windfinder.com/locations/palau) wind stations, kayak/SUP tours (Rock Island permit required) and a windsurf rental listing; the kite hits were Porto Pollo, Sardinia.
- Wind is seasonal (Koror windiest in Feb, about 29 km/h strongest daily, per weatherandclimate.com), but no named launch beach, no operator. Windy not browsed. Not added. Revisit if a school or a named launch beach appears.

## San Marino (WHE-482, 12 Dec 2026), settled, worst case: no spot added
- No `SM` file created. San Marino is landlocked (no coast, no lake or reservoir known for kiting). One search found no kite school, club, IKO centre or spot guide in the country; results were only Italian coastal spots and a generic [Windfinder](https://es.windfinder.com/locations/san_marino) page. Windy not browsed.
- The nearest riding is the Adriatic coast around Rimini/Riccione, covered by the Italy card (WHE-416). Not added.

## Papua New Guinea (WHE-468, 12 Dec 2026), settled, worst case: no spot added
- No `PG` file created. Three searches. Kiting exists but only thinly documented: [Unplug](https://www.unplug-kitesurf.com/spots/taurama-beach-papua-new-guinea) lists Taurama Beach (Port Moresby, flat shallow, SE wind, June to Oct, no public transport) and Gelebara Kite Club; [Unplug Daugo Island](https://www.unplug-kitesurf.com/spots/daugo-island-fishermans-beach-papua-new-guinea) is a boat ride from the city. The Gelebara "club" is a camp known only from 2012-13 [Seabreeze threads](https://storm.seabreeze.com.au/forums/Kitesurfing/General/New-PNG-Kite-Camp?page=1), described as 1.5 h out of Port Moresby, so the Taurama location is unclear. Nothing confirms it still runs. Louisiade (Milne Bay) is a charter/boat-trip destination ([Paradise, 2020](https://www.pressreader.com/papua-new-guinea/paradise/20200101/281530817966039)), not a spot.
- No current school, federation or official page: not a spot a travelling kiter would know. Windy not browsed. Revisit if an operating school or a named launch beach with a current source appears (Taurama and Hula are the candidates).
- App-side note for the Lead: nothing needed while PG has no spots.

## Senegal (WHE-485, 12 Dec 2026), settled, worst case: no spot added
- No `SN` file created. Three searches found only thin sources. [au-senegal.com](https://au-senegal.com/le-kitesurf,1614.html) (old page) says there is no kite school in Senegal and names La Somone as a good spot with no club. [Unplug](https://www.unplug-kitesurf.com/spots/yoff-senegal) lists Yoff (N wind, 10-15 kn, Nov-May, intermediate). Lac Rose, Ngor and Saint-Louis come only from generic travel blogs. No school, club, IKO centre or beach plan was tied to a named launch.
- No spot has two independent sources, so none was added. Windy not browsed. Revisit if a school opens at Yoff, Somone or Saint-Louis.

## Serbia (WHE-486, 12 Dec 2026), settled, worst case: no spot added
- No `RS` file created. Three searches. Serbia is landlocked; riding is only on flat lakes and rivers, with no kite school, club or federation found. [Wannakitesurf](https://wannakitesurf.com/spot/Europe/Serbia/Palic_lake) lists Palić lake as a "Standard" windsurf-oriented spot, and [Kitejungle](https://kitejungle.com/kite-places/serbia/rusanda-lake) lists Rusanda lake (Melenci) with an empty school section and a note that a local organisation's permit or membership may be needed. Ada Ciganlija (Belgrade) lists swimming, kayaking, windsurfing but no kiting ([official](https://www.adaciganlija.rs/en/sports-activities/kayaking/)). The Danube is flagged as dangerous (barge traffic, currents, border zone) by the [kite and windsurfing guide](https://www.kite-and-windsurfing-guide.com/de/europa/serbien.html).
- Only one Serbian IKO instructor profile turned up, with no location. Nothing a travelling kiter would know; permit rules unclear. Windy not browsed. Revisit if a school or club at Palić or Rusanda with a current page appears.
- App-side note for the Lead: nothing needed while RS has no spots.

## Seychelles (WHE-487, 12 Dec 2026), settled, worst case: no spot added
- No `SC` file created. Two searches. [KiteJungle](https://kitejungle.com/kite-places/seychelles) lists spots (Anse aux Pins, North East Point, Source d'Argent on La Digue) but no kite school; blogs ([TheKiteMag](https://www.thekitemag.com/travel-list/seychelles/), [vvanat.fr](https://vvanat.fr/blog/kitesurf-seychelles-septembre/)) name Beau Vallon, Anse Volbert and Grand Anse, and contradict each other on which is best. No school, club, IKO centre or beach plan ties a named launch. The only official text is a 2017 [Tourism Dept policy](https://tourism.gov.sc/wp-content/uploads/2022/08/Motorized-Watersport-Activities-Policy.pdf): kite surfing must stay within the water sports activity zone.
- No spot has two independent sources of the right kind, so none was added. Windy not browsed. Revisit if a school opens at Beau Vallon (Mahé) or Anse Volbert (Praslin).

## Slovakia (WHE-490, 12 Dec 2026), settled, worst case: no spot added
- No `SK` file created. Two searches. Slovakia is landlocked; the [national tourism site](https://slovakia.travel/en/windsurfing) names Orava, Domaša and Zemplínska Šírava as reservoirs for windsurfing, not kiting. The only kite pages found are a river spot at Kráľová ([Kiteforum](https://se.kiteforum.com/kitesurf/spot/kralova___soporna), no details) and snowkite lessons in the High Tatras ([tatry.sk](https://www.tatry.sk/en/pre-aktivnych/kiting/)). The IKO centre near the border is in Hungary (Gárdony), not Slovakia.
- No Slovak kite school, club or federation found, no official kite-zone rules: not a spot a travelling kiter would know. Windy not browsed. Revisit if a school at Šírava or Senec with a current page appears.
- App-side note for the Lead: nothing needed while SK has no spots.

## Ukraine (WHE-515, 12 Dec 2026), settled, worst case: no spot added
- No `UA` file created. Three searches. Mainland kiting exists (Tiligul estuary base and Hrybivka championship stage per [Fakty](https://fakty.com.ua/ua/videos/kajtserfing-v-ukrayini-skilky-koshtuye-kupyty-sporyadzhennya-i-de-navchayut/); Serhiivka lagoon on [KiteJungle](https://kitejungle.com/kite-places/ukraine/spot-sergeevka)), but those pages are old and name no school with a current page. Every school found (Mezhvodnoe, Arabat Spit, Shcholkine) is in Russian-occupied Crimea.
- The Black Sea coast is a war zone: Odesa and Mykolaiv beaches are closed by the military administration, sea mines have killed swimmers on closed beaches ([Ukrinform](https://www.ukrinform.net/rubric-society/3698088-no-public-access-to-beaches-in-odesa-this-year.html), [GBNews](https://www.gbnews.com/news/world/ukrainian-beachgoers-killed-sea-mine), [Nikvesti](https://nikvesti.com/en/news/public/319170-swimming-restrictions-summer-mykolaiv)). Pointing riders there is unsafe, so no spot. Windy not browsed. Revisit once beaches reopen and a school has a current page.
- App-side note for the Lead: nothing needed while UA has no spots.

## Andorra (WHE-336, 12 Dec 2026), settled, worst case: no spot added
- No `AD` file created. Two searches. Andorra is landlocked, mountainous, with no kite school, club or federation found; the only "kitesurf" hits were Andora in Italy (Savona), a name mix-up. The one listing found is a generic surf-lessons page in Encamp ([CheckYeti](https://www.checkyeti.com/en/surfing/andorra/encamp/surfing-windsurfing-kitesurfing)) with no kite detail.
- Lake Engolasters is a hydro/drinking-water reservoir with a swimming ban ([Wikipedia](https://en.wikipedia.org/wiki/Lake_Engolasters)) and appears only in hiking/snowshoe pages: no kiting found. Windy not browsed. Nearest real kiting is Spain (Empuriabrava / Roses, Costa Brava), already covered.
- App-side note for the Lead: nothing needed while AD has no spots.

## Benin (WHE-351, 12 Dec 2026), settled, worst case: no spot added
- No `BJ` file created. Two searches. No kite school, club or IKO centre found in Benin; the only traces are two user-uploaded Wikiloc kiteboarding trails (Ouidah lagoon, Tchonvi near Cotonou, [Wikiloc](https://www.wikiloc.com/trails/kiteboarding/benin)), which are not an independent local source. Wind and surf pages ([Windfinder](https://www.windfinder.com/locations/benin), [Surf-Forecast](https://www.surf-forecast.com/regions/Benin-Bight-of-Benin/breaks)) only list generic locations, and nothing describes a kite season or conditions. Gulf of Guinea coast is a heavy-surf, low-wind shore.
- Windy not browsed. Revisit if a school opens at Grand-Popo or Ouidah.
- App-side note for the Lead: nothing needed while BJ has no spots.

## Angola (WHE-337, 12 Dec 2026), settled, worst case: no spot added
- No `AO` file created. Five searches. Kiting exists around Luanda: [Unplug](https://www.unplug-kitesurf.com/spots/ilha-de-luanda-north-point-angola) lists Ilha de Luanda North Point (intermediate, shallow chop; school Duk Kite), [Wannakitesurf](https://en.wannakitesurf.com/spot/Africa/Angola/Mussulo_Lagoon) lists Mussulo Lagoon (intermediate; boats, current, sharks noted), and a 2017 [Ver Angola](https://www.verangola.net/va/pt/012017/Desporto/7031/Milton-Kite-School-primeira-escola-de-kitesurf-do-país-abre-portas-em-Fevereiro.htm) article reports the Milton Kite School (Panorama / Mussulo).
- Not enough to add: those are directory listings and a 2017 news item, with no school, club or authority page that is current and no wind season found (Windfinder has no statistics for Ponto Radical). Duk Kite's status is unconfirmed. No OSM element could be tied to the actual launch (Overpass was down; Mussulo has only generic `natural=beach` ways and a bay). Windy not browsed.
- Revisit if Duk Kite or another Luanda school has a current page naming its beach; candidates are Ilha de Luanda North Point and Mussulo Lagoon (lagoon, hint to be set from the school's launch).
- App-side note for the Lead: nothing needed while AO has no spots.

- Guyana (WHE-405, 2026-12-12): 2 searches found no kite school, club or spot guide in Guyana (muddy Atlantic coast, Shell Beach is a turtle reserve); results were all French Guiana or Cayman. No spots added.

## Central African Republic (WHE-365, 12 Dec 2026), settled, worst case: no spot added
- No `CF` file created. One search. The country is landlocked (no sea coast, no known kite lake or reservoir), with no kite school, club or federation found. Only generic Windfinder location listings turned up ([Windfinder CAR](https://windfinder.com/locations/central_african_republic)), none naming a kite spot. Security situation also rules out a travelling kiter's trip. Revisit only if a local source appears.

## Kuwait (WHE-425, 12 Dec 2026), settled, worst case: no spot added
- No `KW` file created. 3 searches. Kuwait has a small scene: one IKO school, [Salty Sports](https://beta.ikointl.com/school/kuwait/salmiya/salty-sports) in Salmiya (shallow water, beginners), plus guide entries on Unplug Kitesurf ([Power Plant Beach](https://www.unplug-kitesurf.com/spots/power-plant-beach-kuwait), [Zour Beach](https://www.unplug-kitesurf.com/spots/zour-beach-kuwait), [Mc D's Beach](https://www.unplug-kitesurf.com/spots/mc-d-s-beach-kuwait)), Kiteforum (Khiran lagoon, Open Eye Creek), a [Kuwait Times](https://kuwaittimes.com/surfers-dazzle-off-shuwaikh-beach/amp) piece on Shuwaikh and an old [expat.com thread](https://www.expat.com/en/forum/middle-east/kuwait/194128-kitesurfing.html) on the Khiran lagoons.
- Why nothing added: no source places the school on a named beach, and the Khiran evidence is a 2007 forum post plus a lifestyle feature. Nominatim finds no beach or kite feature to pin (only the village of Al Khiran), and Overpass was unreachable this session. Unplug gives mostly-dated, one-source spots, some with gusty city-funnelled wind or dirty sand. Rule applied: unclear means not added.
- Revisit when a local source (Salty Sports page, Khiran marina kite zone, Kuwait kite club) names a beach we can pin from OSM. Likely first candidate: Khiran lagoons (flat water, probably tide-dependent) and Salmiya.
- App-side note for the Lead: no Kuwait coverage work needed until a spot exists. Forecast is the Gulf shamal (NW), Nov–Jun, like Qatar (QA.csv).

## Mauritania (WHE-443, 12 Dec 2026), settled, worst case: no spot added
- No `MR` file created. 2 searches. Only general travel guides ([Ze Wandering Frogs](https://www.zewanderingfrogs.com/travel/mauritania), [Routard Nouadhibou](https://www.routard.com/fr/guide/afrique/mauritanie/cote-atlantique/nouadhibou), Lonely Planet FR) name Baie de l'Étoile / Nouadhibou, Cap Blanc and Nouakchott bay as kite spots, with a 4x4 needed for remote ones and Banc d'Arguin as a multi-day trip. No kite school, club, federation or authority page found, and the sources disagree on season (Nov-Mar vs Feb-Sep). Cap Blanc is partly in Western Sahara. Not two independent sources, no OSM element tied to a launch, Windy not browsed.
- Revisit if a Nouadhibou or Nouakchott kite camp publishes a current page naming its launch; candidate: Baie de l'Étoile (lagoon-like, flat).
- App-side note for the Lead: nothing needed while MR has no spots.

- South Korea (WHE-424, 2026-12-12): 4 searches. Real but small scene, no spot added yet. East Jeju is the hub: Stagehouse (IKO school, Korean Olympic kite team base, Jongdal-ri per Trazy) and JDM Kitesurfing (tours beaches by wind: Sinyang, Gimnyeong, Pyoseon, Hado, Jongdal, Geumneung). Spring and autumn 15-30 kt. Dadaepo (Busan) is listed on kitejungle (155 windy days, 5-9 kt average) but has no current school; the only source is a ~2011 city programme, and a permit or club may be needed.
- Not added: sources disagree on where Stagehouse launches (IKO says east shore, Trazy says Jongdal-ri, one guide says Sinyang), JDM moves with the wind, and Overpass was down, so no OSM beach could be tied to a launch (the only beaches found near Jongdal are Udo, 1.8 km offshore, and an unnamed way 2 km north). Jeju also has sea-police rules (fines up to 500,000 KRW) we couldn't pin down. Windy not browsed.
- Revisit: with a school page naming its beach (Stagehouse or JDM), add one Jeju east spot (Jongdal or Sinyang) with an OSM beach, check the sea-police rules, and add `KR.csv`. Dadaepo only with a current club source.
- App-side note for the Lead: nothing needed while KR has no spots.

## Nepal (WHE-456, 12 Dec 2026), settled, worst case: no spot added
- No `NP` file created. Two searches found no kite school, club or spot guide in Nepal. The country is landlocked and mountainous; Phewa Lake (Pokhara) only turns up for paragliding, paddling and kayaking, with boating banned after 6 pm because of sudden storms ([Nepali Times](https://nepalitimes.com/phewa-rules)). The only kite-related result is a sceptical snowkiting thread ([Seabreeze](https://www.seabreeze.com.au/forums/Land-Kiting/Snowkiting/snowkiting-in-Nepal?page=1)), which isn't a water spot. Revisit only if a local source appears.
- App-side note for the Lead: nothing needed while NP has no spots.

- **Nigeria (WHE-461, 12 Dec): no spots added, settled.** 3 searches. No kite school, club or federation found in Nigeria. Only trace: a Kiteforum listing for Tarkwa Bay (Lagos), no wind or operator detail, and a Lonely Planet line listing kitesurfing among Lagos beach activities. Tarkwa Bay is a surf spot (GP Surfing School, Tarkwa Bay Surf Club), in a busy port channel with tankers and pipelines. One source, no local operator: worst case applied, not added. Revisit if a kite school opens.

## Paraguay (WHE-469, 12 Dec 2026), settled, worst case: no spot added
- No `PY` file created. 2 searches. Landlocked; only candidates are Lago Ypacaraí and the Paraguay/Paraná rivers near Asunción and Encarnación. Only generic forecast listings turned up ([Windfinder Paraguay](https://windfinder.com/locations/paraguay), [Windy.app Lago Ypacaraí](https://windy.app/ja/forecast2/spot/322648/Lago+Ypacarai+YCY+Spot/statistics)). No kite school, club, federation or guide found, so no local source. Windy not browsed.
- Revisit if a Paraguayan kite school or club page names a launch (candidate: Lago Ypacaraí).
- App-side note for the Lead: nothing needed while PY has no spots.

## Yemen (WHE-524, 12 Dec 2026), settled, worst case: no spot added
- No `YE` file created. Two searches found no kite school or club in Yemen or on Socotra, only spot-guide listings (Irsal, Howlef, Shuab, Mahfirhin, Detwah) with a monsoon wind reputation ([Socotra Advisor](https://socotradvisor.com/surfing-and-kite-surfing/), [Kite Season](https://kitejungle.com/kite-places/yemen), [kite-and-windsurfing-guide](https://kite-and-windsurfing-guide.com/en/continents/countries/regions/socotra)). Kite Season states travel to Yemen isn't currently possible (civil war) and Socotra access needs heavy planning and unreliable flights. Not a destination a travelling rider can plan around, so nothing is listed. Revisit if a kite operator on Socotra appears and access normalises.

## Mozambique (WHE-452, 12 Dec 2026), settled, worst case: no spot added yet
- No `MZ` file created. Three searches. Vilanculos (Bazaruto side, Inhambane) is a real kite hub: [IKO centres](https://www.ikointl.com/de/destination/kitesurfing-mozambique) (VilanCool, Vilanculos Kiteclub), [Unplug](https://www.unplug-kitesurf.com/spots/vilanculos-mozambique) (shallow, flat to chop, any level, NE/SE wind) and [Kitejungle](https://kitejungle.com/kite-places/mozambique/vilanculos-bazarouto-archipeligo) agree. Season Sep/Oct–Mar (SE "Kusi"). VilanCool is on South Beach.
- Not added: no OSM kite or beach element could be tied to the launch. Overpass was down (the fallback returned a bay 690 km away) and Nominatim only returns hotels (Baobab Beach, `osm:w327956990`), which would be a typed-in guess. Hint would be E (open water toward the Bazaruto archipelago; tide matters on the sandbanks).
- Others: Tofo (school Kitesurf Tofo, wind reportedly weaker, 2013 forum only), Pemba (one old forum post), Maputo/Macaneta (one school, [Cycloscope](https://cycloscope.net/kitesurfing-mozambique-maputo/)), Ponta do Ouro (not checked). Too thin.
- Revisit: when Overpass is back, run `osm_lookup.py near -22.00 35.32 3000`, pick the `natural=beach` way at South Beach, add `MZ,Inhambane,Vilanculos,sea,osm:…,E,…` as `pro`. Needs Windy visitor check first.
- App-side note for the Lead: nothing needed while MZ has no spots.
- **Algeria (WHE-335, 12 Dec): no `DZ` file created.** Three searches. Kiting exists (Le Grand Bleu, Zemmouri/Boumerdès, shown in [The National](https://thenationalnews.com/mena/2022/03/02/kite-surfing-in-algeria-in-pictures); Oran association announced in 2013 per [Algérie360](https://www.algerie360.com/lalgerie-et-le-kite-surf-du-6-au-9-juin-2013-a-oran/)), but no school, club or IKO centre with a current page, and no spot guide. Windy as a visitor shows kite markers near Algiers (La Pérouse, Zemmouri, Sablette), which only proves they exist. Worst case applies: not added. Revisit if a school or federation page appears.
- **Armenia (WHE-340)**: no spots added. Lake Sevan is a windsurf, sailing and wakeboard venue (Sky Club Armenia, Winds of Armenia: sailing); no kite school, club or guide found, only generic mentions on armenia.travel. Worst case applies: not added. Revisit if a kite school opens at Sevan.
- **Bangladesh (WHE-346)**: no `BD` file created. Two searches (Cox's Bazar, Saint Martin's, Kuakata, Patenga): no kite school, club, IKO centre or spot guide; only the Cox's Bazar beach kite (flying) festival and wind-stat pages on forecast sites. Worst case applies: not added. Revisit if a kite school opens at Cox's Bazar or Saint Martin's.
- **Bhutan (WHE-352)**: no `BT` file created. Landlocked mountain country; two searches (kite school, lake/reservoir kiting): no kite school, club, IKO centre or spot guide, only generic wind-forecast pages and adventure-travel lists without kiting. Worst case applies: not added.

- **Belarus (WHE-348)**: no spots added, no `BY` file. The only kiting found is the Minsk Sea (Zaslavl reservoir, about 31 km², inland, average depth 3.5 m). [kitesurfing.by](https://kitesurfing.by) is a live school page (updated Jul 2026) that calls itself "the only kite station in Belarus"; a [travel article](https://livetheworld.com/post/a-weekend-by-the-minsk-sea-in-landlocked-belarus-820a) mentions kite schools on the reservoir and Windfinder lists the spot. The school page gives no address or beach name and no second kite source exists, so I can't pin the right beach from OSM. Worst case applies: not added. Revisit: find the school's beach (social pages, Yandex Maps), then add one `BY` row as `pro` after a Windy visitor check. App-side note for the Lead: nothing needed while BY has no spots.


## Azerbaijan (WHE-343, 12 Dec 2026), settled, worst case: no spot added yet
- Only real kite spot: Shorabad (Şorabad / Shuraabad), Caspian coast of Khizi, ~50 min north of Baku. Blue Planet kite centre and Kite.az / White Wind school, flat lagoon, May–October, 5–35 kn. Sources: azerbaijan.travel/enjoy-kitesurfing-shorabad, kitejungle.com/kite-places/azerbaijan/shuraabad, azertag.az active-tourism article. Bilgah (Absheron) is a one-line mention; Nabran has only a family kite festival; Pirallahi, Sumqayit, Zagulba have no kite source.
- Not added: the only OSM hit for Shorabad is the hamlet (w273658768), not a beach or lagoon, and Overpass was unreachable for a beach/lagoon lookup (typing coordinates is forbidden). A pin on the hamlet could sit off the water. A permit/club membership may also be needed.
- To redo: find an OSM beach or lagoon element at Şorabad, add AZ.csv (Shorabad, lagoon/sea, 1 Pro or basic spot), and the Lead adds AZ coverage in the app.

- **Botswana (WHE-355)**: no `BW` file created. Two searches (Makgadikgadi/Sua/Nata pans, Gaborone Dam, Okavango, Chobe): no kite school, club, IKO centre or spot guide; only a generic [NewsBytes guide](https://www.newsbytesapp.com/news/lifestyle/kite-surfing-on-botswana-s-salt-pans-a-guide/story) on salt-pan kiting (pans mostly dry, no named spot) and windsurf/sailing at Gaborone Dam (Gaborone Yacht Club, [HATAB](https://hatab.bw/gaborone-dam/)). Worst case applies: not added. Revisit if a school opens at Gaborone Dam or the pans.

- **Brunei (WHE-357)**: no `BN` file created. Two searches (Muara, Berakas, Seria, Merangang): no kite school, club or IKO centre in the country; only a 2010 seabreeze forum thread (poster rates Berakas/Muara in NE monsoon; another says "not a destination", ~8–10 kn) and Panaga Club windsurf section. One dated source, no second: worst case applies, not added. Nearest school: Waterfly Borneo, Kota Kinabalu (Malaysia). Revisit if a kite school or club opens in Muara/Berakas.

- **Burkina Faso (WHE-359)**: no `BF` file created. Landlocked Sahel country; two searches (kite school, Bagré/Ziga/Kompienga reservoirs): no kite school, club, IKO centre or spot guide; only a Windfinder location list. French foreign ministry formally advises against travel there. Worst case applies: not added.

- **Burundi (WHE-360)**: no `BI` file created. Two searches (Bujumbura, Rumonge, Lake Tanganyika): no kite school, club, IKO centre or guide; only one user-submitted kiteforum listing (Kiboko Beach) with no hazards info, plus crocodile/health warnings for the lake. One source only, so worst case applies: not added. Revisit if a school opens on the lake.

- **Cameroon (WHE-363)**: no `CM` file created. Two searches (Kribi, Limbé, Douala): no kite school, club, IKO centre or spot guide; only generic forecast pages (Windfinder, Windy, Surf-Forecast, which calls Kribi a fickle surf spot). Worst case applies: not added. Revisit if a school opens at Kribi or Limbé.

- **Chad (WHE-366)**: no `TD` file created. Landlocked; two searches (kite school on Lake Chad / N'Djamena, kite spot guides): no kite school, club, IKO centre or spot guide, only generic Windfinder location lists, and Lake Chad has security and travel-advisory issues. Worst case applies: not added. App-side note: nothing needed.

- **Comoros (WHE-370), settled: no spots added.** Two searches found no kite school, club or IKO centre on Grande Comore, Anjouan or Mohéli; only Windfinder wind stations and dive/surf pages. No second source, so the worst case applies. Revisit if a school opens.

- **Congo, both countries (WHE-371)**: no `CG` or `CD` file created. Two searches (Pointe-Noire, Brazzaville, Muanda, Kinshasa, Lake Kivu): no kite school, club, IKO centre or spot guide; only surf coverage at Pointe-Noire ([Congo Travel and Tours](https://congotravelandtours.com/surfing-lesson-rental/), [Nomad Surfers](https://nomadsurfers.com/?p=415148)) and forecast-site wind pages. Worst case applies: not added. Revisit if a school opens on the Pointe-Noire coast.

- **DR Congo (WHE-372)**: no `CD` file created. Two searches (Moanda/Muanda Atlantic coast, Kinshasa, Matadi, Lake Kivu/Goma, French and English): no kite school, club, IKO centre or spot guide; only [Windfinder](https://www.windfinder.com/windstatistics/moanda_bas_congo_congo_drc) generic wind pages for Moanda (no live station, nearest is Cabinda, Angola). Coastline is about 40 km, Congo River and Lake Kivu have no known kiting. Worst case applies: not added. Revisit if a school opens at Moanda or Lake Kivu.

- **Côte d'Ivoire (WHE-374, 12 Dec): no spots added, no `CI` file, settled.** 2 searches. No current kite school, club or federation found. Only traces: a ~2015 expat.com forum thread about a *planned* kite school at Assinie (never confirmed open), Surf-Forecast's user rating of Assinie wind/kite (3.5/5, isolated, SSW wind) and a Windy.app kite forecast point at Assouinde Beach (forecast listing only, no operator). Assinie/Assouindé is a surf area (surf camps, Souley Surf School); no wind station nearby (nearest Port Bouët airport). No local source, no second source: worst case applies, not added. Revisit if a kite school opens at Assinie lagoon/ocean. App-side note for the Lead: nothing needed while CI has no spots.

- **Djibouti (WHE-380)**: no `DJ` file created. Three searches (kite school, Gulf of Tadjoura, Goubet, Obock, Arta, Khor Ambado, Doraleh): no kite school, club, IKO centre or spot guide; only Lonely Planet FR saying the steady winds and sheltered waters suit kitesurfers (generic, names no spot) and Windfinder/Windy location lists. Doraleh and Khor Ambado are described as beaches, not kite spots. Worst case applies: not added. Revisit if a kite school or club opens near Djibouti City or Goubet.

## Equatorial Guinea: no spots (settled 12 Dec 2026, WHE-386)
Searched kite schools, IKO, kite atlases (wannakitesurf, thekitemag, kite-and-windsurfing-guide) and travel guides: no kite school, club or documented spot. Only surf on Bioko (nomadsurfers.com). Windfinder has wind stats for Bata/Malabo but that shows no kiting. Worst case applies: not added. No `GQ.csv`.

- **Eritrea (WHE-387)**: no `ER` file created. Two searches (Massawa, Dahlak, Assab): no kite school, club, IKO centre or spot guide; only generic forecast pages (Windfinder Massawa/Assab) and a 2005 sailing report saying little wind apart from land and sea breezes. Country also has restricted travel and no tourism kite infrastructure. Worst case applies: not added. Revisit if a school opens.

- **Eswatini (WHE-389), settled: no spots added.** Landlocked; two searches (kite spots on dams, kite schools at Maguga / Hawane / Mlilwane): no kite school, club, IKO centre or spot guide, only Windfinder station lists and South African dams (Sterkfontein, Koppies). Worst case applies: not added, no `SZ` file. App-side note: nothing needed. Revisit if a school opens on a dam.

- **Ethiopia (WHE-390)**: no `ET` file created. Two searches (Langano, Ziway, Awassa, Bahir Dar, IKO): no kite school, club, IKO centre or spot guide; only a surf/water-sports tour package at Langano, generic forecast pages (Windfinder, Windy.app) saying Langano wind is often too light, and landlocked highland lakes with bilharzia risk. Worst case applies: not added. Revisit if a school opens on Langano.

- **Gabon (WHE-395), settled: no spots added.** No `GA` file created. Two searches (Libreville, Pointe-Denis, Port-Gentil, Mayumba): no kite school, club or IKO centre. Only a single thin [Wannakitesurf listing](https://en.wannakitesurf.com/spot/Africa/Gabon) (Port-Gentil bay, no operator) and an [expat.com thread](https://www.expat.com/fr/forum/afrique/gabon/121786-spots-de-kitesurf-proches-de-libreville.html) asking for spots with no answers. Worst case applies. Revisit if a school opens. App-side: nothing needed.
- **Gambia (WHE-396, 12 Dec): no spots added, no `GM` file, settled.** 3 searches. Only Kotu Beach is named as a kite spot, by one undated [kiteforum](https://se.kiteforum.com/kitesurf/spot/kotu_beach) page (west-facing Atlantic beach, thermal sea breeze, wind often fades by noon, no help on the water) and a West Africa roundup that lists Kololi. No kite school, club or IKO centre found anywhere in the country (Sanyang has one unnamed lessons mention), and sources disagree on level and season. One real source only, so the worst case applies: not added. Revisit if a school opens at Kotu or Kololi. App-side note for the Lead: nothing needed while GM has no spots.
- **Georgia (WHE-397, 12 Dec 2026)**: no spots added. Windy (browsed as visitor via search) lists Anaklia, Ureki, Kobuleti and Batumi beaches as kite spots, but no kite school, club, IKO centre or official kite zone found for any of them (only a Batumi surf station, ArgoNautic, with no kite mention; an undated magazine note says schools on the Black Sea spit are mostly Russian-run, unnamed). One source only, so per the worst-case rule: not added. Revisit if a school or second guide appears.
- **Ghana (WHE-399, 2026-12-12, settled without Ben)**: no spots added. Ada Foah (Volta estuary) is the only candidate: one travel guide ([ADV Collective](https://app.advcollective.com/travel-guides/Ada%20Foah/harnessing-the-wind-kite-surfing-the-ada-estuary-at-ghanas-volta-river-mouth)) says kiting happens there but names no school; [Unplug](https://www.unplug-kitesurf.com/destinations/ghana) lists 0 schools; Windfinder statistics give about 6 kt average. Busua and Kokrobite are surf-only. Labadi (Accra) is an open-ocean entry on one spot database, no school. One weak source and no school = not added (unclear = no). Revisit if a named Ada kite school appears.
## Fiji (WHE-391, 12 Dec): no spots added
- Settled: not added. Nananu-i-Ra ("Kite Point", fiji.travel; unplug-kitesurf, SE wind, May–Oct) is the only real kite area, but the lodge/school (Wind Sports Fiji, ex-Safari Island Lodge) has conflicting status (a post says it was closing), and OSM has no kite-zone or beach feature at Kite Point (only one beach 3 km away, w445336668). Natadola (SE, light wind, no school), Mamanuca resorts (Namotu, Mana, Qalito: guests only) and Vacala Bay, Taveuni (private resort) are not public spots. Worst-case rule applies. Revisit if an operator is confirmed open and a pin exists.

- **Guinea (WHE-403), settled: no spots added.** No `GN` file created. Two searches (Conakry, Îles de Loos, Bel Air; English and French): no kite school, club or IKO centre. Only generic [Windfinder Conakry](https://www.windfinder.com/locations/guinea/conakry) forecast pages and tourism pages for [Îles de Loos](https://www.partir.com/Guinee/lieux-d-interet.html) and Bel Air beach, none mentioning kiting. Worst case applies. Revisit if a school opens. App-side: nothing needed.

- **Guinea-Bissau (WHE-404), settled: no spots added.** No `GW` file created. Two searches (Bijagós, Bubaque, Bissau, schools, IKO): no kite school, club, IKO centre or spot guide. Only generic [Windfinder](https://www.windfinder.com/forecast/bubaque/birdseye) forecast pages, a [climate page](https://weatherandclimate.com/guinea-bissau/wind) (Bijagós windiest in August, rainy season) and a Windy.app forecast point near Bissau (listing only, no operator). Worst case applies: not added. Revisit if a school opens in the Bijagós. App-side: nothing needed.

- **Haiti (WHE-406), settled: no spots added.** No `HT` file created. Two searches: the only kite operator found is Boukan Guinguette at Môle Saint-Nicolas (north-west), described by [Lonely Planet](https://www-lonelyplanet-com-57e2.imagizer.com/haiti/mole-saint-nicolas/hotels/boukan-guinguette/a/poi-sle/1562045/1341905) and a [kite-camp listing](https://bstoked.azurewebsites.net/listings/kitesurf-camp-haiti) as "the first and only kitesurfing school in Haiti" (cross-onshore NE wind, Nov-Apr). Both are old listings with no confirmed current operation, no IKO centre, no second independent source; Jacmel, Port-Salut and Cap-Haïtien have no kite scene. Worst case applies (and travel there is unsafe). Revisit if a second source shows an active school. App-side: nothing needed.

- **Iraq (WHE-413), settled: no spots added.** No `IQ` file created. Two searches (kite schools, Basra / Al-Faw / Shatt al-Arab, Habbaniyah): no kite school, club or IKO centre. Only [Windfinder station pages](https://windfinder.com/locations/iraq/basra) for Al-Faw and Basra (9–12 kn NW readings, no kiting info). Security and access make any spot unusable for travelling riders anyway. Worst case applies. App-side: nothing needed.
- **Iran (WHE-412), settled: no spots added.** No `IR` file created. 3 searches. There is a small scene: [Kish Island](https://kitejungle.com/kite-places/iran/kish-kite-beach) (directory listing of the school "Iran Kitesurfing"; national championships at Damoon Beach during Kish Sailing Week per [Press TV](https://www.presstv.co.uk/Detail/2026/12/10/782790/kish-island-hosts-national-kiteboarding-championships-as-sailors-take-on-wind-and-waves)), an IKO school in Bushehr ([Orca Manta](https://www.ikointl.com/school/iran/bushehr/orca-manta)), plus Qeshm and Chabahar as Windy-only/guide-only names ([Kiterr](https://kiterr.com/?p=8901664)).
- Why nothing added: no source ties a school or event to a beach we can pin. Nominatim/OSM near Kish only gives the tourist beaches (men's / women's / Maryam / Marjan), not Damoon or a kite zone, and Bushehr/Qeshm/Chabahar have no local school page. Kiterr/Kitejungle also warn of permits or club membership and extra rules for women, which we can't verify. Unclear means not added.
- Revisit when a local page (Kish Free Zone, Iran sailing/kite federation, a school site) names the beach for Damoon and OSM has a matching element. Likely first candidates: Kish (Damoon Beach), then Bushehr. App-side: nothing needed.
## Venezuela (WHE-522, 12 Dec)
- Added El Yaque (Margarita) and Adícora (Paraguaná), both free. Sources: IKO Venezuela pages, iksurfmag El Yaque, wannakitesurf Adícora, OSM school features.
- Not added: Los Roques (boat/posada-only, downwinder-style), Coche (island, boat access, no pin or school confirmed), Playa Parguito (wave/wind beach, one source). No Windy pass done (browser not used). Lead: VE needs ANCHORS_BY_COUNTRY entry (both spots flagged ferry) and app coverage.
## Japan (WHE-418, 12 Dec)
- Added Yonaha Maehama (Miyako-jima, Okinawa) only: unplug-kitesurf.com spot page, M-air school at Yonaha, Veltra/Rakuten lesson listings. Beach faces SW (OSM, Apple agrees).
- Not added: Sanitu/Sanitsuhama (high-tide only, sources conflict on location), Torii Station Beach (US base), Uruma/Katsuren (one source), mainland Chiba/Miura/Futtsu/Tsuruga/Shonan (IKO says kiters are kicked off many beaches in summer; no verified zone). Settled: not added.
## Singapore (WHE-489, 12 Dec 2026), settled: East Coast Park added, Changi Beach not
- `SG.csv` created with one spot, East Coast Park (pin: OSM beach `w174718125`, faces about 166°, Apple Maps agrees). Sources: [Unplug](https://www.unplug-kitesurf.com/spots/east-coast-park-singapore), [Kitejungle](https://kitejungle.com/kite-places/singapore/east-coast-park), [Changi Airport guide](https://nowboarding.changiairport.com/explore-singapore/windsurfing-and-kitesurfing-spots-in-the-east-of-singapore.html), plus the IKO schools JC Kitesurf and Singapore Kitesurfing on site. Winds are light (SW monsoon Jun-Sep, NE Dec-Mar).
- Rules: kiters register with the Kitesurfing Association Singapore (KAS); [CAAS](https://caas.gov.sg/public-passengers/aerial-activities/kitesurfing) asks for a permit within 5 km of airports, which covers East Coast Park. No official source gives dates or hours, so no `banned` rule; the permit is in `notes`.
- Changi Beach not added (worst case): sources conflict (KAS members only, beginners not allowed, or beginner flat water) and no OSM kite feature. Revisit with a KAS or school page. Windy not browsed.
- App-side note for the Lead: the build marks the spot `access: ferry` because Singapore is an island with no mainland link; check the drive-time filter doesn't hide it for riders in Singapore. Add SG to the regions list, and check forecast models for SE Asia.
## Slovenia (WHE-491, 12 Dec 2026), SI.csv: 1 Pro spot
- Four searches. Only Seča (Portorož) has an operator: Chickenloop Kite Club on the cape ([portoroz.si](https://www.portoroz.si/en/objects/chickenloop/), official tourism board) plus spot guides for the Piran bay ([Unplug](https://www.unplug-kitesurf.com/spots/piran-slovenia), [KiteJungle](https://kitejungle.com/kite-places/slovenia/piran)). Pinned on Plaža Ribič (OSM w616123158), faces NW 317°, Apple Maps agrees.
- Left out: Piran (tiny rocky launch, KiteJungle warns of a permit or membership), Izola (crowded bathing beach, "no space for kitesurfing"), Strunjan (nothing), Koper/Žusterna (single guide). No official kite-zone or ban text found: nothing encoded as `banned`. Windy not browsed. Kept Pro: a small scene, one school.
- App-side note for the Lead: SI needs a region/coverage entry like other new countries; no ferry or anchor issue (mainland).
## China (WHE-368, 12 Dec 2026), settled: one spot added (Pingtan), Boao not added
- New `CN.csv`, 1 spot: Pingtan – Longwangtou (Longfengtou), Fujian, `basic`. Sources: [IKO centre China Kiteboard Union](https://www.ikointl.com/school/china/fuzhou/china-kitesurf) (base at Longwangtou Beach, season June-November, 15-30 kn) and Pingtan local news on the kite festival and wind seasons ([ptnet.cn](https://en.ptnet.cn/content/2025-07/14/content_2106649.html)). Longwangtou and Longfengtou are the same bathing beach (OSM `w390385570`, faces E, Apple Maps agrees).
- Build: no PROBLEMS. Warning "needs a ferry" is a routing-data gap: Pingtan has been road-linked to the mainland by the Strait bridge for years. Harmless, but the Lead may see it flagged.
- Boao, Hainan (the other big scene, IKO lists Boao, Sanya, Qingshuiwan; [China Daily](https://www.chinadaily.com.cn/a/202604/22/WS69e8ef4aa310d6866eb44f51.html) calls it the epicentre) not added, worst case: no source names the launch beach. Yudai Beach is a sandbar with reported rip currents, an older guide says Boao's beach is awkward for launching. Revisit once a school page gives its beach (Wenchang Gaolong Bay and Sanya/Qingshuiwan are other candidates). Windy not browsed.
- App-side note for the Lead: China is one island spot; Open-Meteo works worldwide, nothing needed unless a regions list gates countries.
- Honduras (WHE-407, 2026-12-12): one spot added, Camp Bay (Roatán), tier basic. Sources: iKSURF Roatán guide, Kite Honduras (IKO school), Camp Bay Lodge & Kitesurf Roatan, Unplug spot page. Pin = OSM beach way w1328922432, faces N (Apple Maps agrees), 690 m of beach. Not added: Paya Bay, Utila (Rocky Point, Pumpkin Hill), Water Cay (boat only), Guanaja and Amapala: one guide each, no current school page. Windy not browsed. App-side note for the Lead: Roatán needs a ferry/flight from the mainland (flagged by the build); HN may need adding to any country/region coverage list.
## Jamaica (WHE-417, 12 Dec 2026), settled: one Pro spot
- Added `JM.csv` with Burwood Beach (Trelawny, `pro`). Sources: [Moon Jamaica Burwood Beach](https://moonjamaica.com/node/1195), [GearJunkie Jamaica coasts](https://gearjunkie.com/travel/explore-jamaica-untapped-coasts), [Isle Blue guide](https://isleblue.co/magazine/jamaicas-best-surfing-kitesurfing-spots/), [Brian Schurton school post, 2015](https://buddyhuggins.blogspot.com/2015/01/kitesurf-jamaica-with-master-instructor.html). Build: direction agrees (faces NNW, 330°).
- Not added: Bounty Bay, Flamingo Beach, Plumb Point (single directory or blog mention only), Long Bay Portland (2010 World Cup venue, no current source), Negril and Treasure Beach (no kite school found). Windy not browsed. All sources are 2011-2015: operators not reconfirmed.
- App-side note for the Lead: build output has `"region": "europe"` and `access: ferry` for this island spot; check forecast model coverage for the Caribbean and the road-access logic.

- **Kiribati (WHE-422, 16 Dec 2026): no spots added, no `KI` file, settled.** 2 searches. Kiritimati (Christmas Island) lagoon is described as flat, 15–20 kt trades (Jul–Sep) in [Seabreeze forum](https://www.seabreeze.com.au/forums/Kitesurfing/General/Christmas-Island-Surf-Kiritimati-Island) and [Michael Behar's trip article](https://www.michaelbehar.com/tangents/a-sleigh-ride-at-sea/), but it needs a boat, launches are described as sketchy, and no named spot or kite school exists. Tarawa: only a 2012 [forum thread](https://www.seabreeze.com.au/forums/Kitesurfing/General/Anyone-been-or-heard-of-kiting-at-Tarawa-isl) (about 13 kt, cross-shore on the south side). No school, club or IKO centre in the country, so the worst case applies: not added. Revisit if a kite operator opens on Kiritimati. App-side: nothing needed.
## North Korea (WHE-423, 16 Dec 2026), settled: no spots
- No kite school, club or kite-travel page found for the DPRK. Only a small surf camp (Majon) and the Wonsan-Kalma resort exist; foreign access is tightly restricted and official travel advice warns against going. Nothing added, no `KP.csv`. Windy not browsed. Sources: [Culture Trip](https://theculturetrip.com/asia/north-korea/articles/is-north-korea-surfings-new-go-to-destination), [Outside](https://www.outsideonline.com/outdoor-adventure/water-activities/welcome-north-koreas-first-surf-camp), [SCMP Wonsan-Kalma](https://www.scmp.com/news/asia/east-asia/article/3316578/peek-inside-north-koreas-huge-new-beach-resort).
- **Kyrgyzstan (WHE-426, 16 Dec 2026): no spots added, no `KG` file, settled.** 2 searches. Only Issyk-Kul (Balykchy area, a "Blue Lagoon" caption) is named, by one undated travel blog ([travel-kyrgyzstan.com](https://travel-kyrgyzstan.com/?p=773)) that says a kite school is "coming soon", plus a tour operator ([Baibol](https://www.baibol.kg/tours/sport-tours/kite-surfing-trip)) with a multi-day trip that includes one kite day. No named school, club, IKO centre or official kite zone found, so the worst case applies: not added. Revisit if a school opens at Balykchy or Cholpon-Ata. App-side note for the Lead: nothing needed while KG has no spots.
- Lesotho (WHE-430): settled, no spots. Landlocked, no kite schools or water kiting found on Katse/Mohale dams; only snow-kiting mentioned. Revisit only if a school appears.
## Liberia (WHE-431, 16 Dec 2026), settled: no spots added
- Two searches (kite spots, kite schools) found only surf coverage: Robertsport Surf Club, Kokon Ecolodge (Marshall), a Monrovia surf school. No kite school, club, IKO centre or spot guide; the only kite mention is a generic travel blurb with no beach named ([newsbytes](https://www.newsbytesapp.com/news/lifestyle/kitesurfing-in-liberia-a-must-try-experience/story)). Windfinder has a Robertsport forecast page, which is not evidence of kiting.
- Worst case applied: not added. Revisit if a school opens on the coast. Windy not browsed.
## Libya (WHE-432, 16 Dec 2026), settled: no spots added
- Kiting exists (Tripoli harbour, Al Fateh Tower beach, Garabuli, Farwa Island, Tajora, Benghazi) but every source is 2012-2019: [Arab News](https://www.arabnews.com/travel/kitesurfers-ride-new-winds-libya), [Middle East Eye](https://www.middleeasteye.net/features/kite-surfing-edge-libyas-civil-conflict), [Africanews 2019](https://www.africanews.com/2019/03/04/kitesurfers-hope-to-make-libya-water-sports-powerhouse), [WannaKitesurf Tripoli Harbor](https://wannakitesurf.com/spot/Africa/Libya/Tripoli_Harbor). Instructor Jalal El-Walid's shop was disrupted by the 2014 and later fighting; no current school or club page found.
- Worst case applied: no current operator, ongoing security risk (official travel advice against travel), harbour/urban spots with traffic or sewage. Nothing a travelling kiter would plan a trip around. Windy not browsed. Revisit if a school page appears (Farwa Island would be the first candidate).
## Kazakhstan (WHE-420, 16 Dec 2026), settled, worst case: no spot added
- Kiting exists but is informal. [Tengri News guide](https://tengrinews.kz/my-country/osedlat-chilik-balhash-zapad-takoe-kaytserfing-gde-zanyatsya-409588/) (Aviata, photos Kiteboarding.kz): "no schools in Kazakhstan, no official clubs", only informal groups in Almaty, Astana, Aktau and Oskemen; no rental. Spots it names: Kapchagay reservoir (between pump stations 5 and 6 north of Shengeldy, Chilik east wind, an hour or two from Almaty), Big Saryoba lake near Astana, Chubar-Tyubek on Lake Balkhash, Bukhtarma reservoir (Samarka).
- Aktau (Caspian) is the only scene with some history: [Lada.kz 2012](https://www.lada.kz/sport/4322-v-aktau-deystvuet-shkola-kaytserfinga.html) (a small "Dyadyushka Pashtet" kite school, Soldatsky beach) and a [Lada.kz interview, Sept 2026](https://www.lada.kz/in_details/158383-kaity-vmesto-ofisa-kak-zhitel-aktau-prevratil-uvlechenie-v-obraz-zhizni.html) (about 40 local riders, season April–mid-summer then autumn to November, NW wind, shallow Kenderli). No current school or club page found, no spot guide beyond a crowd-sourced wannakitesurf entry, and no OSM beach or kite feature found for Soldatsky or Kenderli (Nominatim empty, Overpass down). One local source type only: not "famous to a travelling kiter".
- Not added (worst case, per the 2 Nov rule): Aktau (Soldatsky, Kenderli), Kapchagay, Big Saryoba, Balkhash, Bukhtarma. Windy not browsed. Revisit if a school or club page appears for Aktau or Kapchagay, then pin from OSM.
- App-side note for the Lead: nothing to do until a Kazakh spot exists; if one is added later, Aktau and Kapchagay are far from any road anchor, so a regions list or anchor entry for KZ would be needed.

## Liechtenstein (WHE-433, 16 Dec 2026), settled, worst case: no spot added
- No `LI` file created. One search. Liechtenstein is landlocked (no sea, no lake; the Rhine on the Swiss border is a fast, cold river). No kite school, club or IKO centre found in the country; only generic [Windfinder](https://www.windfinder.com/locations/liechtenstein) location pages. Nearest riding is in Switzerland and on Lake Constance ([Kitejungle Switzerland](https://kitejungle.com/kite-places/switzerland)). Windy not browsed.
- App-side note for the Lead: nothing needed while LI has no spots.
## Malawi (WHE-437, 16 Dec 2026): no spot added
- Settled: only kite offer found is the Kaya Mawa resort school on Likoma Island (Elite Traveler article, undated, "first and only"); resort-only, remote, no second independent source, no club, federation or spot guide. Senga Bay, Mangochi, Cape Maclear, Nkhata Bay only appear in generic travel pieces (windsurf/watersports). Worst case applies: no spot. Windy not browsed. Revisit if an independent school opens on the lake shore.
## Mali (WHE-440, 16 Dec 2026), settled, worst case: no spot added
- Two searches (English and French: Bamako, Ségou, Mopti, Niger river) found no kite school, club, IKO centre or spot guide in Mali. Only Windfinder weather-station listings (Bamako, Gao, Mopti airports), which are not kite evidence. Landlocked, Sahel, official travel advice against travel to most of the country.
- Not added (worst case, per the 2 Nov rule): nothing. Windy not browsed. Revisit if a school or club page appears.
- App-side note for the Lead: nothing to do.
## Marshall Islands (WHE-442, 16 Dec 2026), settled, worst case: no spot added
- Only kite destination found is Beran Island (Jaluit atoll): a single surf-and-kite resort reached by Honolulu, Majuro, a domestic flight and a boat ([The Trip Verdict guide](https://www.thetripverdict.com/surfing-kitesurfing-marshall-islands), [Cabrinha / Moona Whyte trip](https://cabrinha.com/blogs/news/moona-marshall-islands)). Season late January to March. Resort guests only, no public beach or school: not "famous to a travelling kiter".
- No kite school, club or IKO centre found on Majuro, Bikini or Kwajalein (Kwajalein is also a US military base with restricted access). Windfinder lists Majuro only as a generic forecast point.
- Not added: Beran Island, Majuro. Windy not browsed. Revisit if a public school or club appears.
- App-side note for the Lead: nothing to do; any future spot would be far from every road anchor.
## Mongolia (WHE-449, 16 Dec 2026), settled, worst case: no spot added
- Two searches (Khövsgöl kite school; Gobi / Ulaanbaatar kite spots) found no kite school, club, federation or spot guide. Only kite-buggy and snowkiting expeditions ([Explorersweb](https://explorersweb.com/across-mongolia-by-kite-buggy/), [Seabreeze snowkiting Asia](https://www.seabreeze.com.au/forums/Land-Kiting/Snowkiting/Snowkiting-Asia)). Lake Khövsgöl is a cold alpine lake (water rarely above 14°C), frozen most of the year, with no beach infrastructure. The Wuhai lake hits are in Inner Mongolia, China.
- Not added (worst case, per the 2 Nov rule): nothing worth a travelling kiter's trip. Windy not browsed. Revisit if a school page appears.
- App-side note for the Lead: nothing to do.
## Myanmar (WHE-453, 16 Dec 2026), settled, worst case: no spot added
- Only one documented kite event: Myanmar Wave Rider Cup and KTA Race Open at Ngwe Saung (2015, [The Kite Mag](https://www.thekitemag.com/news/myanmar-wave-rider-cup-and-kta-race-open/)); reports note almost no local riders and a lack of wind on the early days. A [French travel blog](https://vvanat.fr/blog/spot-de-kitesurf-birmanie/) calls Myanmar kite "unexplored potential". Ngapali and Chaungtha: only surf / hotel water-sports mentions.
- No kite school, club or IKO centre found, no spot guide with a current rider base, no second independent source for any beach. Windy not browsed. Not added: Ngwe Saung, Ngapali, Chaungtha. Revisit if a school page appears (Ngwe Saung first).
- App-side note for the Lead: nothing to do until a Myanmar spot exists.
## Nauru (WHE-455, 16 Dec 2026), settled, worst case: no spot added
- Nauru is a 21 km² raised-coral island ringed by reef with no lagoon or sandy beach to launch from, a single ring road and a tiny population. Search (kitesurfing Nauru, schools, IKO, spot atlases) found no kite school, club, federation page, guide or forum report. The only hits were wind-station pages ([Windfinder Nauru](https://en.windfinder.com/locations/nauru), not used as a source) and Fiji's Nananu-i-Ra, a different country.
- Not added: nothing. Windy not browsed (no local source to compare against). Revisit only if a school or operator page appears.
- App-side note for the Lead: nothing to do.
- **Niger (WHE-460, 16 Dec): no spots added, settled.** 2 searches. Landlocked, no sea; no kite school, club, federation or IKO centre found anywhere in Niger (Niamey, River Niger). Windfinder only has a generic location index. Worst case applied: not added. Revisit if a kite school opens.


## Pakistan (WHE-465, settled 16 Dec 2026): no spot added
Searched Karachi, Hawksbay, Sandspit, Gwadar, Sonmiani, Churna: no kite school, club or IKO centre found. Windfinder's Pakistan kitesurfing page lists no location. Coverage is surf and paragliding only (Dawn, Tribune, Gulf News). Rule: no two independent sources, so no spot. Revisit if a school opens (Karachi coast or Gwadar).


## Rwanda (WHE-477, 16 Dec 2026): no spot added
- Settled: no kite school, club or spot guide found for Lake Kivu (Gisenyi/Rubavu, Karongi). Travel pages list kayaking, SUP and hotel windsurf hire ([The EastAfrican](https://www.theeastafrican.co.ke/tea/magazine/watersports-on-lake-kivu--1361700), [Portfolio Collection](https://portfoliocollection.com/activities/rwanda/rubavu/kayaking-on-lake-kivu-in-the-african-rift-valley/)); kite surfing appears only as a generic bullet with no site named. Wind is light on the lake (Windfinder lists Karongi and Gisenyi among Rwanda's calmest places). Worst case applies: no spot. Windy not browsed. Revisit if a school opens on the lake.

## Saint Kitts and Nevis (WHE-478, 16 Dec 2026), settled, worst case: no spot added
- Two searches plus the Unplug and Wannakitesurf pages. St Kitts has two small schools (St Kitts Kiteboarding, said to be the only IKO school; Beach Addiction, Frigate Bay; St Kitts Watersports also sells lessons). Sources: [Unplug Frigate Bay](https://www.unplug-kitesurf.com/spots/frigate-bay-saint-kitts-and-nevis) (trade wind NNE–E, chop to big waves, visible reefs, lifeguards, best Dec–Apr), [Wannakitesurf](https://wannakitesurf.com/spot/Central_America/St_Kitts/Frigate_Bay/) (2010 photos, "few surfers", several beaches within 10 min).
- No source names the exact launch beach (Frigate Bay Atlantic side, Timothy Beach, Turtle Beach, South Friars all possible), and the only evidence is directories plus school sales pages, no club, federation or travel-guide spot description. A pin would be a guess among beaches facing different ways. Nevis: nothing found.
- Not added (worst case, per the 2 Nov rule): Frigate Bay, Turtle Beach, Nevis. Windy not browsed. Revisit if a school page names its launch beach: Frigate Bay's OSM beach is `osm:w545339776` (about 17.281, -62.689), with `osm:w667342824` the bay.
- App-side note for the Lead: nothing to do until a spot exists; island is tiny, so one anchor entry would cover it.

## São Tomé and Príncipe (WHE-483, 16 Dec 2026), settled, worst case: no spot added
- Two searches. No kite school, club, IKO centre or spot guide found for São Tomé or Príncipe. Coverage is surf only (Santana, Voz da America, Porto Alegre; [Medium](https://medium.com/surfers-hangout/surfing-santana-sao-tomes-finest-point-break-and-the-national-championship-be7c4b4ff6e9)). [Windfinder's country page](https://en.windfinder.com/locations/sao_tome_and_principe) names no kite spot. Kite pages that come up are Cape Verde and Brazil.
- Wind is weak equatorial (about 5 m/s in the Windy.app forecasts seen). Worst case applies: no spot. Windy not browsed. Revisit if a school opens.

## Sierra Leone (WHE-488, 16 Dec 2026): no spot added
- Settled: three searches found no kite school, club, federation or spot guide. Coverage is surf only (Bureh Beach surf club, [Huck](https://www.huckmag.com/article/bureh-beach-sierra-leone-surfing-capital), [Irish Times](https://www.irishtimes.com/news/world/africa/bringing-surfing-to-sierra-leone-now-90-per-cent-of-the-youths-are-surfing-1.4844456), [Tourism Sierra Leone marine adventures](https://tourismsierraleone.com/explore/marine-adventures/)). Wind is light (Freetown daily maxima about 9-15 km/h, calmest Oct-Dec, per Windfinder/weather stats). Worst case applies: no spot. Windy not browsed. Revisit if a kite school opens on the Western Area Peninsula (Lakka, River No. 2, Bureh).
- App-side note for the Lead: nothing to do until a spot exists.

## Somalia (WHE-493, 16 Dec 2026): no spot added
- Settled: two searches found no kite school, club, federation or spot guide in Somalia, Somaliland or Puntland (Mogadishu, Berbera, Bosaso). Results were only Kenya, Egypt, Tanzania ([IKO Kenya](https://www.ikointl.com/destination/kitesurfing-kenya)); Bosaso only appears on forecast pages ([Windy.app](https://windy.app/de/forecast2/spot/565192/Bosaaso/statistics)), which is not evidence of kiting. Security and access (Foreign-office travel advisories) make a spot unusable for travelling riders. Worst case applies: no spot. Windy not browsed. Revisit if a school opens (e.g. Berbera, Bosaso, Mogadishu Lido).
- App-side note for the Lead: nothing to do until a spot exists.

## Solomon Islands (WHE-492, 16 Dec 2026), settled, worst case: no spot added
- Two searches. No kite school, club, IKO centre or spot guide found. Only old Seabreeze forum threads ([Kitesurf Solomon Islands](https://classic.seabreeze.com.au/forums/Kitesurfing/General/Kitesurf-Solomon-Islands), [Wind in Honiara](https://www.seabreeze.com.au/forums/Kitesurfing/General/Wind-in-Honiara-Solomon-Islands)); tourism board ([visitsolomons.com.sb](https://www.visitsolomons.com.sb/?p=5564)) promotes surf and diving only.
- Wind is light and irregular: a kiter reported little above 12-15 kn around Gizo/Kolombangara, trades mainly June-August; Honiara described as having few windy days. Worst case applies: no spot. Windy not browsed. Revisit if a school opens.

## Sudan (WHE-498, 16 Dec 2026): no spot added
- Settled: two searches found no kite school, club or federation in Sudan (Port Sudan, Suakin, Dungonab); results were all Egypt Red Sea ([IKO Egypt](https://app.ikointl.com/destinations/kitesurfing-egypt)). The only mention is a user-submitted, empty listing for [Dungonab Bay](https://en.wannakitesurf.com/spot/Africa/Sudan/Dungonab_Bay) (4x4 access, reef/rocks). One weak source, no school, plus the ongoing conflict and travel advisories: worst case applies, no spot. Windy not browsed. Revisit if a school opens.

## Suriname (WHE-499, 16 Dec 2026): no spot added
- Settled: two searches found no kite school, club, federation or spot guide in Suriname (Paramaribo, Braamspunt, Galibi). IKO directory results cover Bonaire and Curaçao only ([IKO](https://www.ikointl.com/taxonomy/term/145)); Suriname pages are forecast listings ([Windfinder Suriname](https://en.windfinder.com/locations/suriname), [Windy.app Paramaribo](https://windy.app/forecast2/spot/396071/Paramaribo)) or surf/beach/turtle pages (Galibi Nature Reserve, [Lonely Planet](https://www.lonelyplanet.com/points-of-interest/galibi-nature-reserve/1592622)), not evidence of kiting. Muddy coast, turtle-nesting beaches. Worst case applies: no spot. Windy not browsed. Revisit if a school opens (Paramaribo, Braamspunt).
- App-side note for the Lead: nothing to do until a spot exists.

## Tajikistan (WHE-503, 16 Dec 2026): no spot added
- Settled: two searches found no kite school, club or federation in Tajikistan. The only kiting is expedition-style at Lake Karakul (about 3,900 m, Pamir, Tajik National Park permit needed, frozen most of the year, kiteable roughly Sep-Nov): [Kitejungle](https://kitejungle.com/kite-places/tajikistan/karakul), [Cabrinha](https://www.cabrinha.com/blogs/news/polly-tajikistan), [The Kite Mag, Roof of the World Regatta](https://www.thekitemag.com/news/roof-of-the-world-regatta). Kayrakkum and Nurek reservoirs are only mentioned in travel guides, with no kiting source ([Eurasia Travel](https://eurasia.travel/tajikistan/khujand/kayrakkum/)). A remote one-off event site is not a spot a rider drives to: worst case applies, no spot. Windy not browsed. Revisit if a school opens.
- App-side note for the Lead: nothing to do until a spot exists.

## Togo (WHE-507, 16 Dec 2026): no spot added
- Settled: two searches found no kite school, club or federation in Togo. The only kite listing is Lomé Revage on [WannaKiteSurf](https://wannakitesurf.com/spot/Africa/Togo/Lome_Revage), one old user review (comments back to 2010) describing a private beach with an access fee and a rescue swimmer; one source only, no school. Aného is a surf break, not a kite spot ([Surf-Forecast](https://www.surf-forecast.com/breaks/Aneho-Beach/reviews)). Expat forum thread asks about kiting without an answer ([expat.com](https://www.expat.com/fr/forum/afrique/togo/144653-surf-ou-kitesurf-au-togo.html)). Needs two independent sources and a travelling kiter would not know it: worst case applies, no spot. Windy not browsed. Revisit if a school opens in Lomé.

## Timor-Leste (WHE-506, 16 Dec 2026): no spot added
- Settled: two searches found no kite school, club or federation in Timor-Leste. Only anecdotal 2011-2012 forum threads ([Seabreeze 1](https://www.seabreeze.com.au/forums/Kitesurfing/General/East-Timor-kiteboarding?page=1), [Seabreeze 2](https://www.seabreeze.com.au/forums/Kitesurfing/General/East-Timor-Kiteboarding-2)) mention Tacitolu (west of Dili airport), Atauro and Jaco, with mixed wind reports; [Windfinder](https://www.windfinder.com/locations/timor_leste?activity=kitesurfing) lists no kitesurfing locations. One weak source, no infrastructure: worst case applies, no spot. Windy not browsed. Revisit if a school opens (Dili, Atauro, Jaco).
- App-side note for the Lead: nothing to do until a spot exists.

## Madagascar (WHE-436, 16 Dec 2026): one spot added (Sakalava Bay)
- Settled: Sakalava Bay (Diego Suarez, north tip) is the one famous kite spot: reef-protected flat bay with schools. Sources: [IKO Madagascar](https://www.ikointl.com/destinations/kitesurfing-madagascar), [iKsurf travel guide](https://iksurfmag.com/travel-guides/africa/madagascar/sakalava-bay), [Kiterr](https://kiterr.com/?p=7040400), [Manawa lessons](https://www.manawa.com/en-GB/activity/madagascar/sakalava-bay/kitesurfing/kitesurf-lessons-in-sakalava-bay-and-andovokonko-bay-in-madagascar/2457), [KiteParadise FAQ](https://kiteparadise.squarespace.com/faq). Pin is OSM locality `n731360798`; faces about 80° (E), Apple Maps agrees.
- Not added (worst case, one weak source each): Emerald Sea / Babaomby (lodge pages and a Windguru claim, same area as Sakalava), Anakao and Tulear (IKO centre listings only, no spot guide found), Nosy Be (no kite centre found), Lavanono, Tolanaro. Windy not browsed; Overpass was down so no beach-level OSM lookup. Revisit with a second source.
- For the Lead: the build flags the spot `access: ferry` because Madagascar has no entry in `ANCHORS_BY_COUNTRY` (same fix as Morocco): add Antsiranana (-12.279, 49.292) so it routes on the island. App side: forecast and region coverage for Madagascar to check.


## Russia (WHE-476, 16 Dec 2026): one spot added
- Settled: added Blagoveshchenskaya (Bugaz spit, Anapa), liman side, flat water, May-Oct. Sources: [iksurfmag Anapa guide](https://iksurfmag.com/travel-guides/asia/russia/anapa), [tonkosti.ru](https://tonkosti.ru/Бугазская_коса) (about 10 kite schools), [t-j.ru](https://t-j.ru/nauchitsia-kaitu/) (IKO instructor teaching there since 2013), [Yandex Maps TOP SPOT](https://yandex.com/maps/org/topspot/10919271026/). Pin: OSM beach w73413742 on the spit, Apple Maps agrees.
- Not added: Yeysk / Dolzhanskaya (one passing mention each, no school page), Dzhemete, Baltic (Kaliningrad, St Petersburg) and Moscow lakes (nothing kite-specific found). Crimea is Ukraine and was left out. Windy not browsed.
- For the Lead: Russia sits in the Black Sea zone; check the app's forecast regions cover RU. Sanctions and travel advice are not a catalogue matter.

## Saint Lucia (WHE-479, 16 Dec 2026), settled: 2 spots added (LC.csv)
- Anse de Sables (Vieux Fort, basic): main island spot, schools on the beach (The Reef Kite + Surf, Coconut Bay Surf Shack IKO). Sources: [kitejungle](https://kitejungle.com/kite-places/st-lucia/anse-des-sables), [isleblue](https://isleblue.co/magazine/kitesurfing-st-lucia/), [Coconut Bay](https://cbayresort.com/surf-shack/kitesurfing), [windsurf.co.uk micro guide](https://www.windsurf.co.uk/micro-guide-the-reef-vieux-fort-st-lucia). Pinned on OSM Sandy Beach r14987749; Apple Maps agrees (faces SE).
- Cas en Bas (Gros Islet, pro): Aquaholics school on the beach, protected bay for learners ([iksurfmag](https://www.iksurfmag.com/schools/kitesurfing-st-lucia/), [kitejungle](https://kitejungle.com/kite-places/st-lucia)). OSM w673894054; Apple Maps agrees (faces E).
- Not added: Savannes Bay (one guide only, no school), Cap Estate / Reduit (no kite source). Windy not browsed.
- App-side note for the Lead: island, so the build flags both as "needs a ferry" (same as other Caribbean islands); check Saint Lucia gets a Caribbean road anchor / a regions entry so riders there can see them.

## Indonesia (WHE-411, 17 Dec 2026)
- Added Sanur Beach (Bali): flat reef-sheltered water, IKO-listed Rip Curl School of Surf and Bali Kitesurfing School run kite arenas on the beach; dry season May-Sep. Sources: ikointl.com (Rip Curl School of Surf), villa-bali.com kitesurfing guide, unplug-kitesurf.com Sanur. Pin is OSM public beach n1572432793 (south Sanur), direction E agrees with Apple Maps.
- Not added: Ekas Bay (Lombok, one IKO centre only, no second source), Lakey Peak/Sumbawa (surf, one IKO listing), Jeneponto, Bintan (single guide mentions). Settled as worst case: not listed until a second source exists.

## Syria (WHE-502, 19 Dec 2026): settled, no spot added
- Two searches: no kite school, club or federation found. Only Syria's first surf school (Surf Syria, Tartus) and paragliding/diving projects on the coast (theinertia.com, surfertoday.com, syrianguides.com).
- Windfinder lists generic Syrian locations but gives no kite operator. Windy/Chrome not browsed.
- Worst-case rule applies: not added. Revisit if a Tartus/Latakia kite school appears.

## Turkmenistan (WHE-512, 19 Dec 2026)
- No spot added. Only Caspian site with any wind-sport record is Awaza (near Türkmenbaşy): a 2014 PWA windsurf World Cup (light, unreliable wind reported by competitors) and a one-off kite demonstration at the event. No kite school, club or guide found; Windfinder lists Awaza as a wind spot only. Visa and access are also very restrictive. Settled as worst case: not listed until a kite operator or guide appears. Sources: dawn.com/news/1119404, thepeninsulaqatar.com (19 Jul 2014), seabreeze.com.au "New Stop For 2014".

## Uganda (WHE-514), settled: no spots added
- Searched kite schools/clubs for Lake Victoria (Entebbe, Jinja, Ssese Islands) and Lake Albert: none found. Only Entebbe Sailing Club (sailing, self-promotional wind claim) and rafting/jet-ski operators. Regional kiting is Kisumu (Kenya).
- No second source, no school, so per the worst-case rule nothing is added. Windy not browsed.

## Uzbekistan (WHE-520, 19 Dec 2026): settled, worst case: no spot added
- Three searches. Only lead: Tudakul reservoir (Navoi region, near Bukhara), where a "first kitesurfing school in Uzbekistan" was announced for 26-28 May 2023 at the Silk Road Family Resort ([uzbekistan.travel](https://uzbekistan.travel/en/o/first-kitesurfing-school-uzbekistan-opening-tudakol), [afisha.uz](https://www.afisha.uz/ru/gorod/2023/06/07/watersports)). Single launch announcement, no school page, no recent reviews, no wind data: a second source and proof it still runs are missing.
- Aydarkul, Charvak, Aral Sea / Muynak: no kite school or club found (Windfinder lists Charvak as paragliding only). Windy/Chrome not browsed.
- Worst-case rule applies: not added. Revisit if the Tudakul school shows a live page or a second source.

## Vanuatu (WHE-521), settled: no spots added
- Only Efate has any kiting: Takara Beach (shallow flat water, E/ESE/SE wind, high tide only, reef passable only at high tide, Jun-Aug) appears on unplug-kitesurf.com alone (page dated 2019, lists two schools "Kite Vanuatu" and "Vanuatu Kite Surfing" with no details).
- Second source missing: Salt Water Players (vanuatu.travel, Pango Point) lists stand-up paddle only, no kite lessons; Wanderlog "Vanuatu Kite & Surfing" reviews are about surf lessons; no IKO centre; Seabreeze threads/2014 Classic are old and unreadable (403). Kakula Island needs a boat.
- Worst-case rule: one dated source, tide-dependent reef access, nothing added. Windy not browsed.

## Zambia (WHE-525, 19 Dec 2026): settled, worst case: no spot added
- Two searches. Lake Kariba (Siavonga): water sports listed are jet-ski, houseboat, sailing, water skiing, no kiting ([zambiatourism.com](https://www.zambiatourism.com/activities/siavonga-activities/)); crocodiles, hippos and bilharzia along the shore.
- Lake Tanganyika (northern Zambia): one travel-magazine line lists "kite surfing" among activities ([issuu](https://issuu.com/lyngrandemange/docs/issue_5_-_oct-dec_2016/s/13203558)), no school, club or named launch site. Livingstone/Zambezi is rafting only. Lake Mweru: nothing.
- Windy/Chrome not browsed. Worst-case rule applies: not added. Revisit if a Tanganyika (Mpulungu/Nsumbu) or Kariba kite operator appears. Lake Malawi (Malawi) is the regional kite lake.

## Zimbabwe (WHE-526, 19 Dec 2026): settled, no spot added
- Three searches (Kariba, Chivero, Mutirikwi, Harare clubs): no kite school, club or guide. Only sailing (Mazowe Sailing Club, Harare Safari Lodge regattas at Chivero), houseboats, fishing, diving, rafting and Zambezi river surfing. Windfinder has a Lake Chivero station page but no kite operator. Windy/Chrome not browsed.
- Landlocked country, crocodile/hippo lakes: worst-case rule applies, not added. Revisit if a Kariba or Chivero kite operator appears.

- WHE-509 Trinidad and Tobago: added Pigeon Point (Tobago, lagoon, Radical Sports school; kitesurfingmag, Unplug, IKO, vvanat, sportif.travel). Lambeau / Little Rockley (wave spot, no school found) and Trinidad island (Manzanilla, Mayaro: name list only) not added. Windy/Chrome step not done. Build flags ferry (island): Lead to check routing and Caribbean forecast coverage.

## Switzerland (WHE-576, 2026-12-23, settled without Ben)
- Yvonand revived (free, ban 15 Jun–15 Aug) and Portalban added (Pro): sources in docs/validation/ch-all.md. Yvonand's tier is your call (free vs Pro).
- Lake Geneva (Vaud and Geneva), La Tène, Cudrefin, Estavayer, Maggiore stay out: commune corridors unpublished, Promenthoux is a bird reserve, Geneva tolerates only. Worst case applied.
- Settled by WHE-593 (2026-12-24, docs/validation/complete-switzerland.md): St-Sulpice, Walenstadt and Kehlhof added (Pro). Hermance closed by its commune since 2022. No legal launch found at Montreux or Versoix.
- Open: Romanshorn archived, worst case. The town says allowed since 2020, the club factsheet of Dec 2025 shows the shore as closed. A call to the Thurgau cantonal police would settle it.
- Le Bouveret archived only because the build pins it on the Rhône: revive as Pro (ban 1 Oct–31 Mar) once the pipeline is fixed.

- Summer-closure warnings (WHE-574, 2026-12-24): 32 live spots whose private notes say "closed / banned in summer" now carry one hedged "Before you go" line ("Reported closed to kites…: check locally"), worded from the sources already in each note (spot guides, schools, tourist boards). No official text exists for any of them, so no `banned` rule is encoded. Re-searched Le Boucanet, Mellieħa, Poetto and Óbidos on 2026-12-24: still no kite-specific order (Grau-du-Roi beach guide and Transport Malta swimmer-zone notices don't name kites; the 2011 Peniche harbour notice only says special bathing-season notices will follow). Not given a line: spots where the summer limit is only a bathing zone inside a larger open beach (Le Touquet, Deauville, Colleville, Langrune, Courseulles, Ver-sur-Mer, Hardelot, Saint-Malo, Gravelines, Merville: official or already worded as such) and Penthièvre / Erdeven / Lancieux, whose summer rules are already in `banned` or before-you-go text.

## Mauritius and Rodrigues (WHE-592, 24 Dec 2026): settled, worst case applied
- Grand Gaube: guides also ride the SE trade, but it is 122° off the bay launch, so the app scores it 0. Kept.
- La Preneuse and Mon Choisy: guides give N to W wind only; `sector` 160 so a southerly is for advanced riders only.
- La Prairie, Blue Bay, Flic en Flac, One Eye / Chameau / Little Reef / Manawa: not added. Baie du Cap and Rivière des Galets (Cemetery): archived. Reasons in docs/validation/complete-mauritius.md.
- No ban encoded: the minister said on 31 Jul 2025 that there is no kite zone and no permit for individuals. The Kite Surfing Regulations 2015 text was not found; look again if it turns up.

## Tarifa to Huelva and the Canaries, complete review (WHE-596), settled 25 Dec 2026
- One guide is enough for Pro, so the earlier "one guide only" refusals of Güímar, La Garita, Barbate, Sanlúcar, Buzo, Estepona, Sotogrande and Torrox are lifted. This replaces those lines above.
- Summer closures told by one guide only (Rota, El Palmar, Getares, Torreguadiaro, Torrox, Barbate, Buzo, Cabopino) are "Before you go" lines, `banned` stays empty. Bolonia and Balneario keep their 15 Jun–15 Sep dates as the safe choice.
- Official texts now used: Málaga harbour master 2026 (airport no-kite area, marked zones only), Chiclana ordinance art. 24, Cádiz ordinance art. 25.
- Tarifa: a travel site reports a by-law in force since 16 Nov 2026 (level III card, insurance). Official text not found; in the Los Lances note only. Recheck when the town hall text is reachable.
- Bahía Feliz archived, Playa del Águila live instead. Ketchup stays out (no map element at the launch). Tazacorte (La Palma) stays out: one kite-shop blog only.

## Valencia, Murcia, Balearics, eastern Andalusia (WHE-595, 25 Dec 2026): settled, worst case applied
- Calp: town page allows kites only in S, SSW and SW wind, and from 19:00 (1 Jun-31 Aug) or 10:00 (1 Sep-15 Oct). Hours encoded, `sector` 130; SE can't be excluded with today's columns.
- Cullera – Racó archived (a guide says kiting is banned), replaced by El Pollo. Valencia – El Saler archived (no authorised channel, Valencia Plaza May 2023).
- Motril and Carchuna: town ordinance art. 22, no kites on the beach 11:00-20:00 in bathing season. Dates 15 Jun-15 Sep come from the press, not the ordinance.
- Ibiza closed 1 Jun-31 Oct and Formentera 1 May-31 Oct: wider than the Eivissa ordinance (1 Jul-30 Sep); Ca Marí uses the Illetes dates by analogy.
- Almerimar and Roquetas: guides report no kiting 15 Jun-15 Sep, no official text. Warning only, no ban.
- Open: Tamarit decree for 2026 not found (2024 renewal used); Cabo de Gata buoyed zones not confirmed for 2026; Salobreña has no kite rule found.
- Left out Windy markers and reasons: docs/validation/complete-es-med.md.

## Northern Spain (WHE-597, 25 Dec 2026): worst case applied
- Corrubedo – A Ladeira archived: kitesurf banned on the park beaches (Decreto 90/2021). Zarautz stays archived: town by-law.
- Los Peligros: ban 1 Jun–30 Sep kept, school only. Luanco, Gijón – San Lorenzo: summer bans reported by guides, no by-law read, so a warning and not `banned`.
- Laida: "kite only north of Sandinderi island" comes from the press and a guesthouse; the Urdaibai reserve text was not readable.
- Open, Ben's call: nine Windy markers with one guide each (Ponzos, Santa Comba, Ancoradoiro, Lariño, Nerga, Moris, Rostro, Abelleira, Oriñón) are left out. Reasons in docs/validation/complete-es-north.md.

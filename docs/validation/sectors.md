# Open water per spot: proposed sectors (WHE-266)

## Lead's read (27 Nov)

- **Coves (89): safe to apply, with a few false alarms.** A cove sector only takes winds away (it scores more angles as offshore), so the worst case is a hidden good day, never an unsafe one. Some come from a harbour or headland that doesn't really shelter the beach: likely Vila Praia de Âncora (harbour) and L'Hospitalet de l'Infant (port). The real coves look right: Cala Tirant, Anavyssos, La Fosca, Ftelia.
- **Points (5): don't apply.** They would add winds that are offshore today, and at least two are wrong. Ouistreham and Saint-Brevin sit by a jetty at a river mouth, and the estuary behind the jetty counts as sea. That would make a south wind at Riva-Bella look rideable when it's offshore. If any of them should be a point, set it by hand.
- **How it measures.** From the shoreline in front of the pin (15 m out), 72 rays out to 1 km; land strips under 80 m across (breakwaters, groynes) don't block a ray. Spots with land within 100 m on the sea side, unstable widths (500 m vs 1 km over 30° apart), or water on two separate sides are left alone and listed at the end.
- **Apply:** `python3 tools/apply_sectors.py <measures.json> --all-coves` (or `--ids …`) writes the `sector` column, then the normal catalogue build publishes it.

Measured 676 sea spots with `tools/measure_sectors.py` (rays every 5° from the pin, open water out to 1 km, checked at 500 m and 2 km). 443 are straight beaches and stay as they are. **94 sectors are proposed**: 89 coves (fewer rideable winds: safer) and 5 points (more rideable winds: check these first). 137 spots look odd and are left alone, listed at the end.

Rule used: with the default offshore tolerance a wind 100° or more off the beach scores 0.

## Points: winds that become rideable

| Spot | Beach faces | Open water | Change |
|---|---|---|---|
| Cuxhaven – Kugelbake (`de-cuxhaven-kugelbake`) | NE 47° | 275° | SSE–NW (150–305°) |
| Ouistreham – Riva-Bella (`fr-ouistreham-riva-bella`) | NE 41° | 260° | SE–WNW (145–300°) |
| Husum – Dockkoog (`de-husum-dockkoog`) | W 274° | 225° | NNE–NE (15–55°), SE–S (130–170°) |
| Saint-Brevin – Le Pointeau (`fr-saint-brevin-le-pointeau`) | W 272° | 225° | NNE–NE (15–55°), SE–S (130–170°) |
| Baarland (`nl-baarland`) | SSE 158° | 215° | NNE–NE (25–55°), W–WNW (260–290°) |

## Coves: winds that become offshore (score 0)

| Spot | Beach faces | Open water | Change |
|---|---|---|---|
| Menorca – Cala Tirant (`es-menorca-cala-tirant`) | N 357° | 45° | NNE–E (30–95°), W–NW (260–320°) |
| Ftelia (`gr-ftelia`) | NNE 21° | 65° | ENE–ESE (65–120°), WNW–NNW (285–335°) |
| Anavyssos (`gr-anavyssos`) | SE 142° | 80° | NE–E (45–90°), SSW–WSW (195–240°) |
| Palamós (La Fosca) (`es-palamos-la-fosca`) | ESE 118° | 85° | NNE–ENE (20–65°), S–SW (175–215°) |
| Vila Praia de Âncora (`pt-vila-praia-de-ancora`) | WSW 255° | 85° | SSE–SSW (155–200°), NW–N (310–350°) |
| L'Hospitalet de l'Infant (`es-l-hospitalet-de-l-infant`) | S 171° | 100° | ENE–ESE (75–110°), SW–W (235–270°) |
| Bormes-les-Mimosas – Cabasson (`fr-bormes-les-mimosas-cabasson`) | WSW 252° | 100° | SSE–S (155–190°), NW–N (315–350°) |
| Cloughey (`gb-cloughey`) | ENE 76° | 100° | NNW–NNE (340–15°), SE–S (140–175°) |
| Tiree – The Maze (`gb-tiree-the-maze`) | W 268° | 100° | NNW–N (330–5°), S–SSW (170–205°) |
| Tiree – Balevullin (`gb-tiree-balevullin`) | NNW 335° | 105° | NE–ENE (40–75°), WSW–W (240–270°) |
| Garrylucas (`ie-garrylucas`) | SW 230° | 105° | SE–SSE (135–165°), WNW–NNW (295–330°) |
| Foz do Douro – Cabedelo (`pt-foz-do-douro-cabedelo`) | WSW 258° | 105° | SSE–SSW (160–195°), NW–N (325–355°) |
| Sant Martí d'Empúries (`es-sant-marti-d-empuries`) | ENE 70° | 110° | NNW–N (330–0°), SE–SSE (135–165°) |
| Poole Harbour – Shore Road (`gb-poole-harbour-shore-road`) | SW 216° | 110° | ESE–SSE (120–150°), WNW–NW (285–315°) |
| Mikri Vigla (`gr-mikri-vigla`) | NW 314° | 110° | NNE–NE (20–50°), SW–WSW (215–245°) |
| Louisburgh – Carrownisky (`ie-louisburgh-carrownisky`) | W 270° | 110° | NNW–N (335–5°), S–SSW (170–200°) |
| Torre Canne (`it-torre-canne`) | E 88° | 110° | N–NNE (350–20°), SSE–S (155–185°) |
| L'Île-Rousse – Plage Napoléon (`fr-l-ile-rousse-plage-napoleon`) | NNE 24° | 115° | E–ESE (95–120°), WNW–NW (285–315°) |
| Fouras – Plage Nord (`fr-fouras-plage-nord`) | NNW 348° | 115° | ENE–E (60–85°), WSW–W (250–280°) |
| Troon – South Beach (`gb-troon-south-beach`) | SSW 212° | 115° | ESE–SE (115–140°), W–NW (280–310°) |
| Maharees – Sandy Bay (`ie-maharees-sandy-bay`) | ESE 114° | 115° | NNE–NE (15–45°), S–SSW (185–210°) |
| Cullera – Platja del Racó (`es-cullera-platja-del-raco`) | SE 135° | 120° | NE–ENE (35–60°), SSW–SW (205–230°) |
| Vilanova i la Geltrú (La Farola) (`es-vilanova-i-la-geltru-la-farola`) | SE 135° | 120° | NE–ENE (40–65°), SSW–SW (210–235°) |
| Corrubedo – A Ladeira (`es-corrubedo-a-ladeira`) | NW 304° | 120° | NNE–NE (15–40°), SSW–SW (205–230°) |
| Trégunc – Kersidan (`fr-tregunc-kersidan`) | S 185° | 120° | E–ESE (90–115°), W–WNW (260–285°) |
| Llangennith (Rhossili Bay) (`gb-llangennith-rhossili-bay`) | NW 310° | 120° | NNE–NE (20–45°), SSW–SW (210–235°) |
| Sagres – Tonel (`pt-sagres-tonel`) | W 265° | 120° | NNW–N (335–0°), SSE–S (165–190°) |
| Los Caños de Meca (`es-los-canos-de-meca`) | SE 130° | 125° | NE–NE (35–55°), SSW–SW (205–230°) |
| Cambrils (Platja del Regueral) (`es-cambrils-platja-del-regueral`) | S 170° | 125° | ENE–E (70–95°), WSW–W (245–265°) |
| Lancieux (`fr-lancieux`) | NNW 328° | 125° | NE–ENE (45–65°), SW–WSW (230–255°) |
| Daymer Bay (`gb-daymer-bay`) | W 272° | 125° | NNW–N (345–10°), S–SSW (175–195°) |
| Nin – Kraljičina plaža (`hr-nin-kraljicina-plaza`) | N 358° | 125° | ENE–E (75–95°), W–WNW (260–285°) |
| Inch Beach (`ie-inch-beach`) | SW 222° | 125° | SE–SSE (125–150°), WNW–NW (295–320°) |
| Streedagh (`ie-streedagh`) | N 10° | 125° | E–ESE (85–110°), W–WNW (275–295°) |
| Putzu Idu (`it-putzu-idu`) | WSW 243° | 125° | SE–S (145–170°), NW–NNW (320–340°) |
| Jastarnia (Hel Peninsula) (`pl-jastarnia-hel-peninsula`) | SSW 195° | 125° | E–ESE (100–120°), W–WNW (270–295°) |
| Carrapateira – Amado (`pt-carrapateira-amado`) | WNW 294° | 125° | N–NNE (10–30°), SSW–SW (195–220°) |
| Nørre Vorupør (`dk-nrre-vorupr`) | NNW 341° | 130° | ENE–E (60–80°), WSW–W (245–265°) |
| Tallinn – Kakumäe (`ee-tallinn-kakumae`) | W 277° | 130° | N–NNE (355–15°), S–SSW (180–200°) |
| Gran Canaria – Vargas (`es-gran-canaria-vargas`) | E 101° | 130° | N–NNE (5–25°), S–SSW (180–200°) |
| Tarifa – Balneario (`es-tarifa-balneario`) | WSW 250° | 130° | SSE–S (155–175°), NNW–N (330–350°) |
| Mesquer – Sorlock (`fr-mesquer-sorlock`) | NW 305° | 130° | NNE–NE (25–45°), SSW–SW (210–230°) |
| Gwithian (`gb-gwithian`) | NW 307° | 130° | NNE–NE (25–45°), SSW–SW (210–230°) |
| Cranfield (`gb-cranfield`) | S 186° | 130° | E–ESE (90–110°), W–WNW (265–285°) |
| Golden Beach (Chrysi Akti) (`gr-golden-beach-chrysi-akti`) | S 169° | 130° | ENE–E (70–90°), WSW–W (245–265°) |
| Rena Majore (`it-rena-majore`) | WNW 303° | 130° | NNE–NE (20–40°), SSW–SW (205–225°) |
| Dakhla – Oum Labouir (Westpoint) (`ma-dakhla-oum-labouir-westpoint`) | W 274° | 130° | N–N (350–10°), S–SSW (175–195°) |
| Scheveningen (`nl-scheveningen`) | NNW 329° | 130° | NE–ENE (45–65°), SW–WSW (230–250°) |
| Harlingen (`nl-harlingen`) | WSW 258° | 130° | SSE–S (160–180°), NNW–N (335–355°) |
| Delfzijl (`nl-delfzijl`) | NNE 28° | 130° | ESE–SE (105–125°), WNW–NW (290–310°) |
| Cuxhaven – Grimmershörn (`de-cuxhaven-grimmershorn`) | ENE 69° | 135° | SSE–SSE (150–165°), NNW–N (330–350°) |
| Klitmøller (`dk-klitmller`) | N 351° | 135° | ENE–E (70–90°), WSW–W (255–270°) |
| Fuerteventura – Costa Calma (`es-fuerteventura-costa-calma`) | SE 129° | 135° | NNE–NE (30–50°), SSW–SW (210–225°) |
| O Grove – A Mexilloeira (`es-o-grove-a-mexilloeira`) | NNW 336° | 135° | NE–ENE (55–75°), WSW–WSW (240–255°) |
| Somo (`es-somo`) | NW 326° | 135° | NE–ENE (45–65°), SW–WSW (230–245°) |
| Kalajoki – Hiekkasärkät (`fi-kalajoki-hiekkasarkat`) | WNW 288° | 135° | N–NNE (10–25°), S–SSW (190–210°) |
| Sète – La Corniche (`fr-sete-la-corniche`) | SSE 164° | 135° | ENE–E (65–85°), WSW–W (245–260°) |
| Lannion – Beg Léguer (`fr-lannion-beg-leguer`) | W 265° | 135° | NNW–N (345–5°), S–S (170–185°) |
| Viganj (Pelješac) (`hr-viganj-peljesac`) | SW 219° | 135° | ESE–SE (120–140°), WNW–NW (300–315°) |
| San Foca (`it-san-foca`) | NE 38° | 135° | ESE–SE (120–135°), WNW–NW (300–320°) |
| Essaouira (`ma-essaouira`) | W 278° | 135° | N–NNE (0–15°), S–SSW (180–200°) |
| Öland – Böda (`se-oland-boda`) | ENE 68° | 135° | SSE–SSE (150–165°), NNW–N (330–350°) |
| Algeciras – Palmones (`es-algeciras-palmones`) | SE 144° | 140° | NE–ENE (45–60°), SW–WSW (225–240°) |
| Mallorca – Sa Ràpita (`es-mallorca-sa-rapita`) | SSW 210° | 140° | ESE–SE (110–125°), WNW–NW (290–305°) |
| Carnac – Grande Plage (`fr-carnac-grande-plage`) | S 185° | 140° | E–E (85–100°), W–W (265–280°) |
| Étables – Les Godelins (`fr-etables-les-godelins`) | E 79° | 140° | SSE–S (160–175°), NNW–N (340–355°) |
| Llandudno – West Shore (`gb-llandudno-west-shore`) | SW 234° | 140° | SE–SSE (135–150°), NW–NNW (315–330°) |
| Tyrella (`gb-tyrella`) | SSE 162° | 140° | ENE–E (65–80°), WSW–W (245–260°) |
| Keros (`gr-keros`) | SE 125° | 140° | NNE–NE (25–40°), SSW–SW (205–220°) |
| Carrapateira – Bordeira (`pt-carrapateira-bordeira`) | NW 319° | 140° | NE–NE (40–55°), SW–SW (220–235°) |
| Rügen – Thiessow (Weststrand) (`de-rugen-thiessow-weststrand`) | SW 236° | 145° | SE–SSE (140–150°), NW–NNW (320–335°) |
| Bjert Strand (`dk-bjert-strand`) | S 175° | 145° | E–E (80–90°), W–W (260–270°) |
| Gran Canaria – Bahía Feliz (`es-gran-canaria-bahia-feliz`) | SSE 166° | 145° | ENE–E (70–80°), WSW–W (250–265°) |
| Estepona – Guadalmansa (Heaven) (`es-estepona-guadalmansa-heaven`) | SSE 158° | 145° | ENE–ENE (60–75°), WSW–WSW (245–255°) |
| Carchuna (`es-carchuna`) | SSE 168° | 145° | ENE–E (70–85°), WSW–W (255–265°) |
| Riumar (Ebro delta) (`es-riumar-ebro-delta`) | NNE 20° | 145° | ESE–ESE (105–115°), W–WNW (280–295°) |
| Oléron – Plaisance (`fr-oleron-plaisance`) | NE 49° | 145° | SE–SE (135–145°), NW–NW (310–325°) |
| Larmor-Plage – Toulhars (`fr-larmor-plage-toulhars`) | SE 139° | 145° | NE–NE (40–55°), SW–SW (225–235°) |
| Le Ster (`fr-le-ster`) | S 180° | 145° | E–E (85–95°), W–W (265–280°) |
| Hillion – Bon Abri (`fr-hillion-bon-abri`) | NNE 15° | 145° | E–ESE (100–115°), W–WNW (280–290°) |
| Antifer (`fr-antifer`) | W 264° | 145° | N–N (350–0°), SSE–S (165–180°) |
| Weymouth – Overcombe (`gb-weymouth-overcombe`) | SE 145° | 145° | NE–ENE (45–60°), SW–WSW (230–240°) |
| Minnis Bay (`gb-minnis-bay`) | NW 323° | 145° | NE–ENE (50–60°), SW–WSW (225–240°) |
| Tiree – Crossapol (`gb-tiree-crossapol`) | SSE 165° | 145° | ENE–E (70–80°), WSW–W (250–265°) |
| Mastichari (`gr-mastichari`) | N 349° | 145° | ENE–E (75–85°), WSW–W (250–265°) |
| Astros (`gr-astros`) | SE 127° | 145° | NNE–NE (30–40°), SSW–SW (210–225°) |
| Gizzeria – Hang Loose Beach (`it-gizzeria-hang-loose-beach`) | SW 233° | 145° | SE–SSE (135–150°), NW–NNW (320–330°) |
| Tangier – Achakar (Cap Spartel) (`ma-tangier-achakar-cap-spartel`) | WNW 290° | 145° | NNE–NNE (15–30°), SSW–SSW (195–205°) |
| Borestranda (`no-borestranda`) | WSW 243° | 145° | SE–SSE (145–160°), NNW–NNW (330–340°) |

## Left alone: check by eye

| Spot | Why |
|---|---|
| Terschelling – Groene Strand (`nl-terschelling-groene-strand`) | land 11 m away toward 119° (groyne, pier or notch next to the pin): check by eye |
| Oostvoorne (`nl-oostvoorne`) | land 19 m away toward 310° (groyne, pier or notch next to the pin): check by eye |
| Lista (`no-lista`) | land 22 m away toward 255° (groyne, pier or notch next to the pin): check by eye |
| Six-Fours – Le Brusc (`fr-six-fours-le-brusc`) | land 23 m away toward 233° (groyne, pier or notch next to the pin): check by eye |
| Lavrio (`gr-lavrio`) | land 25 m away toward 20° (groyne, pier or notch next to the pin): check by eye |
| Saal (Saaler Bodden) (`de-saal-saaler-bodden`) | land 25 m away toward 306° (groyne, pier or notch next to the pin): check by eye |
| Korfos (`gr-korfos`) | land 32 m away toward 137° (groyne, pier or notch next to the pin): check by eye |
| Cayeux-sur-Mer – La Mollière (`fr-cayeux-sur-mer-la-molliere`) | land 34 m away toward 276° (groyne, pier or notch next to the pin): check by eye |
| Fehmarn – Lemkenhafen (Orther Reede) (`de-fehmarn-lemkenhafen-orther-reede`) | land 39 m away toward 165° (groyne, pier or notch next to the pin): check by eye |
| Premantura (Kamenjak) (`hr-premantura-kamenjak`) | land 40 m away toward 150° (groyne, pier or notch next to the pin): check by eye |
| Büsum – Perlebucht (`de-busum-perlebucht`) | land 44 m away toward 155° (groyne, pier or notch next to the pin): check by eye |
| Dagebüll (`de-dagebull`) | land 46 m away toward 183° (groyne, pier or notch next to the pin): check by eye |
| Capo Mannu (`it-capo-mannu`) | land 47 m away toward 229° (groyne, pier or notch next to the pin): check by eye |
| Machrihanish (`gb-machrihanish`) | land 54 m away toward 302° (groyne, pier or notch next to the pin): check by eye |
| Hoylake – Red Rocks (`gb-hoylake-red-rocks`) | land 6 m away toward 298° (groyne, pier or notch next to the pin): check by eye |
| Talamone (`it-talamone`) | land 60 m away toward 145° (groyne, pier or notch next to the pin): check by eye |
| Fécamp (`fr-fecamp`) | land 60 m away toward 246° (groyne, pier or notch next to the pin): check by eye |
| Gallipoli – Lido Pizzo (`it-gallipoli-lido-pizzo`) | land 63 m away toward 289° (groyne, pier or notch next to the pin): check by eye |
| Marseille – Pointe Rouge (`fr-marseille-pointe-rouge`) | land 65 m away toward 263° (groyne, pier or notch next to the pin): check by eye |
| Lanzarote – Costa Teguise (`es-lanzarote-costa-teguise`) | land 65 m away toward 64° (groyne, pier or notch next to the pin): check by eye |
| Alaçatı (`tr-alacat`) | land 72 m away toward 18° (groyne, pier or notch next to the pin): check by eye |
| Elafonisi (`gr-elafonisi`) | land 79 m away toward 258° (groyne, pier or notch next to the pin): check by eye |
| Gorliz (`es-gorliz`) | land 8 m away toward 356° (groyne, pier or notch next to the pin): check by eye |
| Bonifacio – Piantarella (`fr-bonifacio-piantarella`) | land 81 m away toward 26° (groyne, pier or notch next to the pin): check by eye |
| Texel – Dijkmanshuizen (`nl-texel-dijkmanshuizen`) | land 85 m away toward 59° (groyne, pier or notch next to the pin): check by eye |
| Bol (Brač) (`hr-bol-brac`) | land 88 m away toward 198° (groyne, pier or notch next to the pin): check by eye |
| Menorca – Punta Prima (`es-menorca-punta-prima`) | land 94 m away toward 190° (groyne, pier or notch next to the pin): check by eye |
| Kalafati (`gr-kalafati`) | land 95 m away toward 195° (groyne, pier or notch next to the pin): check by eye |
| Borkum – Nordstrand (`de-borkum-nordstrand`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Rügen – Schaprode (`de-rugen-schaprode`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Amrum – Wittdün Badebucht (`de-amrum-wittdun-badebucht`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Sylt – List (Königshafen) (`de-sylt-list-konigshafen`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Copenhagen – Amager Strandpark (`dk-copenhagen-amager-strandpark`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Krik Vig (`dk-krik-vig`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Fuerteventura – Majanicho (`es-fuerteventura-majanicho`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Mar Menor – Los Narejos (`es-mar-menor-los-narejos`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Santander – Los Peligros (`es-santander-los-peligros`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Gijón – El Arbeyal (`es-gijon-el-arbeyal`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Bonifacio – Tonnara (`fr-bonifacio-tonnara`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Carro (`fr-carro`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Bénodet – Lagune du Letty (`fr-benodet-lagune-du-letty`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Pouldreuzic – Penhors (`fr-pouldreuzic-penhors`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Jonville (Réville) (`fr-jonville-reville`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Les Hemmes de Marck (`fr-les-hemmes-de-marck`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Bantham (`gb-bantham`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Walney Island – Earnse Bay (`gb-walney-island-earnse-bay`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Tiree – Balephuil (`gb-tiree-balephuil`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Nafplio (Karathona) (`gr-nafplio-karathona`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Vouliagmeni (`gr-vouliagmeni`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Tramore (`ie-tramore`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Mulranny (`ie-mulranny`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Magheraroarty (`ie-magheraroarty`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Dakhla – Dune Blanche (`ma-dakhla-dune-blanche`) | no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect |
| Tiree – Gott Bay (`gb-tiree-gott-bay`) | open water centred 159° away from the beach direction: check the pin or direction |
| L'Escala (Platja dels Riells) (`es-l-escala-platja-dels-riells`) | open water centred 31° away from the beach direction: check the pin or direction |
| Sutton – Burrow Beach (`ie-sutton-burrow-beach`) | open water centred 33° away from the beach direction: check the pin or direction |
| Belhaven Bay (`gb-belhaven-bay`) | open water centred 36° away from the beach direction: check the pin or direction |
| Laida (Mundaka) (`es-laida-mundaka`) | open water centred 38° away from the beach direction: check the pin or direction |
| Felixstowe Ferry (`gb-felixstowe-ferry`) | open water centred 41° away from the beach direction: check the pin or direction |
| Bassin d'Arcachon – La Hume (`fr-bassin-d-arcachon-la-hume`) | open water centred 42° away from the beach direction: check the pin or direction |
| Primel-Trégastel (`fr-primel-tregastel`) | unstable: 105° at 500 m, 40° at 1 km |
| Downings (`ie-downings`) | unstable: 105° at 500 m, 70° at 1 km |
| Santa Cristina (Oleiros) (`es-santa-cristina-oleiros`) | unstable: 110° at 500 m, 50° at 1 km |
| Roundstone – Gurteen Bay (`ie-roundstone-gurteen-bay`) | unstable: 115° at 500 m, 70° at 1 km |
| Belmullet – Elly Bay (`ie-belmullet-elly-bay`) | unstable: 115° at 500 m, 75° at 1 km |
| Ereaga (Getxo) (`es-ereaga-getxo`) | unstable: 125° at 500 m, 80° at 1 km |
| Varberg – Apelviken (`se-varberg-apelviken`) | unstable: 130° at 500 m, 75° at 1 km |
| Ajaccio – Capo di Feno (`fr-ajaccio-capo-di-feno`) | unstable: 130° at 500 m, 90° at 1 km |
| Brest – Moulin Blanc (`fr-brest-moulin-blanc`) | unstable: 130° at 500 m, 95° at 1 km |
| Gran Canaria – Arinaga (`es-gran-canaria-arinaga`) | unstable: 135° at 500 m, 85° at 1 km |
| Kouremenos (Palaikastro) (`gr-kouremenos-palaikastro`) | unstable: 140° at 500 m, 100° at 1 km |
| Mellieħa Bay (Għadira) (`mt-melliea-bay-gadira`) | unstable: 140° at 500 m, 75° at 1 km |
| Tenerife – El Médano (`es-tenerife-el-medano`) | unstable: 140° at 500 m, 90° at 1 km |
| Gravelines – Petit-Fort-Philippe (`fr-gravelines-petit-fort-philippe`) | unstable: 145° at 500 m, 105° at 1 km |
| IJmuiden (`nl-ijmuiden`) | unstable: 145° at 500 m, 110° at 1 km |
| Saint-Florent – La Roya (`fr-saint-florent-la-roya`) | unstable: 150° at 500 m, 100° at 1 km |
| Sant Carles de la Ràpita (Badia dels Alfacs) (`es-sant-carles-de-la-rapita-badia-dels-alfacs`) | unstable: 150° at 500 m, 105° at 1 km |
| La Pineda (`es-la-pineda`) | unstable: 150° at 500 m, 110° at 1 km |
| Lefkandi (`gr-lefkandi`) | unstable: 150° at 500 m, 115° at 1 km |
| Saint-Jean-de-Luz (`fr-saint-jean-de-luz`) | unstable: 150° at 500 m, 95° at 1 km |
| Aguieira (Ría de Muros) (`es-aguieira-ria-de-muros`) | unstable: 155° at 500 m, 105° at 1 km |
| Crozon – Goulien (`fr-crozon-goulien`) | unstable: 155° at 500 m, 115° at 1 km |
| Ballyholme (Bangor) (`gb-ballyholme-bangor`) | unstable: 155° at 500 m, 80° at 1 km |
| Saint-Lunaire – Longchamp (`fr-saint-lunaire-longchamp`) | unstable: 160° at 500 m, 115° at 1 km |
| Les Sables-d'Olonne – Grande Plage (`fr-les-sables-d-olonne-grande-plage`) | unstable: 160° at 500 m, 120° at 1 km |
| Lozari (`fr-lozari`) | unstable: 160° at 500 m, 125° at 1 km |
| Gijón – San Lorenzo (`es-gijon-san-lorenzo`) | unstable: 160° at 500 m, 90° at 1 km |
| Lampaul-Ploudalmézeau – Trois Moutons (`fr-lampaul-ploudalmezeau-trois-moutons`) | unstable: 165° at 500 m, 100° at 1 km |
| Galway – Silverstrand (Barna) (`ie-galway-silverstrand-barna`) | unstable: 165° at 500 m, 110° at 1 km |
| Tiree – Balephetrish (`gb-tiree-balephetrish`) | unstable: 165° at 500 m, 120° at 1 km |
| El Puerto – Valdelagrana (`es-el-puerto-valdelagrana`) | unstable: 165° at 500 m, 125° at 1 km |
| Porto Cesareo – Torre Lapillo (`it-porto-cesareo-torre-lapillo`) | unstable: 165° at 500 m, 125° at 1 km |
| Ameland – Waddenzee (`nl-ameland-waddenzee`) | unstable: 165° at 500 m, 125° at 1 km |
| La Rochelle – Aytré (`fr-la-rochelle-aytre`) | unstable: 165° at 500 m, 130° at 1 km |
| Saint-Cast – Grande Plage (`fr-saint-cast-grande-plage`) | unstable: 165° at 500 m, 130° at 1 km |
| Loutsa (Artemida) (`gr-loutsa-artemida`) | unstable: 165° at 500 m, 130° at 1 km |
| Villasimius – Campulongu (`it-villasimius-campulongu`) | unstable: 165° at 500 m, 130° at 1 km |
| Neeltje Jans (`nl-neeltje-jans`) | unstable: 165° at 500 m, 130° at 1 km |
| Redondela – Cesantes (`es-redondela-cesantes`) | unstable: 170° at 500 m, 110° at 1 km |
| Porto Pollo (`it-porto-pollo`) | unstable: 170° at 500 m, 125° at 1 km |
| Segur de Calafell (`es-segur-de-calafell`) | unstable: 170° at 500 m, 130° at 1 km |
| La Torche (`fr-la-torche`) | unstable: 170° at 500 m, 130° at 1 km |
| Santec – Le Dossen (`fr-santec-le-dossen`) | unstable: 170° at 500 m, 130° at 1 km |
| Oyambre (`es-oyambre`) | unstable: 170° at 500 m, 135° at 1 km |
| Crozon – Morgat (`fr-crozon-morgat`) | unstable: 175° at 500 m, 100° at 1 km |
| Algajola – Plage d'Algajola (`fr-algajola-plage-d-algajola`) | unstable: 175° at 500 m, 120° at 1 km |
| Crozon – Kersiguénou (`fr-crozon-kersiguenou`) | unstable: 175° at 500 m, 120° at 1 km |
| Porto-Pollo – Plage du Taravo (`fr-porto-pollo-plage-du-taravo`) | unstable: 175° at 500 m, 125° at 1 km |
| Port-la-Nouvelle (`fr-port-la-nouvelle`) | unstable: 175° at 500 m, 125° at 1 km |
| Saint-Cyr-sur-Mer – Les Lecques (`fr-saint-cyr-sur-mer-les-lecques`) | unstable: 175° at 500 m, 130° at 1 km |
| Saint-Malo – Le Sillon (`fr-saint-malo-le-sillon`) | unstable: 175° at 500 m, 135° at 1 km |
| Rosses Point (`ie-rosses-point`) | unstable: 175° at 500 m, 135° at 1 km |
| El Portil (`es-el-portil`) | unstable: 175° at 500 m, 140° at 1 km |
| Rossnowlagh (`ie-rossnowlagh`) | unstable: 175° at 500 m, 140° at 1 km |
| Sola – Solastranden (`no-sola-solastranden`) | unstable: 175° at 500 m, 140° at 1 km |
| Patos (Nigrán) (`es-patos-nigran`) | unstable: 180° at 500 m, 115° at 1 km |
| Assérac – Pont-Mahé (`fr-asserac-pont-mahe`) | unstable: 180° at 500 m, 120° at 1 km |
| Glyfada (`gr-glyfada`) | unstable: 180° at 500 m, 130° at 1 km |
| Hellestø (`no-hellest`) | unstable: 180° at 500 m, 130° at 1 km |
| Apani (`it-apani`) | unstable: 180° at 500 m, 135° at 1 km |
| Liencres (Valdearenas) (`es-liencres-valdearenas`) | unstable: 180° at 500 m, 145° at 1 km |
| Freshwater West (`gb-freshwater-west`) | unstable: 180° at 500 m, 145° at 1 km |
| Tenby – South Beach (`gb-tenby-south-beach`) | unstable: 180° at 500 m, 145° at 1 km |
| Longniddry Bents (`gb-longniddry-bents`) | unstable: 180° at 500 m, 145° at 1 km |
| Caminha – Moledo (`pt-caminha-moledo`) | unstable: 180° at 500 m, 145° at 1 km |
| Dunfanaghy – Killahoey (`ie-dunfanaghy-killahoey`) | unstable: 185° at 500 m, 115° at 1 km |
| Cleethorpes (Humberston) (`gb-cleethorpes-humberston`) | unstable: 185° at 500 m, 125° at 1 km |
| Brancaster (`gb-brancaster`) | unstable: 185° at 500 m, 130° at 1 km |
| Doniños (Ferrol) (`es-doninos-ferrol`) | unstable: 185° at 500 m, 135° at 1 km |
| Vignola Mare (`it-vignola-mare`) | unstable: 185° at 500 m, 145° at 1 km |
| Le Havre (`fr-le-havre`) | unstable: 190° at 500 m, 145° at 1 km |
| Port-Camargue – Plage Sud (`fr-port-camargue-plage-sud`) | unstable: 200° at 500 m, 145° at 1 km |
| Afiartis – Makry Gialos (`gr-afiartis-makry-gialos`) | unstable: 70° at 500 m, 35° at 1 km |
| Brusand (`no-brusand`) | water on 2 separate sides (100° wide toward 138°, 75° wide toward 230°): spit or channel, consider a second side |
| Pounta (`gr-pounta`) | water on 2 separate sides (110° wide toward 258°, 65° wide toward 5°): spit or channel, consider a second side |
| Sagres – Martinhal (`pt-sagres-martinhal`) | water on 2 separate sides (45° wide toward 90°, 60° wide toward 148°): spit or channel, consider a second side |
| Lo Stagnone (Marsala) (`it-lo-stagnone-marsala`) | water on 2 separate sides (80° wide toward 172°, 100° wide toward 282°): spit or channel, consider a second side |

# App Store Connect: what to enter

**Next version: [Version 1.5: paste this](#version-15-paste-this)**, one ready-to-paste block per
language. Everything below it is the 1.0 setup, in the order App Store Connect asks for it; its
store texts are superseded by the 1.5 blocks. Last updated 2026-12-25.

Server base URL used below: `https://wheretokite-api.wheretokite-api.workers.dev` (replace it
everywhere once the custom domain is live).

## Version 1.5: paste this

**This is the one source of truth for the store page.** Four languages: English, Spanish, French and
Portuguese (Portugal), the ones live in App Store Connect (Ben, 25 Dec: no German, Dutch or Brazilian
page). The texts start from what was live on 25 Dec 2026, so Ben's own edits are kept (name
`Where To Kite`, no list of places). Checked by `python3 tools/check_store_texts.py`.

Facts checked on 25 Dec 2026: **1,083 spots** (`testStoreTextSpotCountStaysTrue` fails under 1,000);
140 added in France (71), Spain (56), Mauritius (9) and Switzerland (4); 43 pins moved over 100 m;
"Before you go" on 375 spots, was 64. The app itself still speaks German and Dutch. Only free features
are described: no Pro, no paywall.

**What 1.5 adds since 1.4:**

| What riders get | Card |
|---|---|
| 140 new spots in four countries, pins moved, safety lines | WHE-592 to 596, 598 to 601 |
| Tide times 30 min later, matching real gauges; local delays in lagoons and the Wadden Sea | WHE-583, WHE-584 |
| A tide spot with no tide data says so and is Worth a try at best | WHE-570 |
| Alcochete has tide times; Sotavento's lagoon counts only when it has water | WHE-582, WHE-579 |
| Sotavento's blue area follows the coast; short message far from any spot | WHE-609, WHE-581 |

**Not in 1.5:** northern Spain (WHE-597, not finished) and Go alerts.

**Steps**

0. **Upload:** Xcode → Window → Organizer → Archives → WhereToKite **1.5 (1)** → **Distribute App** →
   **App Store Connect** → **Upload**. Wait for Apple's email (10–30 min).
1. App Store Connect → **iOS App** → **+** → version `1.5` → build **1.5 (1)**.
2. For each of the four languages: promotional text, description and What's New → **Save**. The name,
   subtitle, keywords, screenshots and URLs carry over from 1.4: nothing to change.
3. **Add for Review** → **Submit**.

### English (U.K.)

| Field | Text |
|---|---|
| Name | `Where To Kite` |
| Subtitle | `Kitesurf forecast for your day` |
| Keywords | `kitesurfing,kiteboarding,gusts,tide,beach,knots,weather,waves,flat,tarifa,leucate,dakhla,best,today` |

**Promotional text**

```
Tell it where you start, how far you'll drive and when you ride. Where To Kite checks over 1,000 kite spots worldwide and tells you where to go.
```

**Description**

```
Where should you kite today? Where To Kite answers in one search.

Set your start point, how far you'll drive, the day and your session. Where To Kite checks the wind forecast at every well-known kite spot in reach and ranks them, with the best two-hour window, the wind and gusts you'll get, and the kite to rig. Up to three hours' drive and four days ahead.

THE WIND, MATCHED TO YOUR KITES
Enter your weight, level and kites once. Every hour is scored on what matters on the water:
• Strength: does it fit one of your kites?
• Steadiness: gusts against the mean wind.
• Direction: the wind against the way each beach faces. Side-onshore is best, offshore scores zero.

OVER 1,000 KITE SPOTS
Each beach's direction is measured from map data and checked. Tide-dependent spots get the tide forecast. Seasonal bans and summer bathing zones are built in.

EVERY SPOT AT A GLANCE
• Hour-by-hour wind and gust chart.
• The weather and the air temperature.
• Wave height and water temperature, when you ask for flat or wavy water.
• The spot's grade for each of the next four days, at your hours.
• Nothing works on your day? It shows the next day that does.

SAFETY FIRST
Thunderstorms, darkness and banned hours score zero. A confidence rating shows how far the weather models agree for your day.

ALSO
• Real drive times and directions (Apple Maps, Google Maps, Waze).
• Find any spot by name.
• Favourites in their own tab.
• Add your own secret spot: it's ranked like the others.
• No signal? Your last forecasts stay on screen for up to three hours.
• Spot wrong? Report it from the app; fixes reach everyone without an update.
• In English, Spanish, French, German, Dutch and Portuguese.

NO ACCOUNT, NO TRACKING, NO ADS
Your profile and spots stay on your phone.

Scores are estimates from weather forecasts, not safety advice. Always check conditions and local rules on site, and ride at your own risk.

Weather data by Open-Meteo.com. Spots © OpenStreetMap contributors.
```

**What's New**

```
• Over 1,000 kite spots: 140 new ones in France, Spain, Mauritius and Switzerland, and dozens of launch points moved to the right beach.
• Before you go: 375 spots now tell you what to watch for, such as local rules, hazards and risky winds. It was 64.
• More accurate tides: times now line up with real tide gauges, including in lagoons and the Wadden Sea.
• No tide data for a tidal spot? The app says so, and never calls it a Go.
```

### Spanish (Spain)

| Field | Text |
|---|---|
| Name | `Where To Kite` |
| Subtitle | `Previsión kitesurf para tu día` |
| Keywords | `kiteboard,rachas,marea,playa,nudos,meteo,olas,cometa,tramontana,levante,tarifa,hoy,mejor,dónde` |

**Promotional text**

```
Dinos desde dónde sales, cuánto quieres conducir y cuándo navegas. Where To Kite mira más de 1000 spots de kite en todo el mundo y te dice adónde ir.
```

**Description**

```
¿Dónde hago kite hoy? Where To Kite te lo dice en una sola búsqueda.

Elige tu punto de salida, cuánto quieres conducir, el día y tu sesión. Where To Kite consulta la previsión de viento en cada spot de kite conocido a tu alcance y los ordena, con la mejor ventana de dos horas, el viento y las rachas que tendrás y la cometa que montar. Hasta tres horas de trayecto y cuatro días vista.

EL VIENTO, SEGÚN TUS COMETAS
Indica una vez tu peso, tu nivel y tus cometas. Cada hora se puntúa según lo que importa en el agua:
• Fuerza: ¿encaja con alguna de tus cometas?
• Regularidad: las rachas frente al viento medio.
• Dirección: el viento frente a la orientación de cada playa. El side-onshore es lo mejor; el offshore puntúa cero.

MÁS DE 1000 SPOTS
La orientación de cada playa se mide con datos de mapas y se comprueba. Los spots que dependen de la marea tienen la previsión de mareas. Se tienen en cuenta las prohibiciones de temporada y las zonas de baño de verano.

CADA SPOT DE UN VISTAZO
• Gráfico de viento y rachas hora a hora.
• El tiempo y la temperatura del aire.
• Altura de las olas y temperatura del agua, si buscas agua plana o con olas.
• La nota del spot para cada uno de los próximos cuatro días, en tu horario.
• ¿Nada funciona ese día? Te muestra el siguiente día que sí.

LA SEGURIDAD PRIMERO
Las tormentas, la noche y las horas prohibidas puntúan cero. Un indicador de fiabilidad te dice cuánto coinciden los modelos meteorológicos para tu día.

ADEMÁS
• Tiempos de trayecto reales y cómo llegar (Apple Maps, Google Maps, Waze).
• Busca cualquier spot por su nombre.
• Tus favoritos en su propia pestaña.
• Añade tu spot secreto: se clasifica como los demás.
• ¿Sin cobertura? Tus últimas previsiones siguen en pantalla hasta tres horas.
• ¿Un spot está mal? Avísalo desde la app; la corrección llega a todos sin actualizar.
• En español, inglés, francés, alemán, neerlandés y portugués.

SIN CUENTA, SIN RASTREO, SIN ANUNCIOS
Tu perfil y tus spots se quedan en tu teléfono.

Las puntuaciones son estimaciones a partir de previsiones meteorológicas, no consejos de seguridad. Comprueba siempre las condiciones y las normas locales en el spot, y navega bajo tu propia responsabilidad.

Datos meteorológicos de Open-Meteo.com. Spots © colaboradores de OpenStreetMap.
```

**What's New**

```
• Más de 1000 spots de kite: 140 nuevos en Francia, España, Mauricio y Suiza, y decenas de puntos de salida colocados en la playa correcta.
• Antes de ir: 375 spots te dicen ahora a qué prestar atención, como normas locales, peligros y vientos arriesgados. Antes eran 64.
• Mareas más precisas: las horas coinciden ahora con los mareógrafos reales, también en lagunas y en el mar de Frisia.
• ¿Sin datos de marea en un spot que depende de ella? La app te lo dice y nunca lo marca como Go.
```

### French (France)

| Field | Text |
|---|---|
| Name | `Where To Kite` |
| Subtitle | `Météo kitesurf pour ta session` |
| Keywords | `kiteboard,prévision,rafales,marée,plage,nœuds,aile,vagues,tramontane,mistral,leucate,où,kiter` |

**Promotional text**

```
Dis d'où tu pars, combien de route tu acceptes et quand tu rides. Where To Kite regarde plus de 1 000 spots de kite dans le monde entier et te dit où aller.
```

**Description**

```
On kite où aujourd'hui ? Where To Kite te répond en une seule recherche.

Choisis ton point de départ, le temps de route que tu acceptes, le jour et ta session. Where To Kite consulte la prévision de vent sur chaque spot de kite connu à ta portée et les classe, avec le meilleur créneau de deux heures, le vent et les rafales que tu auras et l'aile à gonfler. Jusqu'à trois heures de route et quatre jours à l'avance.

LE VENT, SELON TES AILES
Indique une fois ton poids, ton niveau et ton quiver. Chaque heure est notée sur ce qui compte sur l'eau :
• Force : convient-elle à une de tes ailes ?
• Régularité : les rafales comparées au vent moyen.
• Direction : le vent face à l'orientation de chaque plage. Le side-on est idéal, l'offshore vaut zéro.

PLUS DE 1 000 SPOTS
L'orientation de chaque plage est mesurée à partir de données cartographiques, puis vérifiée. Les spots à marée ont la prévision des marées. Les interdictions saisonnières et les zones de baignade d'été sont prises en compte.

CHAQUE SPOT EN UN COUP D'ŒIL
• Le vent et les rafales heure par heure.
• La météo et la température de l'air.
• La hauteur des vagues et la température de l'eau, si tu cherches de l'eau plate ou des vagues.
• La note du spot pour chacun des quatre prochains jours, à tes heures.
• Rien ne marche ce jour-là ? Le prochain jour qui marche.

LA SÉCURITÉ D'ABORD
Les orages, la nuit et les heures interdites valent zéro. Un indice de confiance te dit à quel point les modèles météo s'accordent pour ton jour.

AUSSI
• De vrais temps de trajet et l'itinéraire (Apple Plans, Google Maps, Waze).
• Trouve n'importe quel spot par son nom.
• Tes favoris dans leur propre onglet.
• Ajoute ton spot secret : il est classé comme les autres.
• Pas de réseau ? Tes dernières prévisions restent affichées jusqu'à trois heures.
• Un spot est faux ? Signale-le depuis l'app ; la correction arrive chez tout le monde sans mise à jour.
• En français, anglais, espagnol, allemand, néerlandais et portugais.

PAS DE COMPTE, PAS DE PISTAGE, PAS DE PUB
Ton profil et tes spots restent sur ton téléphone.

Les notes sont des estimations à partir de prévisions météo, pas des conseils de sécurité. Vérifie toujours les conditions et les règles locales sur place, et navigue à tes risques.

Données météo Open-Meteo.com. Spots © contributeurs OpenStreetMap.
```

**What's New**

```
• Plus de 1 000 spots de kite : 140 nouveaux en France, en Espagne, à Maurice et en Suisse, et des dizaines de mises à l'eau replacées sur la bonne plage.
• Avant d'y aller : 375 spots t'indiquent maintenant à quoi faire attention, comme les règles locales, les dangers et les vents risqués. Il y en avait 64.
• Des marées plus justes : les heures correspondent maintenant aux vrais marégraphes, y compris dans les lagunes et la mer des Wadden.
• Pas de données de marée pour un spot qui en dépend ? L'app te le dit, et ne le classe jamais en Go.
```

### Portuguese (Portugal)

| Field | Text |
|---|---|
| Name | `Where To Kite` |
| Subtitle | `Previsão de kitesurf para hoje` |
| Keywords | `kiteboard,rajadas,maré,praia,nós,meteo,ondas,nortada,lagoa,guincho,peniche,melhor,amanhã,onde` |

**Promotional text**

```
Diz de onde partes, quanto queres conduzir e quando vais para a água. O Where To Kite vê mais de 1000 spots de kite em todo o mundo e diz-te onde ir.
```

**Description**

```
Onde vais fazer kite hoje? O Where To Kite responde numa só pesquisa.

Escolhe o ponto de partida, quanto tempo queres conduzir, o dia e a sessão. O Where To Kite consulta a previsão do vento em cada spot de kite conhecido ao teu alcance e ordena-os, com a melhor janela de duas horas, o vento e as rajadas que vais ter e o kite a montar. Até três horas de viagem e quatro dias de previsão.

O VENTO, À MEDIDA DOS TEUS KITES
Indica uma vez o teu peso, o teu nível e os teus kites. Cada hora é avaliada pelo que conta na água:
• Força: serve para algum dos teus kites?
• Regularidade: as rajadas comparadas com o vento médio.
• Direção: o vento face à orientação de cada praia. Side-onshore é o ideal; offshore vale zero.

MAIS DE 1000 SPOTS
A orientação de cada praia é medida a partir de dados de mapas e verificada. Os spots que dependem da maré têm a previsão de marés. As proibições sazonais e as zonas balneares de verão são tidas em conta.

CADA SPOT NUM RELANCE
• Vento e rajadas hora a hora.
• O tempo e a temperatura do ar.
• Altura das ondas e temperatura da água, se procuras água lisa ou com ondas.
• A nota do spot para cada um dos próximos quatro dias, no teu horário.
• Nada dá nesse dia? Mostra-te o próximo dia que dá.

SEGURANÇA PRIMEIRO
Trovoada, noite e horas proibidas valem zero. Um índice de confiança mostra até que ponto os modelos meteorológicos concordam para o teu dia.

E AINDA
• Tempos de viagem reais e caminho até lá (Apple Maps, Google Maps, Waze).
• Encontra qualquer spot pelo nome.
• Os teus favoritos num separador próprio.
• Adiciona o teu spot secreto: entra no ranking como os outros.
• Sem rede? As tuas últimas previsões ficam no ecrã até três horas.
• Um spot está errado? Avisa pela app; a correção chega a todos sem atualizar.
• Em português, inglês, espanhol, francês, alemão e neerlandês.

SEM CONTA, SEM RASTREIO, SEM PUBLICIDADE
O teu perfil e os teus spots ficam no teu telemóvel.

As notas são estimativas a partir de previsões meteorológicas, não conselhos de segurança. Confirma sempre as condições e as regras locais no spot e pratica por tua conta e risco.

Dados meteorológicos: Open-Meteo.com. Spots © colaboradores do OpenStreetMap.
```

**What's New**

```
• Mais de 1000 spots de kite: 140 novos em França, Espanha, Maurícia e Suíça, e dezenas de pontos de entrada colocados na praia certa.
• Antes de ires: 375 spots dizem-te agora a que deves ter atenção, como regras locais, perigos e ventos arriscados. Antes eram 64.
• Marés mais certas: as horas batem agora certo com os marégrafos reais, também em lagoas e no mar de Wadden.
• Sem dados de maré num spot que depende dela? A app avisa-te e nunca o marca como Go.
```

## 0. Before you start

| What | Status | Where |
|---|---|---|
| Apple Developer Program (€99/yr) | done? | developer.apple.com |
| Name + contact email on `/privacy` and `/support` (GDPR) | **missing** | give them to Claude: `OPERATOR_NAME`, `CONTACT_EMAIL` in `server/wrangler.toml`, then redeploy |
| EU trader status (Digital Services Act) | **to decide** | App Store Connect → Business. See below |
| `main` pushed | **waiting** | say "push" |
| Agreements, tax, banking | not needed for a free app | Business → Agreements: accept the Free Apps agreement |

**EU trader status.** Required to be distributed in the 27 EU countries. Declaring yourself a
trader means your address, phone number and email are shown publicly on the store page.
Declaring yourself a non-trader is allowed if the app isn't a commercial activity, which is
true for a free v1 without purchases or ads. You'll have to switch to trader when Pro goes on
sale. Your call.

- Non-trader now: Business → Agreements → Compliance → Digital Services Act → Complete
  Compliance Requirements → "This is not a trader account" → Done. No contact details asked.
- Trader later (before v2 with Pro is submitted): the app → App Information → App Store
  Regulations and Permits → Digital Services Act → Edit. The first time, you enter and verify
  the contact details shown on the store page.
- Apple's own page: [Manage EU DSA trader requirements](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/).
  Apple says it can't decide for you and that it isn't legal advice.

## 1. Create the app (Apps → +)

| Field | Value |
|---|---|
| Platform | iOS |
| Name | `WhereToKite` |
| Primary language | English (U.K.). |
| Bundle ID | `com.benjcvd.wheretokite` (register it first under Certificates, IDs & Profiles if it isn't listed; Xcode's automatic signing usually did it) |
| SKU | `wheretokite-ios` (internal, anything unique) |
| User access | Full access |

## 2. App information

| Field | Value |
|---|---|
| Subtitle (30 max) | `Best kite spot for your day` |
| Category | Primary: **Sports**. Secondary: **Weather** |
| Privacy policy URL | `https://wheretokite-api.wheretokite-api.workers.dev/privacy`: entered on the **App Privacy** page (Edit next to Privacy Policy), once per language |
| Support URL | `https://wheretokite-api.wheretokite-api.workers.dev/support`: entered on the **version 1.0** page, once per language (English, Spanish, French, Portuguese) |
| Marketing URL | leave empty |
| Copyright | `2026 Benjamin Chevignard` (or your company name): on the **version 1.0** page, General App Information block, below the build |
| Content rights | "Yes, it contains third-party content, and I have the rights": weather from Open-Meteo (CC BY 4.0) and spots from OpenStreetMap (ODbL), both credited in the app |

## 3. Store listing (version 1.0)

**Promotional text** (170 max, can be changed anytime without review):

```
Tell it where you start, how far you'll drive and when you ride. WhereToKite checks the wind at every famous kite spot in reach and tells you where to go.
```

**Description** (4,000 max):

```
Where should you kite today? WhereToKite answers in one search.

Set your start point, how long you're willing to drive, the day and your session (morning, afternoon, evening or your own hours). WhereToKite checks the forecast at every well-known kite spot in reach and gives you a ranked list, with the best two-hour window at each spot. Up to three hours' drive and four days ahead.

MATCHED TO YOU AND YOUR KITES
Enter your weight, your level and the kites in your quiver once. Each hour is scored on what matters on the water:
• Wind strength: does it fit one of your kites, for a chill or an intense session?
• Steady wind: gusts compared with the mean wind.
• Direction: the wind against the way each beach faces. Side-onshore is best, offshore scores zero.

THE SPOTS
Over 900 famous kitesurf spots, all over the world. Each beach's direction is measured from map data and checked, so onshore, side-shore and offshore are told apart. Spots that only work at a certain tide get the tide forecast. Seasonal bans and summer bathing zones are taken into account.

SAFETY FIRST
Thunderstorms, darkness and banned hours score zero. A confidence rating tells you how far the weather models agree for your day.

ALSO
• Real drive times from Apple Maps.
• An hourly wind and gust chart for every spot, and directions in one tap.
• Add your own secret spot: it gets ranked like the others.
• Something wrong about a spot? Report it from the app; fixes reach everyone without an update.

NO ACCOUNT, NO TRACKING
Your profile and your own spots stay on your phone. No ads.

Scores are estimates from weather forecasts, not safety advice. Always check the conditions and local rules on site, and ride at your own risk.

Weather data by Open-Meteo.com. Spots © OpenStreetMap contributors.
```

**Keywords** (100 max, commas, no spaces after commas; don't repeat words from the name):

```
kitesurf,kitesurfing,kiteboarding,wind,forecast,spot,beach,tide,gusts,knots,weather,flat water
```

Don't name competitors (Windy, Windguru…) in keywords or text: App Review rejects it.

**What's new**: not shown for a first version.

## 3b. Store listing in Spanish

The app is in English and Spanish, so the store page can be too. Add the language once:

1. **App Information** (left column) → language menu at the top right (it shows
   "English (U.S.)") → **Add language** → **Spanish (Spain)**. Spanish (Mexico) can be
   added later for Latin America.
2. Still in Spanish (Spain), fill in **Name** `WhereToKite` and **Subtitle** below, then **Save**.
3. **iOS App → 1.0 Prepare for Submission** → the same language menu → **Spanish (Spain)** →
   paste the promotional text, description and keywords below, then **Save**.
4. Screenshots: if you leave them empty, the English ones show. Spanish ones come from the
   `store-screenshots` skill with the simulator in Spanish.

The URLs are **not** shared: in each language, enter the same Support URL on the version page and
the same Privacy Policy URL on App Privacy, or Add for Review fails with "This field is required".

| Field | Value |
|---|---|
| Subtitle (30 max) | `Spots de kite según el viento` |

**Promotional text**:

```
Clasificación de los spots de kitesurf a tu alcance según la previsión de viento, para el día y la franja horaria que elijas. En todo el mundo.
```

**Description**:

```
WhereToKite indica en qué spots de kitesurf habrá mejores condiciones para un día y una franja horaria concretos.

Indicas tu punto de salida, el tiempo máximo de trayecto, el día y la franja (temprano, tarde, atardecer u horario personalizado). La app consulta la previsión de cada spot al que puedes llegar en ese tiempo y los ordena, con la mejor ventana de dos horas de cada uno. Trayectos de hasta tres horas y previsión de hasta cuatro días.

CÓMO SE PUNTÚA
Indicas una vez tu peso, tu nivel y tus cometas. Cada hora se puntúa según:
• la fuerza del viento, comparada con el rango de uso de tus cometas;
• la regularidad del viento (rachas frente al viento medio);
• la dirección del viento respecto a la orientación de la playa. El viento offshore puntúa cero.

SPOTS
Más de 900 spots de kitesurf conocidos en todo el mundo. La orientación de cada playa se calcula a partir de los datos cartográficos de OpenStreetMap y se comprueba. En los spots que dependen de la marea se tiene en cuenta la previsión de mareas, así como las prohibiciones de temporada y las zonas de baño de verano.

SEGURIDAD
Las horas con riesgo de tormenta, las horas nocturnas y los periodos de prohibición puntúan cero. Un índice de fiabilidad indica en qué medida coinciden los modelos meteorológicos para el día elegido.

OTRAS FUNCIONES
• Tiempos de trayecto calculados con Mapas de Apple.
• Gráfico horario de viento y rachas para cada spot, e indicaciones para llegar.
• Añadir tus propios spots, que se ordenan igual que los demás.
• Avisar de un error en un spot desde la app; las correcciones se aplican sin actualizar la app.

DATOS PERSONALES
No hace falta cuenta. Tu perfil y tus spots se quedan en tu teléfono. Sin publicidad ni rastreo.

Las puntuaciones son estimaciones basadas en previsiones meteorológicas y no son un consejo de seguridad. Comprueba siempre las condiciones y la normativa local en el spot.

Datos meteorológicos: Open-Meteo.com. Spots: © colaboradores de OpenStreetMap.
```

**Keywords**:

```
kitesurf,kite,viento,previsión,playa,marea,rachas,nudos,tiempo,agua plana,cometa,terral,levante
```

## 3c. Store listing in French

Same steps as [Spanish](#3b-store-listing-in-spanish), with **French (France)** as the
language. It also serves the other French-speaking stores.

| Field | Value |
|---|---|
| Subtitle (30 max) | `Spots de kite selon le vent` |

**Promotional text**:

```
Classement des spots de kitesurf à portée de route selon la prévision de vent, pour le jour et le créneau de votre choix. Dans le monde entier.
```

**Description**:

```
WhereToKite indique les spots de kitesurf où les conditions seront les meilleures pour un jour et un créneau donnés.

Vous indiquez votre point de départ, le temps de route maximum, le jour et le créneau (matin, après-midi, soir ou horaires personnalisés). L'application récupère la prévision de chaque spot accessible dans ce temps de route et les classe, avec pour chacun le meilleur créneau de deux heures. Temps de route jusqu'à trois heures, prévisions jusqu'à quatre jours.

CALCUL DE LA NOTE
Vous renseignez une fois votre poids, votre niveau et vos ailes. Chaque heure est notée selon :
• la force du vent, comparée à la plage d'utilisation de vos ailes ;
• la régularité du vent (rafales par rapport au vent moyen) ;
• la direction du vent par rapport à l'orientation de la plage. Un vent offshore donne une note nulle.

SPOTS
Plus de 900 spots de kitesurf connus dans le monde entier. L'orientation de chaque plage est calculée à partir des données cartographiques d'OpenStreetMap, puis vérifiée. Pour les spots qui dépendent de la marée, la prévision de marée est prise en compte, ainsi que les interdictions saisonnières et les zones de baignade estivales.

SÉCURITÉ
Les heures avec risque d'orage, les heures de nuit et les périodes d'interdiction reçoivent une note nulle. Un indice de confiance indique dans quelle mesure les modèles météo concordent pour le jour choisi.

AUTRES FONCTIONS
• Temps de trajet calculés avec Apple Plans.
• Graphique horaire du vent et des rafales pour chaque spot, et itinéraire.
• Ajout de vos propres spots, classés comme les autres.
• Signalement d'une erreur sur un spot depuis l'application ; les corrections sont appliquées sans mise à jour.

DONNÉES PERSONNELLES
Aucun compte n'est nécessaire. Votre profil et vos spots restent sur votre téléphone. Pas de publicité, pas de pistage.

Les notes sont des estimations calculées à partir de prévisions météo et ne constituent pas un avis de sécurité. Vérifiez toujours les conditions et la réglementation locale sur place.

Données météo : Open-Meteo.com. Spots : © contributeurs OpenStreetMap.
```

**Keywords**:

```
kitesurf,kite,vent,prévision,météo,plage,marée,rafales,nœuds,aile,eau plate,glisse,kiteboard
```

## 4. Screenshots

- iPhone only: **6.9" display, 1320 × 2868 px**; Apple scales them down for smaller iPhones.
  A 6.3" copy (1206 × 2622) sits next to each set in case App Store Connect asks for it.
- One captioned set per store language (WHE-561, shot on a clean Go day from Barcelona, free plan):
  `docs/store/6.9/en/`, `es/`, `fr/`, `pt/` (the Portugal page; the app screens are in its
  Brazilian Portuguese). Drag them in **file order** under each language:
  1. Results: the best spot for the day, ranked ("Where to kite, ranked in seconds").
  2. Spot page: map, score and the wind against your kite ("Matched to your kites").
  3. Wind hour by hour, Before you go, next days ("The wind you'll get, hour by hour").
  4. Favorites ("Your favourite spots at a glance").
  5. Rider profile: weight, kites, level ("Set your weight, level and kites").
  6. "How is this scored?" ("Every score explained").
- Search results show the first three. Captions and order live in `tools/store_captions.py`;
  how to reshoot: the `store-screenshots` skill.

## 5. App Privacy

**Privacy policy URL**: as above. Then "Do you or your third-party partners collect data from
this app?" → **Yes**. Declare exactly these data types, and for each one answer: **not linked
to the user's identity**, **not used for tracking**.

| Data type (Apple's name) | Purpose | What it is in the app |
|---|---|---|
| Location → **Coarse Location** | App Functionality | Rough area of the start point (about 10 km) and spot positions, sent to the server for forecasts (or to Open-Meteo directly when the server can't be reached) |
| Usage Data → **Product Interaction** | Analytics | "How was it?" answers (spot, day, score, rating) |
| Diagnostics → **Crash Data** | App Functionality | iOS MetricKit crash reports |
| Diagnostics → **Performance Data** | App Functionality | MetricKit hang and resource reports |
| User Content → **Other User Content** | App Functionality | "Report an issue" text, published as a GitHub issue |

Not collected: contact info, health, financial info, precise location (the start point goes
from the phone to Apple Maps directly, which is Apple's own service), identifiers, purchases,
contacts, browsing or search history, sensitive info.

App Attest (WHE-291): each report carries a one-time proof from Apple that it comes from the
genuine app. The key is new for every report and never reused, so it isn't an identifier and
nothing is linked to the rider: nothing to declare. It's authentication, so the encryption
answer stays exempt.

Directions: the phone hands the spot to Apple Maps, Google Maps or Waze (the rider's pick). That is
the rider opening another app, not collection by WhereToKite: nothing to declare, no SDK involved.

These match `App/WhereToKite/PrivacyInfo.xcprivacy` and the `/privacy` page. If one of them
changes, update all three.

## 6. Age rating, encryption

**Age rating questionnaire**: answer **None / No** everywhere: no violence, no sexual content,
no profanity, no drugs, no gambling, no contests, no horror, no medical content. "Unrestricted
web access": **No**. "User-generated content shown to other users in the app": **No** (reports
go to GitHub and are not shown in the app). Expected result: **4+**.

**Export compliance**: already answered in the build (`ITSAppUsesNonExemptEncryption = NO`,
HTTPS only), so App Store Connect won't ask.

## 7. Pricing and availability

| Field | Value |
|---|---|
| Price | **Free** (USD 0, tier 0) |
| In-app purchases | none in v1 (Pro is hidden: `PaywallMode.freeOnly`) |
| Availability | All countries: the spot list is worldwide |
| Pre-order | No |
| Distribution | Public (App Store) |

## 8. App Review information

| Field | Value |
|---|---|
| Sign-in required | **No** (no account in the app) |
| Contact | your first name, last name, phone, email (private, only for Apple) |
| Attachment | none |

**Notes for the reviewer** (paste):

```
WhereToKite ranks kite spots within driving distance for a chosen day and session. No account or purchase is needed.

To test:
1. On first launch, accept the safety terms and fill in the rider profile (any values, e.g. 75 kg, intermediate, 9 m and 12 m kites).
2. On the Kite tab ("Where to kite?"), tap the start point and type "Tarifa" (Tarifa has several spots in reach). Pick a day and a session.
3. The ranked list of spots updates by itself. Tap a spot to see the hourly wind chart and directions.

Location is used only as the start point and is optional: any town can be typed instead. The catalogue is worldwide but limited to well-known kite spots, so a start point far from any of them returns no spots.

"Report an issue" sends a short anonymous report that is published as an issue on our public GitHub repository; the app says so before sending. Weather data comes from Open-Meteo through our server (directly from Open-Meteo if our server can't be reached).
```

## 9. Build and submission, in order

1. Push `main`, wait for the catalogue build on GitHub (it updates the bundled `Data/spots.json`).
2. Xcode: scheme WhereToKite, destination "Any iOS Device (arm64)" → **Product → Archive**.
3. Organizer → **Distribute App → App Store Connect → Upload**. Tick "Automatically manage
   version and build number". Wait for the "processing complete" email (10–30 min).
4. **TestFlight**: add yourself and a few riders as internal or external testers. External
   testers need a short beta review (usually under 24 h), with "What to test" text.
5. Once the build is tested: version 1.0 → select the build → fill sections 2 to 8 → **Add
   for Review** → **Submit**. Choose "Manually release this version" to pick the launch day.
6. Review usually takes 24–48 h. Answer any message from App Review in Resolution Center.

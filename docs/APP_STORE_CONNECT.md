# App Store Connect: what to enter for v1

Everything to fill in for WhereToKite 1.0, in the order App Store Connect asks for it. Text in
code blocks is ready to paste. Last updated 2026-10-23.

Server base URL used below: `https://wheretokite-api.wheretokite-api.workers.dev` (replace it
everywhere once the custom domain is live).

## 0. Before you start

| What | Status | Where |
|---|---|---|
| Apple Developer Program (€99/yr) | done? | developer.apple.com |
| Name + contact email on `/privacy` and `/support` (GDPR) | **missing** | give them to Claude: `OPERATOR_NAME`, `CONTACT_EMAIL` in `server/wrangler.toml`, then redeploy |
| EU trader status (Digital Services Act) | **to decide** | App Store Connect → Business. See below |
| `main` pushed (Morocco fix in the bundled catalogue) | **waiting** | say "push" |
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
| Primary language | English (U.K.). The app UI is English; Europe is the market |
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
Over 900 famous kitesurf spots, most of them in Europe and Morocco, from Tarifa to Sylt and from Leucate to Dakhla. Each beach's direction is measured from map data and checked, so onshore, side-shore and offshore are told apart. Spots that only work at a certain tide get the tide forecast. Seasonal bans and summer bathing zones are taken into account.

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
   "English (U.S.)") → **Add language** → **Spanish (Spain)**. Coverage is Europe and
   Morocco, so Spain is enough: no need for Spanish (Mexico).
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
Clasificación de los spots de kitesurf a tu alcance según la previsión de viento, para el día y la franja horaria que elijas. Europa y Marruecos.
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
Más de 900 spots de kitesurf conocidos, la mayoría en Europa y Marruecos. La orientación de cada playa se calcula a partir de los datos cartográficos de OpenStreetMap y se comprueba. En los spots que dependen de la marea se tiene en cuenta la previsión de mareas, así como las prohibiciones de temporada y las zonas de baño de verano.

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
language. It also covers Belgium, Switzerland and Morocco, so no French (Canada) needed.

| Field | Value |
|---|---|
| Subtitle (30 max) | `Spots de kite selon le vent` |

**Promotional text**:

```
Classement des spots de kitesurf à portée de route selon la prévision de vent, pour le jour et le créneau de votre choix. Europe et Maroc.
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
Plus de 900 spots de kitesurf connus, pour la plupart en Europe et au Maroc. L'orientation de chaque plage est calculée à partir des données cartographiques d'OpenStreetMap, puis vérifiée. Pour les spots qui dépendent de la marée, la prévision de marée est prise en compte, ainsi que les interdictions saisonnières et les zones de baignade estivales.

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

## 3d. Store listing in Brazilian Portuguese

**Paste this only once the Brazil spots are live in the app** (they come with the spot
catalogue, no app release needed): the text promises spots in Brazil.

Same steps as [Spanish](#3b-store-listing-in-spanish), with **Portuguese (Brazil)** as the
language. The app itself is in Brazilian Portuguese from this version on; iPhones set to
European Portuguese should get it too (not checked on a device). Without a **Portuguese (Portugal)** store page, the App Store
in Portugal shows the English one.

| Field | Value |
|---|---|
| Subtitle (30 max) | `Spots de kite conforme o vento` |

**Promotional text**:

```
Ranking dos spots de kitesurf ao seu alcance conforme a previsão de vento, para o dia e o horário que você escolher. Brasil, Europa e Marrocos.
```

**Description**:

```
O WhereToKite mostra em quais spots de kitesurf as condições vão estar melhores para um dia e um horário específicos.

Você informa o ponto de partida, o tempo máximo de trajeto, o dia e o horário (manhã, tarde, fim de tarde ou horário personalizado). O app consulta a previsão de cada spot que você alcança nesse tempo e monta um ranking, com a melhor janela de duas horas de cada um. Trajetos de até três horas e previsão de até quatro dias.

COMO A NOTA É CALCULADA
Você informa uma vez seu peso, seu nível e seus kites. Cada hora recebe uma nota conforme:
• a força do vento, comparada com a faixa de uso dos seus kites;
• a constância do vento (rajadas em relação ao vento médio);
• a direção do vento em relação à orientação da praia. Vento offshore (terral) recebe nota zero.

SPOTS
Mais de 900 spots de kitesurf conhecidos, a maioria na Europa e no Marrocos, além do Brasil. A orientação de cada praia é calculada a partir dos dados de mapa do OpenStreetMap e conferida. Nos spots que dependem da maré, a previsão de maré entra na conta, assim como as proibições sazonais e as áreas de banho.

SEGURANÇA
Horas com risco de tempestade, horas noturnas e períodos de proibição recebem nota zero. Um índice de confiança mostra o quanto os modelos meteorológicos concordam para o dia escolhido.

OUTROS RECURSOS
• Tempos de trajeto calculados com os Mapas da Apple.
• Gráfico hora a hora de vento e rajadas para cada spot, e rotas até lá.
• Adicione seus próprios spots, que entram no ranking como os outros.
• Relate um erro em um spot pelo app; as correções chegam a todos sem atualizar o app.

DADOS PESSOAIS
Não precisa de conta. Seu perfil e seus spots ficam no seu celular. Sem anúncios e sem rastreamento.

As notas são estimativas feitas a partir de previsões do tempo e não são um conselho de segurança. Sempre confira as condições e as regras locais no spot.

Dados meteorológicos: Open-Meteo.com. Spots: © colaboradores do OpenStreetMap.
```

**Keywords**:

```
kitesurf,kite,vento,previsão,praia,maré,rajadas,nós,tempo,flat,lagoa,velejar,kiteboard
```

## 3e. Store listing in German

Same steps as [Spanish](#3b-store-listing-in-spanish), with **German** as the language. The
app itself is in German from this version on. One German page covers Germany, Austria and
Switzerland.

| Field | Value |
|---|---|
| Subtitle (30 max) | `Kitespots passend zum Wind` |

**Promotional text**:

```
Die Kitespots in deiner Reichweite, sortiert nach der Windvorhersage für den Tag und die Uhrzeit, die du wählst. Europa und Marokko.
```

**Description**:

```
WhereToKite zeigt dir, an welchen Kitespots die Bedingungen an einem bestimmten Tag und zu einer bestimmten Uhrzeit am besten sind.

Du gibst deinen Startpunkt, die maximale Fahrzeit, den Tag und deine Session an (morgens, nachmittags, abends oder eigene Uhrzeiten). Die App prüft die Vorhersage an jedem bekannten Kitespot in Reichweite und sortiert sie, mit dem besten Zwei-Stunden-Fenster für jeden Spot. Bis zu drei Stunden Fahrt und vier Tage im Voraus.

PASSEND ZU DIR UND DEINEN KITES
Du gibst einmal dein Gewicht, dein Level und deine Kites an. Jede Stunde wird bewertet nach:
• der Windstärke, verglichen mit dem Einsatzbereich deiner Kites;
• der Gleichmäßigkeit des Windes (Böen im Vergleich zum Mittelwind);
• der Windrichtung im Verhältnis zur Ausrichtung des Strandes. Side-onshore ist am besten, ablandiger Wind (offshore) bekommt null Punkte.

DIE SPOTS
Über 900 bekannte Kitespots, die meisten in Europa und Marokko, von Tarifa bis Sylt und von Leucate bis Dakhla. Die Ausrichtung jedes Strandes wird aus OpenStreetMap-Kartendaten berechnet und geprüft. An Spots, die nur bei bestimmtem Wasserstand funktionieren, fließt die Gezeitenvorhersage ein, ebenso saisonale Verbote und Badezonen im Sommer.

SICHERHEIT ZUERST
Gewitter, Dunkelheit und Sperrzeiten bekommen null Punkte. Eine Verlässlichkeitsangabe zeigt, wie sehr sich die Wettermodelle für deinen Tag einig sind.

AUSSERDEM
• Echte Fahrzeiten mit Apple Karten.
• Stündliches Wind- und Böendiagramm für jeden Spot, Route mit einem Tipp.
• Füge deinen eigenen Spot hinzu: Er wird wie die anderen bewertet.
• Stimmt etwas an einem Spot nicht? Melde es in der App; Korrekturen kommen ohne App-Update bei allen an.

KEIN KONTO, KEIN TRACKING
Dein Profil und deine eigenen Spots bleiben auf deinem iPhone. Keine Werbung.

Die Bewertungen sind Schätzungen auf Basis von Wettervorhersagen und keine Sicherheitsberatung. Prüfe vor Ort immer die Bedingungen und die örtlichen Regeln. Kiten auf eigene Gefahr.

Wetterdaten: Open-Meteo.com. Spots: © OpenStreetMap-Mitwirkende.
```

**Keywords**:

```
kitesurfen,kite,wind,vorhersage,strand,gezeiten,böen,knoten,wetter,flachwasser,kiteboarding,spot
```

## 3f. Store listing in Dutch

Same steps as [Spanish](#3b-store-listing-in-spanish), with **Dutch** as the language. The app
itself is in Dutch from this version on. One Dutch page covers the Netherlands and Flanders.

| Field | Value |
|---|---|
| Subtitle (30 max) | `Kitespots op basis van wind` |

**Promotional text**:

```
De kitespots binnen je bereik, gerangschikt op de windverwachting voor de dag en het tijdvak dat jij kiest. Europa en Marokko.
```

**Description**:

```
WhereToKite laat zien op welke kitespots de omstandigheden het best zijn op een bepaalde dag en een bepaald tijdstip.

Je geeft je vertrekpunt, je maximale reistijd, de dag en je sessie op (ochtend, middag, avond of eigen tijden). De app bekijkt de verwachting op elke bekende kitespot binnen bereik en zet ze op volgorde, met het beste tijdvak van twee uur per spot. Tot drie uur rijden en vier dagen vooruit.

AFGESTEMD OP JOU EN JE KITES
Je vult één keer je gewicht, je niveau en je kites in. Elk uur krijgt een score op basis van:
• de windkracht, vergeleken met het bereik van je kites;
• hoe constant de wind is (vlagen tegenover de gemiddelde wind);
• de windrichting ten opzichte van de ligging van het strand. Side-onshore is het best, aflandige wind (offshore) scoort nul.

DE SPOTS
Meer dan 900 bekende kitespots, de meeste in Europa en Marokko, van Tarifa tot Sylt en van Leucate tot Dakhla. De ligging van elk strand wordt berekend uit kaartgegevens van OpenStreetMap en gecontroleerd. Spots die alleen bij een bepaald getij werken, krijgen de getijdenverwachting mee, net als seizoensverboden en zwemzones in de zomer.

VEILIGHEID VOOROP
Onweer, duisternis en verboden uren scoren nul. Een betrouwbaarheidsindicatie laat zien hoe goed de weermodellen het eens zijn voor jouw dag.

VERDER
• Echte reistijden via Apple Kaarten.
• Een wind- en vlagengrafiek per uur voor elke spot, en de route met één tik.
• Voeg je eigen geheime spot toe: die wordt net zo gerangschikt als de rest.
• Klopt er iets niet aan een spot? Meld het in de app; correcties bereiken iedereen zonder update.

GEEN ACCOUNT, GEEN TRACKING
Je profiel en je eigen spots blijven op je telefoon. Geen advertenties.

Scores zijn schattingen op basis van weersverwachtingen, geen veiligheidsadvies. Controleer ter plekke altijd de omstandigheden en de lokale regels. Kiten is op eigen risico.

Weergegevens: Open-Meteo.com. Spots: © OpenStreetMap-bijdragers.
```

**Keywords**:

```
kitesurfen,kite,wind,voorspelling,strand,getij,vlagen,knopen,weer,vlak water,kiteboarden,spot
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
| Availability | Recommended: the countries the catalogue covers, i.e. the EU + United Kingdom, Switzerland, Norway, Montenegro, Morocco. Elsewhere the app finds no spots, which brings 1-star reviews |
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
2. On the Kite tab ("Where to kite?"), tap the start point and type "Tarifa" (or use Current location if you are in Europe). Pick a day and a session.
3. The ranked list of spots updates by itself. Tap a spot to see the hourly wind chart and directions.

Location is used only as the start point and is optional: any town can be typed instead. The catalogue covers Europe and Morocco only, so a start point in the United States returns no spots.

"Report an issue" sends a short anonymous report that is published as an issue on our public GitHub repository; the app says so before sending. Weather data comes from Open-Meteo through our server (directly from Open-Meteo if our server can't be reached).
```

## 9. Build and submission, in order

1. Push `main`, wait for the catalogue build on GitHub (the bundled `Data/spots.json` then
   has the Morocco fix).
2. Xcode: scheme WhereToKite, destination "Any iOS Device (arm64)" → **Product → Archive**.
3. Organizer → **Distribute App → App Store Connect → Upload**. Tick "Automatically manage
   version and build number". Wait for the "processing complete" email (10–30 min).
4. **TestFlight**: add yourself and a few riders as internal or external testers. External
   testers need a short beta review (usually under 24 h), with "What to test" text.
5. Once the build is tested: version 1.0 → select the build → fill sections 2 to 8 → **Add
   for Review** → **Submit**. Choose "Manually release this version" to pick the launch day.
6. Review usually takes 24–48 h. Answer any message from App Review in Resolution Center.

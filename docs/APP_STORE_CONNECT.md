# App Store Connect: what to enter

**Next version: [Version 1.4: paste this](#version-14-paste-this)**, one ready-to-paste block per
language. Everything below it is the 1.0 setup, in the order App Store Connect asks for it; its
store texts are superseded by the 1.4 blocks. Last updated 2026-12-23.

Server base URL used below: `https://wheretokite-api.wheretokite-api.workers.dev` (replace it
everywhere once the custom domain is live).

## Version 1.4: paste this

**This is the one source of truth for the store page from 1.4 on.** One block per language, in the
order App Store Connect asks: name and subtitle on **App Information**, the rest on the **1.4**
version page. Every length and keyword rule is checked by `python3 tools/check_store_texts.py`
(name and subtitle ≤ 30, keywords ≤ 100 with no word from the name or subtitle, promotional text
≤ 170, description and What's New ≤ 4,000, no double full stop). The sections further down are
the 1.0 setup reference; their older texts are superseded by this one.

Facts checked against the code on 23 Dec 2026: free plan looks **4 days** ahead and up to **3 h**
of driving (`Entitlements.free` in `Plan.swift`); **944 spots**, most of them in Europe and
Morocco (kept as "over 900"; `testStoreTextSpotCountStaysTrue` fails if that stops being true);
directions in Apple Maps, Google Maps or Waze; app languages English, Spanish, French, German,
Dutch and (Brazilian) Portuguese. Only free features are described: no Pro, no paywall.

**What 1.4 adds since 1.3.2** (live version; app code since `d766d8a`):

| What riders get | Card |
|---|---|
| Find a spot: pull down on Kite or Favorites to search the whole list by name, region or country | WHE-555 |
| Weather tile on the spot page: sky, rain and air temperature | WHE-554, WHE-563 |
| Waves tile on sea spots when the rider picks Flat or Wavy water: wave height and water temperature | WHE-142, WHE-563 |
| Launches on the same beach fold under the best one, "+N nearby" | WHE-27 |
| A strip on the spot page with the spot's grade for each of the next 4 days, same hours; tap a day to see it | WHE-310 |
| When nothing works on the chosen day, results show the next day that does, within the 4 days | WHE-311 |
| No signal: the last forecasts stay up to 3 h, marked "Offline" | WHE-147 |
| App in German and Dutch | WHE-144 |
| VoiceOver plays the wind chart as an audio graph | WHE-149 |
| Spot fixes: Le Morne, Long Bay, Punta Chame, Poé (wrong shore), Gâvres, Penthièvre; lagoon side at Sotavento; Yvonand and Portalban on Lake Neuchâtel | WHE-564, WHE-571, WHE-576, WHE-578 |

**Not in 1.4: Go alerts.** Removed on 23 Dec at Ben's request, so no text or screenshot may mention
alerts or notifications. The wave height under each hour of the chart was removed too (WHE-554).

**Steps**

0. **Upload:** Xcode → Window → Organizer → Archives → WhereToKite **1.4 (4)** → **Distribute App** →
   **App Store Connect** → **Upload**. Wait for Apple's email (10–30 min).
1. **App Information** → language menu (top right) → for each language below: **Name** and
   **Subtitle** → **Save**. Portuguese (Portugal) is new: **Add language** → **Portuguese
   (Portugal)** first. German and Dutch too, if they aren't listed yet.
2. **iOS App** → **+** → version `1.4` → build **1.4 (4)** (never an older 1.4: (1) is a dead
   TestFlight build, (2) still has Go alerts, (3) has the old spot list).
3. On the 1.4 page, same language menu, for each language: promotional text, description,
   keywords, What's New → **Save**. Support URL and copyright carry over; a new language needs the
   Support URL again (`https://wheretokite-api.wheretokite-api.workers.dev/support`) and, on **App
   Privacy**, the Privacy Policy URL (`…/privacy`).
4. Screenshots: under each language, delete the old ones and drag in the files from
   `docs/store/6.9/` (`en`, `es`, `fr`, `pt`) in file order. German and Dutch show the English set.
5. **App Review Information** → Notes: replace the text with [the reviewer notes](#8-app-review-information)
   (the coverage sentence changed).
6. **Add for Review** → **Submit**. Apple may question the new name: if so, fall back to
   `Where To Kite` alone (ratings and search history stay, the app id doesn't change).

### English (U.K.)

Paste into whichever English page is your primary (U.K. or U.S.).

| Field | Text |
|---|---|
| Name | `Where To Kite: Wind & Spots` |
| Subtitle | `Kitesurf forecast for your day` |
| Keywords | `kitesurfing,kiteboarding,gusts,tide,beach,knots,weather,waves,flat,tarifa,leucate,dakhla,best,today` |

**Promotional text**

```
Tell it where you start, how far you'll drive and when you ride. Where To Kite checks over 900 kite spots, most in Europe and Morocco, and tells you where to go.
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

OVER 900 KITE SPOTS
Most of them in Europe and Morocco, from Tarifa to Sylt, Leucate to Dakhla. Each beach's direction is measured from map data and checked. Tide-dependent spots get the tide forecast. Seasonal bans and summer bathing zones are built in.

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
• Find a spot: pull down on Kite or Favorites and search every spot by name, region or country.
• Weather on each spot page: the sky and the air temperature for your session.
• Waves: pick Flat or Wavy under Water & weather, and sea spots show the wave height and the water temperature.
• Launches on the same beach fold under the best one, with "+N nearby".
• Four days at a glance: each spot page shows its grade for the next four days at your hours. Tap a day to see it.
• Nothing works on your day? The results show the next day that does.
• No signal? Your last forecasts stay on screen for up to three hours, clearly marked.
• Now in German and Dutch.
• VoiceOver can play the wind chart as an audio graph.
• Spot fixes: Le Morne, Long Bay, Punta Chame, Poé and Gâvres corrected, the lagoon side added at Sotavento, and Yvonand and Portalban added on Lake Neuchâtel.
```

### Spanish (Spain)

| Field | Text |
|---|---|
| Name | `Where To Kite: viento y spots` |
| Subtitle | `Previsión kitesurf para tu día` |
| Keywords | `kiteboard,rachas,marea,playa,nudos,meteo,olas,cometa,tramontana,levante,tarifa,hoy,mejor,dónde` |

**Promotional text**

```
Dinos desde dónde sales, cuánto quieres conducir y cuándo navegas. Where To Kite mira más de 900 spots de kite, la mayoría en Europa y Marruecos, y te dice adónde ir.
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

MÁS DE 900 SPOTS
La mayoría en Europa y Marruecos, de Tarifa a Sylt, de Leucate a Dajla. La orientación de cada playa se mide con datos de mapas y se comprueba. Los spots que dependen de la marea tienen la previsión de mareas. Se tienen en cuenta las prohibiciones de temporada y las zonas de baño de verano.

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
• Buscar un spot: desliza hacia abajo en Kite o en Favoritos y busca cualquier spot por nombre, región o país.
• El tiempo en la página de cada spot: el cielo y la temperatura del aire para tu sesión.
• Olas: elige Plana o Con olas en Agua y tiempo, y los spots de mar muestran la altura de las olas y la temperatura del agua.
• Los puntos de salida de una misma playa se agrupan bajo el mejor, con «+N cerca».
• Cuatro días de un vistazo: la página de cada spot muestra su nota para los próximos cuatro días en tu horario. Toca un día para verlo.
• ¿Nada funciona ese día? Los resultados te muestran el siguiente día que sí.
• ¿Sin cobertura? Tus últimas previsiones siguen en pantalla hasta tres horas, bien señaladas.
• Ahora también en alemán y neerlandés.
• VoiceOver puede reproducir el gráfico de viento como un gráfico de audio.
• Spots corregidos: Le Morne, Long Bay, Punta Chame, Poé y Gâvres; el lado de la laguna en Sotavento; y Yvonand y Portalban, nuevos en el lago de Neuchâtel.
```

### French (France)

| Field | Text |
|---|---|
| Name | `Where To Kite : vent et spots` |
| Subtitle | `Météo kitesurf pour ta session` |
| Keywords | `kiteboard,prévision,rafales,marée,plage,nœuds,aile,vagues,tramontane,mistral,leucate,où,kiter` |

**Promotional text**

```
Dis d'où tu pars, combien de route tu acceptes et quand tu rides. Where To Kite regarde plus de 900 spots de kite, surtout en Europe et au Maroc, et te dit où aller.
```

**Description**

```
On ride où aujourd'hui ? Where To Kite te répond en une seule recherche.

Choisis ton point de départ, le temps de route que tu acceptes, le jour et ta session. Where To Kite consulte la prévision de vent sur chaque spot de kite connu à ta portée et les classe, avec le meilleur créneau de deux heures, le vent et les rafales que tu auras et l'aile à gonfler. Jusqu'à trois heures de route et quatre jours à l'avance.

LE VENT, SELON TES AILES
Indique une fois ton poids, ton niveau et ton quiver. Chaque heure est notée sur ce qui compte sur l'eau :
• Force : convient-elle à une de tes ailes ?
• Régularité : les rafales comparées au vent moyen.
• Direction : le vent face à l'orientation de chaque plage. Le side-on est idéal, l'offshore vaut zéro.

PLUS DE 900 SPOTS
Pour la plupart en Europe et au Maroc, de Tarifa à Sylt, de Leucate à Dakhla. L'orientation de chaque plage est mesurée à partir de données cartographiques, puis vérifiée. Les spots à marée ont la prévision des marées. Les interdictions saisonnières et les zones de baignade d'été sont prises en compte.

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
• Trouver un spot : tire vers le bas dans Kite ou Favoris et cherche n'importe quel spot par nom, région ou pays.
• La météo sur la page de chaque spot : le ciel et la température de l'air pour ta session.
• Vagues : choisis Plat ou Vagues dans Eau et météo, et les spots en mer affichent la hauteur des vagues et la température de l'eau.
• Les mises à l'eau d'une même plage sont rangées sous la meilleure, avec « +N à côté ».
• Quatre jours d'un coup d'œil : la page de chaque spot donne sa note pour les quatre prochains jours, à tes heures. Touche un jour pour le voir.
• Rien ne marche ce jour-là ? Les résultats te montrent le prochain jour qui marche.
• Pas de réseau ? Tes dernières prévisions restent affichées jusqu'à trois heures, bien signalées.
• L'app parle maintenant allemand et néerlandais.
• VoiceOver peut lire le graphique de vent sous forme de graphique audio.
• Spots corrigés : Le Morne, Long Bay, Punta Chame, Poé et Gâvres ; le côté lagon ajouté à Sotavento ; Yvonand et Portalban ajoutés sur le lac de Neuchâtel.
```

### Portuguese (Portugal)

**New page.** It promises Portugal (27 spots), not Brazil. Written in European Portuguese ("tu",
"telemóvel"), while the app itself speaks Brazilian Portuguese. **Have a Portuguese rider proofread
it before pasting**: it wasn't written by a native speaker.

| Field | Text |
|---|---|
| Name | `Where To Kite: vento e spots` |
| Subtitle | `Previsão de kitesurf para hoje` |
| Keywords | `kiteboard,rajadas,maré,praia,nós,meteo,ondas,nortada,lagoa,guincho,peniche,melhor,amanhã,onde` |

**Promotional text**

```
Diz de onde partes, quanto queres conduzir e quando vais para a água. O Where To Kite vê mais de 900 spots de kite, a maioria na Europa e em Marrocos, e diz-te onde ir.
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

MAIS DE 900 SPOTS
A maioria na Europa e em Marrocos. Em Portugal: Guincho, Peniche, Fonte da Telha, Lagoa de Óbidos, Viana do Castelo, Alvor, Ria Formosa e mais. A orientação de cada praia é medida a partir de dados de mapas e verificada. Os spots que dependem da maré têm a previsão de marés. As proibições sazonais e as zonas balneares de verão são tidas em conta.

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
• Encontrar um spot: puxa para baixo em Kite ou nos Favoritos e procura qualquer spot por nome, região ou país.
• O tempo na página de cada spot: o céu e a temperatura do ar para a tua sessão.
• Ondas: escolhe Flat ou Com ondas em Água e tempo, e os spots de mar mostram a altura das ondas e a temperatura da água.
• Os pontos de entrada da mesma praia ficam sob o melhor, com «+N perto».
• Quatro dias num relance: a página de cada spot mostra a nota para os próximos quatro dias, no teu horário. Toca num dia para o ver.
• Nada dá no teu dia? Os resultados mostram o próximo dia que dá.
• Sem rede? As tuas últimas previsões ficam no ecrã até três horas, bem assinaladas.
• Agora também em alemão e neerlandês.
• O VoiceOver pode ler o gráfico de vento como gráfico áudio.
• Spots corrigidos: Le Morne, Long Bay, Punta Chame, Poé e Gâvres; o lado da lagoa em Sotavento; e Yvonand e Portalban, novos no lago de Neuchâtel.
```

### Portuguese (Brazil)

Brazil has 12 spots (Cumbuco, Jericoacoara…) since 1.3.2, so this page can go live now; it still
says most spots are in Europe and Morocco. The app's own button labels are quoted as they appear.

| Field | Text |
|---|---|
| Name | `Where To Kite: vento e spots` |
| Subtitle | `Previsão kitesurf pro seu dia` |
| Keywords | `kiteboard,rajadas,maré,praia,nós,tempo,lagoa,velejar,ondas,cumbuco,jericoacoara,melhor,onde,hoje` |

**Promotional text**

```
Diga de onde você sai, quanto quer dirigir e quando vai velejar. O Where To Kite olha mais de 900 spots de kite, a maioria na Europa e no Marrocos, e diz aonde ir.
```

**Description**

```
Onde velejar hoje? O Where To Kite responde em uma só busca.

Escolha o ponto de partida, quanto tempo quer dirigir, o dia e a sessão. O Where To Kite consulta a previsão de vento em cada spot de kite conhecido ao seu alcance e monta um ranking, com a melhor janela de duas horas, o vento e as rajadas que você vai ter e o kite para montar. Até três horas de trajeto e quatro dias de previsão.

O VENTO, DO JEITO DOS SEUS KITES
Informe uma vez seu peso, seu nível e seus kites. Cada hora recebe uma nota pelo que importa na água:
• Força: serve para algum dos seus kites?
• Constância: as rajadas comparadas com o vento médio.
• Direção: o vento em relação à orientação de cada praia. Side-onshore é o ideal; offshore (terral) vale zero.

MAIS DE 900 SPOTS
A maioria na Europa e no Marrocos, de Tarifa a Sylt, de Leucate a Dakhla, e também no Brasil, de Cumbuco a Jericoacoara. A orientação de cada praia é medida com dados de mapa e conferida. Os spots que dependem da maré têm a previsão de maré. Proibições sazonais e áreas de banho no verão entram na conta.

CADA SPOT NUM PISCAR DE OLHOS
• Vento e rajadas hora a hora.
• O tempo e a temperatura do ar.
• Altura das ondas e temperatura da água, se você procura água flat ou com ondas.
• A nota do spot para cada um dos próximos quatro dias, no seu horário.
• Nada funciona no seu dia? Ele mostra o próximo dia que funciona.

SEGURANÇA EM PRIMEIRO LUGAR
Tempestades, noite e horas proibidas valem zero. Um índice de confiança mostra o quanto os modelos meteorológicos concordam para o seu dia.

E MAIS
• Tempos de trajeto reais e rotas (Apple Maps, Google Maps, Waze).
• Busque qualquer spot pelo nome.
• Seus favoritos numa aba própria.
• Adicione seu spot secreto: ele entra no ranking como os outros.
• Sem sinal? Suas últimas previsões ficam na tela por até três horas.
• Um spot está errado? Avise pelo app; a correção chega a todos sem atualizar.
• Em português, inglês, espanhol, francês, alemão e holandês.

SEM CONTA, SEM RASTREAMENTO, SEM ANÚNCIOS
Seu perfil e seus spots ficam no seu celular.

As notas são estimativas a partir de previsões do tempo, não conselhos de segurança. Sempre confira as condições e as regras locais no spot, e veleje por sua conta e risco.

Dados meteorológicos: Open-Meteo.com. Spots © colaboradores do OpenStreetMap.
```

**What's New**

```
• Buscar um spot: puxe para baixo em Kite ou nos Favoritos e busque qualquer spot por nome, região ou país.
• O tempo na página de cada spot: o céu e a temperatura do ar para a sua sessão.
• Ondas: escolha Flat ou Com ondas em Água e tempo, e os spots de mar mostram a altura das ondas e a temperatura da água.
• Os pontos de entrada da mesma praia ficam sob o melhor, com "+N perto".
• Quatro dias num piscar de olhos: a página de cada spot mostra a nota para os próximos quatro dias, no seu horário. Toque num dia para ver.
• Nada funciona no seu dia? Os resultados mostram o próximo dia que funciona.
• Sem sinal? Suas últimas previsões ficam na tela por até três horas, bem sinalizadas.
• Agora também em alemão e holandês.
• O VoiceOver pode tocar o gráfico de vento como um gráfico de áudio.
• Spots corrigidos: Le Morne, Long Bay, Punta Chame, Poé e Gâvres; o lado da lagoa em Sotavento; e Yvonand e Portalban, novos no lago de Neuchâtel.
```

### German

One German page covers Germany, Austria and Switzerland.

| Field | Text |
|---|---|
| Name | `Where To Kite: Wind & Spots` |
| Subtitle | `Kitesurf-Wetter für deinen Tag` |
| Keywords | `kitesurfen,vorhersage,böen,gezeiten,strand,knoten,flachwasser,wellen,ostsee,nordsee,fehmarn,sylt` |

**Promotional text**

```
Sag, wo du startest, wie weit du fährst und wann du aufs Wasser willst. Where To Kite prüft über 900 Kitespots, die meisten in Europa und Marokko, und sagt dir, wohin.
```

**Description**

```
Wo kitest du heute? Where To Kite sagt es dir mit einer einzigen Suche.

Gib deinen Startpunkt, die maximale Fahrzeit, den Tag und deine Session an. Where To Kite prüft die Windvorhersage an jedem bekannten Kitespot in Reichweite und sortiert sie, mit dem besten Zwei-Stunden-Fenster, dem Wind und den Böen, die dich erwarten, und dem passenden Kite. Bis zu drei Stunden Fahrt und vier Tage im Voraus.

DER WIND, PASSEND ZU DEINEN KITES
Gib einmal dein Gewicht, dein Level und deine Kites an. Jede Stunde wird danach bewertet, was auf dem Wasser zählt:
• Stärke: Passt sie zu einem deiner Kites?
• Gleichmäßigkeit: Böen im Vergleich zum Mittelwind.
• Richtung: der Wind im Verhältnis zur Ausrichtung des Strandes. Side-onshore ist am besten, ablandiger Wind (offshore) bekommt null Punkte.

ÜBER 900 KITESPOTS
Die meisten in Europa und Marokko, von Tarifa bis Sylt, von Leucate bis Dakhla. Die Ausrichtung jedes Strandes wird aus Kartendaten berechnet und geprüft. Spots, die vom Wasserstand abhängen, bekommen die Gezeitenvorhersage. Saisonale Verbote und Badezonen im Sommer sind eingerechnet.

JEDER SPOT AUF EINEN BLICK
• Wind und Böen Stunde für Stunde.
• Das Wetter und die Lufttemperatur.
• Wellenhöhe und Wassertemperatur, wenn du Flachwasser oder Welle suchst.
• Die Bewertung des Spots für jeden der nächsten vier Tage, zu deinen Uhrzeiten.
• Passt an deinem Tag nichts? Dann siehst du den nächsten Tag, der passt.

SICHERHEIT ZUERST
Gewitter, Dunkelheit und Sperrzeiten bekommen null Punkte. Eine Verlässlichkeitsangabe zeigt, wie sehr sich die Wettermodelle für deinen Tag einig sind.

AUSSERDEM
• Echte Fahrzeiten und Route (Apple Karten, Google Maps, Waze).
• Finde jeden Spot über seinen Namen.
• Deine Favoriten in einem eigenen Tab.
• Füge deinen geheimen Spot hinzu: Er wird wie die anderen bewertet.
• Kein Netz? Deine letzten Vorhersagen bleiben bis zu drei Stunden sichtbar.
• Stimmt an einem Spot etwas nicht? Melde es in der App; Korrekturen kommen ohne Update bei allen an.
• Auf Deutsch, Englisch, Spanisch, Französisch, Niederländisch und Portugiesisch.

KEIN KONTO, KEIN TRACKING, KEINE WERBUNG
Dein Profil und deine Spots bleiben auf deinem iPhone.

Die Bewertungen sind Schätzungen auf Basis von Wettervorhersagen und keine Sicherheitsberatung. Prüfe vor Ort immer die Bedingungen und die örtlichen Regeln. Kiten auf eigene Gefahr.

Wetterdaten: Open-Meteo.com. Spots: © OpenStreetMap-Mitwirkende.
```

**What's New**

```
• Spot suchen: In Kite oder Favoriten nach unten ziehen und jeden Spot nach Name, Region oder Land finden.
• Wetter auf jeder Spot-Seite: Himmel und Lufttemperatur für deine Session.
• Wellen: Wähle unter Wasser & Wetter „Flach“ oder „Welle“, dann zeigen Spots am Meer die Wellenhöhe und die Wassertemperatur.
• Einstiege am selben Strand stehen unter dem besten, mit „+N in der Nähe“.
• Vier Tage auf einen Blick: Jede Spot-Seite zeigt die Bewertung für die nächsten vier Tage zu deinen Uhrzeiten. Tippe auf einen Tag, um ihn zu sehen.
• Passt an deinem Tag nichts? Die Ergebnisse zeigen den nächsten Tag, der passt.
• Kein Netz? Deine letzten Vorhersagen bleiben bis zu drei Stunden sichtbar, deutlich markiert.
• Jetzt auf Deutsch und Niederländisch.
• VoiceOver kann das Winddiagramm als Audiodiagramm abspielen.
• Spots korrigiert: Le Morne, Long Bay, Punta Chame, Poé und Gâvres; die Lagunenseite in Sotavento ergänzt; Yvonand und Portalban am Neuenburgersee sind neu dabei.
```

### Dutch

One Dutch page covers the Netherlands and Flanders.

| Field | Text |
|---|---|
| Name | `Where To Kite: wind en spots` |
| Subtitle | `Kitesurfweer voor jouw dag` |
| Keywords | `kitesurfen,voorspelling,vlagen,getij,strand,knopen,vlakwater,golven,brouwersdam,zandvoort,vandaag` |

**Promotional text**

```
Zeg waar je vertrekt, hoe ver je rijdt en wanneer je het water op gaat. Where To Kite bekijkt meer dan 900 kitespots, de meeste in Europa en Marokko, en zegt waarheen.
```

**Description**

```
Waar ga je vandaag kiten? Where To Kite zegt het je met één zoekopdracht.

Kies je vertrekpunt, hoe ver je wilt rijden, de dag en je sessie. Where To Kite bekijkt de windverwachting op elke bekende kitespot binnen bereik en zet ze op volgorde, met het beste tijdvak van twee uur, de wind en vlagen die je krijgt en de kite die je opzet. Tot drie uur rijden en vier dagen vooruit.

DE WIND, AFGESTEMD OP JE KITES
Vul één keer je gewicht, je niveau en je kites in. Elk uur krijgt een score op wat telt op het water:
• Kracht: past die bij een van je kites?
• Constantheid: vlagen tegenover de gemiddelde wind.
• Richting: de wind ten opzichte van de ligging van elk strand. Side-onshore is het best, aflandige wind (offshore) scoort nul.

MEER DAN 900 KITESPOTS
De meeste in Europa en Marokko, van Tarifa tot Sylt, van Leucate tot Dakhla. De ligging van elk strand wordt berekend uit kaartgegevens en gecontroleerd. Spots die van het getij afhangen, krijgen de getijdenverwachting. Seizoensverboden en zwemzones in de zomer zijn meegerekend.

ELKE SPOT IN ÉÉN OOGOPSLAG
• Wind en vlagen per uur.
• Het weer en de luchttemperatuur.
• Golfhoogte en watertemperatuur, als je vlak water of golven zoekt.
• De score van de spot voor elk van de komende vier dagen, op jouw uren.
• Werkt er niets op jouw dag? Dan zie je de volgende dag die wel werkt.

VEILIGHEID VOOROP
Onweer, duisternis en verboden uren scoren nul. Een betrouwbaarheidsindicatie laat zien hoe goed de weermodellen het eens zijn voor jouw dag.

VERDER
• Echte reistijden en de route (Apple Kaarten, Google Maps, Waze).
• Vind elke spot op naam.
• Je favorieten in een eigen tabblad.
• Voeg je geheime spot toe: die wordt net zo gerangschikt als de rest.
• Geen bereik? Je laatste verwachtingen blijven tot drie uur in beeld.
• Klopt er iets niet aan een spot? Meld het in de app; correcties bereiken iedereen zonder update.
• In het Nederlands, Engels, Spaans, Frans, Duits en Portugees.

GEEN ACCOUNT, GEEN TRACKING, GEEN ADVERTENTIES
Je profiel en je spots blijven op je telefoon.

Scores zijn schattingen op basis van weersverwachtingen, geen veiligheidsadvies. Controleer ter plekke altijd de omstandigheden en de lokale regels. Kiten is op eigen risico.

Weergegevens: Open-Meteo.com. Spots: © OpenStreetMap-bijdragers.
```

**What's New**

```
• Spot zoeken: trek omlaag in Kite of Favorieten en zoek elke spot op naam, regio of land.
• Het weer op elke spotpagina: de lucht en de luchttemperatuur voor jouw sessie.
• Golven: kies Vlak of Golven onder Water & weer, en spots aan zee tonen de golfhoogte en de watertemperatuur.
• Instapplekken op hetzelfde strand staan onder de beste, met "+N in de buurt".
• Vier dagen in één oogopslag: elke spotpagina toont de score voor de komende vier dagen op jouw uren. Tik op een dag om die te zien.
• Werkt er niets op jouw dag? De resultaten tonen de volgende dag die wel werkt.
• Geen bereik? Je laatste verwachtingen blijven tot drie uur in beeld, duidelijk gemarkeerd.
• Nu ook in het Duits en het Nederlands.
• VoiceOver kan de windgrafiek afspelen als audiografiek.
• Spots gecorrigeerd: Le Morne, Long Bay, Punta Chame, Poé en Gâvres; de lagunekant toegevoegd bij Sotavento; Yvonand en Portalban aan het Meer van Neuchâtel zijn nieuw.
```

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

Location is used only as the start point and is optional: any town can be typed instead. Most spots are in Europe and Morocco, so many other start points (most of the United States, for example) return no spots.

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

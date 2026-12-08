# Release 1.3: upload and submit

Build **1.3 (1)**, archived on 5 Dec from main. Since 1.2: favourites, "Before you go" notes, wind wedges and spot shapes on the map, gusts in the headline, the wind chart above the hours with a dot per hour, Waze, large text, Brazilian Portuguese, the first spots outside Europe, report attestation, and the safety cap when the model check can't run.

## 1. Upload (5 min)

1. Xcode → **Window → Organizer** → WhereToKite **1.3 (1)** → **Distribute App** → **App Store Connect** → Upload.
2. Wait for the "processing complete" email from Apple (10–30 min).
3. Install it from TestFlight and **send one report** from a spot page (flag icon). It proves App Attest works on a real build (WHE-291). If it doesn't show up as a GitHub issue within a minute, tell the Lead before submitting.

## 2. Create the version (5 min)

1. App Store Connect → WhereToKite → **+ Version** → `1.3`.
2. Under **Build**, pick 1.3 (1).
3. Paste **What's New** below, once per language. Portuguese (Brazil) is new: add it under App Information → Localizable information if it isn't there yet (store texts in [the store page doc](../APP_STORE_CONNECT.md)).
4. **Add for Review** → **Submit**.

## What's New

### English (U.S.)

```
Your spots, your way.
• Favourites: star a spot and see all your favourites in their own tab.
• Before you go: a short box on the spot page with level, hazards and winds to avoid (Catalonia and Leucate first, more coming).
• The spot map shows the wind directions the spot works in, and the water follows the real shore.
• Gusts in the headline, in orange when they're too strong for your kite.
• "Wind vs your kite" is back above the hour list, and each hour gets a dot: green good, orange marginal, red no go.
• Coves and spits are taken into account: some cross winds become rideable, some become dangerous.
• Directions with Waze.
• First spots outside Europe: USA, Australia, South Africa, Egypt, Mexico.
• Português (Brasil).
• Safer when a check fails: if the weather models can't be compared, no spot shows a full Go.
```

### French (France)

```
Tes spots, à ta façon.
• Favoris : mets une étoile sur un spot et retrouve tous tes favoris dans leur onglet.
• Avant d'y aller : un encadré sur la page du spot avec le niveau, les dangers et les vents à éviter (Catalogne et Leucate d'abord, la suite arrive).
• La carte du spot montre les directions de vent qui marchent, et l'eau suit le vrai rivage.
• Les rafales dans le titre, en orange quand elles sont trop fortes pour ton aile.
• « Le vent face à ton aile » revient au-dessus des heures, et chaque heure a sa pastille : vert bon, orange limite, rouge non.
• Criques et pointes prises en compte : certains vents de travers deviennent navigables, d'autres dangereux.
• Itinéraire avec Waze.
• Premiers spots hors d'Europe : États-Unis, Australie, Afrique du Sud, Égypte, Mexique.
• Português (Brasil).
• Plus sûr quand une vérification échoue : si les modèles météo ne peuvent pas être comparés, aucun spot n'affiche un Go complet.
```

### Spanish (Spain)

```
Tus spots, a tu manera.
• Favoritos: marca un spot con una estrella y ve todos tus favoritos en su pestaña.
• Antes de ir: un recuadro en la página del spot con el nivel, los peligros y los vientos a evitar (primero Cataluña y Leucate, pronto más).
• El mapa del spot muestra las direcciones de viento que funcionan, y el agua sigue la costa real.
• Las rachas en el titular, en naranja cuando son demasiado fuertes para tu cometa.
• «Viento frente a tu cometa» vuelve encima de las horas, y cada hora tiene un punto: verde bien, naranja justo, rojo no.
• Calas y puntas cuentan: algunos vientos cruzados se vuelven navegables, otros peligrosos.
• Ruta con Waze.
• Primeros spots fuera de Europa: EE. UU., Australia, Sudáfrica, Egipto, México.
• Português (Brasil).
• Más seguro si falla una comprobación: si no se pueden comparar los modelos, ningún spot muestra un Go completo.
```

### Portuguese (Brazil)

```
Seus spots, do seu jeito.
• Favoritos: marque um spot com estrela e veja todos os seus favoritos na própria aba.
• Antes de ir: um quadro na página do spot com nível, perigos e ventos a evitar (primeiro Catalunha e Leucate, mais em breve).
• O mapa do spot mostra as direções de vento que funcionam, e a água segue a costa real.
• Rajadas no destaque, em laranja quando fortes demais para o seu kite.
• "O vento e o seu kite" volta acima das horas, e cada hora ganha um ponto: verde bom, laranja no limite, vermelho não.
• Enseadas e pontais contam: alguns ventos cruzados ficam velejáveis, outros perigosos.
• Rotas com Waze.
• Primeiros spots fora da Europa: EUA, Austrália, África do Sul, Egito, México.
• Português (Brasil).
• Mais seguro quando uma verificação falha: se os modelos não puderem ser comparados, nenhum spot mostra Go completo.
```

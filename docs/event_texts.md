# Event texts

The events of step 15 written in full, in English and Brazilian Portuguese, for the owner to review before
any code. The design (where, how often, the window, mood, chains) is in `docs/events.md`. Written in batches;
each batch is reviewed, then wired in (15b, 15e). Numbers are *draft*, to tune in play.

## How to read an entry

- **Where / when**: the place (road, camp, settlement, after battle) and the conditions for it to come up;
  **cooldown** in days (*once* = once a campaign); **weight** if it should be rarer than 1.
- **Picture**: one line for the Gemini prompt (15f).
- **Text**: what the window shows. Then the **choices**, each with its button text, then its **outcomes**, with
  hidden chances (the player never sees them), the result text and the effects the result page lists.
- `{name}` is the member a choice or the event is about; `{settlement}`, `{house}` the settlement and its house.
  In Portuguese, `{o|a}` takes the member's sex (*ferid{o|a}*: ferido, ferida), as `Loc.tg` does today.
- **[Hunter]**, **[Farsighted]**, **[Dwarf]**: a choice that only shows when someone in the company has that
  background, trait or race; its button names them. These are wired in 15c; until then the event plays with its
  other choices, so every event has at least two choices anyone can take.
- **Effects** use the game's words: gold, an injury by id (`broken_ribs`, `wounded_arm`, `wounded_leg`,
  `concussion`, `swollen_eye`), XP, reputation with the settlement or the house, Glory, mood (15a; *draft*
  points on its 0-100 scale), a fight (enemy kits from `GameData.KITS`), time lost (in days), a lair or warband
  revealed on the map.
- Portuguese dialogue uses the dash (—), as Brazilian books do.

---

# Batch 1: the first twelve (for 15b)

Three per place, the simplest effects, no member leaving and no chains, so the event system can be built and
tested on them.

## On the road

### 1. `road_broken_axle`: The broken axle / O eixo quebrado

- **Where / when**: road, on or beside a road or track; any region. Cooldown 30.
- **Picture**: a merchant's cart tilted in the mud of a forest road, one wheel off its cracked axle, a thin
  merchant and a mule looking at the viewer, overcast light.

**EN.** A merchant's cart leans in the mud, one wheel off its broken axle. The merchant, a thin man with
ink-stained fingers, watches the company come up the road the way a hare watches a dog.
"I carry nothing worth the taking," he says, too quickly.

**PT.** Uma carroça de mercador tomba na lama, uma roda solta do eixo quebrado. O mercador, um homem magro de
dedos manchados de tinta, observa a companhia subir a estrada como uma lebre observa um cão.
— Não levo nada que valha a pena tomar — diz ele, depressa demais.

**Choices**

1. **Help him lift the cart and mend the axle.** / **Ajudar a erguer a carroça e consertar o eixo.**
   - *70%*: It takes the rest of the morning and a good deal of swearing, but the cart rolls again. The merchant
     presses a purse into your hand and promises to speak well of you in {settlement}.
     / Leva o resto da manhã e muito palavrão, mas a carroça volta a rodar. O mercador põe uma bolsa na sua mão e
     promete falar bem de vocês em {settlement}.
     → +20 gold; reputation +3 with the nearest settlement; 0.3 days lost.
   - *30%*: The cart slips as they lift it and comes down on {name}'s arm. The merchant pays, pale and apologising.
     / A carroça escorrega enquanto a erguem e desaba sobre o braço de {name}. O mercador paga, pálido, pedindo
     desculpas.
     → +10 gold; {name}: `wounded_arm`; 0.3 days lost.
2. **[Blacksmith] {name} has a look at the axle.** / **[Ferreiro] {name} dá uma olhada no eixo.**
   - {name} wedges the axle, binds it with wire from the merchant's own load, and has the wheel back on before
     the merchant has finished thanking the gods. He pays double, out of sheer surprise.
     / {name} calça o eixo, amarra-o com arame da própria carga do mercador e recoloca a roda antes que ele
     termine de agradecer aos deuses. Ele paga em dobro, de puro espanto.
     → +35 gold; reputation +4 with the nearest settlement; {name}: mood +5.
3. **Take what is in the cart.** / **Tomar o que há na carroça.**
   - He was lying: bolts of good cloth and a strongbox. He weeps while you load it. Word of this will reach
     {settlement}.
     / Ele mentia: peças de bom tecido e um cofre. Ele chora enquanto vocês carregam tudo. A notícia vai chegar
     a {settlement}.
     → +60 gold; reputation -10 with the nearest settlement and -3 with its house.
4. **Leave him to it.** / **Deixá-lo com seu problema.**
   - The company walks on. Behind you, the merchant curses his mule.
     / A companhia segue adiante. Atrás de vocês, o mercador amaldiçoa a mula.
     → nothing.

### 2. `road_fresh_tracks`: Fresh tracks / Rastros frescos

- **Where / when**: road, in forest or hills. Cooldown 25.
- **Picture**: a muddy forest path seen from low down, the hoofprints of a great stag crossing it, and among
  them the print of a boot; ferns, morning mist.

**EN.** Across the path, pressed deep into the mud, the hoofprints of a stag: a big one, and not long gone. A
fine supper is somewhere in those trees. Among the prints, half hidden, there is something else: the mark of
a boot.

**PT.** Atravessando a trilha, fundos na lama, os rastros de um cervo: um dos grandes, e passou há pouco. Uma
bela ceia está em algum lugar entre aquelas árvores. No meio das pegadas, meio escondida, há outra coisa: a
marca de uma bota.

**Choices**

1. **[Hunter or Trapper] {name} follows the tracks.** / **[Caçador ou Armadilheiro] {name} segue os
   rastros.**
   - *70%*: {name} comes back at dusk with the stag across their shoulders. That night the company eats like lords.
     / {name} volta ao anoitecer com o cervo nos ombros. Naquela noite a companhia come como nobres.
     → everyone: mood +6; {name}: +20 XP.
   - *30%*: {name} brings back the stag, and news: the boot prints lead to a camp of armed men, not far.
     / {name} traz o cervo e uma notícia: as pegadas de bota levam a um acampamento de homens armados, não
     muito longe.
     → everyone: mood +6; {name}: +20 XP; the nearest enemy warband is revealed on the map.
2. **Send two of the company after it.** / **Mandar dois da companhia atrás dele.**
   - *40%*: They come back with the stag, muddy and proud.
     / Eles voltam com o cervo, enlameados e orgulhosos.
     → everyone: mood +5; 0.25 days lost.
   - *40%*: They come back with nothing but wet boots.
     / Eles voltam só com as botas molhadas.
     → 0.25 days lost.
   - *20%*: {name} turns an ankle in a hidden hole and is carried back cursing.
     / {name} torce o tornozelo num buraco escondido e volta carregad{o|a}, praguejando.
     → {name}: `wounded_leg`; 0.25 days lost.
3. **Keep moving.** / **Seguir em frente.**
   - The company keeps to the road. Somewhere in the trees, a stag lives another day.
     / A companhia segue pela estrada. Em algum lugar entre as árvores, um cervo vive mais um dia.
     → nothing.

### 3. `road_man_in_ditch`: The man in the ditch / O homem na vala

- **Where / when**: road, outside a settlement's lands, where the road meets forest or hills. Cooldown 40.
- **Picture**: a man lying in a roadside ditch with blood on his shirt, one hand raised; behind him the road
  bends into dark trees; dusk.

**EN.** A man lies in the ditch beside the road, his shirt dark with blood. He lifts a hand as you come near.
"Robbers," he gasps. "They took everything. Please." Past him, the road bends into the trees, and the trees
are very quiet.

**PT.** Um homem está caído na vala ao lado da estrada, a camisa escura de sangue. Ele ergue a mão quando vocês
se aproximam.
— Ladrões — ele arqueja. — Levaram tudo. Por favor.
Depois dele, a estrada faz uma curva para dentro do bosque, e o bosque está quieto demais.

*Hidden when the event starts: half the time the man is real, half the time he is bait.*

**Choices**

1. **[Farsighted] {name} watches the trees.** / **[Vista de águia] {name} observa as árvores.**
   - If bait: {name} sees it: the glint of an arrowhead between the leaves, then another. The man in the ditch
     sees that {name} has seen, and stops moaning. → second page:
     / Se for isca: {name} vê: o brilho de uma ponta de flecha entre as folhas, depois outra. O homem na vala
     percebe que {name} viu e para de gemer. → segunda página:
     - **Charge the trees before they shoot.** / **Investir contra as árvores antes que atirem.**
       → a fight: 3 `raider`, 2 `raider_archer`, on forest ground; the company moves first.
     - **Go back and around.** / **Voltar e dar a volta.**
       → 0.5 days lost; everyone: mood +2 ("we were not fools today").
   - If real: {name} watches the trees a long while. Nothing moves. Only a hurt man, then. → as choice 2, real.
     / Se for real: {name} observa as árvores por um bom tempo. Nada se mexe. É só um homem ferido, então.
     → como a escolha 2, real.
2. **Go and help him.** / **Ir ajudá-lo.**
   - If real: He is a carter from {settlement}, robbed of his mule and his wages. When his wound is bound he looks
     at the company's weapons a long time. "I can't go home with nothing," he says. → second page:
     / Se for real: É um carreteiro de {settlement}, roubado da mula e do salário. Com o ferimento enfaixado, ele
     olha muito tempo para as armas da companhia.
     — Não posso voltar para casa sem nada — diz.
     → segunda página:
     - **Take him on.** / **Aceitá-lo na companhia.** → a recruit joins for free: background `caravan_hand`,
       level 1, wounded (`broken_ribs`).
     - **See him to the road home.** / **Acompanhá-lo até o caminho de casa.** → reputation +4 with
       {settlement}; everyone: mood +2.
   - If bait: Arrows hiss out of the trees. The "wounded" man rolls aside with a knife in his hand.
     / Se for isca: Flechas silvam saindo das árvores. O "ferido" rola para o lado com uma faca na mão.
     → a fight: 4 `raider`, 2 `raider_archer`, on forest ground; the enemy moves first.
3. **Ride on.** / **Seguir viagem.**
   - The company passes by on the far side of the road. The man calls after you for a while, then stops.
     / A companhia passa pelo outro lado da estrada. O homem chama por vocês por um tempo, depois se cala.
     → nothing (if he was real, nobody will ever know).

## At camp

### 4. `camp_wolves`: Eyes in the dark / Olhos no escuro

- **Where / when**: camp, in forest, hills or snow, more than 4 leagues from a settlement. Cooldown 30.
- **Picture**: a campfire at night seen from outside the circle of light, sleeping shapes around it, and at the
  edge of the dark, the green eyes and grey shapes of wolves; snow or forest.

**EN.** Past midnight the horses start to stamp. At the edge of the firelight there are eyes, green and low, and
more of them every time you count. The wolves are thin. Winter has been hard on them too.

**PT.** Passada a meia-noite, os cavalos começam a bater os cascos. Na borda da luz da fogueira há olhos, verdes e
rentes ao chão, e mais deles a cada vez que vocês contam. Os lobos estão magros. O inverno também foi duro
para eles.

**Choices**

1. **[Hunter] {name} knows wolves.** / **[Caçador] {name} conhece lobos.**
   - {name} piles green wood on the fire for smoke, then walks out to the edge of the light, shouting and
     clashing two pans together. The eyes go out one by one.
     / {name} joga lenha verde na fogueira para fazer fumaça, depois caminha até a borda da luz, gritando e
     batendo duas panelas. Os olhos se apagam um a um.
     → {name}: +15 XP, mood +4.
2. **Build up the fires and keep watch.** / **Reforçar as fogueiras e montar guarda.**
   - *70%*: Nobody sleeps, but at grey dawn the wolves are gone.
     / Ninguém dorme, mas ao amanhecer cinzento os lobos se foram.
     → everyone: mood -2.
   - *30%*: Near dawn, hunger beats fear. They come in low and fast.
     / Perto do amanhecer, a fome vence o medo. Eles vêm baixos e rápidos.
     → a fight: 4 `wolf`, on the ground where the company camps; the enemy moves first.
3. **Go out and drive them off with steel.** / **Sair e expulsá-los a ferro.**
   - The company takes up torches and weapons and goes out into the dark.
     / A companhia pega tochas e armas e sai para o escuro.
     → a fight: 3 `wolf` and 1 `warg` in the North, 4 `wolf` elsewhere; the company moves first. Won: everyone
     mood +3.

### 5. `camp_old_stories`: Stories by the fire / Histórias ao pé do fogo

- **Where / when**: camp; someone of level 5 or more and someone of level 2 or less in the company. Cooldown 20.
- **Picture**: a grizzled mercenary talking by a campfire, hands shaping a shield wall in the air, two young
  recruits listening wide-eyed; warm firelight, dark trees.

**EN.** {name} has had a cup or two and is telling the young ones about the shield wall at a ford whose name
nobody else remembers. The story grows with every telling. Still, they are listening, and some of it is even
true.

**PT.** {name} tomou um ou dois copos e está contando aos mais novos sobre a parede de escudos num vau cujo nome
ninguém mais lembra. A história cresce a cada vez que é contada. Ainda assim, eles estão ouvindo, e parte dela
é até verdade.

**Choices**

1. **Let them talk late into the night.** / **Deixá-los conversar até tarde.**
   - The fire burns low before the last story is told. In the morning the young ones are slow, but they stand a
     little straighter.
     / A fogueira já está baixa quando termina a última história. De manhã os mais novos estão lentos, mas ficam
     um pouco mais eretos.
     → every member of level 3 or less: +25 XP; everyone: mood +3; 0.1 days lost.
2. **[Border veteran] {name2} gets them up for drills instead.** / **[Veterano da fronteira] {name2} os põe
   para treinar em vez disso.**
   - "Stories don't block a spear," says {name2}, and has them on their feet with sticks until the fire dies.
     They hate it. They learn.
     / — História não segura lança — diz {name2}, e os mantém de pé com varas até o fogo morrer. Eles odeiam.
     Eles aprendem.
     → every member of level 3 or less: +45 XP, mood -2; {name2}: mood +3.
3. **Everyone to sleep: we march at dawn.** / **Todos para a cama: marchamos ao amanhecer.**
   - {name} grumbles and finishes the story in a whisper.
     / {name} resmunga e termina a história em sussurros.
     → {name}: mood -2.

*`{name2}` is a second member, the retired mercenary; if {name} is one, the choice still shows with {name}.*

### 6. `camp_stranger_at_fire`: A stranger at the fire / Uma estranha na fogueira

- **Where / when**: camp, any region. Cooldown 30.
- **Picture**: an old woman in a patched cloak sitting by a campfire among mercenaries, her face lit from
  below, one bony hand pointing off into the dark hills.

**EN.** An old woman walks out of the dark and asks, politely, for a place by the fire. Her cloak is mostly
patches. When the pot comes round she eats like a soldier, and then she wipes her mouth and says she knows
where there is silver under the stones, if anyone cares to hear.

**PT.** Uma velha sai do escuro e pede, com educação, um lugar junto ao fogo. O manto dela é quase todo remendos.
Quando a panela passa, ela come como um soldado, depois limpa a boca e diz que sabe onde há prata debaixo das
pedras, se alguém quiser ouvir.

**Choices**

1. **Share the fire and the food, and listen.** / **Dividir o fogo e a comida, e ouvir.**
   - *60%*: Her directions are odd but exact: a lair the company did not know of, and what it guards. By dawn
     she is gone, and so is the last of the bread.
     / As indicações dela são estranhas, mas exatas: um covil que a companhia não conhecia, e o que ele guarda.
     Ao amanhecer ela sumiu, e o resto do pão também.
     → the nearest unknown lair is revealed on the map, with its hoard.
   - *40%*: Her story is long and goes nowhere. In the morning she is gone, and so is a purse from the company's
     chest.
     / A história dela é longa e não leva a lugar nenhum. De manhã ela sumiu, e uma bolsa do baú da companhia
     também.
     → -30 gold (or all of it, if less).
2. **[Thief] {name} keeps an eye on her hands.** / **[Ladrão] {name} fica de olho nas mãos dela.**
   - She sees {name} watching and smiles with all four teeth. Her story, this time, is a good one.
     / Ela vê {name} observando e sorri com os quatro dentes. A história dela, desta vez, é boa.
     → the nearest unknown lair is revealed on the map, with its hoard; {name}: mood +3.
3. **Send her on her way.** / **Mandá-la seguir seu caminho.**
   - She goes without a word. Later someone swears they heard her laughing, far off in the dark.
     / Ela vai sem uma palavra. Mais tarde alguém jura que a ouviu rindo, longe, no escuro.
     → nothing.

## Entering a settlement

### 7. `town_beggar_child`: The beggar child / A criança pedinte

- **Where / when**: settlement, a town or a city. Cooldown 30.
- **Picture**: a barefoot child in rags holding out a cupped hand at a town gate, a mercenary's boots and
  scabbard in the foreground, a busy street behind.

**EN.** At the gate a child in rags falls in beside the company, hand held out, saying nothing. The child is
very thin, and very good at walking exactly at your pace.

**PT.** No portão uma criança em farrapos se põe ao lado da companhia, mão estendida, sem dizer nada. A criança é
muito magra, e muito boa em andar exatamente no seu passo.

**Choices**

1. **Give a coin.** / **Dar uma moeda.**
   - The coin disappears so fast nobody sees where it goes.
     / A moeda some tão rápido que ninguém vê para onde vai.
     → -2 gold; everyone: mood +1.
2. **Give a good handful.** / **Dar um bom punhado.**
   - The child stares at the coins, then runs. A woman at a stall saw it, and nods to you.
     / A criança encara as moedas e sai correndo. Uma mulher numa barraca viu, e acena para vocês.
     → -15 gold; reputation +4 with {settlement}; everyone: mood +2.
3. **[Rat-catcher] {name} knows this game.** / **[Caçador de ratos] {name} conhece esse jogo.**
   - {name} crouches and asks the child a few quiet questions. A man takes the begging children's coins at the end
     of each day. {name} takes the child to the temple, and has a word with the town watch about the man.
     / {name} se agacha e faz à criança algumas perguntas baixinho. Um homem recolhe as moedas das crianças
     pedintes ao fim de cada dia. {name} leva a criança ao templo e tem uma conversa com a guarda sobre o homem.
     → reputation +6 with {settlement}; {name}: mood +6.
4. **Shoo the child off.** / **Enxotar a criança.**
   - The child goes. One or two of the company look away.
     / A criança vai embora. Um ou dois da companhia desviam o olhar.
     → everyone: mood -1.

### 8. `tavern_bully`: The local bully / O valentão do lugar

- **Where / when**: settlement, any with a tavern. Cooldown 30. `{name}` is the member with the lowest Resolve.
- **Picture**: a crowded tavern, a huge man in a leather apron looming over a seated mercenary, ale spilled on
  the table, the other drinkers turning to watch.

**EN.** The tavern goes quiet when a man the size of a door stops beside {name}'s bench. He says something about
sellswords and their mothers, loud enough for the whole room, and pours {name}'s ale onto the floor.

**PT.** A taverna fica em silêncio quando um homem do tamanho de uma porta para ao lado do banco de {name}. Ele
diz algo sobre mercenários e as mães deles, alto o bastante para o salão inteiro, e derrama a cerveja de {name}
no chão.

**Choices**

1. **[Fair champion] {name2} stands up.** / **[Campeão de feira] {name2} se levanta.**
   - *80%*: It is over in three blows, and the first two are the bully's. The room cheers, and the bets come {name2}'s
     way.
     / Acaba em três golpes, e os dois primeiros são do valentão. O salão comemora, e as apostas vão para {name2}.
     → +15 gold; Glory +1; everyone: mood +4.
   - *20%*: The bully is better than he looks. {name2} wakes up on the floor, to laughter.
     / O valentão é melhor do que parece. {name2} acorda no chão, sob risadas.
     → {name2}: `concussion`, mood -4.
2. **Everyone on their feet.** / **Todos de pé.**
   - *60%*: The bully counts the company, counts again, and remembers he has somewhere to be.
     / O valentão conta a companhia, conta de novo e lembra que tem um compromisso.
     → everyone: mood +2.
   - *40%*: He swings anyway, and his friends join in. By the time the watch arrives the tables are kindling.
     / Ele ataca mesmo assim, e os amigos dele entram na briga. Quando a guarda chega, as mesas viraram lenha.
     → one or two members: `concussion` or `swollen_eye`; -20 gold for the damage; reputation -3 with
     {settlement}.
3. **Buy him a drink and laugh it off.** / **Pagar uma bebida para ele e levar na brincadeira.**
   - He drinks it, laughs louder than you, and walks off. {name} stares at the table for the rest of the night.
     / Ele bebe, ri mais alto que vocês e vai embora. {name} fica olhando para a mesa o resto da noite.
     → -3 gold; {name}: mood -4.

*In 15c: if `{name}` is Hot-headed, choice 3 is gone and the page opens with "{name} has already thrown the
first punch" (the brawl of choice 2, 40%).*

### 9. `town_fair`: Fair day / Dia de feira

- **Where / when**: settlement, a town or a city. Cooldown 40.
- **Picture**: a town square on fair day, bunting and stalls, an archery butt at one end and a wrestling ring
  of straw bales, a crowd in bright cloth.

**EN.** It is fair day in {settlement}. There are stalls, music, a roasting pig, and at the far end of the square
two contests with purses for the winners: archery at the butts, and wrestling in a ring of straw.

**PT.** É dia de feira em {settlement}. Há barracas, música, um porco assando, e no fundo da praça duas
competições com bolsas para os vencedores: tiro ao alvo com arco, e luta num ringue de palha.

**Choices**

1. **Put up your best archer.** / **Inscrever o seu melhor arqueiro.** (`{name}`: the best Aim in the company)
   - Wins (*chance from {name}'s Aim; better for Farsighted*): {name}'s last arrow splits the peg. The crowd roars.
     / Vence: a última flecha de {name} racha a estaca. A multidão vibra.
     → +40 gold; Glory +2; {name}: mood +5.
   - Loses: {name} comes second, to a farmer's daughter with a bow taller than she is.
     / Perde: {name} fica em segundo, atrás da filha de um lavrador com um arco maior que ela.
     → {name}: mood -2.
2. **Put up your strongest for the wrestling.** / **Inscrever o mais forte na luta.** (`{name}`: the best
   Health; better for Strong)
   - Wins: {name} throws the town's champion into the straw, twice.
     / Vence: {name} joga o campeão da cidade na palha, duas vezes.
     → +30 gold; Glory +2; {name}: mood +5.
   - Loses: The town's champion is a blacksmith, and {name} learns how an anvil feels.
     / Perde: O campeão da cidade é um ferreiro, e {name} aprende como se sente uma bigorna.
     → {name}: `broken_ribs` (25%) or mood -2.
3. **Give everyone a few coins and a day off.** / **Dar a todos umas moedas e um dia de folga.**
   - The company scatters into the fair and comes back late, loud and happy.
     / A companhia se espalha pela feira e volta tarde, barulhenta e feliz.
     → -3 gold per member; everyone: mood +6; 0.5 days lost.
4. **Pass through.** / **Passar direto.**
   → nothing.

## After a battle

### 10. `battle_dying_enemy`: Mercy / Misericórdia

- **Where / when**: after a battle won against bandits, orcs or goblins. Cooldown 20.
- **Picture**: a battlefield at evening, a wounded raider on his back in the grass holding a mercenary's boot,
  the mercenary's sword lowered, crows on a broken cart.

**EN.** The fight is over. As {name} walks among the fallen, a hand grabs their boot: one of the enemy, with a
wound in his belly, still alive. "Mercy," he says. "Please. I know things."

**PT.** A luta acabou. Enquanto {name} anda entre os caídos, uma mão agarra sua bota: um dos inimigos, com um
ferimento na barriga, ainda vivo.
— Misericórdia — diz ele. — Por favor. Eu sei de coisas.

**Choices**

1. **Bind his wound and hear what he knows.** / **Enfaixar o ferimento e ouvir o que ele sabe.**
   - *50%*: He talks all night: where his band keeps its camp, and how many are left there.
     / Ele fala a noite toda: onde o bando dele acampa e quantos ainda restam lá.
     → the lair of his faction nearest the field is revealed, with its garrison.
   - *30%*: He talks of his mother and the farm he left, and by morning he is dead.
     / Ele fala da mãe e da fazenda que deixou, e de manhã está morto.
     → {name}: mood -2.
   - *20%*: In the morning he is gone, and so is a weapon from the stash.
     / De manhã ele sumiu, e uma arma da bagagem também.
     → the cheapest weapon in the stash is lost. *(In 15d: a flag, and he may come back.)*
2. **End it quickly.** / **Acabar com isso rápido.**
   - {name} does it cleanly. Nobody speaks of it.
     / {name} faz isso de forma limpa. Ninguém fala no assunto.
     → nothing; *(in 15c: members of the Monk background mood -3, Hot-headed +2)*.
3. **Leave him for the crows.** / **Deixá-lo para os corvos.**
   - His voice follows the company a long way.
     / A voz dele segue a companhia por um bom tempo.
     → everyone: mood -1.

### 11. `battle_villagers_strip`: The scavengers / Os catadores

- **Where / when**: after a battle won, within 5 leagues of a village. Cooldown 30.
- **Picture**: villagers with sacks creeping among the fallen on a misty field, a woman pulling boots off a dead
  raider, mercenaries watching from a hill.

**EN.** Before the company has even counted its own, people come out of the trees with sacks: villagers from
{settlement}, thin and quick, pulling boots and belts off the dead.

**PT.** Antes mesmo que a companhia termine de contar os seus, gente sai do bosque com sacos: aldeões de
{settlement}, magros e ligeiros, arrancando botas e cintos dos mortos.

**Choices**

1. **Let them take what we leave.** / **Deixá-los levar o que nós deixarmos.**
   - They wait at a distance until the company has picked over the field, then sweep it clean.
     / Eles esperam à distância até a companhia escolher o que quer, e depois limpam o campo.
     → reputation +4 with {settlement}.
2. **Share the spoils with them.** / **Dividir o saque com eles.**
   - The company hands over half of the gold. An old man kisses {name}'s hand.
     / A companhia entrega metade do ouro. Um velho beija a mão de {name}.
     → half of the battle's gold lost; reputation +8 with {settlement}; everyone: mood +2.
3. **Drive them off.** / **Expulsá-los.**
   - They scatter at the first shout. One of them throws a stone over her shoulder as she runs.
     / Eles se espalham ao primeiro grito. Uma delas joga uma pedra por cima do ombro enquanto corre.
     → reputation -5 with {settlement}.
4. **[Shepherd] {name} knows these people.** / **[Pastor] {name} conhece essa gente.**
   - {name} walks over and talks with them by name. That evening they come back with bread, cheese and a cask of
     cider.
     / {name} vai até eles e conversa chamando cada um pelo nome. À noite eles voltam com pão, queijo e um barril
     de sidra.
     → reputation +5 with {settlement}; everyone: mood +5.

### 12. `battle_trophy_banner`: The enemy's banner / O estandarte inimigo

- **Where / when**: after a battle won against a warband with a chief (bandits, orcs, goblins, undead).
  Cooldown 25.
- **Picture**: a torn war banner lying in trampled mud, a mercenary lifting it on its broken pole, smoke behind.

**EN.** The enemy's banner lies in the mud where its bearer fell, torn but whole. Someone has already picked it
up and is waving it, to cheers.

**PT.** O estandarte inimigo está na lama, onde caiu o seu porta-estandarte: rasgado, mas inteiro. Alguém já o
ergueu e está agitando, sob aplausos.

**Choices**

1. **Keep it: hang it over the company's camp.** / **Ficar com ele: pendurá-lo sobre o acampamento.**
   - It goes up on a spear by the fire. Every time someone looks at it they stand a little taller.
     / Ele sobe numa lança junto à fogueira. Toda vez que alguém olha para ele, fica um pouco mais ereto.
     → Glory +3; everyone: mood +3.
2. **Sell it in the next town.** / **Vendê-lo na próxima cidade.**
   - There are always collectors for such things, and lords who like to hang them in their halls.
     / Sempre há colecionadores para essas coisas, e senhores que gostam de pendurá-las em seus salões.
     → +35 gold (paid at once, from a "buyer" in the next settlement visited: in 15b simply paid now).
3. **Burn it.** / **Queimá-lo.**
   - It burns badly, with a stink of old grease. But it burns.
     / Queima mal, com um fedor de gordura velha. Mas queima.
     → everyone: mood +1.

---

# Batch 2: the company's people (for 15c)

Nine events about the members themselves: who they were before the company, what they are like, what they want.
*Written 2026-12-10, for the owner to review.*

What they need that batch 1 did not have, to build in 15c:

- **Choices opened by someone's background, trait or race** (the **[ ]** choices; batch 1's come alive too). The
  button shows the name in the member's form, as the sheet does (*[Lavradora] Ada*).
- **Who an event is about**: by background, trait, mood or level; `{name2}` (and `{name3}`) a second (third)
  member. In Portuguese `{o|a}` takes {name}'s sex, `{2:o|a}` {name2}'s, `{r:o|a}` the recruit's.
- **New effects**:
  - `trait`: {name} gains a trait (one that contradicts it goes: Nervous drives out Steady) or loses one;
  - `leave`: {name} leaves the company for some days, **kept** with their gear, level and skills. Until batch 3
    (15d) writes their return events, they simply come back when the days are up, with a line in the journal;
  - `desert`: {name} leaves for good, with what they wear; the stash keeps the rest. The player always had a way to
    keep them (the design's rule);
  - `wage`: {name}'s daily wage goes up;
  - `hurt_some`: some members lose part of their health (not an injury: it heals as wounds do);
  - `hire`: a recruit joins for a price (the tavern's), or free;
  - `page`: a second page with choices (batch 1 has it; the old crime uses it).
- **New conditions**: a region (the Alp only in the Heartlands), a member's mood below a number, someone of a
  background or trait, the company's size, a settlement visited before.
- Amounts in braces are worked out when the event comes: `{raise}`, `{bonus}`, `{price}`.

## At camp

### 13. `camp_quarrel`: A quarrel by the fire / Briga na fogueira

- **Where / when**: camp; three members or more. Cooldown 25. `{name}` and `{name2}`, two members (a Hot-headed one
  is likelier to be one of them); `{name3}` the Steady one, for choice 4.
- **Picture**: two mercenaries on their feet across a campfire, one jabbing a finger, the other with a hand on a
  knife hilt; the rest of the company watching from their blankets; firelight and deep shadows.

**EN.** It started over a wager, or the last of the stew, or a word about somebody's mother. By the time anyone
listens, {name} and {name2} are on their feet across the fire, and the rest of the camp has gone very quiet.

**PT.** Começou por uma aposta, ou pelo resto do ensopado, ou por uma palavra sobre a mãe de alguém. Quando alguém
presta atenção, {name} e {name2} já estão de pé, um de cada lado da fogueira, e o resto do acampamento ficou em
silêncio.

**Choices**

1. **Side with {name}.** / **Ficar do lado de {name}.**
   - {name} grins. {name2} spits into the fire and goes to sleep at the edge of the camp.
     / {name} sorri. {name2} cospe no fogo e vai dormir na beira do acampamento.
     → {name}: mood +4; {name2}: mood -8.
2. **Side with {name2}.** / **Ficar do lado de {name2}.**
   - {name2} nods, satisfied. {name} says nothing for the rest of the night, which is worse.
     / {name2} acena, satisfeit{2:o|a}. {name} não diz mais nada pelo resto da noite, o que é pior.
     → {name2}: mood +4; {name}: mood -8.
3. **Let them settle it with their fists.** / **Deixar que resolvam no braço.**
   - *60% (35% if either is Hot-headed)*: A few blows, a bloody nose, and an hour later they are sharing a skin of
     wine as if nothing had happened.
     / Uns socos, um nariz sangrando, e uma hora depois estão dividindo um odre de vinho como se nada tivesse
     acontecido.
     → {name} and {name2}: mood +3; everyone: mood +1.
   - *40% (65%)*: It goes too far. Someone grabs a burning branch, and the others have to drag them apart.
     / A coisa passa do ponto. Alguém pega um galho em brasa, e os outros precisam separar os dois à força.
     → {name2}: `swollen_eye`; {name} and {name2}: mood -4.
4. **[Steady] {name3} talks them down.** / **[Firme] {name3} acalma os dois.**
   - {name3} steps between them, says something too low for the others to hear, and sits them down on the same
     log. Whatever it was, it works.
     / {name3} se põe entre os dois, diz alguma coisa baixo demais para os outros ouvirem, e os faz sentar no mesmo
     tronco. Seja o que for, funciona.
     → {name} and {name2}: mood +2; {name3}: mood +3; everyone: mood +1.

### 14. `camp_harvest_home`: Harvest home / A colheita

- **Where / when**: camp; `{name}` a member with the background Farmer, Shepherd or Miller who has been with the
  company 20 days or more. Once for each member.
- **Picture**: a mercenary sitting apart from the campfire at dawn, a worn folded letter in hand, looking past the
  trees at a field of ripe grain bending in the wind.

**EN.** {name} has been quiet for days. Tonight it comes out: a letter from home, three weeks on a pedlar's cart.
The grain is standing in the fields and there is no one to bring it in. "Two weeks," says {name}. "Three at the
most. Then I come back. I swear it on my mother."

**PT.** Faz dias que {name} anda calad{o|a}. Hoje a coisa sai: uma carta de casa, três semanas na carroça de um
mascate. O trigo está de pé nos campos e não há ninguém para colher. — Duas semanas — diz {name}. — Três, no
máximo. Depois eu volto. Juro pela minha mãe.

**Choices**

1. **Go, with our blessing.** / **Vá, com a nossa bênção.**
   - {name} is gone before the sun is up, with a sack of bread and a borrowed cloak.
     / {name} parte antes do sol nascer, com um saco de pão e uma capa emprestada.
     → {name} leaves for 15 to 20 days (kept); on coming back, mood 80; everyone: mood +2.
2. **Send money home instead.** / **Mandar dinheiro para casa em vez disso.** *(40 gold)*
   - *70%*: {name} turns the purse over in both hands. "It'll hire two pairs of hands. It's not the same. But
     thank you."
     / {name} vira a bolsa nas duas mãos. — Dá para pagar dois braços. Não é a mesma coisa. Mas obrigad{o|a}.
     → -40 gold; {name}: mood +6.
   - *30%*: "Money doesn't cut wheat," {name} says, and gives it back.
     / — Dinheiro não corta trigo — diz {name}, e devolve a bolsa.
     → {name}: mood -6.
3. **We need every blade. Refuse.** / **Precisamos de todas as lâminas. Recusar.**
   - {name} folds the letter very small and puts it away, and does not look at you again that night.
     / {name} dobra a carta bem pequena, guarda, e não olha mais para você naquela noite.
     → {name}: mood -18; everyone: mood -2.

### 15. `camp_desertion`: In the grey before dawn / Antes do amanhecer

- **Where / when**: camp; `{name}` the unhappiest member, whose mood is below 20 (*Ready to quit*). Cooldown 5,
  weight 3: when someone is that low, this comes before anything else. The design's desertion event: the only way
  someone walks out without a blessing, and it always offers ways to keep them.
- **Picture**: a mercenary in the grey light before dawn, pack on the back, stepping between sleeping shapes toward
  the dark trees; a sentry by the dead fire raising a hand.

**EN.** The sentry catches {name} in the grey before dawn, pack on back, halfway to the trees. {name} does not run.
"I'm done," {name} says, tired more than angry. "Pay that doesn't come, roads that don't end. Let me go."

**PT.** O sentinela pega {name} na luz cinzenta antes do amanhecer, com a trouxa nas costas, a meio caminho das
árvores. {name} não corre. — Para mim chega — diz, mais cansad{o|a} do que zangad{o|a}. — Pagamento que não vem,
estrada que não acaba. Me deixa ir.

**Choices**

1. **Offer more pay, from today.** / **Oferecer um pagamento maior, a partir de hoje.** *(+{raise} a day)*
   - *80% (95% if Greedy)*: {name} stops. Thinks. Takes the pack off.
     / {name} para. Pensa. Tira a trouxa das costas.
     → {name}: wage +{raise} a day (a quarter more, at least 2), mood +30.
   - *20%*: "It isn't the money," {name} says, and goes.
     / — Não é o dinheiro — diz {name}, e vai embora.
     → {name} leaves the company for good (with what {name} wears).
2. **Put a bonus in their hand now.** / **Pôr um bônus na mão del{e|a} agora.** *({bonus} gold: a week's wage)*
   - *65% (90% if Greedy)*: The coins go into {name}'s belt, and {name} comes back to the fire.
     / As moedas vão para o cinto de {name}, que volta para a fogueira.
     → -{bonus} gold; {name}: mood +22.
   - *35%*: {name} takes the coins, and stays, and is still sullen about it.
     / {name} pega as moedas e fica, mas continua emburrad{o|a}.
     → -{bonus} gold; {name}: mood +10.
3. **Remind them what they swore, and who they would leave behind.** / **Lembrar o que jurou, e quem deixaria
   para trás.**
   - *45% (70% if Brave, 25% if Greedy)*: {name} looks back at the sleeping shapes around the fire for a long
     time. Then {name} walks back and lies down among them.
     / {name} olha por muito tempo para os vultos dormindo em volta da fogueira. Depois volta e se deita entre eles.
     → {name}: mood +20.
   - *55%*: "They'll manage," says {name}, and is gone.
     / — Eles se viram — diz {name}, e some.
     → {name} leaves the company for good.
4. **Threaten them: deserters hang.** / **Ameaçar: desertor vai para a forca.**
   - *60% (85% if Craven or Nervous, 15% if Brave or Hot-headed)*: {name} goes white and stays. The others heard.
     / {name} fica pálid{o|a} e fica. Os outros ouviram.
     → {name}: mood +10; everyone else: mood -3.
   - *40%*: {name} laughs in your face and walks into the trees. Nobody follows.
     / {name} ri na sua cara e entra no mato. Ninguém vai atrás.
     → {name} leaves the company for good; everyone else: mood -3.
5. **Let them go, with the pay they are owed.** / **Deixar ir, com o pagamento devido.** *({bonus} gold)*
   - {name} takes the purse, and your hand. "You were fair. Mostly."
     / {name} pega a bolsa, e aperta sua mão. — Você foi just{o|a}. Quase sempre.
     → -{bonus} gold; {name} leaves the company for good (a flag: parted on good terms, for batch 3); everyone else:
     mood +2.

## Entering a settlement

### 16. `town_sweetheart`: Someone in {settlement} / Alguém em {settlement}

- **Where / when**: entering a village or a town the company has been to before; `{name}` a member whose mood is 40
  or more. Cooldown 40, once for each member, weight 0.5. `{name2}` the Monk, for choice 4.
- **Picture**: a mercenary at dusk in a village lane, holding the hands of someone half hidden in a doorway, warm
  light inside the house, the company's packs waiting in the road behind.

**EN.** It turns out {name} has been finding reasons to come back to {settlement} for a while now. Today {name}
comes to you with a face scrubbed clean and says it straight: there is someone here. They want to marry. {name}
wants to stay.

**PT.** Pelo jeito, faz tempo que {name} anda arrumando motivos para voltar a {settlement}. Hoje {name} vem falar com
você de rosto lavado e diz sem rodeios: tem alguém aqui. Os dois querem se casar. {name} quer ficar.

**Choices**

1. **Give them your blessing.** / **Dar a sua bênção.**
   - Half the village comes to the wedding. The company drinks to {name}'s health, and marches on one blade short.
     / Meia aldeia vem ao casamento. A companhia bebe à saúde de {name}, e segue com uma lâmina a menos.
     → {name} leaves the company (kept; batch 3 writes how they come back, or send a kinsman); everyone: mood +3;
     reputation +5 with {settlement}.
2. **Pay for a wedding feast, and ask {name} to stay on.** / **Pagar a festa de casamento, e pedir que {name} fique
   na companhia.** *(40 gold)*
   - *50%*: The feast goes on till dawn. In the morning {name} shoulders a pack after all: "They'll wait for me.
     I'll come back to them between contracts."
     / A festa vai até o amanhecer. De manhã {name} põe a trouxa nas costas, afinal: — Vão me esperar. Eu volto
     entre um contrato e outro.
     → -40 gold; everyone: mood +6; {name}: mood +25; reputation +6 with {settlement}.
   - *50%*: The feast is a good one. In the morning {name} is not at the gate.
     / A festa é boa. De manhã {name} não está no portão.
     → -40 gold; everyone: mood +6; {name} leaves the company (kept); reputation +8 with {settlement}.
3. **Refuse: the company needs {name}.** / **Recusar: a companhia precisa de {name}.**
   - {name} stands very still, then nods once. That night {name} drinks alone.
     / {name} fica muito quiet{o|a}, depois acena uma vez com a cabeça. Naquela noite, bebe sozinh{o|a}.
     → {name}: mood -25.
4. **[Monk] {name2} weds them at the village shrine.** / **[Monge] {name2} casa os dois no santuário da aldeia.**
   - {name2} says the old words, and asks for nothing. After, {name} takes {name2} aside: "I'll come back to them
     between contracts. Tell the captain."
     / {name2} diz as palavras antigas, e não pede nada. Depois, {name} chama {name2} de lado: — Eu volto para cá
     entre um contrato e outro. Diz isso ao capitão.
     → *65%*: {name}: mood +25; {name2}: mood +4; everyone: mood +4. *35%*: as choice 1 (without the gold).

### 17. `town_old_crime`: An old crime / Um crime antigo

- **Where / when**: entering a settlement (not the one the company started from); `{name}` a member with the
  background Thief, Raider, Deserter or Poacher. Once for each member, cooldown 40. `{name2}` a Bright member, for
  choice 4.
- **Picture**: a townsman pointing at a mercenary in a muddy square, two watchmen with halberds hurrying up behind
  him, townsfolk gathering, the mercenary's hand resting near a sword hilt.

**EN.** A man in the square stops dead, stares at {name}, and starts to shout. {crime} The watch comes at a trot.
A crowd gathers. Everyone is looking at you.

**PT.** Um homem na praça para de repente, encara {name} e começa a gritar. {crime} A guarda chega correndo. Junta
gente. Todo mundo olha para você.

`{crime}`, by {name}'s background:

- *Thief*: "That's the one who cleaned out my shop, three winters back!" / — Foi el{e|a} que limpou a minha loja,
  três invernos atrás!
- *Raider*: "That one burned my brother's farm! I'd know that face in my grave!" / — Foi el{e|a} que queimou a
  fazenda do meu irmão! Eu reconheceria essa cara até no túmulo!
- *Deserter*: "A deserter from {house}'s levy! There's a price on that head!" / — Desertor{|a} da tropa de {house}!
  Tem prêmio por essa cabeça!
- *Poacher*: "That's who took the lord's deer and let my boy hang for it!" / — Foi el{e|a} que matou o cervo do
  senhor e deixou o meu filho ser enforcado no lugar!

**Choices**

1. **Hand {name} over to the watch.** / **Entregar {name} à guarda.**
   - The watch takes {name} away. The crowd cheers. Nobody in the company cheers.
     / A guarda leva {name}. A multidão comemora. Ninguém da companhia comemora.
     → {name} leaves the company for 10 to 20 days, held (kept; comes back with mood 10); reputation +8 with
     {settlement} (and +5 with {house}, for a deserter); everyone else: mood -6.
2. **Pay the man off.** / **Pagar o homem.** *(60 gold; 100 in a city)*
   - *70%*: The man weighs the purse, spits, and goes. The watch shrugs.
     / O homem pesa a bolsa, cospe e vai embora. A guarda dá de ombros.
     → -60 gold; reputation -2 with {settlement}; {name}: mood +8.
   - *30%*: He takes the coin, and tells the whole tavern about it that night.
     / Ele pega o dinheiro, e à noite conta a história para a taverna inteira.
     → -60 gold; reputation -6 with {settlement}; {name}: mood +8.
3. **Stand by {name}: the company answers for its own.** / **Ficar do lado de {name}: a companhia responde pelos
   seus.**
   - The company closes ranks around {name}. The watch looks at the company's steel and decides it is not paid
     enough.
     / A companhia fecha fileira em volta de {name}. A guarda olha para o aço da companhia e decide que não ganha
     o bastante para isso.
     → reputation -10 with {settlement} (and -6 with {house}, for a deserter); {name}: mood +15; everyone: mood +3.
4. **[Bright] {name2} picks the story apart.** / **[Esperto] {name2} desmonta a história.**
   - *60%*: {name2} asks the man three questions. The winter was the wrong winter, the town the wrong town. The
     crowd starts to laugh, at him.
     / {name2} faz três perguntas ao homem. O inverno era o inverno errado, a cidade a cidade errada. A multidão
     começa a rir, dele.
     → {name}: mood +10; {name2}: mood +4.
   - *40%*: The crowd is not in the mood for clever talk.
     / A multidão não está com humor para conversa esperta.
     → a second page: choices 1 to 3.

### 18. `town_challenge`: The challenge / O desafio

- **Where / when**: entering a town or a city with a tavern. Cooldown 30. `{recruit}`: a stranger made like a tavern
  recruit (a Sellsword, Pit fighter or Squire, a level near the company's best). `{name}` the member with the best
  Attack; `{name2}` a Pit fighter, `{name3}` a Centaur, for choices 2 and 3.
- **Picture**: a ring of townsfolk in a muddy square around two fighters squaring off with blunt practice swords:
  a tall stranger in a battered gambeson, and a mercenary seen from behind.

**EN.** In the square, a stranger in a battered gambeson stands on an upturned barrel and calls out to the
company. {recruit} will sign with any company in the land — any company whose best can beat {r:him|her} with blunt
steel, here, in front of everyone. A crowd is already gathering.

**PT.** Na praça, alguém de gibão surrado sobe num barril emborcado e chama a companhia. {recruit} assina com
qualquer companhia do reino — qualquer uma cujo melhor guerreiro consiga vencê-l{r:o|a} com aço sem fio, aqui, na
frente de todo mundo. Já está juntando gente.

**Choices**

1. **Send in {name}, the company's best blade.** / **Mandar {name}, a melhor lâmina da companhia.**
   - *by {name}'s Attack against {recruit}'s*: {name} takes a blow on the shoulder, gives one back on the helm,
     and the stranger sits down in the mud, laughing. "Done. Where do I sign?"
     / {name} leva um golpe no ombro, devolve um no elmo, e {recruit} senta na lama, rindo. — Fechado. Onde eu
     assino?
     → {recruit} joins the company for free; {name}: +40 XP, mood +6; everyone: mood +2.
   - *otherwise*: It is over quickly, and not the way anyone in the company hoped. {recruit} helps {name} up,
     bows to the crowd, and walks off.
     / Acaba rápido, e não do jeito que a companhia esperava. {recruit} ajuda {name} a levantar, faz uma reverência
     para a multidão e vai embora.
     → {name}: `swollen_eye`, mood -6.
2. **[Fair champion] {name2} steps into the ring.** / **[Campeão de feira] {name2} entra na roda.**
   - As choice 1, with {name2}'s Attack and a little more (the pits teach dirty tricks); a win also gives
     reputation +3 with {settlement}: the crowd loved it.
     / Como a escolha 1, com o Ataque de {name2} e um pouco mais (a arena ensina truques sujos); a vitória também dá
     reputação +3 com {settlement}: a multidão adorou.
3. **[Centaur] {name3} trots into the ring: nobody said it had to be on two legs.** / **[Centauro] {name3} entra
   trotando na roda: ninguém disse que tinha de ser em duas pernas.**
   - As choice 1, with {name3}'s Attack and a little more; the crowd roars either way: reputation +3 with
     {settlement}.
     / Como a escolha 1, com o Ataque de {name3} e um pouco mais; a multidão vibra de qualquer jeito: reputação +3
     com {settlement}.
4. **Offer {r:him|her} coin instead.** / **Oferecer dinheiro em vez disso.** *({price} gold: the tavern's price)*
   - *40%*: {recruit} shrugs. "Silver spends the same." 
     / {recruit} dá de ombros. — Prata gasta igual.
     → -{price} gold; {recruit} joins the company.
   - *60%*: "I said steel, not silver." {recruit} jumps down and walks off into the crowd.
     / — Eu disse aço, não prata. — {recruit} pula do barril e some na multidão.
     → nothing.
5. **Walk on.** / **Seguir adiante.**
   - Behind the company, someone in the crowd jeers.
     / Atrás da companhia, alguém na multidão vaia.
     → nothing.

## At camp, again

### 19. `camp_alp`: The Alp / O Alp

- **Where / when**: camp, in the Heartlands (the Alp of Germanic folklore, a night-spirit that sits on sleepers).
  Cooldown 30. `{name}` a member at random; `{name2}` a Monk, Gravedigger or Elf, for choices 3 to 5.
- **Picture**: a mercenary asleep by a dying fire, face twisted in a nightmare, and squatting on the sleeper's chest a
  small grey grinning shape with long fingers, half lost in shadow; the others asleep around them.

**EN.** {name} is groaning in sleep, then choking. For a moment, by the embers, the sentry sees it: something small
and grey squatting on {name}'s chest, grinning, heavy as a millstone. Then it is only shadow, and {name} still
cannot wake.

**PT.** {name} geme dormindo, depois começa a sufocar. Por um instante, à luz das brasas, o sentinela vê: uma coisa
pequena e cinzenta agachada no peito de {name}, sorrindo, pesada como uma pedra de moinho. Depois é só sombra, e
{name} continua sem conseguir acordar.

**Choices**

1. **Shake {name} awake, and keep the fire high till dawn.** / **Sacudir {name} até acordar, e manter o fogo alto
   até o amanhecer.**
   - {name} comes up gasping and will not sleep again. Neither will anyone else.
     / {name} acorda ofegante e não dorme mais. Nem ninguém.
     → {name}: mood -4; everyone else: mood -1.
2. **Leave it. It's only a dream.** / **Deixar. É só um sonho.**
   - *60% (80% if Brave, 40% if Nervous)*: {name} wakes at dawn grey and shaking, and says nothing about it.
     / {name} acorda ao amanhecer, pálid{o|a} e tremendo, e não fala nada.
     → {name}: mood -12.
   - *40% (20%, 60%)*: {name} wakes at dawn, and is not quite the same after.
     / {name} acorda ao amanhecer, e nunca mais é bem a mesma pessoa.
     → {name}: mood -12, gains the trait Nervous.
3. **[Monk] {name2} prays over {name}.** / **[Monge] {name2} reza sobre {name}.**
   - Something hisses in the dark beyond the fire. {name} sighs and sleeps like a child.
     / Alguma coisa sibila no escuro além da fogueira. {name} suspira e dorme como criança.
     → {name}: mood +2; {name2}: mood +4; everyone: mood +2.
4. **[Barrow-warden] {name2} knows the old ways: a knife under the head, a broom across the threshold.** /
   **[Guardião dos túmulos] {name2} conhece os modos antigos: uma faca debaixo da cabeça, uma vassoura atravessada na
   entrada.**
   - *85%*: There is no threshold, so {name2} lays a spear across the way into the camp. It works.
     / Não há entrada, então {name2} deita uma lança atravessada no caminho do acampamento. Funciona.
     → everyone: mood +2.
   - *15%*: The Alp, it seems, has never heard of the old ways.
     / O Alp, pelo jeito, nunca ouviu falar dos modos antigos.
     → {name}: mood -8.
5. **[Elf] {name2} sings the old ward-song of the forest folk.** / **[Elfo] {name2} canta a velha canção de
   proteção do povo da floresta.**
   - The song is low and strange, and the weight lifts from {name}'s chest. Nobody asks {name2} what the words
     meant.
     / A canção é baixa e estranha, e o peso sai do peito de {name}. Ninguém pergunta a {name2} o que as palavras
     queriam dizer.
     → {name}: mood +2; {name2}: mood +3.

### 20. `camp_old_wound`: The old wound / A ferida antiga

- **Where / when**: camp, in snow or hills (the cold and the climbing); `{name}` a member of level 4 or more, or
  with the background Retired mercenary, Sellsword, Militiaman, Raider or Pit fighter. Cooldown 30. `{name2}` a
  Monk or a Dwarf, for choices 3 and 4.
- **Picture**: a scarred veteran sitting on a log in the cold dawn, rubbing an old wound on the knee, breath steaming,
  the company packing up around.

**EN.** The cold has got into {name}'s old wound, the one from before the company. {name} says nothing about it, but
walks like someone twice that age, and winces at every step.

**PT.** O frio entrou na ferida antiga de {name}, aquela de antes da companhia. {name} não fala nada, mas anda como
alguém com o dobro da idade, e faz careta a cada passo.

**Choices**

1. **Rest a day: the march can wait.** / **Descansar um dia: a marcha pode esperar.**
   - A day by the fire, a hot stone wrapped in a cloth. By evening {name} can walk again.
     / Um dia junto ao fogo, uma pedra quente enrolada num pano. À tarde {name} já consegue andar.
     → 1 day lost; {name}: mood +4.
2. **March on; it'll loosen up.** / **Seguir a marcha; vai soltar com o caminho.**
   - *55% (25% if Tough)*: It does not loosen up.
     / Não solta.
     → {name}: `wounded_leg`.
   - *45% (75%)*: By noon it has, more or less.
     / Ao meio-dia soltou, mais ou menos.
     → {name}: mood -3.
3. **[Monk] {name2} has a salve, and a prayer to go with it.** / **[Monge] {name2} tem um unguento, e uma oração
   para acompanhar.**
   - The salve stinks of goose fat and something worse. It works.
     / O unguento fede a banha de ganso e a coisa pior. Funciona.
     → {name}: mood +3.
4. **[Dwarf] {name2} brings out a stone jar of something that smells of tar.** / **[Anão] {name2} tira um pote de
   pedra com uma coisa que cheira a piche.**
   - It burns like fire. {name} howls, then admits it helps. {name2} looks very pleased.
     / Arde como fogo. {name} uiva, depois admite que ajuda. {name2} fica muito satisfeit{2:o|a}.
     → {name}: mood +2; {name2}: mood +3.

### 21. `camp_bad_meat`: Bad meat / Carne estragada

- **Where / when**: camp; four members or more. Cooldown 30. `{name}` a Frugal member, `{name2}` a Hunter or Poacher,
  `{name3}` a Dwarf, for choices 3 to 5.
- **Picture**: mercenaries around a cooking pot at a campfire at dusk, one holding up a slab of grey-green salt pork
  on a knife and wrinkling his nose, the others looking at it doubtfully.

**EN.** The salt pork from the last market has turned a colour that salt pork should not be. It is all the meat the
company has, and everyone is hungry.

**PT.** A carne salgada do último mercado ficou de uma cor que carne salgada não deveria ter. É toda a carne que a
companhia tem, e todo mundo está com fome.

**Choices**

1. **Boil it hard and eat it anyway.** / **Ferver bem e comer assim mesmo.**
   - *40%*: It tastes as bad as it looks, but nobody falls ill.
     / O gosto é tão ruim quanto a cara, mas ninguém passa mal.
     → everyone: mood -1.
   - *60%*: By midnight half the camp is in the bushes.
     / À meia-noite meio acampamento está no mato.
     → two to four members lose a third of their health; 0.5 days lost; everyone: mood -5.
2. **Throw it out, and go to sleep hungry.** / **Jogar fora, e dormir com fome.**
   - Nobody sleeps well on an empty belly, but everyone wakes up.
     / Ninguém dorme bem de barriga vazia, mas todo mundo acorda.
     → everyone: mood -4.
3. **[Frugal] {name} has kept something back.** / **[Modesto] {name} guardou alguma coisa.**
   - Out of {name}'s pack come a hard cheese, half a sausage and the last good bread, saved for a day like this.
     / Da trouxa de {name} saem um queijo duro, meia linguiça e o último pão bom, guardados para um dia assim.
     → everyone: mood +2; {name}: mood +3.
4. **[Hunter] {name2} goes out for fresh meat.** / **[Caçador] {name2} sai atrás de carne fresca.**
   - An hour after dark {name2} is back with a pair of hares, and the pork goes to the crows.
     / Uma hora depois de escurecer {name2} volta com um par de lebres, e a carne salgada vai para os corvos.
     → 0.2 days lost; everyone: mood +3.
5. **[Dwarf] {name3} says dwarves have eaten worse in the mines.** / **[Anão] {name3} diz que anões já comeram
   coisa pior nas minas.**
   - {name3} eats a whole slab, to prove it, while the others watch. The others go to sleep hungry, but laughing.
     / {name3} come uma posta inteira, para provar, enquanto os outros olham. Os outros dormem com fome, mas rindo.
     → everyone: mood +1; *20%*: {name3} loses a third of their health.

---

# Batch 3: chains and returns (for 15d)

Thirteen events: the returns of those who left in batch 2, and three short chains that start with one event and
end with another, days later. *Written 2026-12-10; in the game since 15d (2026-12-10). As built, a few
choices more so nobody is stuck without gold: event 23's kinsman can be sent home without the gift, event 26 has
"No. Walk on." / "Não. Seguir adiante.", event 34 "Not now: the ore will keep." / "Agora não: o minério não estraga."
The master of event 25 is called Old Master Brand (Velho Mestre Brand). In the Portuguese, {name} is repeated where
the English repeats it (the game checks the names match).*

What they need that batches 1 and 2 did not have, to build in 15d:

- **Returns instead of the plain one.** When a member's days away are up, the event of *why* they left comes
  (harvest, married, held, training) at the next camp, before anything else (weight 3, like the desertion); until
  it comes they stay away. A reason with no event keeps today's plain return, with its line in the journal.
- **The deserter who parted on good terms is kept** (as the ones away are, but with no day to come back), and
  their event can come 20 to 60 days later, entering a settlement. Those who deserted any other way are gone.
- **Flags tied to a place** (`widow_son` remembers {settlement}) and **follow-ups**: an event that needs a flag set
  some days before (*at least 3 days*, so a chain never ends the day it starts), maybe only back in that place.
  A flag can also be cleared, so a chain ends.
- **New effects**:
  - `skill_point`: {name} gains a skill point (spent on the sheet, as a level's);
  - `upgrade_weapon`: {name}'s weapon becomes the better one of its family (a sword a broadsword, a spear a war
    spear, an axe a war axe...); someone with the best already gets a whetstone's worth of gold instead;
  - `item`: an item put in the stash (by id, or "a weapon of {name}'s family");
  - `stay_gone`: a member who is away never comes back; their gear comes to the stash;
  - `rejoin`: the kept deserter joins again, with their gear, level and skills;
  - `lose_item`: the dearest item in the stash is gone (the spared raider's theft).
- **A kinsman**: `{recruit}` made from {name} (same race and background, a level or two below, the sex by chance),
  so the Portuguese `{r:irmão|irmã}` says brother or sister.
- `{days}`: how long someone was away.

## The returns (at the next camp once the days are up)

### 22. `return_harvest`: Back from the harvest / De volta da colheita

- **Where / when**: the return of someone who went home for the harvest (event 14, choice 1).
- **Picture**: a mercenary walking into a roadside camp at evening with a full sack over one shoulder and a wheel
  of cheese under the arm, the others getting up from the fire to meet them.

**EN.** {name} walks into camp at sundown, browner than before and a little heavier, with a sack over one shoulder.
"The grain is in," {name} says. "And my mother sends this, for the ones who let me go." In the sack: a wheel of
cheese, smoked sausage, two jars of honey and a stone bottle that sloshes.

**PT.** {name} chega ao acampamento ao pôr do sol, mais queimad{o|a} de sol e um pouco mais gordinh{o|a}, com um saco
no ombro. — O trigo está colhido — diz. — E a minha mãe mandou isto, para quem me deixou ir. No saco: um queijo
inteiro, linguiça defumada, dois potes de mel e uma garrafa de barro que faz barulho de líquido.

**Choices**

1. **Open the bottle tonight.** / **Abrir a garrafa hoje à noite.**
   - The cheese does not last the night, and nobody minds.
     / O queijo não sobrevive à noite, e ninguém liga.
     → everyone: mood +4; {name}: mood +4.
2. **Sell the honey and the cheese at the next market.** / **Vender o mel e o queijo no próximo mercado.**
   - The company eats the sausage and banks the rest. {name} says nothing, but it was meant for them.
     / A companhia come a linguiça e guarda o resto. {name} não diz nada, mas era para eles.
     → +35 gold; everyone: mood +1; {name}: mood -4.
3. **[Farmer] {name2} asks how the harvest went, and means it.** / **[Lavrador] {name2} pergunta como foi a colheita,
   e quer mesmo saber.**
   - The two of them talk rain and rust and seed until the fire is ash. The cheese goes round anyway.
     / Os dois falam de chuva, ferrugem e semente até o fogo virar cinza. O queijo passa de mão em mão do mesmo jeito.
     → everyone: mood +4; {name} and {name2}: mood +6.

### 23. `return_married`: Word from {settlement} / Notícias de {settlement}

- **Where / when**: the return of someone who stayed to marry (event 16). *Hidden when the event starts: 50% the
  marriage soured and {name} comes back; 50% {name} stays, and a kinsman comes instead.*
- **Picture**: a young traveller with a bundle and a letter standing at the edge of a camp at dawn, the mercenaries
  looking up from the fire; or a mercenary coming back alone, head down.

**EN.**
- *If {name} comes back*: {name} turns up at the fire with the same pack and a new scar on the knuckles. "Don't
  ask," {name} says. "Is there stew?"
- *If a kinsman comes*: A young {r:man|woman} with {name}'s chin and {name}'s way of standing walks into camp with a
  letter. {name} is staying in {settlement} for good: there is a child coming. "And I'm {recruit}," says the
  stranger. "{name} says you'd take me in {name}'s place. I've done this work before."

**PT.**
- *Se {name} volta*: {name} aparece na fogueira com a mesma trouxa e uma cicatriz nova nos nós dos dedos.
  — Não pergunta — diz. — Tem ensopado?
- *Se vem um parente*: {r:Um rapaz|Uma moça} com o queixo de {name} e o jeito de {name} ficar de pé chega ao
  acampamento com uma carta. {name} vai ficar em {settlement} de vez: tem um filho a caminho. — E eu sou {recruit}
  — diz {r:o|a} estranh{r:o|a}. — {name} disse que vocês me aceitariam no lugar del{e|a}. Já fiz esse serviço antes.

**Choices** *(if {name} comes back)*

1. **Ask no questions. Pass the stew.** / **Não perguntar nada. Passar o ensopado.**
   - {name} eats two bowls and sleeps like the dead.
     / {name} come duas tigelas e dorme como uma pedra.
     → {name} is back, mood 55.
2. **Let the company tease them for it.** / **Deixar a companhia zoar.**
   - *50%*: {name} gives as good as {name} gets, and is laughing by the end.
     / {name} devolve na mesma moeda, e no fim está rindo.
     → {name} is back, mood 65; everyone: mood +2.
   - *50%*: It is too soon. {name} walks off into the dark.
     / Ainda é cedo. {name} sai andando para o escuro.
     → {name} is back, mood 35.

**Choices** *(if a kinsman comes)*

1. **Take {recruit} on.** / **Aceitar {recruit}.**
   - {recruit} hands over the letter and a bundle: {name}'s old kit, sent back for the stash.
     / {recruit} entrega a carta e uma trouxa: o equipamento velho de {name}, mandado de volta para a bagagem.
     → {name} stays gone (their gear comes to the stash); {recruit} joins for free; everyone: mood +2.
2. **Send {recruit} home with our congratulations, and a gift.** / **Mandar {recruit} para casa com os nossos
   parabéns, e um presente.** *(20 gold)*
   - {recruit} goes, a little disappointed, with a purse and a message for {name}.
     / {recruit} vai, meio decepcionad{r:o|a}, com uma bolsa e um recado para {name}.
     → -20 gold; {name} stays gone (their gear comes to the stash); reputation +4 with {settlement};
     everyone: mood +2.

### 24. `return_held`: Out of the lockup / Fora da cadeia

- **Where / when**: the return of someone the watch held (event 17, choice 1).
- **Picture**: a gaunt mercenary with a shaved, lice-scabbed head walking out of a town gate at dawn, squinting at
  the light, the company waiting at the roadside.

**EN.** The watch lets {name} out at dawn, {days} days thinner, head shaved for lice. {name} looks at the company
waiting by the road for a long time before coming over. "You handed me to them," {name} says. "And then you waited."

**PT.** A guarda solta {name} ao amanhecer, {days} dias mais magr{o|a}, de cabeça raspada por causa dos piolhos.
{name} olha muito tempo para a companhia esperando na beira da estrada antes de chegar perto. — Vocês me
entregaram — diz. — E depois esperaram.

**Choices**

1. **Buy {name} a hot meal and a drink, and say sorry.** / **Pagar uma refeição quente e uma bebida para {name}, e
   pedir desculpas.** *(10 gold)*
   - *70%*: {name} eats like a wolf, and by the bottom of the cup it is almost forgiven.
     / {name} come como um lobo, e no fundo do copo está quase tudo perdoado.
     → -10 gold; {name} is back, mood 45.
   - *30%*: {name} eats, and drinks, and says nothing at all.
     / {name} come, bebe, e não diz nada.
     → -10 gold; {name} is back, mood 25.
2. **Ask what they learned inside.** / **Perguntar o que aprendeu lá dentro.**
   - *50%*: A cellmate talked in his sleep: where his band hides its loot.
     / Um companheiro de cela falava dormindo: onde o bando dele esconde o saque.
     → {name} is back, mood 20; the nearest unknown lair is revealed, with its hoard.
   - *50%*: "To keep my back to the wall," {name} says.
     / — A ficar de costas para a parede — diz {name}.
     → {name} is back, mood 20, and gains Cautious.
3. **Say nothing. Hand {name} a sword.** / **Não dizer nada. Entregar uma espada a {name}.**
   - {name} takes it, and takes a place in the line. Something in {name} has gone hard.
     / {name} pega a espada e toma o seu lugar na fila. Alguma coisa em {name} endureceu.
     → {name} is back, mood 20, and gains Steady (*50%*) or Hot-headed (*50%*).

### 25. `return_training`: The master's pupil / O aluno do mestre

- **Where / when**: the return of someone who went off with the sword-master (event 27). `{recruit}`: the master
  himself, made like a tavern recruit: a Retired mercenary of a level above the company's best, old, Steady.
- **Picture**: two figures walking up a road toward a camp at dusk: an old swordsman with a grey beard and a long
  blade across the shoulders, and a mercenary beside him, walking differently now.

**EN.** {name} comes back down the road with the old master at {name}'s side, and walks differently: lighter on
the feet, the hand never far from the hilt. The master leans on his sword and looks the company over. "{name}
learned what I could teach in a season," he says. "The rest is learned in the line. I would like to watch it.
I am old, but not so old I can't hold a corner of it."

**PT.** {name} volta pela estrada com o velho mestre ao lado, e anda de outro jeito: mais leve nos pés, a mão
nunca longe do punho da espada. O mestre se apoia na espada e olha a companhia de cima a baixo. — {name} aprendeu o
que eu podia ensinar numa estação — diz. — O resto se aprende na fileira. Eu gostaria de ver isso. Estou velho, mas
não tão velho que não segure uma ponta dela.

*Whatever the player chooses: {name} is back, mood 75, +1 skill point, and the master's skill (by his weapon:
Swords, Spears or Axes) if {name} lacks it.*

**Choices**

1. **Welcome the master to the company.** / **Receber o mestre na companhia.** *({price} gold: the tavern's price)*
   - The old man counts the coins twice, and puts them in {name}'s hand. "For the lessons you will give the
     others."
     / O velho conta as moedas duas vezes e põe na mão de {name}. — Pelas aulas que você vai dar aos outros.
     → -{price} gold; {recruit} joins; {name}: mood +5.
2. **[Castle guard] or [Border veteran] {name2} knows his name.** / **[Guarda de castelo] ou [Veterano da fronteira] {name2}
   conhece o nome dele.**
   - {name2} goes red and bows, and tells the company who he was. He laughs: "That was a long time ago. Fine: I
     will march for my keep."
     / {name2} fica vermelh{2:o|a}, faz uma reverência e conta à companhia quem ele foi. Ele ri: — Isso foi há muito
     tempo. Está bem: eu marcho pelo pão.
     → {recruit} joins for free; {name2}: mood +5; everyone: mood +2.
3. **Thank him, and part here.** / **Agradecer, e se despedir aqui.**
   - The master bows to {name}, as to an equal, and goes on alone.
     / O mestre se curva para {name}, como para um igual, e segue sozinho.
     → nothing more.

## Chains and those who come back

### 26. `town_deserter_back`: An old face / Um rosto conhecido

- **Where / when**: entering a village or a town, 20 to 60 days after someone deserted on good terms (event 15,
  choice 5: the flag `parted_good`). Once for each of them. If the company is full, the event does not come.
- **Picture**: a ragged mercenary sitting alone on the steps of a tavern, an empty cup between the boots, looking
  up as the company comes down the street.

**EN.** {name} is sitting on the tavern steps in {settlement}, thinner and shabbier than when {name} walked off into
the trees, with an empty cup. {name} stands up when the company comes down the street. "The roads didn't end," {name}
says. "You said I was fair to go. Was I fair enough to come back?"

**PT.** {name} está sentad{o|a} nos degraus da taverna de {settlement}, mais magr{o|a} e mais maltrapilh{o|a} do que
quando foi embora pelo mato, com um copo vazio na mão. Levanta quando a companhia desce a rua. — As estradas não
acabaram — diz. — Você disse que eu fui just{o|a} em ir embora. Fui just{o|a} o bastante para voltar?

**Choices**

1. **Take {name} back, at the old wage.** / **Aceitar {name} de volta, com o salário de antes.**
   - {name} picks up a pack as if it had been put down yesterday.
     / {name} pega a trouxa como se a tivesse largado ontem.
     → {name} rejoins, mood 60; everyone: mood +2.
2. **Take {name} back, at a lower wage.** / **Aceitar {name} de volta, ganhando menos.** *(-{raise} a day)*
   - "Fair," {name} says, after a moment. It sounds like it costs something.
     / — Justo — diz {name}, depois de um instante. Parece custar alguma coisa.
     → {name} rejoins, wage -{raise} a day, mood 40.
3. **No. Buy {name} a drink, and go.** / **Não. Pagar uma bebida para {name}, e ir embora.** *(5 gold)*
   - {name} raises the cup to the company's backs.
     / {name} ergue o copo para as costas da companhia.
     → -5 gold; the flag is cleared: {name} is gone for good.

### 27. `camp_sword_master`: The old master / O velho mestre

- **Where / when**: camp; `{name}` a member of level 3 or more who has a weapon skill (Swords, Spears or Axes),
  with mood 40 or more. Cooldown 60, once a campaign. Starts the chain of event 25.
- **Picture**: an old swordsman with a grey beard watching from the edge of the firelight as a mercenary drills
  alone with a blade in the dusk, the rest of the camp asleep.

**EN.** {name} drills alone at the edge of the camp, as {name} does every night. Tonight an old man is watching from
the dark, leaning on a long sword. When {name} stops, he steps into the light. "Your feet are wrong," he says, "and
your shoulder, and your breathing. Everything else is good. Give me a season, and I will give you back someone
who can't be killed by anyone in this camp."

**PT.** {name} treina sozinh{o|a} na beira do acampamento, como faz toda noite. Hoje um velho observa do escuro,
apoiado numa espada longa. Quando {name} para, ele entra na luz. — Seus pés estão errados — diz —, e o ombro, e a
respiração. O resto está bom. Me dê uma estação, e eu devolvo alguém que ninguém neste acampamento consegue matar.

**Choices**

1. **Let {name} go with him.** / **Deixar {name} ir com ele.**
   - {name} is gone with him at first light, walking the way he walks already.
     / {name} vai com ele ao primeiro raio de sol, já andando do jeito que ele anda.
     → {name} leaves the company for 25 to 35 days, training (kept; event 25 when they come back); {name}: mood +10.
2. **Pay him to teach here, for a few days.** / **Pagar para ele ensinar aqui, por alguns dias.** *(50 gold)*
   - *70%*: Three days of shouting, bruises, and {name} on the ground. On the fourth, {name} stays up.
     / Três dias de gritos, hematomas e {name} no chão. No quarto, {name} continua de pé.
     → -50 gold; 3 days lost; {name}: +60 XP, mood +6.
   - *30%*: On the second morning he is gone, with the gold. "A lesson too," says somebody.
     / Na segunda manhã ele sumiu, com o ouro. — Também é uma lição — diz alguém.
     → -50 gold; 1 day lost; everyone: mood -2.
3. **Send him away. We have no season to spare.** / **Mandá-lo embora. Não temos uma estação sobrando.**
   - The old man shrugs. {name} watches him go for a long time.
     / O velho dá de ombros. {name} fica olhando ele ir por um bom tempo.
     → {name}: mood -10.

### 28. `camp_spared_raider`: The man from the field / O homem do campo de batalha

- **Where / when**: camp, 8 to 30 days after the dying enemy of event 10 was spared and talked (choice 1, the first
  outcome) or slipped away with a weapon (the third): both now set the flag `spared_raider`. Once a campaign.
  *Hidden when the event starts: 60% he means it; 40% he is scouting the camp for his new band.* `{recruit}`: him, a
  Raider (or a Deserter) of level 1 or 2.
- **Picture**: a thin man with a bandaged belly standing at the edge of a camp's firelight with his empty hands
  raised, a sentry's spear point at his chest.

**EN.** The sentry brings in a thin man with his hands up and a dirty bandage round his belly. It takes a moment to
know him: the one who begged for mercy on the field. "I said I'd remember," he says. "I have nowhere to go back to.
Let me carry your packs. Let me fight. I'm good with a knife."
*(If he took the weapon: He lays it at your feet, wrapped in sacking: the weapon he stole.)*

**PT.** O sentinela traz um homem magro de mãos para o alto e uma atadura suja na barriga. Leva um instante para
reconhecer: o que implorou por misericórdia no campo. — Eu disse que ia lembrar — ele diz. — Não tenho para onde
voltar. Deixa eu carregar as trouxas de vocês. Deixa eu lutar. Sou bom de faca.
*(Se ele levou a arma: Ele põe aos seus pés, enrolada num pano de saco, a arma que roubou.)*

**Choices**

1. **Take him on.** / **Aceitá-lo.**
   - *If he means it*: He carries the heaviest pack for a week without a word of complaint, and nobody minds him
     after that.
     / *Se for sincero*: Ele carrega a trouxa mais pesada por uma semana sem uma palavra de queixa, e depois disso
     ninguém se incomoda com ele.
     → {recruit} joins for free; everyone: mood +1.
   - *If he is a scout*: Three nights later he is gone, and so is the best thing in the stash.
     / *Se for batedor*: Três noites depois ele sumiu, e a melhor coisa da bagagem também.
     → (three days later) the dearest item in the stash is lost; everyone: mood -4.
2. **[Thief] {name} has a word with him, alone.** / **[Ladrão] {name} tem uma conversa com ele, a sós.**
   - *If he means it*: "He's honest," says {name}. "Poor fool." → as choice 1.
     / *Se for sincero*: — Ele é honesto — diz {name}. — Coitado. → como a escolha 1.
   - *If he is a scout*: {name} comes back alone. "His friends are two hills east. He's gone to tell them we're
     too many." → the nearest bandit lair is revealed, with its garrison; {name}: mood +3.
     / *Se for batedor*: {name} volta sozinh{o|a}. — Os amigos dele estão a dois morros a leste. Ele foi dizer
     que somos muitos. → o covil de bandidos mais perto é revelado, com a guarnição.
3. **Feed him, and send him on.** / **Dar de comer, e mandá-lo seguir.**
   - He eats, and thanks you, and goes. Whatever he was, he is someone else's trouble now.
     / Ele come, agradece e vai. Seja o que for, agora é problema de outro.
     → everyone: mood +1.
4. **Hand him to the next town's watch.** / **Entregá-lo à guarda da próxima cidade.**
   - He does not beg this time.
     / Desta vez ele não implora.
     → reputation +3 with the nearest settlement; {name} (whoever spared him): mood -4.

### 29. `town_widow`: The widow's son / O filho da viúva

- **Where / when**: entering a village; cooldown 60. Starts a chain: the flag `widow_son` remembers {settlement}.
  Only one widow at a time.
- **Picture**: a widow in a dark shawl at a cottage door holding out a small carved wooden horse, a mercenary
  stooping to take it, a muddy village street behind.

**EN.** A woman in a widow's shawl stops the company at the well. Her son ran off with the bandits in the spring.
"Ansel. Sixteen. Red hair, and a scar here, through the eyebrow, from a fall when he was small." She holds out a
little carved horse. "He'll know this. Bring him home. I can pay — not much, but I can pay."

**PT.** Uma mulher de xale de viúva para a companhia no poço. O filho dela fugiu com os bandidos na primavera.
— Ansel. Dezesseis anos. Cabelo ruivo, e uma cicatriz aqui, cortando a sobrancelha, de um tombo quando era pequeno.
Ela estende um cavalinho de madeira entalhado. — Ele vai reconhecer isto. Traz ele para casa. Eu posso pagar — não
muito, mas posso pagar.

**Choices**

1. **Take the little horse, and promise.** / **Pegar o cavalinho, e prometer.**
   - She holds your hand in both of hers a long time.
     / Ela segura a sua mão entre as duas dela por um bom tempo.
     → the flag `widow_son` ({settlement}); everyone: mood +2. *(The next battle won against bandits brings
     event 30.)*
2. **Tell her the truth: boys who ride with bandits don't come home.** / **Dizer a verdade: menino que anda com
   bandido não volta para casa.**
   - She nods as if she knew it, and goes back inside.
     / Ela acena como se já soubesse, e volta para dentro.
     → everyone: mood -2.

### 30. `battle_widow_son`: Red hair / Cabelo ruivo

- **Where / when**: after a battle won against bandits, while the flag `widow_son` is set (at least 3 days old).
  *Hidden when the event starts: 50% he is alive among the beaten; 50% he is among the dead.*
- **Picture**: a battlefield at evening, a red-haired youth on his knees among beaten bandits, hands bound, staring
  at a small carved wooden horse held out to him.

**EN.**
- *Alive*: Among the bandits on their knees there is a boy with red hair and a scar through his eyebrow. When he
  sees the little horse, his face comes apart.
- *Dead*: Among the dead there is a boy with red hair and a scar through his eyebrow. He looks younger than
  sixteen.

**PT.**
- *Vivo*: Entre os bandidos de joelhos tem um rapaz ruivo com uma cicatriz cortando a sobrancelha. Quando ele vê o
  cavalinho, o rosto dele desmorona.
- *Morto*: Entre os mortos tem um rapaz ruivo com uma cicatriz cortando a sobrancelha. Parece ter menos de
  dezesseis anos.

**Choices** *(alive)*

1. **Take him home to his mother.** / **Levá-lo para a mãe.**
   - He walks with the company, roped, then not roped. He never says thank you, but he carries water for everyone.
     / Ele anda com a companhia, amarrado, depois sem corda. Nunca agradece, mas carrega água para todo mundo.
     → the chain goes on: event 31 when the company enters {settlement}.
2. **He chose his road. Let him join us instead.** / **Ele escolheu a estrada dele. Que entre para a companhia.**
   - "Better than a rope," he says, and signs.
     / — Melhor que a forca — diz ele, e assina.
     → Ansel joins for free (a Raider, level 1); the flag is cleared; everyone: mood -1.

**Choices** *(dead)*

1. **Bury him, and take her his ring.** / **Enterrá-lo, e levar o anel dele para ela.**
   - It is a short grave, and a long silence.
     / É uma cova curta, e um silêncio longo.
     → 0.3 days lost; everyone: mood -3; the chain goes on: event 31 (the sad page).
2. **Leave him with the rest.** / **Deixá-lo com os outros.**
   - Nobody looks at the little horse again. Someone leaves it on his chest.
     / Ninguém olha mais para o cavalinho. Alguém o deixa sobre o peito dele.
     → the flag is cleared; everyone: mood -5.

### 31. `town_widow_return`: The widow's door / A porta da viúva

- **Where / when**: entering {settlement} of the flag `widow_son`, after event 30's choice 1 (alive or dead). Clears
  the flag.
- **Picture**: a widow in a cottage doorway clutching a red-haired youth, her face buried in his shoulder, the
  company standing back in the muddy street.

**EN.**
- *Alive*: She sees him from the door and does not run, as if running might wake her. Then she runs.
- *Dead*: She sees the company's faces from the door, and the ring in your hand, and sits down on the step.

**PT.**
- *Vivo*: Ela vê o filho da porta e não corre, como se correr fosse acordá-la. Depois corre.
- *Morto*: Ela vê o rosto da companhia da porta, e o anel na sua mão, e se senta no degrau.

**Choices**

1. **Take what she can pay.** / **Aceitar o que ela pode pagar.**
   - *Alive*: Forty coins in a knotted cloth, and the whole village watching. / Quarenta moedas num pano com nó, e
     a aldeia inteira olhando.
     → +40 gold; reputation +6 with {settlement}; everyone: mood +3.
   - *Dead*: Twenty coins. Nobody wants to touch them. / Vinte moedas. Ninguém quer tocar nelas.
     → +20 gold; reputation +2 with {settlement}; everyone: mood -2.
2. **Take nothing.** / **Não aceitar nada.**
   - *Alive*: The village sends the company off with bread and a song, and the boy's eyes on its back. / A aldeia
     se despede da companhia com pão e cantoria, e com os olhos do rapaz nas costas dela.
     → reputation +12 with {settlement}; Glory +1; everyone: mood +6.
   - *Dead*: She holds the ring and does not look up. / Ela segura o anel e não levanta os olhos.
     → reputation +6 with {settlement}; everyone: mood +1.

### 32. `town_smith_ore`: Good iron / Ferro bom

- **Where / when**: entering a village or a town with a smithy (a market); cooldown 60. Starts a chain: the flag
  `smith_ore` remembers {settlement}. `{name}` the member with the best Attack who uses a sword, spear or axe that is
  not yet the best of its family.
- **Picture**: a broad smith at a glowing forge holding a mercenary's sword up to the light, squinting along the
  edge, sparks on the anvil.

**EN.** The smith in {settlement} takes {name}'s weapon without asking, sights along it, and grunts. "Bog iron.
I could make you something real out of it, if I had the ore for it. They dig the good stuff up in the hills, where
the goblins are. Bring me a sack of it, and I'll do the work for the price of the coal."

**PT.** O ferreiro de {settlement} pega a arma de {name} sem pedir, mira ao longo da lâmina e resmunga. — Ferro de
brejo. Eu faria uma coisa de verdade com isto, se tivesse o minério. O bom eles cavam lá nos morros, onde ficam os
goblins. Me traz um saco disso, e eu faço o serviço pelo preço do carvão.

**Choices**

1. **Shake on it.** / **Fechar negócio.**
   - "Hills or a goblin hole," he says. "Ore's ore. I'll know it."
     / — Morro ou buraco de goblin — diz ele. — Minério é minério. Eu vou reconhecer.
     → the flag `smith_ore` ({settlement}). *(A battle won in hills or mountains, or against goblins, brings event
     33.)*
2. **[Blacksmith] {name2} asks to use his forge, now.** / **[Ferreiro] {name2} pede para usar a forja dele,
   agora.** *(30 gold)*
   - The two of them argue over the anvil all afternoon, and agree on everything that matters.
     / Os dois discutem na bigorna a tarde inteira, e concordam em tudo que importa.
     → -30 gold; 1 day lost; {name}'s weapon becomes the better one of its family; {name2}: mood +5.
3. **Not today.** / **Hoje não.**
   - He shrugs and goes back to his horseshoes.
     / Ele dá de ombros e volta às ferraduras.
     → nothing.

### 33. `battle_ore`: A sack of ore / Um saco de minério

- **Where / when**: after a battle won in hills or mountains, or against goblins, while the flag `smith_ore` is set
  (at least 3 days old) and the company has no ore yet.
- **Picture**: a mercenary hauling a heavy sack of dark, rust-flecked rock out of a goblin tunnel's mouth on a
  rocky hillside, a pickaxe left on the ground.

**EN.** Behind the fight, half hidden, there is a tunnel mouth, and in it a heap of dark, heavy stones with a rusty
sheen. It is ore, and good ore, if the smith in {settlement} told the truth.

**PT.** Atrás do lugar da luta, meio escondida, há a boca de um túnel, e dentro um monte de pedras escuras e pesadas
com um brilho de ferrugem. É minério, e minério bom, se o ferreiro de {settlement} disse a verdade.

**Choices**

1. **Fill a sack and carry it.** / **Encher um saco e levar.**
   - It is heavy, and it is the strongest who carry it, and they let everyone know.
     / É pesado, quem carrega são os mais fortes, e eles fazem questão que todo mundo saiba.
     → the company has the ore (a flag); 0.3 days lost. *(Event 34 back in {settlement}.)*
2. **Leave it. We are not porters.** / **Deixar. Não somos carregadores.**
   - Someone kicks a stone back into the hole.
     / Alguém chuta uma pedra de volta para o buraco.
     → the chain ends: the flag is cleared.

### 34. `town_smith_reforge`: The reforging / O reforjamento

- **Where / when**: entering {settlement} of the flag `smith_ore`, with the ore. Clears the flag. `{name}` as in
  event 32 (whoever has the best weapon to improve now).
- **Picture**: the smith hammering a glowing blade on the anvil at night, a mercenary watching with arms crossed,
  the forge lighting both faces orange.

**EN.** The smith tips the sack out on his floor, picks up a stone, licks it, and laughs. All night the forge
roars. In the morning he puts the weapon in {name}'s hands, still warm.

**PT.** O ferreiro despeja o saco no chão, pega uma pedra, lambe e ri. A forja ruge a noite inteira. De manhã ele
põe a arma nas mãos de {name}, ainda morna.

**Choices**

1. **Pay for the coal.** / **Pagar o carvão.** *(20 gold)*
   - {name} swings it twice and can't stop grinning.
     / {name} dá dois golpes no ar e não consegue parar de sorrir.
     → -20 gold; {name}'s weapon becomes the better one of its family; {name}: mood +6.
2. **Pay him double: the leftover ore makes a second blade.** / **Pagar em dobro: o minério que sobrou dá uma
   segunda lâmina.** *(80 gold)*
   - He grumbles about a second night without sleep, and does it.
     / Ele reclama de mais uma noite sem dormir, e faz.
     → -80 gold; {name}'s weapon becomes the better one of its family; a weapon of the same family goes to the
     stash (the plain one); {name}: mood +6.

---

# Batch 4: folklore and the rest (for 15e)

Eighteen events, which bring the game to fifty-two: the regions' folklore (the Nøkk in the North, the Leshy in the
East, the Wild Hunt in the Heartlands, the Banshee in the West, the Dead Legion in the South), and the rest of the
design's list. *Written 2026-12-10; in the game since 15e (2026-12-10). As built: the Banshee's "first, mood -6"
is folded into each outcome (singing over it: -2 in all); when the steward's cart guards fight, his pay does not
come (the reputation does); `best_weapon` looks at the weapons worn and in the stash; the pilgrims' thanks are
reputation +8 and mood +3 on arriving.*

What they need that batches 1 to 3 did not have, to build in 15e:

- **New conditions**: a river or a ford near the company (the Nøkk); a member fell in the battle just won (the
  burial); someone fell or was badly hurt (the Banshee); a lair of the beaten faction not yet known (the captive).
  Regions, terrain, factions and settlement kinds are already there.
- **New names in the texts**: `{toll}` (10 gold for each member), `{rival}` (the worst rival of the settlement's
  house), `{fallen}` (the member who fell in the battle just won).
- **New effects**:
  - `item`: a given item to the stash (the peddler's real amulet: a `bone_amulet`; the tomb's `silver_ring`);
  - `lose_trait`: a member loses a trait (the Banshee: a Craven one may lose Craven);
  - `rep_rival`: reputation with `{rival}` (the steward's favour);
  - `escort`: the company is slowed (a third slower) until it enters a settlement, and the effects listed come
    there (the pilgrims): kept as a flag tied to that settlement, like batch 3's chains;
  - `best_weapon`: a weapon better than the best in the stash and on the company, or 60 gold if none is (the
    humming blade);
  - `skip_town`: the settlement's window does not open after the event (the plague gates, choice 3).
- **A return**: `return_hunt`, the Wild Hunt's rider, as batch 3's returns.

## On the road

### 35. `road_toll_bridge`: The toll / O pedágio

- **Where / when**: road, at a bridge (or within a cell of one). Cooldown 30.
- **Picture**: a narrow stone bridge over a brown river, a log laid across it, four ragged men with spears and a
  crossbow standing behind it, one with a hand held out; the company coming up the road.

**EN.** A log lies across the bridge, and behind it four men with spears and a crossbow. "Toll," says the one in
front, holding out a hand. "{toll} gold, by order of the lord." None of them wears the lord's colours, and the
crossbow is pointed at the ground, but not very far from it.

**PT.** Um tronco atravessa a ponte, e atrás dele há quatro homens com lanças e uma besta. — Pedágio — diz o da
frente, estendendo a mão. — {toll} de ouro, por ordem do senhor. Nenhum deles usa as cores do senhor, e a besta está
apontada para o chão, mas não muito longe dele.

**Choices**

1. **Pay.** / **Pagar.** *({toll} gold)*
   - They lift the log and bow, grinning. Somebody in the company spits in the river.
     / Eles tiram o tronco e fazem uma reverência, sorrindo. Alguém da companhia cospe no rio.
     → -{toll} gold; everyone: mood -2.
2. **Refuse, and walk on through.** / **Recusar, e passar assim mesmo.**
   - *40%*: The man in front looks at the company's steel, and the log rolls aside.
     / O da frente olha para o aço da companhia, e o tronco sai do caminho.
     → everyone: mood +2.
   - *60%*: The crossbow comes up.
     / A besta se ergue.
     → a fight: 3 `raider`, 1 `raider_archer`.
3. **[Watchman] {name2} asks which lord, exactly.** / **[Vigia] {name2} pergunta qual senhor, exatamente.**
   - {name2} asks the lord's name, and his steward's, and the name of the reeve of the next village. The answers get
     shorter. The log rolls aside, and the men are gone before the company is across.
     / {name2} pergunta o nome do senhor, e o do intendente, e o do capataz da próxima aldeia. As respostas vão
     ficando mais curtas. O tronco sai do caminho, e os homens somem antes de a companhia terminar de atravessar.
     → {name2}: mood +4; everyone: mood +2; reputation +3 with the nearest settlement.

### 36. `road_pilgrims`: The pilgrims / Os peregrinos

- **Where / when**: road, the nearest settlement at least 3 leagues away (it becomes `{settlement}`). Cooldown 40.
- **Picture**: a line of pilgrims in grey robes on a muddy road, staffs and shell badges, an old woman at the front
  carrying a wooden saint on a pole; the company's mercenaries looking on from the roadside.

**EN.** A line of pilgrims comes down the road behind an old woman carrying a wooden saint on a pole. They are going
to {settlement}, and there are bandits on the road, they have heard. They have no money. They can pray for you.

**PT.** Uma fila de peregrinos desce a estrada atrás de uma velha que carrega um santo de madeira numa vara. Estão
indo para {settlement}, e ouviram dizer que há bandidos na estrada. Não têm dinheiro. Podem rezar por vocês.

**Choices**

1. **Walk with them to {settlement}.** / **Acompanhá-los até {settlement}.**
   - They sing all the way, badly.
     / Eles cantam o caminho inteiro, mal.
     → slowed until {settlement}; there: reputation +8 with {settlement}, everyone: mood +3.
2. **Give them some coin for the road.** / **Dar algumas moedas para a viagem.** *(15 gold)*
   - The old woman blesses the coins, and then the company, in that order.
     / A velha abençoa as moedas, e depois a companhia, nessa ordem.
     → -15 gold; everyone: mood +2.
3. **Wish them luck.** / **Desejar boa sorte.**
   - They go on singing. The sound follows the company a long way.
     / Eles seguem cantando. O som acompanha a companhia por um bom tempo.
     → nothing.
4. **[Monk] {name2} walks a while with them, and prays.** / **[Monge] {name2} anda um pouco com eles, e reza.**
   - {name2} comes back at dusk, quiet and light, with the old woman's blessing for every one of the company.
     / {name2} volta ao anoitecer, calad{2:o|a} e leve, com a bênção da velha para cada um da companhia.
     → 0.3 days lost; everyone: mood +4; {name2}: mood +6.

### 37. `road_peddler_amulet`: The peddler's amulet / O amuleto do mascate

- **Where / when**: road. Cooldown 40. *Hidden when the event starts: 40% the amulet is real (a bone amulet); 60% it
  is a fake.*
- **Picture**: a peddler with a mule hung with pots and charms, holding up a bone amulet on a cord with a showman's
  flourish; a mercenary leaning in, sceptical.

**EN.** A peddler with a mule hung with pots, ribbons and charms stops the company and holds up an amulet on a
cord: a carved bone, old and yellow. "Taken from the grave of a saint," he says, "who never once lost his nerve.
Wear it, and neither will you. Sixty gold, and I am robbing myself."

**PT.** Um mascate com uma mula carregada de panelas, fitas e amuletos para a companhia e ergue um amuleto num
cordão: um osso entalhado, velho e amarelado. — Tirado do túmulo de um santo — diz ele — que nunca perdeu a
coragem. Use, e você também não vai perder. Sessenta de ouro, e estou me roubando.

**Choices**

1. **Buy it.** / **Comprar.** *(60 gold)*
   - *If real*: Whatever saint it came from, the bone is warm to the touch.
     / *Se for verdadeiro*: Seja de que santo for, o osso é morno ao toque.
     → -60 gold; a bone amulet to the stash.
   - *If fake*: By the next village the "bone" has a seam, and the seam says *wood*.
     / *Se for falso*: Na próxima aldeia o "osso" tem uma emenda, e a emenda diz *madeira*.
     → -60 gold; everyone: mood -2.
2. **Haggle him down.** / **Pechinchar.**
   - *50%*: He wails, he swears, he sells it for thirty.
     / Ele chora, jura, e vende por trinta.
     → -30 gold; a bone amulet to the stash if it is real (if fake: everyone: mood -2).
   - *50%*: He is offended, and goes, with the amulet.
     / Ele se ofende, e vai embora, com o amuleto.
     → nothing.
3. **[Thief] {name2} watches his hands.** / **[Ladrão] {name2} observa as mãos dele.**
   - *If real*: "It's real," {name2} says, surprised. "He doesn't know what he has." He sells it for thirty.
     / *Se for verdadeiro*: — É verdadeiro — diz {name2}, surpres{2:o|a}. — Ele não sabe o que tem. Ele vende por
     trinta.
     → -30 gold; a bone amulet to the stash.
   - *If fake*: {name2} lifts three more "saints' bones" out of the mule's packs, every one the same. The peddler
     leaves in a hurry.
     / *Se for falso*: {name2} tira mais três "ossos de santo" das cargas da mula, todos iguais. O mascate vai
     embora com pressa.
     → everyone: mood +3; {name2}: mood +3.
4. **Walk on.** / **Seguir adiante.**
   - "Your loss!" he calls after the company.
     / — Azar o seu! — grita ele para a companhia.
     → nothing.

### 38. `road_gallows_crow`: The gallows / A forca

- **Where / when**: road, near a settlement (within 2 leagues). Cooldown 40.
- **Picture**: a gallows at a crossroads under a grey sky, a body still hanging, a big black crow on the beam
  looking down at a mercenary; the company standing back.

**EN.** At the crossroads there is a gallows, and on it a man not long dead. A crow sits on the beam above him. As
{name} passes underneath, it turns its head and says, quite clearly, "{name}." Then it laughs, the way a man laughs.

**PT.** Na encruzilhada há uma forca, e nela um homem morto há pouco tempo. Um corvo está pousado na trave, em cima
dele. Quando {name} passa embaixo, ele vira a cabeça e diz, bem claro: — {name}. Depois ri, do jeito que um homem ri.

**Choices**

1. **Ask it what it knows.** / **Perguntar o que ele sabe.**
   - *50%*: "Warband," says the crow, and looks east, and won't say more.
     / — Bando — diz o corvo, e olha para o leste, e não diz mais nada.
     → the nearest warband is marked on the map.
   - *50%*: "Dead," says the crow, looking at {name}. "Dead, dead, dead."
     / — Morto — diz o corvo, olhando para {name}. — Morto, morto, morto.
     → {name}: mood -8; everyone: mood -2.
2. **Throw a stone at it.** / **Jogar uma pedra nele.**
   - It flies off, laughing, and the company walks on faster than before.
     / Ele voa embora, rindo, e a companhia segue mais depressa do que antes.
     → everyone: mood -1.
3. **[Barrow-warden] {name2} cuts the man down and buries him.** / **[Guardião dos túmulos] {name2} desce o homem da forca e o
   enterra.**
   - {name2} digs quickly and well. When it is done the crow drops to the fresh earth, says "Thank you," and tells
     {name2} where the hanged man's friends are camped.
     / {name2} cava depressa e bem. Quando termina, o corvo desce para a terra fresca, diz — Obrigado —, e conta a
     {name2} onde os amigos do enforcado estão acampados.
     → 0.2 days lost; the nearest lair is revealed, with its garrison; {name2}: mood +4.

### 39. `road_nokk`: The music at the ford / A música no vau

- **Where / when**: road, in the North, at a ford or by a river (within a cell). Cooldown 60. `{name}` a member at
  random (a Nervous or Dimwitted one if there is one).
- **Picture**: a misty northern river ford at dusk, a pale figure half in the water playing a fiddle on a rock, a
  mercenary wading toward it waist-deep, another running down the bank after them.

**EN.** At the ford there is music: a fiddle, somewhere in the mist on the water, the sweetest tune anyone has ever
heard. {name} stops, smiles, and walks into the river. The water is at {name}'s knees, then at {name}'s waist. In
the mist, something pale sits on a rock and plays.

**PT.** No vau tem música: uma rabeca, em algum lugar na névoa sobre a água, a melodia mais doce que alguém já ouviu.
{name} para, sorri e entra no rio. A água está nos joelhos de {name}, depois na cintura de {name}. Na névoa, uma
coisa pálida está sentada numa pedra, tocando.

**Choices**

1. **Run in after {name}.** / **Correr atrás de {name}.**
   - *70%*: The current is cold and strong, but the hands that grab {name} are stronger. The music stops all at once.
     / A correnteza é fria e forte, mas as mãos que agarram {name} são mais fortes. A música para de repente.
     → {name}: a third of their health lost; everyone: mood +2.
   - *30%*: {name} fights them, half drowned, all the way to the bank.
     / {name} briga com eles, meio afogad{o|a}, até a margem.
     → {name}: `concussion`; everyone: mood -2.
2. **Shout. Throw something. Make noise.** / **Gritar. Jogar alguma coisa. Fazer barulho.**
   - *50%*: The tune breaks. {name} stands in the river, blinking, and wades back alone.
     / A melodia se quebra. {name} fica parad{o|a} no rio, piscando, e volta sozinh{o|a}.
     → {name}: mood -4.
   - *50%*: The music only gets louder, and the others have to go in after {name} after all.
     / A música só fica mais alta, e os outros precisam entrar atrás de {name} de qualquer jeito.
     → {name}: `concussion`; everyone: mood -2.
3. **[Steady] {name2} holds on to {name}.** / **[Firme] {name2} segura {name}.**
   - {name2} wades in, takes {name} by the belt, and does not let go, whatever the music says. Afterwards {name}
     cannot remember the tune, and does not want to.
     / {name2} entra na água, pega {name} pelo cinto e não solta, diga a música o que disser. Depois {name} não
     consegue lembrar a melodia, e nem quer.
     → {name}: gains Brave; {name2}: mood +5.

### 40. `road_leshy`: The Leshy / O Leshy

- **Where / when**: road, in the East, in a forest. Cooldown 60.
- **Picture**: a dark eastern forest path that loops back on itself, the same split birch passed twice, a tall shape
  of bark and moss watching between the trunks, the company lost and arguing.

**EN.** The path is the same path. The split birch is the same split birch, the third time now. Someone swears they
saw a man taller than the trees, made of bark, watching from between the trunks, and laughing without a sound.

**PT.** O caminho é o mesmo caminho. A bétula rachada é a mesma bétula rachada, pela terceira vez. Alguém jura que
viu um homem mais alto que as árvores, feito de casca, olhando do meio dos troncos e rindo sem fazer barulho.

**Choices**

1. **Leave him an offering: bread and salt at the birch.** / **Deixar uma oferenda: pão e sal na bétula.**
   - *70%*: The next time round, the path goes somewhere else.
     / Na volta seguinte, o caminho leva a outro lugar.
     → 0.5 days lost.
   - *30%*: He takes the bread, and keeps the company anyway.
     / Ele pega o pão, e prende a companhia do mesmo jeito.
     → 1.5 days lost; everyone: mood -3.
2. **Turn your clothes inside out, as the old wives say.** / **Vestir a roupa do avesso, como dizem as velhas.**
   - *50%*: It works, and everybody laughs at everybody else.
     / Funciona, e todo mundo ri de todo mundo.
     → 0.5 days lost; everyone: mood +3.
   - *50%*: It doesn't, and everybody is cold, and inside out.
     / Não funciona, e todo mundo está com frio, e do avesso.
     → 2 days lost; everyone: mood -4.
3. **Cut straight through the trees.** / **Cortar caminho pelo meio das árvores.**
   - The forest closes in. It takes two days to find a road, any road.
     / A floresta se fecha. Leva dois dias para achar uma estrada, qualquer estrada.
     → 2 days lost; everyone: mood -5.
4. **[Forest-born] {name2} listens to the trees.** / **[Nascid{2:o|a} na floresta] {name2} escuta as árvores.**
   - {name2} speaks to the forest in a language nobody else knows. The laughing stops. The path is a path again.
     / {name2} fala com a floresta numa língua que ninguém mais conhece. A risada para. O caminho volta a ser caminho.
     → {name2}: mood +5; everyone: mood +2.

### 41. `road_deserter_begs`: The runaway / O fugitivo

- **Where / when**: road, within 6 leagues of a castle or a city of a house (it becomes `{house}`). Cooldown 40.
  `{recruit}`: a Deserter, level 1 or 2.
- **Picture**: a young soldier in a torn tabard with the badge ripped off, kneeling in the mud of a roadside,
  hands clasped, horsemen small on a far hill behind.

**EN.** A young soldier in a torn tabard steps out of the hedge with empty hands. The badge on his chest has been
ripped off, but everybody can see where it was: {house}'s. "They'll hang me," {recruit} says. "Take me on. I'll
fight for you for nothing but bread. Please. They're not far behind."

**PT.** Um jovem soldado de túnica rasgada sai da cerca viva de mãos vazias. O brasão do peito foi arrancado, mas
todo mundo vê onde ele estava: o de {house}. — Vão me enforcar — diz {recruit}. — Me aceitem. Eu luto por vocês só
pelo pão. Por favor. Eles não estão longe.

**Choices**

1. **Take him on.** / **Aceitá-lo.**
   - *70%*: The horsemen ride past an hour later and see a mercenary company, nothing more.
     / Os cavaleiros passam uma hora depois e veem uma companhia de mercenários, nada mais.
     → {recruit} joins for free.
   - *30%*: The horsemen ride past an hour later, and know his face.
     / Os cavaleiros passam uma hora depois, e reconhecem o rosto dele.
     → {recruit} joins for free; reputation -8 with {house}.
2. **Hand him over to {house}'s riders.** / **Entregá-lo aos cavaleiros de {house}.**
   - He does not fight. He just looks at you.
     / Ele não reage. Só olha para você.
     → reputation +5 with {house}; everyone: mood -4; Deserters in the company: mood -8 more.
3. **Give him bread and point him at the hills.** / **Dar pão e apontar os morros.**
   - He runs. Nobody asks what happened to him.
     / Ele corre. Ninguém pergunta o que aconteceu com ele.
     → everyone: mood +1.
4. **[Turncloak] {name2} knows what this is.** / **[Vira-casaca] {name2} sabe o que é isso.**
   - {name2} pulls the boy's tabard off, gives him a spare cloak, and teaches him to stand like a mercenary in the
     time it takes the riders to come up the road.
     / {name2} tira a túnica do rapaz, dá a ele uma capa sobrando, e o ensina a ficar de pé como mercenário no tempo
     que os cavaleiros levam para subir a estrada.
     → {recruit} joins for free; {name2}: mood +6.

## At camp

### 42. `camp_wild_hunt`: The Wild Hunt / A Caçada Selvagem

- **Where / when**: camp, in the Heartlands. Once a campaign, weight 0.3: a legend, rarely seen. `{name}` a member
  at random (a Brave or Reckless one if there is one).
- **Picture**: a night sky torn by a storm, ghostly riders with hounds and horns streaming across the clouds over a
  small campfire; mercenaries flat on the ground, one standing up with a hand raised toward them.

**EN.** The wind drops, and then the dogs come: baying in the sky, above the clouds, and horns, and hooves on
nothing. The Wild Hunt is riding over the camp. The horses scream. Everyone throws themselves flat, except {name},
who stands up in the firelight and looks up, and up there something looks back.

**PT.** O vento para, e então vêm os cães: latindo no céu, acima das nuvens, e trompas, e cascos batendo no nada. A
Caçada Selvagem está passando por cima do acampamento. Os cavalos gritam. Todo mundo se joga no chão, menos {name},
que fica de pé à luz do fogo e olha para cima, e lá em cima alguma coisa olha de volta.

**Choices**

1. **Pull {name} down and put out the fire.** / **Puxar {name} para o chão e apagar o fogo.**
   - The Hunt passes. In the morning there are hoofprints burnt into the grass all round the camp.
     / A Caçada passa. De manhã há marcas de cascos queimadas na grama em volta de todo o acampamento.
     → everyone: mood -4; {name}: mood -6.
2. **Let {name} answer it.** / **Deixar {name} responder.**
   - {name} raises a hand, and a riderless black horse comes down out of the sky. {name} gets on, and is gone.
     / {name} levanta a mão, e um cavalo negro sem cavaleiro desce do céu. {name} monta, e some.
     → {name} rides off with the Hunt for 10 to 30 days (kept; event 43 when they come back); everyone: mood -6.
3. **Everyone: watch, and keep still.** / **Todo mundo: olhar, e ficar quieto.**
   - Nobody who saw it will ever be the same, and nobody will ever say so.
     / Ninguém que viu vai ser o mesmo, e ninguém nunca vai dizer isso.
     → everyone: +30 XP, mood -3; one member at random gains Nervous.
4. **[Monk] {name2} prays aloud, louder than the horns.** / **[Monge] {name2} reza em voz alta, mais alto que as
   trompas.**
   - The Hunt passes high above, and does not stoop.
     / A Caçada passa bem alto, e não desce.
     → everyone: mood +2; {name2}: mood +6.

### 43. `return_hunt`: The rider comes back / O cavaleiro volta

- **Where / when**: the return of someone who rode off with the Wild Hunt (event 42, choice 2).
- **Picture**: dawn mist at a camp, a mercenary walking out of it alone, white-haired and older-looking, a strange
  antler-hilted knife at the belt; the others staring.

**EN.** {name} walks into camp out of the morning mist, on foot. {name}'s hair has gone white, and {name} carries a
knife with a hilt of antler that nobody has seen before. {name} says it has been one night. It has been {days} days.

**PT.** {name} entra no acampamento saindo da névoa da manhã, a pé. O cabelo de {name} ficou branco, e {name} traz
uma faca com cabo de chifre que ninguém tinha visto antes. {name} diz que foi uma noite. Foram {days} dias.

*Whatever the player chooses: {name} is back, mood 50, with +150 XP, and gains Brave or Reckless (50/50).*

**Choices**

1. **Ask where they went.** / **Perguntar aonde foi.**
   - {name} tells it, all night. Nobody believes half of it. Nobody sleeps, either.
     / {name} conta, a noite toda. Ninguém acredita na metade. Ninguém dorme, também.
     → everyone: mood +2.
2. **Don't ask.** / **Não perguntar.**
   - {name} looks grateful, and sits close to the fire for a long time.
     / {name} parece agradecid{o|a}, e fica sentad{o|a} perto do fogo por muito tempo.
     → {name}: mood +10.

## Entering a settlement

### 44. `town_steward`: The steward's favour / O favor do intendente

- **Where / when**: entering a town or a city of a house that has a rival. Cooldown 40. `{house}`: the town's
  house; `{rival}` its worst rival.
- **Picture**: a thin steward in a dark velvet coat in a dim corner of a tavern, sliding a purse across the table to
  a mercenary, a sealed letter under his other hand.

**EN.** {house}'s steward finds the company in the tavern and sits down without being asked. "There is a cart of
{rival}'s going north tomorrow," he says quietly. "It will be lost on the road. Who loses it, nobody needs to know.
Eighty gold. And {house} remembers its friends."

**PT.** O intendente de {house} encontra a companhia na taverna e se senta sem ser convidado. — Uma carroça de
{rival} vai para o norte amanhã — diz ele, baixinho. — Ela vai se perder na estrada. Quem a perdeu, ninguém precisa
saber. Oitenta de ouro. E {house} se lembra dos amigos.

**Choices**

1. **Take the job.** / **Aceitar o serviço.**
   - *75%*: The cart is lost. The steward pays, and smiles thinly.
     / A carroça se perde. O intendente paga, com um sorriso fino.
     → +80 gold; 1 day lost; reputation +6 with {house}, -6 with {rival}.
   - *25%*: The cart's guards are better than promised.
     / Os guardas da carroça são melhores do que o prometido.
     → a fight: 2 `caravan_guard`, 2 `militia`; reputation +6 with {house}, -6 with {rival} (the steward pays
     only if it is won: +80 gold then).
2. **Refuse, politely.** / **Recusar, com educação.**
   - He shrugs, and finds another table.
     / Ele dá de ombros, e procura outra mesa.
     → nothing.
3. **Sell his letter to {rival}'s men.** / **Vender a carta dele para os homens de {rival}.**
   - {rival}'s men are very interested, and pay well.
     / Os homens de {rival} ficam muito interessados, e pagam bem.
     → +50 gold; reputation +6 with {rival}, -10 with {house}.

### 45. `town_plague_gates`: Shut gates / Portões fechados

- **Where / when**: entering a town or a city. Cooldown 60.
- **Picture**: a town gate shut tight, a chalk cross on the planks, a guard on the wall with a cloth over his face
  waving the company away, a cart of bodies under sacking by the ditch.

**EN.** The gates of {settlement} are shut, and somebody has chalked a cross on them. A guard on the wall, a rag over
his face, shouts down: there is sickness in the town, nobody goes in, nobody comes out. Behind him, smoke from the
pyres.

**PT.** Os portões de {settlement} estão fechados, e alguém riscou uma cruz neles com giz. Um guarda na muralha, com
um pano no rosto, grita lá de cima: tem doença na cidade, ninguém entra, ninguém sai. Atrás dele, fumaça das
fogueiras.

**Choices**

1. **Wait outside until it passes.** / **Esperar do lado de fora até passar.**
   - Three days later the chalk is washed off and the gates open.
     / Três dias depois o giz foi lavado e os portões abrem.
     → 3 days lost.
2. **Bribe the guard.** / **Subornar o guarda.** *(30 gold)*
   - *70%*: A side door opens. Inside, the streets are empty.
     / Uma porta lateral se abre. Lá dentro, as ruas estão vazias.
     → -30 gold.
   - *30%*: The door opens, and the sickness comes out with the company.
     / A porta se abre, e a doença sai junto com a companhia.
     → -30 gold; one to three members lose a third of their health.
3. **Go on to the next settlement.** / **Seguir para o próximo povoado.**
   - The company turns its back on the smoke.
     / A companhia dá as costas para a fumaça.
     → the settlement's window does not open.
4. **[Thief] {name2} knows a way over the wall.** / **[Ladrão] {name2} conhece um jeito de pular o muro.**
   - {name2} finds the drain, the loose stones and the sleeping sentry, in that order.
     / {name2} encontra o cano, as pedras soltas e a sentinela dormindo, nessa ordem.
     → reputation -3 with {settlement} (somebody saw); {name2}: mood +3.

### 46. `town_saints_day`: The saint's day / Dia de santo

- **Where / when**: entering a village or a town. Cooldown 50.
- **Picture**: a village feast day, garlands across the street, tables of food outside, a wooden saint carried
  shoulder-high; mercenaries at a long table, one with a cup raised, a small boy's hand slipping into a belt pouch.

**EN.** {settlement} is keeping its saint's day: garlands across the street, tables out in the sun, a wooden saint
carried round on a dozen shoulders. Someone puts a cup in {name}'s hand before the company has even stopped.

**PT.** {settlement} está festejando o dia do seu santo: guirlandas atravessando a rua, mesas no sol, um santo de
madeira carregado em uma dúzia de ombros. Alguém põe um copo na mão de {name} antes de a companhia sequer parar.

**Choices**

1. **Join the feast.** / **Entrar na festa.**
   - *70%*: The company eats, drinks and dances, and is loved by everyone until the morning.
     / A companhia come, bebe e dança, e é amada por todos até de manhã.
     → 1 day lost; everyone: mood +6; reputation +3 with {settlement}.
   - *30%*: The company eats, drinks and dances, and in the morning a purse is missing.
     / A companhia come, bebe e dança, e de manhã uma bolsa sumiu.
     → 1 day lost; everyone: mood +5; -25 gold.
2. **Give something for the saint.** / **Dar alguma coisa para o santo.** *(20 gold)*
   - The priest blesses the company's weapons, one by one, and is very slow about it.
     / O padre abençoa as armas da companhia, uma por uma, e demora bastante.
     → -20 gold; reputation +5 with {settlement}; everyone: mood +2.
3. **No time. Business first.** / **Sem tempo. Negócios primeiro.**
   - The company walks through the feast to the market. Nobody offers a second cup.
     / A companhia atravessa a festa até o mercado. Ninguém oferece um segundo copo.
     → everyone: mood -3.

## After a battle

### 47. `battle_humming_blade`: The humming blade / A lâmina que zumbe

- **Where / when**: after a battle won against people (not beasts). Cooldown 60. *Hidden: 50% a good blade; 50% a
  cursed one.* `{name}` the one who finds it, at random.
- **Picture**: a battlefield at dusk, a mercenary kneeling over a sword stuck in the earth among the dead, the blade
  faintly glowing and trembling, the others keeping their distance.

**EN.** Among the dead, {name} finds a sword standing upright in the earth. Nobody saw who carried it. When {name}
reaches for it, it hums, very low, like a bee in a jar.

**PT.** Entre os mortos, {name} encontra uma espada fincada de pé na terra. Ninguém viu quem a carregava. Quando
{name} estende a mão, ela zumbe, bem baixo, como uma abelha num pote.

**Choices**

1. **Take it.** / **Pegar.**
   - *If good*: The hum stops in {name}'s hand. It is the best steel anyone in the company has held.
     / *Se for boa*: O zumbido para na mão de {name}. É o melhor aço que alguém da companhia já segurou.
     → a weapon better than the company's best (or 60 gold) to the stash.
   - *If cursed*: The hum gets into {name}'s teeth, and into {name}'s sleep.
     / *Se for amaldiçoada*: O zumbido entra nos dentes de {name}, e no sono de {name}.
     → a weapon better than the company's best to the stash; {name} gains Nervous; {name}: mood -10.
2. **Leave it where it stands.** / **Deixar onde está.**
   - The humming follows the company for a mile, and then stops.
     / O zumbido segue a companhia por uma milha, e depois para.
     → nothing.
3. **[Barrow-warden] {name2} says to leave it, and buries it.** / **[Guardião dos túmulos] {name2} diz para deixar, e enterra a
   espada.**
   - {name2} buries it deep, point down, and says the words. The hum stops under the earth.
     / {name2} enterra a espada bem fundo, de ponta para baixo, e diz as palavras. O zumbido para debaixo da terra.
     → everyone: mood +2; {name2}: mood +4.

### 48. `battle_captive_guide`: The captive / O prisioneiro

- **Where / when**: after a battle won against bandits, orcs or goblins, when a lair of that faction is not yet
  known. Cooldown 30. *Hidden: 60% he tells the truth; 40% it is a trap.*
- **Picture**: a captured raider with his hands tied, kneeling, pointing with his chin toward far hills; a
  mercenary holding the rope, the company resting among the dead.

**EN.** One of the beaten is still alive and not badly hurt, and he talks fast. "I know where they keep the loot," he
says. "The camp. I'll take you. All I want is my life, and to be a long way from here after."

**PT.** Um dos derrotados ainda está vivo e não muito ferido, e fala depressa. — Eu sei onde eles guardam o saque —
diz ele. — O acampamento. Eu levo vocês. Só quero a minha vida, e estar bem longe daqui depois.

**Choices**

1. **Let him lead.** / **Deixar que ele guie.**
   - *If true*: He leads the company to a hill above their camp, and then he runs, as promised.
     / *Se for verdade*: Ele leva a companhia até um morro acima do acampamento deles, e depois corre, como
     prometido.
     → the faction's nearest lair is revealed, with its garrison and hoard.
   - *If a trap*: He leads the company into a gully, and the gully is full of his friends.
     / *Se for armadilha*: Ele leva a companhia para uma ravina, e a ravina está cheia de amigos dele.
     → a fight: four or five of the faction's warriors and archers; the enemy moves first.
2. **Make him draw it in the dirt instead.** / **Mandar ele desenhar no chão em vez disso.**
   - *If true*: The drawing is good.
     / *Se for verdade*: O desenho é bom.
     → the lair is revealed.
   - *If a trap*: The drawing is a lie, but a careful one.
     / *Se for armadilha*: O desenho é mentira, mas bem feita.
     → 1 day lost.
3. **Let him go.** / **Deixá-lo ir.**
   - He runs before anyone can change their mind.
     / Ele corre antes que alguém mude de ideia.
     → everyone: mood +1.

### 49. `battle_burial`: A proper burial / Um enterro digno

- **Where / when**: after a battle won in which a member fell. Cooldown 10. `{fallen}` the fallen member; `{name}` a
  survivor at random.
- **Picture**: a mercenary digging a grave alone on a hillside at sunset, a sword stuck in the earth as a marker,
  the rest of the company waiting by the road below.

**EN.** {name} will not leave {fallen} for the crows. "We dig," {name} says, already digging. "A proper grave, and the
words said. Then we go."

**PT.** {name} não vai deixar {fallen} para os corvos. — A gente cava — diz {name}, já cavando. — Uma cova de
verdade, e as palavras ditas. Depois a gente vai.

**Choices**

1. **Everyone digs.** / **Todo mundo cava.**
   - It takes the rest of the day. Nobody says much, but nobody leaves early.
     / Leva o resto do dia. Ninguém fala muito, mas ninguém sai antes.
     → 0.5 days lost; everyone: mood +4; {name}: mood +6.
2. **A quick grave, and on.** / **Uma cova rápida, e seguir.**
   - It is shallow, and the words are short.
     / É rasa, e as palavras são curtas.
     → 0.2 days lost; {name}: mood -3.
3. **No time. Leave the dead.** / **Sem tempo. Deixar os mortos.**
   - {name} looks back the whole way down the road.
     / {name} olha para trás o caminho todo.
     → {name}: mood -15; everyone: mood -5.
4. **[Monk] {name2} says the old rites.** / **[Monge] {name2} diz os ritos antigos.**
   - {name2} says the old words over {fallen}, and for once the whole company listens.
     / {name2} diz as palavras antigas sobre {fallen}, e pela primeira vez a companhia inteira escuta.
     → 0.5 days lost; everyone: mood +6; {name2}: mood +4.

### 50. `battle_wounded_beast`: The wounded beast / A fera ferida

- **Where / when**: after a battle won against wolves. Cooldown 40.
- **Picture**: a battlefield in a forest clearing, a great grey wolf lying wounded, teeth bared, a mercenary
  crouching a few steps away holding out a strip of meat.

**EN.** One of the wolves is still alive, a big grey female with a spear-cut in her flank. She cannot get up. She
watches {name} come closer, and shows every tooth she has.

**PT.** Um dos lobos ainda está vivo, uma loba grande e cinzenta com um corte de lança no flanco. Ela não consegue
levantar. Observa {name} chegar mais perto, e mostra todos os dentes que tem.

**Choices**

1. **Kill her cleanly.** / **Matá-la de forma limpa.**
   - It is quick. Her pelt is a good one.
     / É rápido. A pele dela é boa.
     → +20 gold.
2. **Leave her.** / **Deixá-la.**
   - She watches the company go.
     / Ela observa a companhia ir embora.
     → nothing.
3. **[Hunter] {name2} binds her wound.** / **[Caçador] {name2} enfaixa o ferimento dela.**
   - *60%*: She lets {name2} do it, growling the whole time. For three days a grey shape follows the company at a
     distance. Then it is gone, and the wolves of that wood leave the company alone.
     / Ela deixa {name2} fazer, rosnando o tempo todo. Por três dias um vulto cinzento segue a companhia de longe.
     Depois some, e os lobos daquela mata deixam a companhia em paz.
     → {name2}: mood +6; everyone: mood +2.
   - *40%*: She bites.
     / Ela morde.
     → {name2}: `wounded_arm`.

### 51. `battle_banshee`: The wail / O lamento

- **Where / when**: after a battle won in the West in which someone fell or was badly wounded. Cooldown 40.
- **Picture**: a misty western moor at night after a battle, a pale woman with long grey hair in a torn shroud
  keening on a rock above the field; mercenaries covering their ears.

**EN.** As the company counts its wounded, a woman's wail rises over the field, from nowhere and everywhere, long
and high and terrible. It goes on and on. Some of the company cover their ears. It doesn't help.

**PT.** Enquanto a companhia conta os feridos, um lamento de mulher sobe sobre o campo, de lugar nenhum e de todo
lugar, longo, agudo e terrível. Não acaba nunca. Alguns da companhia tapam os ouvidos. Não adianta.

*Whatever the player chooses, first: everyone: mood -6.*

**Choices**

1. **Leave this place, now.** / **Sair deste lugar, agora.**
   - The company marches through the night. The wail follows for hours.
     / A companhia marcha a noite inteira. O lamento acompanha por horas.
     → 0.5 days lost.
2. **Sing over it.** / **Cantar por cima.**
   - *50%*: Someone starts a marching song, and everyone joins, loud and off-key. The wail gives up first.
     / Alguém começa uma canção de marcha, e todos acompanham, alto e desafinado. O lamento desiste primeiro.
     → everyone: mood +4.
   - *50%*: Nobody can find the tune.
     / Ninguém acha a melodia.
     → nothing more.
3. **[Brave] {name2} walks toward the sound.** / **[Corajos{2:o|a}] {name2} anda na direção do som.**
   - {name2} walks out into the mist alone, and the wail stops. When {name2} comes back, {name2} will not say what was
     there. Someone in the company who was afraid is ashamed of it, and finds their nerve.
     / {name2} anda sozinh{2:o|a} para dentro da névoa, e o lamento para. Quando {name2} volta, {name2} não diz o
     que havia lá. Alguém da companhia que estava com medo fica com vergonha, e encontra a coragem.
     → everyone: mood +6; {name2}: mood +6; one Craven member (if any) loses Craven.

### 52. `battle_legion_tomb`: The legionary's tomb / O túmulo do legionário

- **Where / when**: after a battle won in the South, in hills. Cooldown 60. *Hidden: 60% treasure; 40% the Dead
  Legion.*
- **Picture**: a cracked stone tomb door in a dry hillside, opened by the fighting, old imperial letters carved over
  it, a mercenary holding a torch to the dark inside, rusted legionary shields stacked within.

**EN.** The fighting has cracked open a door in the hillside: stone, carved with the letters of the old empire, and
behind it stairs going down into the dark. The air that comes up smells of dust and bronze.

**PT.** A luta rachou uma porta na encosta: de pedra, entalhada com as letras do antigo império, e atrás dela uma
escada descendo para o escuro. O ar que sobe cheira a poeira e bronze.

**Choices**

1. **Go down with torches.** / **Descer com tochas.**
   - *If treasure*: A legionary officer on a stone bed, and around him his pay, never spent.
     / *Se for tesouro*: Um oficial legionário numa cama de pedra, e em volta dele o seu soldo, nunca gasto.
     → +120 gold; a silver ring to the stash.
   - *If the Legion*: The officer sits up. So do the forty men around him.
     / *Se for a Legião*: O oficial se senta. Os quarenta homens em volta dele também.
     → a fight: 5 `skeleton`, on hill ground; the enemy moves first.
2. **Seal it again.** / **Fechar de novo.**
   - The company rolls stones against the door. Somewhere below, something knocks, once.
     / A companhia rola pedras contra a porta. Em algum lugar lá embaixo, alguma coisa bate, uma vez.
     → everyone: mood -1.
3. **[Barrow-warden] {name2} goes down alone, and quietly.** / **[Guardião dos túmulos] {name2} desce sozinh{2:o|a}, e em
   silêncio.**
   - {name2} knows how to take from the dead without waking them.
     / {name2} sabe tirar dos mortos sem acordá-los.
     → +120 gold; a silver ring to the stash (whatever was down there); {name2}: mood +4.

---

# Batch 5: supplies (step 30f-2)

Five events about the company's food and medicine (written straight into `scripts/data/events.gd`, 2026-12-18; the
texts and both languages are there and in `locale/pt_BR.po`, the pictures' prompts in
`art_source/gemini/event_pictures_prompts.md`). New words: `supply` (a kind, units: to the supplies), `lose_supply`
(a kind or type, the share lost, the fullest first) and the condition `supply` ({kind or type: units carried}).

### 53. `road_farmers_cart`: The farmer's cart / A carroça do lavrador
- On a road with a village within 6 leagues (its settlement). Cooldown 25. A lame ox, a cart of sacks.
- Buy a sack of grain and bread and cheese (20 gold) / [Farmer, Miller] talk crops (10 gold, mood +4) / take the cart
  (60 grain, 10 bread, reputation -10, everyone -2) / walk on.

### 54. `road_smuggler`: The smuggler's mule / A mula do contrabandista
- On the road, 3 leagues from any settlement. Cooldown 40. *Hidden: 60% real, 40% chalk.*
- Buy a chest (25 gold: a surgeon's chest, or only 10 bandages) / [Herbalist, Monk] open a jar first (real: a
  surgeon's chest and herbs for 25; chalk: 10 bandages for nothing) / take the chests (reputation -4) / send him on.

### 55. `camp_wet_sack`: The wet sack / O saco molhado
- At camp with 20 food or more. Cooldown 30.
- Throw out what it touched (a quarter of the food, everyone -1) / dry and boil (a tenth lost, 0.3 days; half the
  time 1 to 3 sick) / [Thrifty, Miller] sort it grain by grain (a twentieth lost, 0.3 days, mood +3).

### 56. `camp_rats`: Rats in the grain / Ratos nos grãos
- At camp with 10 grain or more. Cooldown 30.
- Sift (half the grain, 0.3 days) / burn it (all the grain) / eat it as it is (everyone -2; half the time 1 to 3 sick,
  0.5 days) / [Rat-catcher] (15% lost, mood +5, everyone +1).

### 57. `town_hungry_village`: Empty bellies / Barrigas vazias
- Entering a village with 30 food or more. Cooldown 40.
- Give a quarter of the food (reputation +12, Glory +3, everyone +2) / sell a fifth (25 gold, reputation +4) /
  [Farmer, Shepherd, Monk] acorn bread (a tenth, reputation +8, mood +5) / refuse (reputation -4, everyone -2).

Older events that now pay or cost supplies: the stag of `road_fresh_tracks` (15 fresh meat), the scavengers' bread
(`battle_villagers_strip`, the Shepherd: 10 bread), the widow's village (`town_widow_return`, alive: 10 bread),
`camp_bad_meat` (needs 5 salt pork; throwing it out or the hunter's hares lose it, the hares give 6 fresh meat),
`camp_stranger_at_fire` (the last of the bread goes with her).

---

# Batch 6: trade (step 32f-2)

Seven, written with their code (the full texts are in `scripts/data/events.gd` and `locale/pt_BR.po`; the owner reviews them there or
in play). Their pictures' prompts: `art_source/gemini/event_pictures_trade_prompts.md`.

### 58. `town_late_load`: Before the gates close / Antes que os portões fechem
- Entering a town or a city. Cooldown 40. *Hidden: 65% honest, 35% hunted.*
- Buy the three jars (80 gold: 3 wine; hunted: reputation -5) / [Thief, Drover] ask who is after him (honest: 3 wine for 50; hunted: 40
  gold, reputation +6) / have the watch look (honest: reputation +1; hunted: 30 gold, reputation +6) / wish him luck.

### 59. `town_hidden_grain`: Under the chapel floor / Sob o chão da capela
- Entering a noble house's village. Cooldown 45, likelier in autumn and winter.
- Put the board back (bread, reputation +10, everyone +2) / a sack for silence (30 grain, reputation -6, everyone -2) / tell the steward
  (60 gold, the house +8, reputation -16, everyone -4) / [Thief, Farmer, Rat-catcher] a better place (reputation +14, Glory +1).

### 60. `town_two_guilds`: One contract, two weavers / Um contrato, dois tecelões
- Entering a town or a city. Cooldown 45.
- The tall one's door (25 gold, dyed cloth; 40% a swollen eye) / the wide one's (55 gold; 40% a concussion) / both purses (55%: 85 gold,
  everyone +3; 45%: reputation -9) / [Mummer, Fair champion, Drinker] get them drunk (dyed cloth, fine linen, reputation +8).

### 61. `town_amber_seller`: The dragonfly / A libélula
- In a settlement with a tavern. Cooldown 40. *Hidden: half amber, half resin.*
- Buy it (60 gold: an amber, or nothing) / [Herbalist, Monk, Salt-boiler] try it on a straw first / five gold for the story (everyone +3,
  reputation +2) / the next table.

### 62. `road_empty_cart`: Nobody on the box / Ninguém na boleia
- On a road. Cooldown 40.
- Lead it home (40 gold, reputation +10, 0.3 days) / follow the blood (half the time the merchant alive: 30 gold, salt, reputation +8;
  half the time a fight with three bandits) / [Hunter, Trapper, Drover] read the road (a warband revealed, 30 gold, reputation +8) / take the load
  (salt, tin, reputation -12, everyone -2).

### 63. `camp_grave_goods`: What the dead keep / O que os mortos guardam
- At camp with grave goods in the packs. Cooldown 25.
- Bury them (all of them gone, everyone +5) / tie them tighter (everyone -3; 45% {name} -10 and hurt) / [Barrow-warden, Monk,
  Superstitious, Pious] salt and iron (everyone +1) / sit up and see (60% it is {name}, asleep: everyone +3; 40% one more old coin, everyone -5).

### 64. `town_stolen_silver`: Names scratched in silver / Nomes riscados na prata
- Entering a settlement with stolen silver in the packs. Cooldown 35.
- Give it back (reputation +10, Glory +2, everyone +3) / [Watchman, Castle guard, Border veteran, Grudge-keeper] ask who took it (given back,
  a warband revealed, reputation +10) / sell it to him (14 gold, reputation -4, everyone -2) / he is mistaken (reputation -6, everyone -3).

---

# Batch 7: beasts on the leash (step 43e)

Four, about a tamed beast somebody leads ({beast}; {name} leads it), written with their code as batch 6. Their pictures' prompts: `art_source/gemini/event_pictures_beasts_prompts.md`.

### 65. `town_child_beast`: Somebody who is not afraid / Alguém que não tem medo
- Entering a settlement. Cooldown 40.
- Let her (75%: reputation +8, everyone +3, the beast 40 XP; 25%: reputation -6, 5 gold, {name} -4) / carry her back (reputation +3) / [Shepherd, Farmer, Houndsman, Bear-leader] show her how (reputation +10, mood +4, everyone +2, 40 XP) / it has eaten already (reputation -4, everyone +2).

### 66. `town_lord_beast`: Everybody has bears / Urso todo mundo tem
- Entering a noble house's settlement. Cooldown 50.
- Sell it (a third more than its worth, the house +6, {name} -15, everyone -3) / not for sale ({name} +6, the house -3) / let the guests look (60%: 45 gold, Glory +2, everyone +2; 40%: 20 gold, the house -5, everyone +4, 30 XP) / [Mummer, Drover, Grasping, Drinker] a story instead (30 gold, the house +3, mood +5).

### 67. `road_sheep_gone`: Eleven sheep / Onze ovelhas
- On a road near a village. Cooldown 40. *Hidden: 65% wolves, 35% guilty.*
- Pay (60 gold, reputation +12 or +9) / hold its jaws against the bite (wolves: reputation +6, a wolf den marked, everyone +2; guilty: 40 gold, reputation -8, {name} -5) / [Hunter, Trapper, Shepherd, Houndsman] go up to the fold (wolves: a warband marked, reputation +10; guilty: reputation +4, two moods down) / walk on
  (reputation -12, everyone -1).

### 68. `camp_beast_gift`: What it brought / O que ele trouxe
- At camp. Cooldown 35. *Hidden: 45% a deer, 30% a purse, 25% a boot.*
- See what it is (12 fresh meat; or 35 gold; or a warband marked and 10 gold) / praise it (mood +6, 60 XP) / [Hunter, Trapper, Houndsman] follow its tracks (16 fresh meat, 20 XP) / a better knot (everyone +2).

`battle_wounded_beast` has one more choice: [the four who tame] bring the cage up, when it is empty (75%: a wolf in the cage; 25%: a wounded arm).

# Batch 8: the swamps (step 41h)

Six, only within two tiles of a swamp, written with their code as batches 6 and 7. Pictures' prompts: `art_source/gemini/event_pictures_swamp_prompts.md`, the hag's in the scenes' file.

### 69. `road_wisps`: Lights over the water / Luzes sobre a água
- Marching, not in winter. Cooldown 45.
- Follow them (40%: a lair marked, 0.3 days; 60%: a day lost, everyone -4, {name} -3) / an arrow through the nearest, the best shot (50%: robbers with lanterns, 35 gold; 50%: it goes through, {name} -4, everyone -2) / [Bargeman, Fisherman, Stone-keeper, Superstitious] say goodbye to them (15 XP, mood +4, everyone +1) / eyes on your feet (0.2 days).

### 70. `road_bog_man`: The man in the peat / O homem na turfa
- Marching, a village within 8 leagues. Cooldown 70.
- Take the ring (an arm-ring, reputation -6, everyone -2; or 40%: reputation -3 and the dead stand up) / [Barrow warden, Monk, Stone-keeper, Pious] the words (reputation +7, 20 XP) / lay him back (reputation +4, everyone +2) / sell him (45%: 60 gold; 55%: he rots; reputation -12, everyone -3 or -5).

### 71. `road_boginka`: The cradle in the reeds / O berço nos juncos
- Marching, a village within 8 leagues, not in winter. Cooldown 70. *Hidden: half a child, half the Boginka.*
- Fetch it, the strongest (child: reputation +10, everyone +4; hag: hurt, cracked ribs, everyone -3) / call to it (child: reputation +8, half a day; hag: it answers in your voice, everyone -3) / [Fisherman, Bargeman, Herbalist, Blacksmith, Superstitious] an iron nail (child: reputation +10; hag: gone, 25 XP) / march on (child: everyone -7, reputation -4; hag: everyone -3).

### 72. `camp_sinking`: The ground that moves / O chão que se mexe
- At camp. Cooldown 35.
- {name} first (a quarter of the food, {name} +6) / the provisions first ({name} -12, others -2; or 35% a wounded leg too) / [Bargeman, Tunnel digger, Fisherman, Woodcutter] a floor of reeds (20 XP, everyone +1) / out of here (a tenth of the food, everyone -4).

### 73. `camp_bolotnik`: The master of the mire / O senhor do lodo
- At camp, with 4 food, not in winter. Cooldown 70.
- Supper (75%: 15% of the food for old coins, everyone +2; 25%: 35% of it) / [Drinker, Mummer, Bargeman] drink him for it (60%: amber; 40%: barefoot and blue) / move camp (everyone -2, 0.3 days) / whose parlour it is now (a fight: the drowned).

### 74. `battle_mire_keeps`: What the mire keeps / O que o lodo guarda
- After beating bandits, orcs or goblins by a swamp. Cooldown 40.
- Crawl out over the shields (60%: 70 gold; 40%: 30 gold, hurt, -6) / a hook from the bank (50%: 45 gold; 50%: a handle) / [Bargeman, Fisherman, Light-footed, Flight, Hollow-boned] eleven steps (70 gold, 15 XP) / leave it (everyone +2).

# Batches still to write

- None. New ideas go here.

# Batch 9: the Chudo-Yudo (step 46d)

Nine events, `kalinov_*` in `scripts/data/events.gd`, their Portuguese in `locale/pt_BR.po`; when each comes is `Kalinov.holds`. The design is `docs/chudo_yudo.md`.

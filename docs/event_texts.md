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

1. **[Hunter or Poacher] {name} follows the tracks.** / **[Caçador ou Caçador furtivo] {name} segue os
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
2. **[Retired mercenary] {name2} gets them up for drills instead.** / **[Mercenário aposentado] {name2} os põe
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
3. **[Beggar] {name} knows this game.** / **[Mendigo] {name} conhece esse jogo.**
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

1. **[Pit fighter] {name2} stands up.** / **[Lutador de arena] {name2} se levanta.**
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
2. **[Pit fighter] {name2} steps into the ring.** / **[Lutador de arena] {name2} entra na roda.**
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
4. **[Gravedigger] {name2} knows the old ways: a knife under the head, a broom across the threshold.** /
   **[Coveiro] {name2} conhece os modos antigos: uma faca debaixo da cabeça, uma vassoura atravessada na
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

# Batches still to write

- **Batch 3 (15d, chains and returns)**: the spared thief, the stranger who takes a member away, the returns
  (batch 2's: the farmer back from the harvest with a gift, the married one rejoining or sending a kinsman, the
  one held by the watch, the deserter who parted on good terms), the widow's son, the smith's ore.
- **Batch 4 (folklore and the rest)**: the Nøkk, the Leshy, the Wild Hunt, the Banshee, the legionary's tomb,
  the gallows crow, the toll bridge, pilgrims, the peddler's amulet, the deserter, the plague gates, the
  steward's favour, the saint's day, the humming blade, the captive guide, the burial, the wounded beast.

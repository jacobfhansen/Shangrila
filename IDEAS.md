# Shangrila – ideas and next steps

A working list of what to do next. Each item says what it is, why, and any open questions.
Items marked **Open question** need a decision before work starts.

## Design principles

- **Combat is not the focus.** Some obstacles on the way forward are fights, but many others
  are passed through dialogue choices, party composition, the other abilities and other factors.
- **To finish the game, the player must at some point excel at every aspect and mechanic.** No
  single ability, companion or approach carries the whole game. Each of the ten abilities needs
  obstacles where it is the way through, and a party built only for fighting must get stuck
  somewhere.

## Next steps

### Simpler mechanics: abilities 1-10 and silver only
**Built** (except the parts no scene uses yet: climbing, traps and the Nisk nose).
Still to tune: monster numbers once the party grows. It replaces the 1997 rules: six
attributes rolled 3-18, 22 percentage skills, and coins in copper, silver and gold.

**Ten abilities, from 0 to 10.** 0 means untrained: poor, but you may still try. Some things need
at least 1, such as casting spells, picking locks or disarming traps. A score of 1-2 is green,
5 is a seasoned professional and 10 is legendary. The character screen shows them as pips (●●○○○○○○○○).

| Ability | Covers (old skills and attributes) |
|---|---|
| Combat | Melee hits and parrying (Axes, Blunt, Daggers, Hands & Feet, Pole Arms, Swords; Strength, Dexterity) |
| Missile Weapons | Bows and thrown weapons (Bows, Thrown) |
| Toughness | Health, carrying limit, resisting poison and fear (Constitution, Strength) |
| Stealth | Hiding and sneaking, the Hide action, slipping past monsters (Hide) |
| Thievery | Locks, traps and pockets (Pick Locks, Disarm Traps, Steal) |
| Perception | Spotting things, Examine, noticing (e.g. Tikkat palming coins), acting first in a fight |
| Survival | Foraging, tracking, climbing; less food used on the road (Foraging, Tracking, Climb) |
| Lore | Herbs, first aid, reading, judging an item's worth (Herb Lore, First Aid, Read & Write, Evaluate) |
| Magic | Spells and the mana pool (Magic Arts, Intelligence, Will) |
| Talk | Haggling and persuading; dialogue options that need a smooth tongue (Haggle, Charisma) |

**Checks:** roll d10 + ability against a difficulty: easy 6, normal 9, hard 12. A starter at 2 makes
a normal check half the time, and a 5 almost always does. In combat: d10 + Combat (or Missile
Weapons) + the weapon's bonus against 5 + the target's defence and armour.

**Derived values:**
- Health: a race base (Human 10, Thuug 13, Aeldroe 7, Nisk 9) + 3 × Toughness.
- Mana: 2 + 3 × Magic, for spell casters only (with only 3 × Magic, Ommuk could cast Mend once).
- Carrying limit: grows with Toughness.

**Classes stay**, as a title and a starting point. The class decides which abilities start above 0
and which ones are *favoured* (cheaper to raise). For spell casters it also decides the spell list.

| Class | Favoured abilities |
|---|---|
| Cleric | Magic, Lore, Combat, Toughness |
| Enchanter | Magic, Talk, Lore |
| Mage | Magic, Lore, Perception |
| Monk | Combat, Toughness, Stealth |
| Paladin | Combat, Toughness, Magic, Talk |
| Ranger | Missile Weapons, Survival, Perception, Combat |
| Thief | Stealth, Thievery, Perception, Talk |
| Warrior | Combat, Toughness, Missile Weapons |

New spells open up as Magic rises: the first at 1, the second at 3, the third at 5, and so on.
(Built: see "Spells" below.)

**Races give +1 in one ability and a quirk:**
- Human: +1 in one of the class's favoured abilities. Quick learners: raises cost 10% less.
- Thuug: +1 Toughness. The shell gives +1 armour, but Thuugs are slow and act later in a round.
- Aeldroe: +1 Magic. Half-transparent: +2 Stealth in the dark, but frail (the low health base).
- Nisk: +1 Stealth. Natural climbers (+2 on climbing checks) with a keen nose (+1 Perception for traps).

**The starting company** (race bonus included; nobody starts above 2):

| | Combat | Missile | Tough. | Stealth | Thievery | Percep. | Survival | Lore | Magic | Talk |
|---|---|---|---|---|---|---|---|---|---|---|
| Joss (Human Warrior) | 2 | | 1 | | | | | | | 1 |
| Maera (Human Ranger) | 1 | 2 | | | | 1 | 1 | | | |
| Ommuk (Thuug Cleric) | 1 | | 2 | | | | | 1 | 1 | |
| Ithrae (Aeldroe Mage) | | | | | | 1 | | 1 | 2 | |
| Tikkat (Nisk Thief) | | | | 2 | 1 | 1 | | | | |

**Growth by spending experience.** Fights and story events give experience. At the inn, raising
an ability to N costs N × 100 experience, or N × 150 if the ability is not favoured. This also
settles the old "Experience and levels" item.

**Silver only.** All prices, pay and purses are in whole silver at a believable scale. The copper
and gold coins and the coin picture go. Suggested prices:
- Weapons: Staff 1, Clasp Knife 2, Wood Axe 3, Mace 8, Bardiche 12, Longsword 15, Longbow 25,
  Arrows 1 silver for 5.
- Armour: shirts, pants and sandals 1, shoes and boots 2-3, robes 3, Wooden Shield 4,
  Iron Helmet 6, Leather Armor 12.
- Food and tools: Cheese 1, herbs 2, Rope 2, Quiver 2, kits 5, Spell Book 10, Holy Symbol 5.
- The Lehan job: 100 silver with the head as proof (60 if it was kept, 70 for a lie or a warm
  welcome, 60 for saying nothing). Tikkat palms 15, and Ithrae's sketch costs 5.
- Starting purses: about 10-20 silver each. Monster loot is scaled to match.

**Old saves:** money is converted (old copper ÷ 10, rounded up). Abilities are reset to the
class and race starting values.

**Experience from fights is scaled by how tough the enemy is, so grinding doesn't pay.**
Most experience comes from the story; fights are a small trickle.
- Each character has a *power*: their best fighting ability (Combat, Missile Weapons or Magic)
  plus Toughness. Joss starts at 3 (Combat 2 + Toughness 1) and Ithrae at 2 (Magic 2).
- Each monster has a *level*: rats and bats 1, kobolds 2, brigands and goblins 3, spiders 4,
  skeletons 5, orcs 6, renegades 7. A fight's level is its strongest monster's level, +1 if the
  monsters outnumber the party two to one.
- Each character is paid separately. A fight at their own power gives 1% of the cost of their next
  raise in their best fighting ability. Every level above their power doubles it (2%, 4%, 8%...),
  and every level below halves it. Three or more levels below gives nothing.
- So a strong fighter learns nothing from rats, while a green mage in the same fight still does.
  About 100 even fights make one raise.
- A fight you flee from gives nothing.
- **Story experience** comes in big lumps: the Lehan meeting about a third of a raise, and
  finishing the mines job about half.
- A character who hid for the whole fight gets nothing. One who fell gets half.
- **Agreed, not built: all raises count.** Keeping Combat and Toughness low would make every
  fight pay extra, to be spent on Thievery and the like. So for experience, Power also grows by
  +1 for every 2 raises bought in other abilities since the character was made (starting values
  don't count, so a thief isn't punished for starting with Stealth 2). The more someone has grown,
  in anything, the less easy fights pay. The sheet's Power line shows this full value.
- **Open question:** should Talk also gate some dialogue replies (like the trait tags do now)?
  And should the Perception check in Lehan (who notices Tikkat) use the new Perception directly?

### Spells (agreed; built)
The idea came from a badly wounded companion in the drowned house: a priest of high enough level
should be able to try to heal that in the field, instead of the long walk back to the inn.
- **Spell lists:** five per casting class, at Magic 1, 3, 5, 7 and 9 (Mage: fire and force;
  Enchanter: the mind; Cleric: healing and the dead), and three for the Paladin, a half-caster, at
  Magic 2, 5 and 8. Mana stays 2 + 3 × Magic, for anyone who knows a spell.
- **In fights and outside:** fight spells are chosen from the Spells action (a list when there is
  more than one, then the target). Spells for outside a fight (healing, Knit the Wound, Glamour)
  are cast from the character's spell book, opened from the character sheet.
- **Curing the badly wounded:** *Knit the Wound*, a Cleric spell at Magic 5: outside fights only,
  10 mana, and a Magic check that can fail (the mana is spent either way). The inn stays the sure
  way.
- **Learning:** most spells open as Magic rises. A few are *found* while exploring (a carving, a
  teacher, old books): some for certain classes, and some only for one race, whatever the class
  (a Thuug warrior who learns the Thuug charm gets a small mana pool). A found spell is not known
  at once: the character must study it at an inn for some nights (2 + its level). Each night the
  party rests at an inn counts (Jacob: resting six nights should teach it), or the character is
  left there to study, like resting a wound, and a wound heals meanwhile too.
- **Found so far:** Old Ward (the Drowned Shrine's carving; Cleric, Paladin, Mage), Tide Song (the
  Tidefolk elder's truth; Enchanter, Mage), Stone Shell (Ubba in Oggal; Thuug only), Fade (the
  Aeldroe annals in Aubermont's library; Aeldroe only). Still to place: one for the Nisk, and more
  further on in the story.
- The spell book shows every spell the character could learn: the known ones in gold, the rest
  greyed but readable, with what they wait for (a Magic level, or study at an inn).

### Own monster names
The mines have Giant Rats, Cave Bats, Kobolds, Goblins, Giant Spiders, Skeletons, Orcs and
Renegades (`scripts/combat.gd`). These names come from folklore, so nobody owns them, but home-made
monsters would match the home-made races.
- The **Giant Rat** could be confused with the Nisk (rat-folk). Rename it, or make it an animal the
  Nisk keep or hunt.
- **Open question:** rename all of them, or only the ones closest to familiar fantasy (Kobold,
  Goblin, Orc)?

### Experience and levels
Winning fights gives experience, but it does nothing yet (the 1997 original had no levels).
Settled by "Simpler mechanics": experience is spent to raise abilities, and there are no levels.

### Shop: Talk and Haggle (built)
**Built:** Haggle rolls the best Talk once a day (10% or 20% better prices, buying and selling),
Talk gives news and hints that follow the story, and Sell buys weapons, armour, arrows and ore.

In the weapon smith, Talk and Haggle only print flavour text. Haggle could use the Haggle skill to
lower prices, and Talk could give rumours and hints about the mines.

### Examine in the mines
**Built** with the new mines: Examine (Space) uses what is ahead, and otherwise searches the walls
around with Perception (it finds the stash on level 1). Traps are spotted with Perception when
stepped on.

### Unfinished map
Six passages in the mines lead to squares the original never defined, so they show as rubble.
Settled by "The mines: levels, grinding and story": all levels are drawn fresh.

### Make the first choice matter
The reply chosen at the shrine is stored (`story.prologue_reply`), but nothing uses it yet. Ideas:
- Ithrae's copied inscription turns out to hold part of the spirit's name, or a clue to the
  first remnant.
- Tikkat's ancient coins, stamped with a crowned head, are recognised later by a collector or
  by the sect.
- The watcher in the woods (Maera's tracks) is the sect leader, checking on the job.
- Ommuk's saved stone head can be handed to the client as proof, or kept (see "Arrival in
  Lehan: the employer and the split").
- The same goes for the reply on the road to Lehan, and for which powers the spirit used in the
  first fight.

### Art
The 47 portraits and the item icons were lost from the original's resource forks, so most are drawn
in code. Better home-made art could replace them, including portraits for the four races.

## Ideas

### World map and travel
**Started:** the map screen, travel along routes, and the Endurance cost per day are in the game
(the Old Shrine, Lehan and the Mines, each a day apart). The first discovery by rumour is in
too: the Mines appear on the map after the first visit to Lehan. Still to do: discovering new places, running out of
food (weakened, then losing hit points), and the open questions below.

Bring a world map into play. The party travels between locations (cities, castles, dungeons such
as the mines of Lehan), and travel costs food, so moving around is never free.

**Map**
- A home-made world map generated by code (coasts, mountains, forests, rivers) in a parchment
  style, like the generated textures. It replaces `The_Map.png`, which is a scan of a real
  US map and must go.
- Only discovered locations, and the routes between them, are shown.

**Travel**
- Travel happens along known routes between locations. Pick a destination, and the trip takes a
  number of days.
- Each day of travel uses up Endurance (the apple bar) for every character. Endurance is already
  the food meter: food fills it, and Sleep spends it on healing.

**Running out of food**
- When a character's Endurance reaches 0, they are first *weakened* (lower stats and skills
  until they eat).
- If the starvation goes on, they start losing hit points.

**Discovering locations**
- **By travelling:** only visible places such as cities and castles can be found by travelling
  near them. Other places are plot-only and need one of the ways below.
- **Rumours:** Talk at the inn or a shop can mark a place on the map (ties in with the shop
  Talk item under Next steps).
- **Found maps and clues:** loot in dungeons can reveal places.
- **Mine exits:** passages in dungeons can lead out to new places (for example the rubble
  passages in the mines of Lehan).

**Open questions**
- How much Endurance does a day of travel cost, and how many days are typical trips?
- Can things happen on the road (monsters, travellers, weather), or is travel uneventful?
- Can food be bought (inn, market) or foraged on the way (the Foraging skill)?
- How long does it take to go from weakened to losing hit points, and how much do the
  stats drop?

### Characters with a will of their own
The player decides who is in the party, where it goes and what each character is ordered to do
in combat. But the characters are people: they like or dislike each other, and they do not
always follow orders.

**What shapes relations between characters**
- **Race attitudes:** fixed starting feelings between the races (for example, Thuugs distrust
  Nisk).
- **Personality traits:** each character has one or two traits (brave, greedy, pious,
  hot-tempered, loyal, …) that get on well or clash with other characters' traits. Traits are
  **hidden**. The player learns them only from the characters' comments during play ("Brand
  grumbles that the Nisk took the best share again").
- **Shared deeds:** feelings change with what happens. Saving someone in combat warms them, and
  unfair loot sharing or leaving a fallen friend behind sours them.
- **Values:** characters react to the party's choices. A paladin dislikes stealing or fleeing,
  and a thief scorns paying full price.

**Discipline (how well a character obeys)**
Built from:
- Will Power
- class training (warriors, paladins and monks are drilled; thieves and mages are more
  independent)
- experience (veterans keep their nerve, which finally gives experience a use)
- the party leader's Charisma, which lifts or lowers everyone's discipline

**In combat**
- **Small deviations:** a character with low discipline may swap an order for what they would
  rather do (a hot-head attacks instead of parrying, a coward hides). The log says why.
- **Morale breaks:** under heavy pressure (friends falling, losing badly), morale can break.
  The character flees, freezes or refuses to act. See "Daring to stay" below for fleeing.

**Daring to stay (built)**
Companions don't stay in a hopeless fight just because they were told to. Each one keeps
asking themselves whether they dare to stay, and in the end they may run.
- **When they ask:** there's no check while the fight goes well. Under pressure they make a check
  once per round: their Nerve against how bad it looks (numbers below). Pressure comes from:
  - their own hits running low;
  - a friend falling;
  - the foes clearly outnumbering or outclassing the party.
- **Warning signs first:** a companion doesn't bolt without warning. A round before they run,
  the log shows them wavering ("Brand looks over his shoulder") and their portrait changes
  colour. That gives the player a round to act.
- **Rallying:** a new combat order. Someone tries to steady a wavering friend, or to call back
  one who has fled. It probably rolls on Charisma, and the R8 Command power makes it stronger.
- **Traits matter:** brave characters hardly ever run, cowards run early, and loyal ones stay
  while a friend is down. This is one of the ways the hidden traits come out.
- **Fled:** the companion is greyed out. They can't be hit or given orders, and they come back
  when the fight ends. Fleeing has a cost:
  - no experience and no share of the loot from that fight;
  - friends who stayed think less of them ("Shared deeds").
- **The host never flees.** The spirit holds the host's body, so only companions run.

- **Everyone who stayed falls** (and the host is only wounded): the whole party wakes at the
  checkpoint, the companions who fled included.
- **Rallied back:** a companion who is rallied and comes back mid-fight gets that fight's
  experience after all.

Starting numbers (to tune in playtests):
- **Nerve** (Will Power is gone since the ten skills, so Nerve is worked out, not trained; most
  companions land between 0 and 3):
  - class: Warrior, Paladin, Monk +2; Cleric, Ranger +1; Thief, Mage, Enchanter 0;
  - traits: Brave +2, Coward −2, Loyal +2 while a friend is down;
  - experience: +1 per 5 raises, at most +2;
  - R8 Command (later): +1 to +2 for everyone.
- **Pressure**, counted again each round:
  - own hits below half +1, below a quarter +2;
  - each friend wounded this fight +1, each friend dead +2, the host down +2;
  - each friend who fled +1 (panic spreads);
  - foes outnumber the party +1, twice as many +2;
  - foes outclass the party (their levels against Game.power) +1 to +2;
  - over half the foes down −1.
- **The check:** no check while pressure is below 2. Otherwise d10 + Nerve ≥ 3 + pressure,
  with no automatic fail on a 1, so a steady companion doesn't bolt by bad luck alone.
  - The first fail makes them **wavering** (the warning in the log, the portrait's colour).
  - A pass while wavering steadies them again; a second fail in a row and they **flee**.
  - Example, Nerve 1: at pressure 2 they pass 70% a round (about 9% chance of running within
    two rounds), at pressure 4 50% (about 25%), at pressure 6 30%. A brave Warrior (Nerve 4)
    at pressure 4 passes 80%; a cowardly Thief (Nerve −2) 20%.
- **Rally** (takes the rallier's turn): d10 + Talk ≥ 3 + the target's pressure. A wavering
  companion steadies and gets +2 Nerve for the rest of the fight. Calling back one who fled is
  harder (+2 to the difficulty); they return the next round.

**Outside combat, bad relations can lead to**
- **Refusing to join:** at the inn, a character will not muster into a party with someone
  they dislike.
- **Quarrels on the road:** arguments while travelling or resting cost Endurance or spoil sleep.
- **Leaving the party:** if it gets bad enough, a character walks out and returns to the inn.
- **Stealing or betrayal:** a greedy or hateful character might take loot or abandon someone.

**Open questions**
- How much should the player see? Only comments, or also a mood indicator (a face or colour
  per character) without numbers?
- Who is the party leader: the first slot, or chosen by the player?
- The list of traits, and the starting attitude table between the four races.
- Can the player improve relations (sharing loot fairly, feasting at the inn, a leader with
  high Charisma talking to them)?

### Race secrets
The races are new to the player, so they can still surprise. Each race has hidden traits that
come to light during play, a mix of gifts and drawbacks.

- **At the start:** the create screen keeps the short description and the stat bonuses. The
  secrets come on top of those.
- **How secrets are revealed:**
  - **Situations:** a trait shows the first time it matters (first river crossing, first
    night in the deep mines, first visit to a city shop).
  - **Character comments:** characters say things about their own kind.
  - **NPCs and books:** innkeepers, scholars and found books tell race lore.
  - **Journal:** every discovery is written into an in-game journal the player can reread.
- **Who writes them:** Claude proposes secrets, and Jacob picks, changes or drops them.

**Proposed secrets (to pick from)**

*Thuug*
- T1 **Cold-blooded:** sluggish in cold places (mountain passes, winter, deep mines), with lower
  Dexterity. Quicker in warm places.
- T2 **Slow, strong swimmers:** Thuugs swim well, though slowly, and can hold their breath
  for a very long time: they can cross under water, along river bottoms and through flooded
  passages, where others need a ford or a boat. They can't be hurried in water.
- T3 **Long fasts:** travel uses only half as much of their Endurance, but when they eat, they
  eat a lot.
- T4 **Moulting:** every few weeks the shell is shed. For a few days there is no armour bonus,
  and the Thuug is touchy.
- T5 **Old roads:** Thuugs live long and remember ancient routes. While travelling, a Thuug
  may reveal a forgotten route on the world map.

*Aeldroe*
- A1 **Light-fed:** sunlight restores their mana. In long darkness (deep mines) they fade: Hide
  improves, but they slowly lose Endurance.
- A2 **Colours show feelings:** when afraid or angry they flush with colour and become visible,
  so Hide fails. It also lets the player read their mood (ties into "will of their own").
- A3 **Iron-shy:** carrying iron weapons or armour dulls their magic (Magic Arts penalty).
- A4 **Dreamless:** sleep heals them less, but magic cannot put them to sleep.
- A5 **Ghost-sight:** they sense undead in nearby squares before the undead appear.

*Nisk*
- N1 **Whiskers:** no penalty in darkness. They may sense hidden passages, such as a way
  through the rubble in the mines.
- N2 **Hoarders:** they cannot resist shiny things. They find extra loot, but sometimes
  pocket coins for themselves (ties into stealing and betrayal).
- N3 **Iron stomach:** rotten food and poison do not harm them. They can eat what others
  cannot.
- N4 **Mistrusted:** city shopkeepers charge more and guards watch closely when a Nisk is in
  the party.
- N5 **Pack sense:** a Nisk fights better next to another Nisk, and gets nervous when alone
  (morale).

*Human*
- H1 **Quick learners:** they gain experience faster.
- H2 **Restless:** long stays in town make them bored and irritable (morale drops when idle).
- H3 **Welcome everywhere:** easier to get rumours from NPCs in any city.
- H4 **Ambitious:** they want to lead, and quarrel more if they are not the party leader.

### The player is a patron spirit
The player is not one of the characters. The player is a spirit, a remnant of a fallen ruler
(see "The spirit's forgotten past"), whose followers the characters are. The spirit cannot
act in the world by itself: it needs followers to cling to, and they are not puppets. They
believe in it, more or less. This frames the other ideas:
- **A small secret circle:** the spirit's followers are few, and they behave just like the
  jailers: a secret sect. There are no great hosts of believers and no temple building.
- **Orders** in combat are the spirit's nudges. Discipline is partly devotion ("Characters with
  a will of their own").
- **Hidden traits and race secrets:** the spirit cannot read minds. It learns about its
  followers and their races by watching and listening ("Race secrets", the journal).
- *Shangrila* was the realm the spirit once ruled (see "The spirit's forgotten past").

**Faith**
The spirit's power is measured in faith points.
- **Gained by:**
  - victories and deeds (won fights, quests, discovered places)
  - prayer: followers resting at inns or in hidden sanctums
  - answered prayers: when the spirit helps, believers grow more devoted
  - secret influence: followers quietly win influence in towns (informants, safe houses).
    It gives faith, but also risks discovery by the sect.
- **Spent on:**
  - **miracles:** small interventions such as a heal, a calmed quarrel, or a nudge to obey
  - **saving the fallen:** bringing a dead follower back
- **Lost when followers die:** every death costs the spirit faith, which must be won back.

**Death**
Death is permanent, unless the spirit spends faith to bring the follower back. (Today a
fallen character just comes around with 1 hit point, and a defeated party wakes up at the inn.
That changes.)

**Losing the host: game over**
If the host dies and no follower is close enough to take over, the game is over. The player
loads the last save or checkpoint. (This replaces the earlier idea of the spirit going
dormant.)

**The spirit's character sheet**
A separate sheet for the spirit itself (the player), apart from the followers' sheets. It
keeps track of the spirit's own stats: for example faith, level, remnants merged, powers and
miracles, the follower cap, and recovered memories.
- **First version built** (`scripts/data/spirit.gd`, `scripts/widgets/spirit_sheet.gd`; nine
  remnants in all for now, to settle with the remnant list): opened from a spirit button or emblem next to
  the party portraits, wherever the party panel is shown. It holds:
  - **Powers:** what the spirit can do now (guide the blow, ward, its hold on the companions
    in a fight, later the remnant powers), with locked powers hinted at but not named.
  - **Remnants and level:** remnants merged out of the total, the unfound ones as empty
    slots. The number merged is the spirit's level (`Game.story.remnants` today).
  - **Memories:** the recovered memories of its past, rereadable in gold ink in the order
    they came back.
  - **Lore found:** discovered lore bits, such as inscriptions, the jailers, race secrets
    and places of old worship.

**Orders as nudges (agreed, not built yet)**
In a fight the player may give every follower an order, but only the host's is sure to be
followed. A companion's order is a nudge from the spirit: each companion obeys it on a
discipline check, and the spirit's level (remnants merged, and later R8 Command) makes the
check easier. A companion who doesn't obey does what they would do on their own (their Tactics
default and their traits: a coward hides, a cautious one parries), and the log says so. This
replaces the road's "(From now on you control the host fully in combat. The others still act
on their own.)", which must be reworded when this is built. Until then, mines fights work as
that line says: the player orders only the host.

**Follower cap**
How many characters the spirit can hold, in the party and waiting at inns together, is kept
small. It starts at 6 and grows a little, to around 10–12 at most, through remnants (R5).
(Today the limit is 23 at the inn plus 6 in the party.)

**Parking followers, and the danger of it**
- The player can park followers in a town to put together a party better suited to a
  specific task.
- **The sect strikes at parked followers.** When the party returns to a town to pick
  someone up, assassins may ambush them, and the party must fight to save them.
- **Warning signs** come first, such as strangers asking questions at the inn, so the
  player can hurry back or move them.
- **Safer places:** some places protect parked followers better, such as hidden sanctums
  (R7) or a loyal innkeeper.

**Open questions**
- Exactly how much does the cap grow, and with which remnants?
- Does the spirit have a name, or does the player choose one at the start?
- How does the spirit appear in the game: a voice in the log, an icon that shows faith?
- Which miracles exist, and what do they cost? Are they always available, or only when a
  follower prays?
- How expensive is bringing someone back, and is there a time limit (the body must be
  carried to a shrine)?

### The spirit's forgotten past (main story)
The spirit wakes with no memory of what it was. Uncovering its true origin and nature is the
backbone of the story, a mystery told in fragments.

**How memories come back**
- **Faith thresholds:** each new level of faith brings back a memory. The stronger the spirit
  grows, the more it remembers.
- **Dreams of followers:** when the party sleeps, a follower may dream a fragment of the past.
- **Ruins and old shrines:** forgotten places of the spirit's old worship, plot-only locations
  on the world map ("World map and travel").
- **People who remember:** old NPCs, hostile priests or other spirits who knew it before.
- Every fragment goes into the journal.

**Tone:** tragic. Whether the story ends in redemption or in more darkness is up to the player.

**The backstory** (what the player uncovers, piece by piece)
- **The ruler of Shangrila:** the spirit was once a powerful individual in a world where
  magic exists. It commanded godlike powers and ruled the realm of Shangrila with
  benevolence, defeating its enemies in glorious battles.
- **The one thing it could not command: love.** The spirit loved one particular woman, an
  Aeldroe, and she did not return its love. She loved someone else.
- **Jealousy:** the spirit had her lover slain or disgraced.
- **Despair:** the beloved killed herself.
- **Civil war:** her people, the Aeldroes, revolted. The spirit crushed the rebels with
  great cruelty. The Aeldroes' fading, their half-transparency, is the spirit's curse on
  them from that war. Only the Aeldroe elders know why their people fade: it is kept among
  them as "the secret". Ordinary Aeldroes do not know. (This becomes an Aeldroe race secret,
  and Aeldroe followers may react to the spirit in special ways.)
- **The fall:** to end the mad bloodshed, the once loyal nobles turned on the spirit,
  overthrew it and entombed it in the mines of Lehan. They swore an oath to guard the grave
  so that it could never return.
- **The remnants:** before its death the spirit managed to split off remnants of itself
  and hide them across the world, so that it could one day return and take revenge on its
  enemies. The player is one of them. Once the player learns the truth, they decide
  whether that revenge happens.
- **The centuries since:** plague and war ravaged the lands, Shangrila fell into ruin and
  legend, and most people forgot what it had all been about.
- **The sect:** a select few zealots, heirs of the nobles, still keep the oath. They are
  fanatic followers of what is now a secret sect, unknown to most (see "The jailers: hidden
  among us"). The sect knows about the remnants and hunts them too, to destroy them or keep
  them from the spirit.

**The player's choice: redemption or relapse**
The player can try to redeem the spirit, or simply continue where it left off, doing
terrible things to its enemies. The key choices along the way (see "Runs and endings")
decide which.
- **The ultimate redemption:** ending the Aeldroes' curse. This is the clearest proof that
  the spirit has changed, and the heart of the good ending.
  - **It has a price: the spirit's life.** Lifting the curse costs the spirit its life,
    and the game ends there: the spirit gives itself up to free the people it cursed.
  - **It can only happen after the body rises,** at the very end (see "The ending").
  - Ending the game at that moment also avoids having to show the Aeldroes changed
    afterwards (no longer transparent, and so on).
- **The direct path to the evil ending:** silencing the Aeldroe elders to protect the
  spirit's secret.

**How this fits the earlier origin proposals:** O1 (Shangrila, now the realm it ruled),
O2 (sealed in the mines, now by its own nobles), O3 (remnants, now hidden by the spirit
itself) and O5 (the Aeldroes, now the beloved's people, cursed) all live on in changed form.

**Open questions**
- Who was the beloved, and who was her lover? (Their identities are kept a mystery for now.)
- Was the lover slain or disgraced? Either way, the lover's line lives on: Edrin Calloway
  (see CHARACTERS.md) is a descendant.
- Where are the ruins of Shangrila, and can they be visited?
- How can the player learn "the secret" from the elders, and how do the elders react if
  they recognise what the spirit is? Do they tell their own people?
- What does the sect do with a remnant it finds: destroy it, lock it away, or use it?

**All proposed origins** (kept for reference; the backstory above replaces them)
- O1 **The lost guardian of Shangrila:** the spirit once watched over a hidden valley,
  Shangrila. Its people were scattered or destroyed, faith died out, and the spirit faded.
  Finding Shangrila again is the goal.
- O2 **The sealed one:** other powers bound the spirit for something it did, or was blamed
  for. The mines of Lehan were dug toward its prison, and the deeper the party goes, the more
  it remembers. Was the sealing just?
- O3 **The shattered spirit:** the spirit is one fragment of a greater being that was broken
  apart. Other fragments are rival spirits with followers of their own. Growing means
  winning them over, or absorbing them.
- O4 **The mortal who ascended:** the spirit was once a mortal adventurer (of which race?)
  who reached Shangrila and became something more. Its memories are of a mortal life, and
  its old companions may still have descendants.
- O5 **The faded people:** the Aeldroes are half-transparent because their ancestors were the
  spirit's first followers. When the faith ended, they began to fade with it. This could be
  combined with any of the others and become an Aeldroe race secret.
- O6 **The erased name:** a spirit's power lies in its name, and a rival temple wiped out every
  record of it. Pieces of the name are found one by one. Who erased it, and why?

### The spirit's prison and the journey
The spirit's own nobles overthrew it and buried its body in a sealed tomb deep in the mines
of Lehan. Before it died, the spirit split off remnants of itself and hid them across the world. The player is one
remnant: the one in the roadside shrine, woken after eons by the party camping there.
To be whole and free again, the spirit must find and merge with every other remnant, then
open the tomb and enter its body.

(Words used here: the *host* is the follower the spirit rides in; the *body* is the
spirit's own buried body in the tomb.)

**The host**
- The spirit rides inside one follower, the *host*. It can only see and act where the host is.
  The host is the spirit's anchor, not the player's avatar.
- Being the host matters: extra devotion and a channel for miracles, but also strain (for
  example nightmares, or the other followers' unease). This ties into "Characters with a will
  of their own".
- If the host dies, the spirit jumps to another follower nearby. If no follower is near, the
  game is over ("Losing the host: game over").

**From one party to many**
- **Early game:** the spirit travels only with its host's party. Followers left at inns in
  other towns are out of its reach.
- **Later (unlocked):** free travel. The spirit can jump between followers in different
  towns and manage several small groups.
- **Followers the spirit is not with live their own lives:** they build secret influence,
  earn and spend money, quarrel, and may even leave or die (or be attacked by the sect, see
  "Parking followers, and the danger of it"). When the spirit returns, it learns what
  happened.

**The prison in the mines**
- Deep in the mines lies the gate to the sealed tomb that holds the spirit's body. The party
  can reach the gate early, see that it cannot be opened yet, and must leave again. The
  player knows the final goal from the start.
- The unfinished rubble passages in the mines could become the way toward the chamber.
- Going deeper brings back memories ("The spirit's forgotten past").

**The remnants** (these replace the earlier idea of locks)
- There are **6–9 remnants**. The other remnants all sleep in hidden places, like the
  roadside shrine was. Finding them takes clues and items, and reaching them takes travel
  and strength.
- **Merging:** a found remnant merges with the travelling spirit at once. This levels the
  spirit up (shown on the spirit's character sheet).
- **Each remnant brings:**
  - **memories:** a piece of the spirit's past ("The spirit's forgotten past")
  - **a new power or mechanic, or a stronger version of one:** see the proposals below
- **Finding them, as a chain:** the memories in one remnant can point to where the next one
  sleeps. This keeps the guided story chosen earlier for the locks.
- They can be spread across the regions, and races, of the world. For example, Thuugs
  remember old roads, Nisk tunnels reach hidden places, and the Aeldroes carry the spirit's
  curse.
- **Remnant powers** (all nine are kept; which remnant brings which is decided later):
  - R1 **Free travel:** jump between followers in different towns ("From one party to many").
  - R2 **Insight:** see followers' hidden traits and moods directly, instead of only through
    comments.
  - R3 **Miracles:** the first miracles, and later stronger ones.
  - R4 **Dream-sending:** speak to followers, and potential followers, in their dreams.
    A new way to persuade and to reveal memories.
  - R5 **A wider reach:** a slightly higher follower cap, and followers further away can
    take over as host.
  - R6 **Taking a new host at will:** move into another follower in the party, not only when
    the host dies.
  - R7 **Hidden sanctums:** make secret hiding places (a cellar, a cave) where followers can
    rest safely, pray, and be parked out of the sect's reach.
  - R8 **Command:** a stronger hold on followers in combat (better discipline and morale).
  - R9 **Return from death:** bring a dead follower back ("Saving the fallen").

**The ending**
1. When every remnant is merged, the gate to the tomb can finally be opened or destroyed,
   after an epic boss battle.
2. The spirit enters its buried body, which rises from the dead.
3. **The sect's last stand:** a second epic boss battle. The sect makes its final attempt to
   stop the risen spirit, right before the final choice. It is led by the client who paid
   to have the roadside shrine destroyed at the start of the game.
4. **The final choice:** only now, whole and alive again, can the spirit lift the
   Aeldroes' curse, at the cost of its life (see "The player's choice: redemption or
   relapse"). Or it can keep its power and take its revenge. For maximum drama, the spirit
   must give up everything just when it has won it all back.

**The jailers: hidden among us**
- The heirs of the nobles who overthrew the spirit still live on in plain sight. Most
  have forgotten the oath. A select few zealots still keep it, as a secret sect unknown to
  most people. They may hide among the founding families of Lehan, a respected order, or a
  guild.
- They tie into "People who remember", and could become allies, enemies or a moral choice
  as the truth comes out.
- **Rivals in the race for the remnants:** the sect hunts the remnants too. A remnant
  could be found already guarded, taken, or destroyed by them.
- **The sect leader crosses the party's path often:** the client from the shrine job (see
  "The awakening") keeps turning up throughout the game, hunting remnants, in the towns,
  or questioning people about the night at the shrine. This builds up to the final battle.
- **Two secret circles:** the spirit's followers and the sect mirror each other. Both are
  small, hidden, and hunting the same remnants.

**Open questions**
- Exactly how many remnants (6–9), and in what order are they found?
- Which powers go with which remnant? (With fewer than nine remnants, some bring two.)
- Who exactly are the jailers' heirs, and what do they know?
- How do followers away from the spirit report back (letters at the inn, a summary when the
  spirit returns)?
- Who guards the gate to the tomb (first boss)?
- Where are the checkpoints, and how often?
- Which stats does the spirit's character sheet have?

### Recruiting and the touch of the spirit
How the spirit wins people over, given that it has no body and no voice.

**The spirit acts only through its followers**
The circle recruits on the spirit's behalf, like a real secret sect. The followers make the
approach, pay, do the tasks and talk. The spirit adds what no ordinary person can: miracles,
guidance, and later dreams.

| Want | How it is done in practice |
|---|---|
| Gold | The party pays from its purse; the host or a follower hands it over. |
| An item | The party finds, buys or steals the item and gives it to them. |
| A task | The party does the job: a quest, a fight, a debt paid. |
| Persuasion | A follower talks. That follower's Charisma, race, traits, and testimony matter. |
| Faith and power | The spirit works a miracle *through* the host, in front of the person. |

**How the spirit communicates**
1. **With the host:** an inner voice. At first only urges, feelings and flashes ("You feel
   a cold certainty that the stranger is lying"). It grows clearer with each remnant.
   In the game: the spirit's lines in the log, in italics.
2. **With the touched:** they feel the spirit's guidance themselves, more and more clearly
   the more they are touched.
3. **With outsiders:** no contact, except through miracles they witness and the testimony
   of the touched. Later, R4 Dream-sending lets the spirit reach them in dreams.

**Touched by the spirit**
- **Every intervention is a touch.** When the player works a miracle on a character, or
  takes direct control of their actions (for example their combat orders), that character
  is touched by the spirit.
- **It helps:** touched characters do better and survive more often.
- **It is a risk:** being touched can frighten them. Too much, too soon, and they may leave.
  How they take it depends on their hidden traits (a Pious character may welcome it; a
  Skeptic or Superstitious one may be scared).
- **It grows gradually** in everyone who travels with the host. Sooner or later, each one
  **embraces** it (becoming a believer, with more devotion and discipline) or **rejects**
  it (and may leave).
- **The touched spread it:** they talk about it among themselves and to outsiders. Their
  testimony is a form of persuasion: "Mivvi tells Boddo that he sometimes feels the spirit
  guiding his actions, and feels empowered by it. Boddo can know it too, if he just
  believes."
- **The host:** the spirit can take anyone in the party as host. Being touched makes a
  better, steadier host.

**Control in combat has a price**
- The host is always under the player's control, without a touch (once the spirit is
  strong enough, see "A game that starts by playing itself").
- Characters the player does not control fight on their own, by their traits and default
  tactics (a hot-head attacks, a coward hides, a healer heals).
- Taking control of a character for a round is a touch: better results, but a step closer
  to fear or to belief.
- This ties together "Characters with a will of their own", the touch, and the default
  tactics and auto-combat already in the game.

**The recruiting conversation**
- Recruiting happens in short conversations with **dialogue choices**. Which follower
  speaks, and what they say, matters. The character's hidden traits decide the outcome.
- **Wants and deal-breakers:** besides what a character wants, they have deal-breakers
  about the party. An Honest character will not join a party with a known thief, a Merciful
  one is put off by Ruthless followers, and a Thuug with a grudge refuses if there is a Nisk
  in the party. Who you bring along matters, which gives parking followers a purpose.
- **The shrine party** joins for certain, and after the split in Lehan each one comes back after
  a short talk. Everyone else is a challenge.
- **Higher tiers want more:** for example a task *and* persuasion, or an item *and* a show of
  power.
- **Learning what someone wants is part of the challenge:** through rumours, by watching
  them, and from how they react in conversation. R2 Insight later shows it directly.

**Failure**
- Usually it means "not yet": come back better prepared.
- Some wrong approaches offend a character for good, closing the door for this run.

**Open questions**
- How is the touch shown: a hidden value, comments only, or a visible sign on the
  character (a faint glow on the portrait)?
- How quickly does it grow, and what makes someone reject it?
- What happens to a character who rejects it: leaves quietly, or might tell others,
  including the sect?

### Conversations (the dialogue screen)
**In the game:** *New* starts with "Dawn at the shrine" on this screen (host choice, the scene
playing itself, the inner voice, the Speaking row and tagged replies). Afterwards the Harrow
Company is the party, starting at the ruined shrine on the world map. The Mines are found
through the council's notice on the first visit to Lehan.

Conversations are where recruiting, the touch and the story happen, so they get their own
screen. It is inspired by the Fallout series (a portrait, the other person's line, and a
numbered list of replies with tags), with one twist: the player also chooses *who* speaks.
The scripts are in [DIALOGUES.md](DIALOGUES.md).

**Layout** (640×480, in the parchment style of the existing dialogs)

```
+--------------------------------------------------------------+
| [portrait]  LISBET FARROW                                    |
|             "Information costs, love. Everything in Lehan    |
|              costs."                                         |
|                                                              |
|  *You sense she is lying about the price.*    <- inner voice |
|--------------------------------------------------------------|
|  Speaking:  [Joss*] [Maera] [Ommuk] [Tikkat]   * = host      |
|--------------------------------------------------------------|
|  1. "Fine. How much?"                                        |
|  2. [Haggle 30] "Half that, and I won't tell the innkeeper   |
|     where his ale goes."                                     |
|  3. [Gold 5S] Slide five silver across the table.            |
|  4. [Greedy] "You and I are going to get along."             |
|  5. "Never mind." (leave)                                    |
+--------------------------------------------------------------+
```

**Parts of the screen**
- **The other person:** portrait, name and their line at the top.
- **Inner voice:** the spirit's urges and the host's own thoughts, in italics and a separate
  colour, between the line and the replies. At the start these are only feelings; they grow
  clearer with each remnant.
- **Who speaks:** a row of party portraits. The host speaks freely. Letting any other party
  member speak means taking control of them, so **it counts as a touch** (see "Recruiting and
  the touch of the spirit"). The replies change with the speaker: their traits, race, class
  and skills open different options.
- **Replies:** a numbered list (keys 1–9 or mouse), with tags in brackets for what a reply
  draws on:
  - **Skills,** for example `[Haggle 30]` or `[Read & Write]`. As in Fallout: New Vegas, a skill
    tag shows the level needed. If the speaker has it, the reply works.
  - **Traits,** for example `[Greedy]` or `[Pious]`. These play to the speaker's own nature.
    The outcome depends on the listener's hidden traits, so it is never certain.
  - **Gold and items,** for example `[Gold 5S]` or `[Item: Alnon Leaf]`, which hand over
    something.
  - **The spirit,** for example `[Miracle]` or later `[Dream]`. These need faith or a remnant
    power, and they touch whoever witnesses them.
  - **Race,** for example `[Nisk]` or `[Thuug]`, which use what a race knows or how it is seen.
- **Skill checks (built):** a reply that rolls a check shows the ability as a blue tag in the
  reply itself, for example `[Combat]` or `[Talk, then Perception or Lore]`. Hovering shows
  the details: the difficulty, who rolls (the best in the party, or the host), their skill,
  any bonus and where it comes from, and the chance of success (overall, too, for several
  checks). Very useful while developing and testing; the detail may be trimmed for normal
  play later.
- **Colour by chance (built):** the skill tag is coloured by the chance of
  success, on the usual RPG difficulty scale: red (near impossible), orange, yellow, green,
  grey (a sure thing). For example 10% red, 30% orange, 50% yellow, 80% green, 100% grey. The
  colours stay in normal play even if the tooltip detail is trimmed: they are the player's
  quick read of the odds.
- **Reactions:** after a reply, the others react in a short line ("Maera nods.", "Ommuk
  frowns."). There are no numbers, in keeping with the hidden traits.

**What the player can see of traits**
- The spirit lives inside its host, so **the host's traits are known**. That is why the host's
  trait tags show from the first scene.
- Other characters' traits show as tags only once the spirit has learned them, from
  comments, behaviour, or R2 Insight. Until then, those options are simply missing or
  shown as unnamed instincts.

**Where conversations happen**
- recruiting (see "Recruiting and the touch of the spirit")
- story scenes, such as the first choice at the shrine ("A game that starts by playing
  itself")
- shops (Talk and Haggle, see Next steps), the inn, and rumours ("World map and travel")
- quarrels and moods in the party ("Characters with a will of their own")
- Everything said is kept in the journal.

**Open questions**
- Is the list limited to a few replies at a time, or can it be long?
- Should important conversations have a timer or limited chances (for example, one wrong word
  and the person walks away)?
- Do companions sometimes interrupt on their own (by their traits), even when not chosen
  to speak?

**Let the spirit look (Jacob's idea; agreed, not built)**
- **Today** the spirit comments on people by itself: Insight readings ("Honest, that one") and
  memories or recognitions just appear in the scene.
- **Instead, the player must remember to ask.** The comments become something the player
  chooses, so forgetting to use the spirit means missing what it would have seen.
- **Two actions, split by kind:**
  - **"Let the spirit look"** (tag `[Spirit]`) gives the Insight reading: what a person is
    (honest, deceitful, afraid, hiding something). It appears once Insight is found.
  - **"Try to remember"** (tag `[Spirit]`) brings up a memory or a recognition: an old face, a
    place, a name from the founders' days. It appears where the spirit has something to
    remember, and before the remnants are gathered it gives only a feeling.
- **Where:** a reply in conversations with someone worth reading or remembering, beside the
  other replies. Taking it doesn't close the others, and it can be skipped.
- **Free:** no cost or risk; the reward is simply knowing more. Examples: spotting a liar before
  trusting him (Aldric), or knowing a face before the sect does.
- **Still automatic:** the spirit's own thoughts and urges, and the story moments where it speaks
  unasked (the remnants, the first "honest to whom?" lesson could come on the first look).
- **To settle when building:** whether a person asked once stays read (the tag shows after);
  whether the reply hides itself when there is nothing to see, or answers "nothing more there"
  (which keeps players from learning that the reply means something is there).

### A game that starts by playing itself
A new kind of game experience: the spirit has just woken and is weak, so at first the player
has very little control. Control grows step by step, and that growth *is* the tutorial.

1. **Watching:** the party goes about its job on its own. It walks to the task location,
   moves around, and the characters talk among themselves. The player watches.
2. **The first choice:** in a conversation, the player can suddenly choose the host's
   reply. It is the first real interaction, and the first chance to guide the group.
   It comes with an **inner dialogue**: the host senses something strange in their head
   and reacts according to their traits. A Pious host may think it is a blessing, a
   Superstitious one fears a curse, a Skeptic blames the wine, a Proud one resents the
   intrusion. Each possible host has their own version of this moment.
3. **The first fight:** the characters fight as they would by their traits. The spirit
   cannot yet command the host, only help: give the host a bonus, or prevent a wound.
4. **Full control of the host after the first fight:** the host feels the spirit take
   hold for the first time, and from then on the player controls the host's actions
   completely (the host is never a touch). Touching the others comes after that.
5. From there, each remnant adds a new power or mechanic (R1–R9), so the game keeps
   opening up.

### Pre-made followers instead of rolled characters
The spirit is discovering who it is by gathering and guiding followers, so the player no
longer rolls up characters. Every character is pre-made and named, with a story of their own.

**Where they are**
- Each city or point of interest has a fixed number of characters who can be won over
  to the cause.
- The higher a character's level and stats, the harder or more expensive they are to win.

**Winning them over**
Each character wants something different, a mix of:
- **a specific item** they want
- **gold:** some can simply be hired
- **faith and power:** some are impressed by what the spirit can do
- **a task:** a personal quest, a debt paid, revenge
- **persuasion:** the host's Charisma, the spirit's renown in that town, and shared values

**Each character has a story**
A backstory, fixed hidden traits (see "Characters with a will of their own"), a personal
quest, and possibly knowledge about the remnants or the jailers' heirs.

**Runs and endings**
- **Start of a run:** see "The awakening" below. The choice of first soul flavours the
  whole run.
- **Endings** (good, evil, and others) are decided by key choices, for example at each
  remnant. Different followers make different runs possible: who the spirit has gathered
  affects which choices are available and how they turn out.
- Playing again with other followers gives a different story and possibly a different ending.

**The awakening (opening of every run)**
- The spirit awakens at a roadside shrine on the road to Lehan, about a day from the town. It
  is the first location on the world map.
- A party of 4–5 adventurers, of mixed race and class, is camping at the shrine that night.
- The player chooses one of them, and the spirit takes control of that person **in secret**.
  The host is the spirit's first follower.
- **The group's job becomes the first quest:** the party was on its way to finish a job,
  and the spirit (the player) carries it through with them. It also teaches the game.
- **The party stays together for the job.** When they are paid in Lehan, the company splits up
  at the inn (see "Arrival in Lehan: the employer and the split"). Those who go their own
  way can be talked round again.
- **The shrine party joins for certain:** all five are companions from the start, so the
  game gets going without a struggle. After the split, winning them back is easy: one short
  talk each.
- **They are touched gradually:** the host acts strangely (miracles, odd knowledge, changed
  habits), and the companions begin to feel the spirit themselves. Each reacts according to
  who they are (see "Recruiting and the touch of the spirit").

**Chosen opening: J3, then J2**
1. **Tear down the shrine (J3):** the shrine has lain hidden under undergrowth for ages. The
   client, the leader of the sect (the jailers' heirs), has only just discovered it,
   recognised what it is, and paid the group to destroy it. That night the party camping
   there wakes the remnant, and the spirit takes one of them as its host.
   The client returns at the very end as the second boss, leading the sect's last stand
   (see "The ending"). The first scene and the last are tied together.
   The spirit has no attachment to the shrine: it has just woken and its journey begins in
   its new host. The job can be done as planned, and the group is paid.
2. **Paid off in Lehan:** the company reports to the client, gets paid, and splits up at the
   inn (see "Arrival in Lehan: the employer and the split").
3. **Clear the mines (J2):** the council is hiring people to explore the old mine workings,
   where miners have vanished since something began to stir. To take the job, the host must
   first win companions back. That leads straight toward the spirit's prison, and teaches the
   dungeon.

**All proposed first jobs** (J1, J4 and J5 were not chosen, kept for reference)
- J1 **The sealed box:** the group is escorting a sealed box to Lehan for one of its old
  families, which are secretly the jailers' heirs. The box holds something tied to one of the
  remnants, and the host can feel it. Deliver it, open it, or steal it?
- J2 **Clear the mines:** Lehan's council has hired them to explore the old mine workings,
  where miners have vanished since something began to stir (the spirit waking). It leads
  straight toward the spirit's prison and teaches the dungeon.
- J3 **Tear down the shrine:** someone paid the group to destroy the roadside shrine at
  dawn. The client is one of the jailers' heirs. The spirit wakes inside one of the people
  sent to destroy it.
- J4 **The renegade's bounty:** they are hunting a renegade (the surviving painting "The
  Enemy") who hides in the mines. The renegade turns out to be searching for the spirit too,
  for reasons of his own.
- J5 **The lost girl:** a miner's daughter, an Aeldroe, has gone missing in the mines. She
  followed a calling no one else could hear. A first hint of the Aeldroe secret.

**The roster:** the pre-made characters are listed in [CHARACTERS.md](CHARACTERS.md).

**What changes in the game today**
- The Create screen (rolling stats, picking race and class) is gone (done).
- The inn roster becomes the followers the spirit has won. The pool of possible followers
  lives in the towns and places of the world map.
- This replaces the "follower cap" counting today's 23 + 6 limits (see "The player is a
  patron spirit").

**Open questions**
- How many characters per town?
- Who are the adventurers at the shrine, and why do they travel together?
- The client is the sect leader: what is their name and story? When do they first suspect
  that something escaped from the shrine?
- Can the player run out of followers? With permanent death and a fixed pool, the run could
  get stuck. Some characters could return later, or new ones appear as the story moves on.
- Do characters level up after joining (experience), or stay as they are?
- Is it right to read "different characters give different endings" as: followers decide
  which key choices are possible? Or should followers also shift the ending directly?

### Arrival in Lehan: the employer and the split
**In the game:** the whole scene below is in (the walk with the red dot, the meeting, the proof,
the pay split with each host's twist, the parting at the inn and the talks to win them back,
and the knock replies). The "Break in?" option and the hideout dungeon are still to come. The
script is in [DIALOGUES.md](DIALOGUES.md).

From a playtest of the prologue. Before, the company entered Lehan and went straight on to the
council's notice. Now the shrine job is properly wrapped up first.

1. **Walking to the employer:** a small map of Lehan with a red dot for the company, moving
   through the streets while the characters chat, in the same style as the road scene on the
   world map.
2. **Meeting the employer:** the client from the shrine job, the sect leader himself, waiting
   in a rented house or back room. It is only a **temporary hideout**, not the sect's
   headquarters. The scene is a conversation on the dialogue screen.
3. **Proof of the deed**, which depends on what happened at the shrine:
   - If Ommuk saved the crowned stone head, the company can hand it over or keep it. That is a
     real choice: the client wants it badly, and Ommuk does not want to give it up.
   - Otherwise they bring a broken piece, or only their word, and the client is suspicious.
     He may pay less, or ask sharp questions about the night at the shrine.
4. **The spirit senses an enemy:** during the conversation the host gets a feeling from the
   inner voice ("You feel a cold certainty that this man would see you destroyed"). It is the
   first meeting with the final boss, though nobody knows it yet.
5. **The company splits up at the inn:** the job is done and paid. Everyone except the host
   leaves the party and goes to the inn's roster of available characters.
6. **Winning them back:** to go adventuring again (the council's mines job), the host must
   talk each one round. For the shrine party it is easy, one short talk each, and what each
   wants fits their traits (a fair share, a drink, a good reason). It is a gentle first lesson
   in recruiting (see "Recruiting and the touch of the spirit").

**The payment depends on who the host is**
How the pay is shared matters: a companion who feels cheated is soured, and harder to win back
at the inn. Each possible host gets their own twist:
- **Joss (the leader):** the player splits the pay. Keeping more for Joss's debt is tempting
  (he is Greedy), but an unfair split angers someone.
- **Tikkat (the thief):** Joss splits as usual, but Tikkat gets the option to pocket some of
  the money first. The companion with the best Perception may notice, and reacts by their
  traits: a Greedy one (Joss) wants a cut of the "contraband" before rejoining, an Honest one
  (Ithrae) is soured instead.
- **Ommuk, Ithrae and Maera:** Joss splits the pay, and each has a personal twist that fits
  their traits:
  - **Ommuk (Pious, Calm, Generous):** he can give his share away.
    - To the small temple in Lehan: the old priest remembers him, which gives a friendly contact
      and a quiet place to rest and pray later (ties to prayer and hidden sanctums).
    - To whoever Joss shorted: that companion comes back at the inn without needing a talk.
    - Or keep it. The others think he has gone soft, but nobody is soured either way.
    - Because he is Calm, he can also settle a quarrel over the split, so one soured companion
      becomes neutral again.
  - **Ithrae (Curious, Melancholy, Honest):**
    - If Joss's split is unfair, she can call it out in front of the employer. The shorted
      companion is grateful, but Joss (Proud) is humiliated and soured toward her.
    - She can ask the employer what the shrine really was. He brushes her off, but she can give
      up part of her share for a look at his sketch of the shrine. On it is a small mark she
      copies into her notes, which can be recognised much later.
  - **Maera (Curious, Loyal, Hot-tempered):**
    - She stands up for whoever was shorted. The player picks calm words (the split is put
      right, Joss grumbles) or angry ones (the shorted one is won over at once, but Joss is
      soured and harder to win back).
    - As a tracker she notices things on the way out: a packed cart behind the house and fresh
      mud from the shrine road on the employer's boots. He was the watcher in the woods, and
      he is leaving town. This explains the "No reply" later.

**Note on the spirit's warning:** the jailers have not been introduced at this point, so the
inner voice only gives a vague, cold sense of danger. It does not name the employer as a
jailer, or connect him to anything.

**The hideout afterwards**
- It is an ordinary lower-class house, and it stays on the Lehan map.
- Knocking again during the same visit to Lehan only gets "Our business is done. Go away."
- After the party has left Lehan once, knocking gets no reply. The employer has left town.

**The hideout dungeon (later)**
Later in the game a "Break in?" option appears at the door (not in the first version). It
appears when the spirit realises that the employer in Lehan was connected to the jailers.
Inside, the house is a small playable dungeon of its own, empty or lightly guarded, and
searching it gives clues to where the jailers are.

**Open questions**
- What counts as an unfair split: less than an even share, or less than each one expects by
  their traits (a Proud leader expects more)?
- What makes the spirit realise the employer's connection to the jailers? (Decide later.
  Ithrae's copied mark and Maera's tracks are possible threads.)

### The Lehan quests
**Built:** all three (`scripts/data/lehan_quests.gd`, `quest_lisbet.gd`, `quest_boddo.gd`,
`quest_skee.gd`, and the tunnels in `scripts/areas/lehan_tunnels.gd`), the crier waits for a quest
to be done, and the errand comments are in (companions and Old Wenna).

**Agreed in outline.** Three small quests in Lehan, one for each of the tier-1
characters in the market square: Skee, Boddo and Lisbet (see [CHARACTERS.md](CHARACTERS.md)).
Finishing a quest wins that character, who then joins the inn's list and can be mustered.

**The first one is done alone.** After the company splits at the inn, the host is on their own.
All three hooks are open, and the player picks one. The quest the host finishes first, alone,
makes the crier announce the mines job. The other two stay open and can be done later with the
company's help.

**Errands cost nothing, but people notice.** Putting off the mines job has no real cost. The
player can finish the other two quests calmly. But people remark on it:
- **companions:** *"Six miners are missing and we're chasing a rat-catcher's ghosts?"*, with
  each one's voice and traits (Joss impatient, Ithrae curious, Tikkat happy for any excuse);
- **the crier:** *"The council's notice still stands, friend. Or have you found easier silver?"*;
- **the council's clerk** if the company visits without having gone to the mines;
- **Old Wenna:** *"Still here? I thought you lot were for the mines."*

**Mostly abilities and talk** (as agreed before). Each obstacle has more than one way through:
- a check on one of the host's (or the party's) abilities;
- a dialogue choice that suits the host's traits;
- a small fight as a last resort.
Every host can finish every quest, in their own way. Passing an obstacle with an ability gives
story experience. On the solo quest, the spirit can nudge one check (like *Guide the blow*),
and the host's inner voice reacts to it.

**Mixed format.** Skee's quest goes into a small 3D tunnel area under Lehan, built with the same
engine as the streets. Boddo's and Lisbet's are mostly dialogue and ability checks in the
streets, with a scuffle as a last resort.

#### Skee: the lights under Lehan (built)
As built: the way down is under the tannery, a new door on Tanners' Row (paying the tanner 5 silver
always works). The tunnels are a small maze with the rats blocking the way east, a collapse, Skee's
dropped bag (helps persuade him) and the lights chamber. Behind an old bricked-up doorway lie the
shattered remains of a figure, broken on purpose, with part of what might have been a crown. A few
shards still glow faintly, and one is taken for Skee. What's left of the carvings reads "...kept
below... let it sleep." The hints are kept quiet on purpose: the player may deduce that the jailers
found the figure, destroyed it and walled it in (see "The jailers: hidden among us": remnants
found already destroyed). Failed tries at the rats and the collapse give +1 next time. If every
argument fails, Skee comes anyway. His abilities: Missile 2, Stealth 2, Perception 2, Survival 1.
The original suggestion:
Skee is a Nisk rat-catcher, Superstitious and Cautious, and is won over by persuasion. He has
seen blue lights in the old tunnels below the town and won't go back down alone.
1. **The way down:** a cellar under Tanners' Row. The way in is a locked grate (Thievery), a
   word with the tanner (Talk), or a loose drain found by looking around (Perception).
2. **The tunnels** (3D, a few rooms): rats (an easy fight, or Stealth past them), and a
   collapsed passage where Survival or Perception finds the safe way around.
3. **The lights:** old carved stones, older than the streets above. Lore reads the marks and
   Magic feels a ward. The spirit stirs: the carvings look like the crown on the stone head
   from the shrine. This is a small hook into the main story.
4. **Back to Skee:** persuade him the lights are not ghosts, or that they are worth looking
   into together. He joins.

#### Boddo: a debt of honour (built)
As built: the porter was Tam Reed, the widow Hanna, the merchant Master Gell; his warehouse is a new
door where the smith's street meets the square. Each way to the proof and with Gell is one try per
character (see "One try each"); when nobody has a try left with Gell, he can't be moved until
someone is raised, and paying the widow is always open (the page is no longer burned). Boddo's abilities: Combat 3, Toughness 3.
The original suggestion:
Boddo is a Thuug porter, Calm, Vengeful and Humble, and is won over by a task. A fellow porter
once pulled him out of the harbour. That porter later died, cheated of his wages by a warehouse
master. Boddo swore that the widow would be paid, but nobody listens to a Thuug accusing a
human merchant.
1. **Find the proof:** the warehouse ledger. Thievery lifts it, Stealth gets in at night, and
   Perception or Lore spots the cooked books when the host is shown the accounts.
2. **Face the merchant:** shame him in front of the dockhands (Talk), threaten him (a Proud
   or Vengeful host), or a scuffle with his men.
3. **Another way:** pay the widow from your own silver (about 40). This is honest but costly,
   and Boddo respects it, but less.
4. Boddo's debt is paid, and he joins the one who paid it.

#### Lisbet: a letter across town (built)
As built: the letter goes to Sergeant Rudd at the south gate; the tail is her little brother Pip;
the letter is from a council clerk and says the purse is 400 silver. Mustering costs 20 silver,
or 40 if she was followed, the seal broke or she caught the host lying. Her abilities: Thievery 3,
Talk 2, Stealth 1, Perception 1. The original suggestion:
Lisbet is a Human thief, Deceitful, Cheerful and Curious, and is won over by silver. She sells
rumours and gives the host an errand: carry a sealed letter across town without being followed,
and without opening it.
1. **The tail:** someone follows. Perception spots them, Stealth loses them, and Talk gets a
   guard to stop them.
2. **The seal:** open it (Thievery to reseal it unseen) or not. The letter is about the
   council's purse: what they really have set aside for the missing miners.
3. **The twist:** it was a test of whether the host can be trusted, or is useful. An honest
   host and a clever host each pass, in different ways.
4. **Reward:** Lisbet joins for a fee, cheaper if she likes the host. Whether the letter was
   read or Lisbet tells them, the host knows the council's real budget. This gives a better
   start when haggling at the council.

### The town council
**Built** (except reporting back): `scripts/data/council.gd`, `scripts/screens/council.gd`. The
council house is on the north side of the square; the councillors are Alderman Brannoc, Mistress
Brask and Master Hale. The crier still gives the notice straight away, because the Lehan quests
are not written yet.

A new place in Lehan: the council house, with a door on or near the
market square. The crier's notice puts it on the map, instead of the Mines.
- **Accepting the job:** the company takes the mines job formally at the council. Only then do
  the Mines appear on the world map.
- **Haggling the pay:** a dialogue with Talk checks and choices that suit the host's traits.
  Good arguments and rolls raise the offer, and pushing too hard lowers it. Lisbet's knowledge
  of the council's purse helps.
- **Who goes matters:** who is in the party changes the talk. A Thuug or a Nisk is treated with
  less respect by some councillors. Joss is known as a company leader, and Lisbet knows the
  councillors and their secrets.
- **Reporting back:** after the mines, the company returns here to report and get paid. This
  is where what they found, and who they lost, is told.
- **Suggestion:** two or three councillors with their own interests. For example, one who
  guards the purse, one whose family owns the old workings (and knows more than they say),
  and one who distrusts outsiders.

- **Mustering before the council:** the old companions can be mustered as soon as the crier
  announces the job. So the player chooses who to bring to the haggling.

**The new characters** (Skee, Boddo, Lisbet) are mustered with the same short talk as the old
companions, not a first meeting. They are harder to win than the old companions, because each
needs a quest. In return they are slightly better: for example one ability at 3, or one point
more than the starting companions.

### The quest log (built)
**Built:** `scripts/data/journal.gd`, `scripts/widgets/quest_log.gd`. A window over the screen,
so opening it never loses your place.

A menu listing the current and finished quests. The twist: **it stores the whole conversations**,
not just a line of status. In other games a quest log is little help after a long pause, because
the details are forgotten. Here you can read back exactly what was said. This is partly an
experiment, to see whether it works.
- **For each quest:** its name, current or finished, and every scene played in it, in order:
  narration, speech, the inner voice, the choices made, and how checks went (the skill, the
  chance, passed or failed). Shown in the style of the dialogue history, with a heading per
  scene (where it happened).
  ```
  LISBET'S LETTER (done)

  — The market square —
  Lisbet: "New face. Looking for work?"
  > "What's in it?"
  ...
  — The gate road —
  Someone's following. Lisbet said nobody should.
  > [Perception 40%] Turn round and look properly. (passed)
  ```
- **Where it opens:** a Quests button next to Party in the streets, tunnels, town and dungeon
  screens; from the Party screen; and from the world map.
- The council's haggling and the mines job count as quests too.
- Saved with the game.

### Quest items (built)
**Built:** items 34-37 in `scripts/game.gd`, handed out and taken back by `LehanQuests.sync_items`
from the quest values. The Crowned Head from the shrine is a quest item too.

Today picking up a quest thing (Skee's bag, Lisbet's letter, Tam's page from the wage book, the
chip of glowing stone) only sets a quest flag: nothing shows in any pack. Instead:
- **Real items:** they go into a character's pack like any item, take a slot, and show with a
  quest mark (★). Handing them over in the quest removes them.
- **Protected:** they can't be dropped, sold or given away outside the party.
- **Moved within the party:** they can be passed between characters as usual.
- **Never lost:** if the carrier leaves the party (the split, dismissing, death), the item goes
  to another party member automatically.
- **Read or examined:** some can be read again, for example Tam's page, or Lisbet's letter if
  it was opened.

### One try each (Jacob's idea; built, replaces "Failing costs experience")
**Built:** `LehanQuests.attempt` / `triers` / `note_failed`, the "try" option in `DialogueBox`
(the "Who tries?" picker), the record in `Game.story.tries`.

Before, a failed check could often be tried again until it worked, and each failure took 10% off
the quest's experience. Now:
- **One try each.** A check on something that waits for you (deciphering an inscription, a lock,
  a ledger, a way through, a person to talk round) is one try for each character. Whoever fails
  may try again only after a raise in that skill. Another character with the skill can try
  meanwhile.
- **The player picks who tries.** Choosing the reply asks "Who tries?", listing each character who
  still can, with their skill and chance. With only one left, they simply try.
- **When nobody can,** the reply is greyed out, and its tooltip says who failed at what level,
  until someone is raised. Story-critical blockers always keep another way (pay, a longer way).
- **Reactive checks are unchanged:** dodging an arrow, a trap, an ambush are rolled once, pass or
  fail, with no picker.
- **No experience lost for failing.** Having to train, or missing the information, is penalty
  enough.
- **Reloading is allowed.** A player can reload a save to retry; that's their choice (Jacob).
- **Talks count too:** once a person has said no to one speaker, that speaker can't ask the same
  way again; someone else can.

### The mines: levels, grinding and story (built)
**Built:** `scripts/areas/mines.gd` (the three maps and the 3D view), `scripts/data/mines_quest.gd`
(the scenes, chests, placed groups, Hal, the report), the new monsters in `scripts/combat.gd` and the
textures in `tools/make_textures.py`. As built: the stash is found with Examine (Perception); the
smith buys the ore (forging from it is not built); the jailer's record says no blade can harm the
Warden "while the pieces of the tyrant still sleep apart". Not built yet: anything beyond the
Warden, and the checkpoint saves at the camps (see "Death, wounds and saves").


The mines are the first place where a player who likes that approach can grind, and also where
the council's job (J2), the missing miners and the first look at the spirit's tomb come together.
Grinding is a choice, not a must: the story can be done by a party that fights as little as it
can, in line with the design principles.

**Structure**
- **Three levels now, room for more below.** All three are drawn fresh as text maps for the 3D
  engine, like the tunnels under Lehan. The 1997 map is only inspiration (this replaces
  "Unfinished map").
- **About 16 × 16 squares per level:** twenty to forty minutes to explore one fully. Room for a
  camp, a few placed groups, two or three puzzles and some secrets.
- **Getting around:** each level is reached the first time on foot (stairs, a shaft, the broken
  wall). Repairing the old lift, a mechanism puzzle, opens a shortcut from the entrance to every
  level already reached.
- **A camp on each level** is its checkpoint (see "Death, wounds and saves").

**The levels**
1. **The old workings:** abandoned galleries close to the surface. Rats, bats, kobolds. The lift
   is here, broken. Traces of the miners on their way down.
2. **The new diggings:** where the miners dug deeper last month and broke through Master Hale's
   grandfather's wall. Cave creatures drawn by the breach have moved in. Three miners are holed
   up here, alive, cut off by monsters. Two died at the breach, the foreman among them.
3. **The sealed galleries:** the jailers' work, old fitted stone like the chamber under Lehan.
   The jailers' oath-bound dead guard it: the skeletons, and worse. The sixth miner, an Aeldroe,
   followed a calling no one else heard and is found here, near the tomb gate.
- **Below:** the gate to the tomb that holds the spirit's body, guarded by the Warden. It can be
  seen, but not reached yet.

**The look: new textures for every level**
Each level gets its own walls, floor and ceiling, generated by `tools/make_textures.py` like the
streets' textures, so you can tell at a glance how deep you are:
1. **The old workings:** rough-hewn rock walls with timber props and cross-beams, a dirt and
   gravel floor, rails for the ore carts.
2. **The new diggings:** fresher, paler rock with pick marks, ore veins glinting in the walls,
   new timber, spoil heaps.
3. **The sealed galleries:** old fitted stone blocks, darker and colder, with worn carvings
   (kept vague, like the chamber under Lehan), a dressed stone floor.
- **Special pieces:** the broken wall at the breach, the lift shaft and its cage, sluice gates,
  levers, doors, the camps, and the tomb gate.
- **Props in 3D,** as in the streets and tunnels: ore carts, timber props, lamps, chests, bones.

**Monsters**
- **Placed and wandering.** Each level has a few placed groups (a goblin camp, a spider nest)
  that stay dead once beaten, plus wandering monsters that keep coming, for grinding.
- **The level decides how tough they are**, not the distance from the entrance as now.
- **The jailers' guardians** woke when the wall was broken. They hate the spirit and fight
  harder near the host.
- Nobody else is down there this time: no renegade and no sect men. Rivals come later.

**Puzzles and obstacles** (all four kinds)
- **Ability obstacles,** as in the tunnels: bad air, flooded shafts, collapses, a jammed lift,
  traps. Each has more than one way through (Survival, Perception, Toughness, Thievery, ...).
- **Mechanisms:** levers, sluice gates, ore carts on rails, the lift. Puzzles about doing things
  in the right order.
- **Clues and secrets:** hidden doors found with Examine and Perception (this builds "Examine in
  the mines"), miners' notes and old carvings that point the way or open things.
- **Keys and items:** something found on one level opens the way on another (a foreman's key, a
  lift crank, a lamp for the bad air). These are quest items (★).

**Rewards**
- Experience and silver from monsters, as now.
- **Better gear deeper down:** chests, monster drops and old miners' kit, better on each level,
  some of it not for sale in Lehan.

**The story, and what leads on from it**
- **Rescue and mystery:** bring the three living miners home, find out what happened to the two
  dead, and follow the sixth down to the gate.
- **The jailers' seal:** a seal or ring found below matches the mark of one of Lehan's old
  families, the Holms (see below and "The jailers: hidden among us").
- **A clue to the next remnant:** an old carving or a jailer's record names or maps a place
  where another remnant sleeps, in the Thuug marshes. It adds that place to the world map.
- **The tomb gate:** reaching it shows the final goal, a door that won't open until the
  remnants are gathered. The spirit remembers a little more ("The spirit's forgotten past").
- **Reporting back** to the council ends the job (see "The town council"): who was saved, who
  was lost, and perhaps what Hale would rather keep quiet.

**People and places (settled)**
- **Hal Venner is the way in.** The foreman's son went in after the miners and came back alone.
  He is met in Lehan before the first dive, tells what he saw and knows the old workings. He
  joins the inn's list once the party has found out what happened (see CHARACTERS.md).
- **The foreman, Hal's father, died at the breach.** Hal saw him fall and ran: that is why he
  came back alone. Grief and guilt to work through, which fits his Melancholy trait.
- **The three survivors** on level 2 are cut off by monsters. Once the way up is clear they walk
  out on their own (no escort mission), and they are waiting in Lehan when the party returns.
- **The Aeldroe miner** is a new minor character (name to be decided), not a follower. They hear
  the calling because of the spirit's old curse on the Aeldroes, and are found in a trance at the
  tomb gate and brought home. A first hint of the Aeldroe secret, and a reason for Ithrae's
  unease near the spirit.
- **The seal is the Holms' mark, not Hale's.** Hale's grandfather sealed the galleries as a mason,
  paid by the Holm family. Hale is innocent but knew more than he said. The seal points to
  Garreth Holm, who doesn't know his family's oath: a moral choice for later.
- **The remnant clue points to the Thuug marshes:** a drowned shrine on the causeways. Ubba
  remembers stories of a cruel ruler, and Orrun guards the causeways. It puts the marshes on the
  world map.
- **Coming and going is free.** The party can leave at any time to rest, sell and shop in Lehan,
  and come back. Placed groups stay dead and puzzles stay solved. There is no time pressure on
  the survivors. The job ends when the party reports to the council.
- **Monsters:** rats, bats and kobolds stay on level 1 for now. Level 2 gets home-made cave
  creatures drawn by the breach (for example a spider queen, a rock-burrowing beast). Level 3
  gets the jailers' guardians: oath-bound dead in old armour, one kind per rank, with a warden as
  the strongest.

- **The Aeldroe miner is Saelen.**
- **The new monsters:**
  - level 2, drawn by the breach: **Gloomweaver** (a pale cave spider) and the bigger
    **Gloomweaver Mother** at the nest; **Delver** (a blind, burrowing beast that bursts out of
    walls); **Cave Lurker** (waits motionless in side passages);
  - level 3, the jailers' guardians: **Oathbound** (foot soldiers in rusted mail),
    **Oath-Archer**, **Sworn Knight** (heavier armour), and **the Warden**.
- **The Warden cannot be beaten, yet.** It guards the way to the tomb gate. Blows do nothing to it,
  and the player finds that out the hard way, then has to flee. Learning how to defeat it, and
  getting strong enough, means adventuring elsewhere first (the marshes' remnant is the first
  lead). Only then can the party pass it and reach the tomb.
- **The gear deeper down:**
  - level 1: miners' kit (a pick, a lamp, a leather cap);
  - level 2: better steel from the foreman's stores, and ore the Lehan smith can forge;
  - level 3: the jailers' old arms (an old blade, a ward-etched shield) that hit the guardians
    harder, but feel cold to the host.

### Death, wounds and saves (built)
How the classic party RPGs mostly did it (Wizardry, The Bard's Tale, Might and Magic, Ultima, the
Gold Box games), with a middle step before death.
- **Severely wounded at 0 hits:** a character who drops to 0 hits is out of the fight and has to
  be carried. More damage while down, past a limit (for example down to -5, or a reserve based on
  Toughness), kills them.
  ```
  Hits  8 .. 1   fighting
  Hits  0 .. -5  severely wounded (out)
  Hits  below -5 dead (†)
  ```
- **Recovering from wounds:** the simplest way, and the first to build, is the inn. The wounded
  are carried back to town and left at the inn to rest for some days, costing silver per day.
  They leave the party, and can be mustered again once healed ("Not yet. Two more days."). Later,
  possibly also: a healer (the temple, Siv the herb seller) or a Cleric's spell to speed it up,
  and slower healing while resting at a checkpoint camp.
- **A companion dies:** there is no raising the dead; cheaply bringing anyone back would make
  death meaningless. The player either loads a saved game or mourns the loss. Their gear and silver
  go to the others, as far as the packs hold.
- **The host is severely wounded:** the same as anyone else. They're out of the fight and must be
  carried, and the spirit is muffled until they recover.
- **The host dies:** game over. Back to a checkpoint save, or to one of the player's own saves.
- **The whole party falls:** if the host is only wounded, everyone wakes at the last checkpoint,
  with a cost (for example lost silver, as now when the party wakes at the inn). If the host died,
  it is game over as above.
- **Checkpoints, one per mine level:** a miners' camp or a lift station, found by reaching it. It
  saves the game automatically, the repaired lift can take the party back to its level, and it is
  where the party wakes after a wipe. In town the inn plays the same part.
- **Saves:** a few save slots the player writes, plus the automatic checkpoint saves. The load
  list shows each save's place and party, with who is fine, wounded or dead, before loading:
  ```
  Load game
   1. Lehan, market   Day 4
      Ithrae ♥  Joss ♥  Ommuk ✚
   2. Mines level 2 camp (auto)
      Ithrae ♥  Joss †  Tikkat ♥
  ```

**Decided**
- **Death limit:** 3 + Toughness below 0 (Toughness 0 dies below −3, Toughness 3 below −6).
- **Recovery:** the game keeps a day count (travel days, rest days). A severely wounded companion
  rests at the inn for 2 days at 3 silver a day, out of the party ("Not yet. One more day."). A
  Cleric's heal or a night at a camp only patches hits, it doesn't cure a severe wound.
- **No raising the dead** (see above).
- **Built in two steps:** first, in fights, the severely wounded and dead states together with
  "Daring to stay"; then recovery outside fights (inn rest, the day count), the checkpoint
  autosaves at the camps and the save slots.

**As built (step 1)**
- Hits go below 0; the fallen in the front rank are still struck a third as often as the
  standing, so a downed friend is worth healing. Mend brings them back up from below 0.
- A dead companion leaves the party (Game.bury); the host's death ends the game (back to the
  title, to load a save). After a fight the badly wounded come around with 1 hit, for now:
  resting at the inn comes in step 2.
- The Warden's fights and the prologue's road ambush are not lethal, and on the road nobody
  flees (the spirit can't yet command anyone).
- Fleeing is counted on the character (`fled`), for the later "Shared deeds".
- Simulated: against a fresh party, two Delvers or four kobolds never shake anyone; the
  Gloomweaver Mother's brood makes someone flee in most fights, as does a Sworn Knight's group.

**As built (step 2)**
- **A bad wound** is what a character keeps who is still down when a deadly fight ends: they come
  around with 1 hit, and their hits can't rise above half until they've rested at the inn. They
  can still walk and fight, just weaker; a Mend during the fight prevents it. (Being carried, out
  of every fight, stays the in-fight state of the fallen.)
- **Days:** travel days, each night's Sleep in the mines, and a night at the inn move the count on.
- **The inn:** Dismiss on a badly wounded companion leaves them to rest for 2 days (6 silver, paid
  up front; if the purse can't cover it they wait without healing). Muster too soon: "Not yet. One
  more day." *Rest a night* costs 1 silver a head, brings hits and mana back and passes a day.
- **Checkpoints:** stepping onto a camp in the mines, or entering the inn, saves the game in the
  automatic slot and makes it the place to wake after a wipe. A wipe wounds everyone badly (not
  in the Warden's fight) and costs half the silver.
- **Saves:** three slots plus the automatic one; the load list shows place, day and party
  (♥ fine, ✚ badly wounded, † dead). The title screen's Resume became Load.
- **The dead stay silent:** a dead companion's lines are left out of scenes, and the lines given
  to "whoever isn't the host" pick a living companion.

### A walkable market square
**Started:** the square is in the game, and Lehan's streets with it (`scripts/areas/lehan_streets.gd`):
the gate road, Tanners' Row with the employer's house, the lane to the inn and the street to the
smith, with a Map button for fast travel to the places found so far. The crier still gives the mines
notice straight away, because the Lehan quests are not written yet. Lehan's market square becomes a small first-person 3D area that you
walk around, like the Mines. It has medieval house fronts, stalls and people standing about who
can be talked to. It is the home of the hooks for the Lehan quests.

- **Market first.** Only the market square, about 8 × 8 squares. The town map stays for getting
  around, and other places can become walkable later.
- **Grid steps, like the Mines.** The same step-and-turn movement, keys and compass.
- **One engine for every area.** The 3D view (`scripts/widgets/dungeon_view.gd`) is tied to the
  mines map. It should read any small map instead: walls, open sky or ceiling, textures, props
  and people. The same engine can then serve the tunnels under Lehan (Skee's path) and the
  employer's house dungeon later.
- **Outdoors:** sky and daylight instead of a ceiling, cobbles, house fronts (timber,
  plaster, shop signs, doors) generated by `tools/make_textures.py`, and simple 3D props: stalls
  with awnings, the well, barrels, a cart.
- **People:** flat cut-out figures that always face the viewer, drawn in code like the race
  portraits (all four races, clothes and colours). Real art can replace them later. Walking up
  to someone and facing them opens a talk in the dialogue window.
- **Who stands there:**
  - the crier by the well, who only has the mines notice once the first Lehan quest is done;
  - Skee, Boddo and Lisbet (the hooks for the Lehan quests);
  - a few townsfolk with a line or two of gossip.
- **Doors:** some doors lead on, such as the smith's shop or back to the town map. Others are
  just walls for now.

- **Open question:** what else should be in the square (market sounds, time of day, a
  pickpocket who tests Perception)?

### The Drowned Shrine: the marsh remnant (built)
The Jailer's Record found in the mines says the second piece of the spirit was "drowned at the
old shrine on the marsh-folk's causeway, where the water never clears". The world map already has
the Drowned Shrine, three days from Lehan. This is the next chapter: the road, the Thuug marsh
village, the overgrown shrine grounds and the temple below, and the second remnant.

**Decided**
- **The road (three days):** the food rule from "World map and travel" is built here: a
  character whose Endurance runs out on the road is *weakened*, and if it goes on, loses hits.
  One or two road scenes on the way.
- **A causeway village, walkable in 3D** like Lehan's streets: a small Thuug stilt village on the
  causeway, the hub for the shrine as Lehan is for the mines. Orrun guards the causeway, Ubba
  remembers the old stories, a trader sells and buys. A place to rest and resupply.
- **The shrine grounds, the first level, are outdoors:** open sky instead of a ceiling,
  vine-covered walls of old stone, a wet and muddy floor with standing water.
- **A door leads down** into a classical temple level of fitted stone. It can be opened in
  several ways (see the proposals below), so every host can get through their own way.
- **One temple level** under the grounds, with the remnant at its heart.
- **A test, not a fight, at the heart:** the remnant is reached through a trial, not by beating
  a guardian.
- **The remnant brings R2 Insight:** once merged, the spirit sees its followers' hidden traits
  and moods directly (today they are hidden, and only shown through what people say).

**Proposals (to settle before building)**
- **The road scenes:** a stuck cart of salt traders on the causeway road (help: Toughness, or
  pay; a small reward and news of the village), and a night camp where something takes the food
  unless a watch is kept (Perception).
- **Food:** bread and dried fish to buy in Lehan (the inn) and in the village; Survival forages
  a little on the road. Weakened: −1 on every check and in fights until fed. Starving: lose 1–3
  hits a day, never below 1 on the road.
- **The village (Ommuk's people):** about 8 × 8 squares of boardwalks over water and stilt
  houses. Orrun at the causeway gate asks why strangers want the old shrine; Ubba tells of the
  cruel ruler from the hills and the "sleeping thing in the drowned house"; a trader (food, rope,
  herbs; buys ore and pelts); Ommuk is recognised and can speak for the party.
- **The shrine grounds:** ruined walls and a sunken courtyard, reeds, pools that have to be
  waded or crossed by stepping stones, fallen statues. Daylight and mist. Monsters of the marsh:
  **Bog Leeches** (swarms), **Reed Stalkers** (long-legged ambushers), **Marsh Lights** (lure
  one character away unless held back, ties into Nerve), and a **Mire Toad** as the big one.
- **The ways through the door:**
  1. **The three sigils:** three carved stones lie scattered around the grounds (found with
     Perception, some under water); set them into the door in the order the walls tell (Lore).
  2. **The marsh-folk's blessing:** Ubba knows the old opening chant, and teaches it if the
     party helps the village (for example clearing the leeches from the fish pens), or if
     Ommuk or a Pious host asks (Talk).
  3. **Force:** wedge and lever it open (Toughness, Hard), or work the old lock (Thievery). It
     opens, but loudly: the temple below is warned, and its first room is harder.
- **The temple:** dressed stone, water knee-deep in the low halls, carvings of the ruler's
  reign (Lore reads them: a first memory hint). The drowned dead of the old priests walk here,
  slow and pale (**the Drowned**), and the sect's old wards appear again.
- **The test at the heart:** a flooded inner hall. The remnant lies in a basin where "the water
  never clears". To reach it the party must cross the hall by stepping only on the stones that
  tell the ruler's story in the right order. The wall carvings (Lore), Ubba's song (from the
  village) or the host's faint memory (the spirit remembers a little) each show the way. A
  wrong step: the water rises, someone is hurt and the party is washed back to try again.
  At the basin the remnant shows a memory of the spirit's reign (the first piece of "The
  spirit's forgotten past" from a remnant), then merges.
- **After the merge:** Insight. Traits show on the character sheet and in the dialogue window's
  portraits; moods (wavering, a grudge) show as small icons. The spirit's sheet shows two
  remnants merged.
- **The sect:** no confrontation yet. Signs that someone was here recently (fresh tracks, a
  broken ward), to build up to them.

**Build order:** 1. food and the road scenes (built); 2. the village (built); 3. the shrine grounds and the
door (built); 4. the temple, the test and Insight (built).

**As built (step 1)**
- A day on the road costs 20 Endurance (was 8). Each evening everyone eats one ration from the
  packs (bread, dried fish, cheese; their own first), and more if they would run out tomorrow.
  The best at Survival may forage 10-20 Endurance for the hungriest. Out of Endurance: weakened
  (−1 on checks and to hit, "Weakened" by the portrait), and starving on the road (1-3 hits a
  day, never below 1).
- The inn sells provisions (Bread 1 silver, Dried Fish 2), and the travel question says how
  many days of food the packs hold (a ration a head a day).
- The first trip to the marshes plays Wenna's stuck salt cart (day 1: push with Toughness for
  fish and her word to Orrun, buy fish, or leave her) and the night camp (day 2: a watch with
  Perception, hang the packs with Survival, or sleep and lose rations to a marsh otter).

**As built (step 2)**
- **Oggal**, the Thuug stilt village (`scripts/areas/marsh_village.gd`, `scripts/screens/village.gd`,
  people in `scripts/data/marsh.gd`): boardwalks over black water, reed huts with thatched roofs,
  reed beds and mist. Travelling to the Drowned Shrine on the world map now comes in here.
- **Orrun** stops the party at the causeway gate the first time. Ommuk in the party, or Wenna's
  word (from the road), gets them trusted at once; otherwise the truth (Talk, Easy) or a lie
  (Talk, Hard). Everyone gets in; a failed talk leaves him wary. Trusted, he tells of the grey
  strangers a month ago (the sect) and warns about the lights over the water.
- **Ubba** tells of the king crowned in iron who made the marsh-folk build his house on the water
  (the spirit remembers), and of the door that answers to the old chant, for friends of Oggal:
  clear the leeches from Old Moss's fish pens first (`marsh_leeches=asked`; done in step 3).
- **Grath-Ul** wants a wrestle (Toughness, Hard); **Pim** has gossip; **Old Moss** points to the
  pens in the shrine grounds.
- **Hett's stall** is the shop screen with `{"shop": "marsh"}`: dried fish, herbs, rope, arrows,
  a Bog-Iron Spear and a Shell Shield; Hett buys anything with a price. Haggle is per shop.
- **The guest hut** is the village's checkpoint (saved on going in) and a night's rest (1 silver
  a head). A wipe out in the marsh wakes the party there.
- The quest log has "The Drowned Shrine".

**As built (step 3)**
- **The grounds** (`scripts/areas/shrine.gd`, `scripts/data/shrine_quest.gd`) are walked by the
  dungeon screen like the mines: `Game.site` says which dungeon it shows ("mines" or "shrine"),
  and the screen and the map take their map and story code from it. Open sky and mist, ruined
  walls of different heights with ivy, wet flagstones, shallow water to wade and deep pools,
  reeds, fallen statues. The causeway east from Oggal leads in; the way back is where you came.
- **Monsters:** Bog Leeches, Reed Stalkers, Marsh Lights (they lure someone out of the fight into
  the reeds unless their nerve holds; the host is never lured) and a Mire Toad on the offering box.
- **The three sigils** (quest items): the crown on a broken statue, the chain under shallow water
  (Perception, try again by stepping back), the wave in the Reed Stalkers' nest (fight them).
- **The carving** tells the order (crown, chain, wave) to a Lore check; the panels show it too.
- **The fish pens:** fight the leeches, or smoke them out (Survival). Ubba then teaches the chant.
- **The door, four ways:** the sigils in order (three orders offered if the carving wasn't read;
  a wrong one jolts everyone), Ubba's chant, forcing it (Toughness, Hard) or the lock (Thievery);
  the last two are loud (`s_loud`, the temple below is warned). Behind it the steps go down; the
  temple is step 4.
- "Start at..." has "Oggal, the marsh village" (the mines played, the record found).

**As built (step 4)**
- **The temple** (level 2 of `ShrineArea`): dark dressed stone under a vault, low halls flooded
  knee-deep, a torch's light. The open sunken door leads down; the steps by the arrival lead up.
- **The Drowned:** dead priests, slow and pale (undead). Two in the first room; a pair with leeches
  guarding the east carving. If the door was forced or picked (`s_loud`), three Drowned and
  leeches wait at the foot of the steps.
- **The sect:** a ward slab like those under Lehan, broken recently, boot prints and a grey thread
  (Orrun's grey strangers). No confrontation yet.
- **The carvings of the reign:** west, his glory (the crown, the rose); east, his fall (the fire,
  the chain, the water). Each takes a Lore check; both read, the hall's order is known.
- **The test, the flooded hall:** four rows of three stepping stones, each carved with a sign;
  the right ones tell the story: crown, rose, fire, chain (decoys: sun, sword, tower, star). A
  wrong stone tips, the water rises, someone is hurt and the party is thrown back to the
  threshold. The way is told by both carvings, by **Ubba's skipping rhyme** (asked in Oggal once
  the hall is seen: free for friends of Oggal or with Ommuk, otherwise Talk), or by **the
  spirit's memory** at the threshold, which costs the host 4 hits (it doesn't want to remember the
  fire).
- **The basin:** the remnant shows a memory: the king of Shangrila in a white hall, loved by
  everyone, and one Aeldroe woman who turns away. It merges; the water in the whole temple runs
  clear. "The Drowned Shrine" is done in the quest log; Ubba notices the clear water.
- **R2 Insight:** `Game.has_insight()`, `Game.remnants()` (2 now). The character sheet's new
  *Nature* line shows the host's traits always (and the remnant count in its tooltip), and with
  Insight everyone's traits, nerve (shaky, steady, bold, from `Combat.base_nerve`) and any grudge.
  The conversation window's portraits add the companions' traits to their tooltips.
- "Start at..." has "The drowned temple" (the grounds done, the door opened with the chant).

**Open questions**
- Is Orrun or Ubba recruitable after the shrine (CHARACTERS.md has them as Tier 2 followers)?
- Where does the next remnant point? (Proposed: north, see "The story onward".)

### Papercut everywhere (agreed; built)

Jacob likes the papercut look of the cutscenes and the monsters, and wants it everywhere.
Agreed:

- **Toy theatre, not just paper textures.** The 3D walking stays, but buildings become flat
  card cut-outs: house fronts as stage flats cut round their gables and chimneys, with the sky
  behind; props stood up like stage flats; layered rooftops and hills as backdrops.
- **Style: the paper theatre** of the present-day cutscenes (muted coloured paper layers, soft
  card shadows, dark cut silhouettes). Gold ink stays for the spirit's memories.
- **Everything goes:** streets and buildings, sky and light (a paper sky, no real lighting),
  the interiors and screens, and the UI frames. Lehan first.
- **As built (Lehan and the screens).** `tools/paper_textures.py` draws everything as cut
  paper: a `Card` lays hand-cut polygons with soft card shadows and adds paper grain.
  - *Lehan's streets* (`LehanStreets.build`): every wall is a 5 m stage flat (two storeys and
    a gable, eaves with a dormer, a stepped gable or a parapet), unlit; flats stand a little in
    front of or behind each other and overlap, and each street's are a shade lighter or darker
    by the way they face. Special fronts for the inn, smith, gate (the road and fields through
    the arch), council (with its banner), Gell's warehouse and the tannery. The sky is a flat
    colour with paper clouds and a paper sun; a ring of backdrop flats (far hills, the windmill,
    a church tower, the town's roofs) stands round the town. Stalls, the well, the cart and the
    barrels are cut-outs turning to face you, like the people.
  - *The screens:* the stone background is a dark card table of laid sheets; `Ui.frame` is a
    card laid on a card (the edge colour a sheet a little bigger); buttons, tooltips and text
    fields are cut card (`Ui.card`). This changes every screen at once.
  - *Interiors:* the Lehan inn's picture and the council hall (panels, banners, the smoky fire,
    the scarred table as a sheet in front of the councillors) are cut paper. The smith's
    portrait stays: it is "The Enemy", the one painting left from 1997.
  - *Oggal* (`MarshVillage.build`): every hut wall is a flat from the water up to the eaves,
    reed walling bound across, on stilts with the water showing between. The roofs are folded
    card (Jacob's idea): two thatch sheets leaning in at 45 degrees from the long walls, stapled
    together over the ridge (a strip of tape here and there), a paper triangle closing each end,
    and each roof set on by hand, a little crooked. Fronts for Hett's stall (dark iron hung up,
    fish on the counter), the guest hut (firelit door, lanterns), Ubba's hut (hide curtain,
    nets) and the elder's longhouse (carved posts, a great shell disc, bone charms). The water
    and boardwalks are paper sheets; reeds, the boat, the fish rack and the charm-post gates are
    cut-outs; the causeways are paper planks. The ring of backdrop flats is the marsh: grey
    hills, dead trees, reed beds, another stilt village far off and low mist; the mist (fog) is
    the one effect.
  - *Aubermont* (`AubermontStreets.build`): the leaning houses keep their shape (storey on
    storey jutting out over the street, as folded card), but every face is soot-dark card, cut
    stone in courses or timber and plaster, with its windows cut in and only some lit; nothing is
    lit by lamps (the lanterns and lamp posts are cut-outs). The grand fronts (library, temple
    with the Hours' clock in its rose window, the black Morvane house, the noble gates with their
    crests, Grell's chained warehouse) and the shops, inn, tavern and arches are redrawn the same
    way. The Founders, stalls, barrels, crates, graves, the dead yew and the well are cut-outs;
    the ships are side-on flats turning to face you; gulls are paper. Round the town a ring of
    backdrop flats: rows of roofs, spires and chimney smoke under a low smoke-grey sky; on the
    docks the south half is the harbour's horizon (the breakwater, the lighthouse, a far ship).
    The old `aub_*` textures are no longer used.
  - *The world map and the road* (`paper_world_map`, `MapLayer`): the same land as the inked
    chart (the same height field, so every place is where it was), as layered paper: a blue-grey
    sea with cut waves and paler shallows, the land laid on in sheets for each step up, each
    casting its shadow, paper woods and mountains (snow on the tallest), a cut compass rose.
    The roads are dashes of pale paper strip with their shadows; the places are little paper
    tokens (towns with red roofs, Aubermont's slate towers and keep, the broken pillar, the
    cave mouths); names sit on paper slips; the party is a red-headed pin stuck in the map,
    lifted and bobbing while it travels the road. The same in the world map seen from town.
  - *The maps* (`PaperDraw`): the town plans and the dungeon map are drawn on a cream paper
    sheet. On the plans the houses are blocks of card laid along the streets (warm with red roofs
    in Lehan, soot-grey with slate in Aubermont, paler for the grand fronts), the harbour is
    blue-grey paper with the ships cut out on it, the places are red-headed pins with their
    names on slips, and the party is a red paper arrow. On the dungeon map the passages walked
    are tan card laid on the sheet, so the walls are their cut edges. The message and confirm
    boxes (`Ui.parchment`) are a cream sheet on card instead of parchment.
  - *The dungeons* (`PaperDungeon`): a tunnel book. The mines' rock is torn strata of brown
    and grey paper with chips of stone and dark cracks (pit props and cap beams of cut timber on
    level 1, a seam of gold and silver chips for the ore), the gaol, the temple and the drains
    are dressed blocks and bricks of cut card, a corner torn off here and there, the floors
    trodden earth with gravel or big cut flagstones, the water a sheet of paper water. Across
    every step of a passage hangs a frame cut from card: ragged rock wings and a top border in
    the mines and Lehan's tunnels, a dressed stone arch in the gaol, the temple and the drains,
    so the way ahead is layer behind layer. Everything is unshaded and the dark is depth fog
    closing to black (teal in the deep drains). The ward carvings are cut grooves that turn cold
    blue when touched; the temple's reign panels, the drains' drawing and the tally marks are
    lifted off the old painted walls and laid on the new paper stone. Doors, gates and the
    shrine's carvings are the old pictures recut as layered paper.
  - *The dungeon props* (`PaperDungeon.prop` / `flat`, `assets/paper_dp_*`): cut-outs standing
    in the passages and turning to face you, as in the towns: the chests (wood, stone, brick, and
    the great clam in the deep, its pearl until taken), the ore cart heaped with ore, the camp's
    ring of stones and embers, the lift (whole, or smashed with its rope cut), the Warden in dark
    plate with his sword point down and two cold eyes, the rubble and the wrapped dead at the
    breach, bones and skulls, the broken ward, the fallen statues, Old Moss's wicker pens, the
    mound, the shell boat, the trail of staves and fish bones, the drowned elder on his seat with
    his arm up to the wheel, the last eggs, the kelp, the sack, the tunnel collapse and the
    broken figure with its blue shards. Levers, the sluice wheel and the ladders are cut-outs
    fixed flat on the wall. The rats in the tunnels are the papercut rats from the fights. The
    glows (haze, the basin, the sump, the sea light) are as they were.
  - *The inns and the shopkeepers*: Aubermont's two inns are cut-paper common rooms like
    Lehan's, soot-dark, with the fire, lamps hung low and warm pools of their light: the
    Lamplighter with its tall pointed window on the night and the lamplighter's pole, the Gull and
    Anchor with a porthole on the sea, a net and an anchor. The shop portraits are cut paper too:
    the smith bald and red-bearded at his forge with his hammer on his shoulder (instead of the old
    painted stranger), Hett under the stall's reed awning with fish hung up and rope coiled, Corvin
    grey-bearded before his racks of city steel.
  - *The title and the last portraits*: the title screen is a paper theatre at night (stars
    and a thin moon, hills laid one before the other, the roadside shrine with green light
    seeping from under it, the five travellers round their fire, the road winding off), in place
    of the stone and the two old paintings. Those two faces (the dark-haired swordsman and the
    old bald mage, portraits 0 and 1) and the Renegade in the encounter window are recut in paper.
- **Left on purpose:** the about screen's original 1997 painting of the sword.

### The world map from town (built)

Jacob: in a town there was no way to look at the world map. Now M on the town plan (or its
"World map" button) shows the known lands over the screen, with the roads and the party's
place: to look at only, travelling is still done by leaving town. M again or Esc closes it;
"Town plan" goes back. Oggal has no plan, so its Map button (M) shows the world map at once.
Built in Lehan's streets, Aubermont and Oggal (`WorldGlance`).

### Encounters on the road (Jacob's idea; built)
Jacob: "a number of random encounters for when travelling on the world map. Some should just be
monster encounters, but most should be like the already created ones" (the salt cart, the night
camp, the toll bridge, Odo).
- **When:** each day of travel without a scene of its own, 30% (20% on a one-day hop), at most
  two a trip, and only once the party is on the road for real (after the first road to Lehan).
  About 70% are scenes; each scene is met once (`Game.story.road_seen`); fights repeat.
- **The roads:** "hills" (Lehan, the mines, the old shrine), "marsh" (to Oggal), "north" (to
  Aubermont). Scenes and fights belong to their road.
- **The scenes (13):** Old Pim the tinker (herbs; haggle; news), the lost boy Tobin (Survival or
  Perception; food), a storm (shelter, or soaked), Mother Sallow the hedge witch (she sees two
  lives in the host's hand, one very old, "it wants something back that was never its own"), an
  old ring-carved stone where the king once drank (Lore, or the host touches it: a memory and a
  nosebleed), a goblin camp (search it, or wait for them); on the causeway false toll men (pay,
  call the bluff, easier with a Thuug, or a fight) and Thuug fishers with a snagged net; on the
  north road Fennick's Players rehearsing *The Tyrant's Fall* (the spirit is outraged: "I wasn't
  fat"), Sheaf pilgrims in grey singing the coronation hymn (a Pious companion gets their token:
  the Sheaf's almoner talks), a deserter from the Lions' hired swords (share food: his Lion token
  gets the party past Voss), a courier for the Wheel with a lame horse, and grey men digging up an
  old stone for the hill (listen, drive them off, or let them).
- **The fights:** wolves (new, with their own paper figure), goblins, brigands, orcs; bog
  leeches, reed stalkers, marsh lights, a mire toad. In the battle window, like the first ambush:
  nobody dies, a lost fight costs half the silver.
- **Open:** more scenes as the world grows (the Aeldroe valley road); a scene or two that only
  happens after something in the story (e.g. once the Lions' plot is known).

### The forest, the hut and the cave (Jacob's idea; not built)
A map of a new kind: first a forest, walked outdoors, with two ways in. A hut, which opens on a
small map of its inside, and a cave entrance, which leads down into a larger dungeon of several
levels.

**Decided**
- **Where:** on the road to the Aeldroe valley, the chapter after Aubermont. **The valley lies
  east of Aubermont, in the northern part of the mountains**, and the forest on the way there;
  Aubermont is the nearest town with an inn.
- **The forest is walked in first person, like Aubermont's streets:** an outdoor map with trees as
  paper flats, paths and clearings, and the hut and the cave mouth as its entrances.
- **The hut is abandoned, with clues:** nobody is home. What is left tells what happened, and
  points at the cave.
- **The cave is all four kinds at once, going down:** a beasts' lair near the top, natural caves
  going deep below it, old ruins under those, and puzzles and secrets on the way, not only
  fights.
- **It is the second way into the Aeldroe valley, and the only one open to the party.** The other
  is the walled and guarded mountain pass, which needs a special pass the party can't get.
- **The hut's owner was a stranger:** a hermit who lived in the forest and stumbled on the secret
  way into the valley.
- **The ruins are Aeldroe.** The way was sealed by the Aeldroe themselves after the king's wrath
  (the burning of the tall ones). Sealed and left, it was invaded by monsters and forgotten.
- **Some puzzles need an Aeldroe in the party.** Among them, an impassable barrier that only an
  Aeldroe can open; once one does, the whole party goes through. So this way needs Ithrae, or
  another Aeldroe follower, along.
- **In the valley, a heat system like Aubermont's.** Outsiders are not welcome: the party must
  pass as Aeldroe, or not be seen for what they are. Non-Aeldroe keep the heat down by:
  - **dressing as Aeldroe:** Aeldroe clothes hide what they are at a glance; close up, a check.
    **Only Humans can pass as Aeldroe** (Jacob): a Thuug or a Nisk can't, dressed or not.
    **Thuug and Nisk leave the party and go to the nearest town with an inn**, to wait there
    (Jacob: this uses "Splitting the party at obstacles": the secret way in is such an obstacle,
    the Thuug and Nisk wait there a few days and rejoin when the party comes back out the same
    way; after that, or if it leaves the valley another way, they walk to the nearest inn). Once
    the beloved's family is won over with the Lady's Comb, they may come in: see below;
  - **lying (Talk)** when questioned: from a far settlement, a servant, someone's guest;
  - **magic:** Glamour for the lie, and Fade (the Aeldroe spell found in Aubermont's library) to
    slip past unseen.

- **The Lady's Comb is an easy key** (Jacob; settled): the comb from the drains (optional, from
  the drowned elder) is Aeldroe work, the king's beloved's. It is not a pass on its own; it takes
  some effort:
  - **The party goes in without its Thuug and Nisk** like any other party (they wait at the way
    in, or go to the nearest inn), and the heat works as usual.
  - **It has to find the right people:** an Aeldroe of the beloved's family, somewhere in the
    valley.
  - **Show them the comb, and choose the right words** (the talk can go wrong: the wrong answer,
    a lie they see through, and they stay cold, or worse).
  - **Then they become friendly** and take the party under their protection: **the heat is
    gone**, and the party no longer has to keep it down by the other ways (dressing as Aeldroe,
    lying, magic) or do whatever else the valley would ask of them for that.
  - **From then on Thuug and Nisk may enter too** (Jacob), as long as they travel with the host
    and the host carries the comb: the party can go back and fetch them.
  Never required; only easier.

**Proposals (to settle)**
- **The forest:** old and dark, the trees getting paler and stranger toward the valley (the
  Aeldroe's land beginning). A path from the road, a stream, a clearing with the hut, and the cave
  mouth in a rocky slope beyond. Wolves and spiders about (`Wanderers`, seen before they reach you,
  as in the dungeons). Maybe a ring-carved stone of the king's time in a clearing.
- **The hermit's hut:** he lived alone in the forest for years, found the cave and, deep in it,
  the way through, and didn't come back from it. Inside: a cold hearth, a bed, a table with a journal (the forest, the
  pale lights he followed, the cave as a way past the Aeldroe border, his last entry going in), a
  locked chest (Thievery, or the key found later in the cave, on him), a map scratched on the wall.
  The hut can also be a safe place to rest, a camp with a roof.
- **The cave, level by level:**
  1. **The den:** the mouth and the first chambers, the beasts' lair: wolves or giant spiders,
     bones, and what they dragged in. The forest's trouble comes from here.
  2. **The deep caves:** natural passages going down, an underground river (Thuug swim; others
     need a rope or a way round), narrow squeezes, dark water. The hermit, found where he fell,
     with the chest's key and his last page.
  3. **The ruins:** the cave opens into worked Aeldroe stone, pale and fine: a forgotten border
     post or sealed way, with doors that open only one way and puzzles of light and mirrors. Its
     far door opens into the valley.
- **What it gives:** the way into the valley, Aeldroe things, and a first look at the valley's
  secret before the elders can hide it.
- **Proposed, the valley's heat:** the same strip on the quest log as Aubermont's. It rises for
  an undisguised Human, Thuug or Nisk being seen, a failed lie, a disguise seen through, being
  where outsiders can't be; it cools as days pass. At the top, the elders' wardens come, and the
  spirit is in danger of being recognised. Aeldroe clothes from the ruins (old, a little out of
  fashion: a Lore or Talk check to carry off) or bought or taken in the valley.
- **Leaving the party, anywhere:** a companion can leave, or be dismissed, at any time, not only
  at an inn: they walk to the nearest town with an inn and wait there to be mustered again.
- **Coming out of the cave into the valley, the party talks it over:** Ithrae points out that
  Ommuk would never pass as an Aeldroe, and so on, companion by companion. Then the Thuug and Nisk
  go back (by the leaving above).
- **A Thuug or Nisk host:** the spirit can't stay in a host who can't go into the valley, so it
  must move into a Human or Aeldroe companion first. That is what free travel, the third
  remnant's power (Aubermont's), is for. **So the valley comes after the third remnant.**
- **The old host, left behind, feels empty:** like an addict without his fix. They miss the
  spirit, the voice, the strength it lent.
  - **A penalty for some days** (decided): weaker for a while after the spirit leaves.
  - **How they take it depends on who they are** (decided; traits): some get jealous of the new
    host, others see it differently. Ommuk, Pious, takes it as a divine punishment. The others
    (agreed): Maera, angry, jealous and bitter; Tikkat, frightened, relieved and ashamed of
    being relieved; Joss, the soldier, takes it like a dismissal; Ithrae, bookish, wants to
    understand what she lost. It shows in what they say when mustered again, and in their talk
    with the new host.
- **Open:** whether anyone in the valley notices the party came in by the sealed way; what
  Ithrae (or Miraen) does in the valley; what the penalty is (abilities, Endurance, nerve)
  and how many days; whether a jealous old host can turn on the new one (a nature change, or
  leaving for good).

### Wandering monsters you can see (agreed; built in the dungeons and the tunnels)

Today a wandering encounter is a dice roll on a step: the combat screen just pops up. Instead the
monsters should be out there in the passages, visible, so the player decides whether to fight
or slip away. Jacob's idea.

- **Where.** The dungeon screen (the mines, the shrine and its temple, the Tidefolk drains),
  Lehan's rat tunnels, and something new: the town streets at night (footpads, or worse).
- **Spawning.** The per-step roll stays, but instead of a fight it puts a wandering group
  somewhere out of the party's sight: round a corner, behind, a few squares off. Never on top
  of the party, never in the view. Sleeping away from a camp can still be ambushed straight
  into combat, as now.
- **Seen in the view.** A group shows as its papercut cut-out (MonsterArt, the same figures
  as the encounter window and the drains' Tidefolk dead), swaying, walking from square to
  square. A group of several shows as two or three figures.
- **Real time.** They move at their own pace even while the party stands still: fast monsters
  quicker, slow ones slower. Stand still and they come to you; when one steps onto the party's
  square (or the party walks into theirs) the fight starts as usual, with their group.
- **Losing them.** They chase while they can see the party (line of sight down the grid). Out
  of sight, they go to where they last saw it, then wander off after a while. Stealthy parties
  (Nisk, Hide) are noticed later and lost sooner. Unaware groups just wander.
- **Out of view.** A group behind or to the side shows as a soft red glow on that edge of the
  view (left, right, or the bottom for behind) and a tick on the compass rim pointing at it,
  brighter the closer it is.
- **Open questions.** Whether placed groups (the camps, the Tidefolk dead) also wake and move
  or stay put; whether groups that get bored leave the level (despawn) or keep roaming;
  whether some monsters (bats, marsh lights) are faster than the party and can't be
  out-walked; which towns get night streets (Lehan's and Aubermont's streets are first-person;
  Oggal is a stilt village), and whether towns have a day and night at all yet.
- **As built (stage 1, the dungeon screen).** `Wanderers` runs the groups on the area's grid; the
  10% roll per step (after 3 quiet steps) spawns a group 4 to 9 squares off by the passages,
  out of the view and out of its sight of the party, at most two at once. Groups see 6 squares
  every way along open lines (4 for a party at least half Nisk); the party sees 7 squares in a
  72° cone. Speeds by the monster's `speed`: 1.7 / 1.25 / 0.95 s a square hunting, half again
  slower wandering. Groups keep off squares with anything in them (and camps, a safe place);
  after 36 moves unseen they leave. They are kept across a rebuilt view (a scene, the sheet),
  not across levels or saves.
- **As built (stage 2, Lehan's tunnels).** Rats and bats (one group at a time, the tunnels are
  small), spawned and walking as in the dungeons. The tunnels have no combat screen, so a group
  that reaches the party starts a fight in a `BattleWindow` over the view, as on the road:
  everyone fights on their own, the spirit can guide or ward its host, nobody dies; a lost
  fight leaves the party robbed of half its silver, and it climbs out to Tanners' Row. Rats sit
  on the floor at rat size and bats fly (`MonsterArt.STANCE`). Next: town streets at night.

### Cutscenes (agreed, not built; the first one is built)
Jacob's idea, after the paper-cutout of the thing in Grell's warehouse: reading box after box of
description gets tiring. A short animated cutscene at an important moment catches the player's
attention and says "something new is happening, or being introduced, here".
- **Where:** story turning points, the first sight of a place, discoveries and clues, and new
  mechanics being introduced.
- **Two styles:** the present as a paper theatre (flat card, drop shadows, figures jerking on
  their sticks, like the warehouse scene); **the spirit's memories in a style of their own**
  (proposed: faded gold ink on dark parchment, lines drawing themselves), so a memory is
  recognisable at once.
- **Less text:** where a cutscene shows something, the narration around it is cut to a line.
- **Watch again:** each cutscene is kept in the quest log where it happened, with a button to
  play it again.
- **Short and skippable:** about 4 to 6 seconds, a click skips; the dialogue waits for it.
- **Testing:** `tools/cutscenes.sh` plays every cutscene in turn (`CutoutScene.KINDS`).
- **Candidates (proposed):**
  - turning points: the spirit waking at the roadside shrine (the party's campfire, the stone
    stirring); each remnant merging (as a memory: the king in the white hall, the Aeldroe woman
    turning away); reaching the tomb gate in the mines;
  - first sight: Lehan from the road; Oggal rising out of the reeds on its stilts; the drowned
    temple's door opening; Aubermont's black walls on four hills; the docks and the sea;
  - discoveries: the black ship's crate splitting on a shrine stone; the steward's ward-stone key
    glimpsed on its chain; the broken ward and the boot prints in the temple; the jailers' seal
    in the mines;
  - new mechanics: the first fight; the company splitting up; gaining Insight (the spirit's
    sight opening on the party, their natures showing); later, free travel.
- **Built:** "fishman" (the thing in the warehouse), `scripts/widgets/cutout_scene.gd`, played
  by the scene effect "cutout:KIND"; and **"possess"** (Jacob's pick, replacing the prologue's
  flash of light when the spirit takes hold of its host; the eyes opening stay as they are): the
  camp at dawn in card, the five of the Harrow Company as silhouettes shaped by race, a wisp of
  light curling out of the crowned stone into the chosen one, who jolts and glows; then the first
  memory in the memory style, gold ink drawing itself on dark parchment: a hall of pillars and
  arches, a crowned figure on a high seat with light around him, two rows of a crowd kneeling and
  bowing low; then back. The line after it is shortened. And **"lehan"**, the first sight of
  Lehan at the end of the first road scene (Jacob: an idyllic small town, chimneys smoking):
  evening light over the fields, the town on its rise with whitewashed houses and red roofs, a low
  wall and gate, the council tower, a windmill turning, smoke from every chimney, windows lighting
  one by one, the mine hills blue behind with a headframe, birds going home, and the company
  walking up the winding road to the gate. And **"oggal"**, arriving at the Thuug village (before
  Orrun stops the party): thick mist thinning off reed huts on stilts with cones of thatch and the
  elder's longhouse, boardwalks between them, smoke hanging low over the water, nets drying, marsh
  lanterns glowing, a Thuug fisher poling a punt, a heron lifting out of the reeds, fish rings,
  reeds swaying in front, and the causeway winding in to the charm-post frame with the company on
  it. The arrival's first line is cut down to Orrun. And **"aubermont"**, the first sight of the
  city on the first trip north: cresting a rise in the rain, four black hills of houses at the
  mouth of the Aube, windows glimmering down the slopes, a skyline of steep roofs and spires, the
  highest hill walled again with the pale great houses and the black Morvane house and tower, one
  window lit; chimney smoke gathering into a brown haze, crows round a spire, the river past the
  walls to the river gate, masts in the harbour, a dead tree, far lightning, the company on the
  road. Its message after is shortened. And **"tide"**, a memory in the drains under the docks,
  played when the sea gate opens: the king on the sea wall raises his hand, and the sea stands up
  and comes over the Tidefolk's stilt houses and their little people, while far out a boat with
  two figures in it rows away under the moon. And **"remnant"** ("Everyone but her"), at the
  Drowned Shrine's basin when the host leans over the water (Jacob: the first remnant found
  deserves one): a pale light breathing under black water rises into the host in a white flash;
  then the memory in gold ink: a white hall open to the sky, banners of beaten armies, the king on
  his seat under a plain iron crown, the crowd cheering with their arms up; and among them one
  tall pale woman, in silver, who doesn't cheer, looks up at him, turns and walks out, and the gold
  fades behind her; back in the temple the basin's water runs clear to plain stone.
- **Watch again (built):** every cutscene seen is kept (Game.story.cutscenes, in the order
  seen; a new game starts with the prologue's, older saves get what they must have seen). In a
  quest's record a "▶ Watch again: ..." line sits where it happened (written by the dialogue when
  it plays the effect, or by the screen for the first sight of Aubermont), and a "Cutscenes" entry
  at the end of the quest log's list holds all of them. Clicking one plays it over the log.
  The first sights of Lehan and the prologue's belong to no quest, so they are only in that list.
- **Open:** which candidates to do next.

### The story onward: Aubermont in the north, then the Aeldroe valley (agreed, not built)
With two remnants merged, the game opens up beyond Lehan's corner of the map. Lehan is a small
town; the world needs real cities. Next comes a great human city up north, and after it, as
the chapter where the truth about the spirit gets darker, a hidden Aeldroe city.

**Decided**
- **The city is Aubermont.**
- **Order:** the northern city is the next chapter; the Aeldroe city is the one after.
- **The northern city is the sect's home, and the chapter is a heist.** The old founding families
  live there, and among them the jailers' heirs. The sect has already found the third remnant and
  keeps it locked in a noble house's vault. Getting it takes intrigue rather than a dungeon:
  learning who belongs to the sect, then getting into the vault by one of several ways.
- **The northern city is walked in districts:** several street maps like Lehan's, joined by
  gates, so it feels far bigger than Lehan without one enormous map.
- **The Aeldroe city is hidden, and holds the beloved's tomb:** a secret valley city of pale
  stone and light, closed to outsiders. The front way in is a walled, guarded mountain pass that
  needs a special pass the party can't get; the way in is the forest's cave (see "The forest, the
  hut and the cave"). (Earlier: "getting in needs Ithrae, or Miraen's help"; what they do now is
  open.) The elders,
  Liraeth among them, would recognise the spirit at once, so the host must hide what it is. A
  remnant lies at the tomb of the woman the king loved: the big test of redemption or relapse.

**Proposals (to settle before building)**
- **The way north:** the grey thread and the boot prints at the broken ward, Orrun's grey
  strangers, and the Holm seal from the mines all point to one family in the north. The second
  remnant's memory adds a sense of the third: "north, behind iron, in a house that knows my
  name." The city appears on the world map, about four days from Lehan by the north road (food
  matters again), with a road scene or two.
- **The look of the streets (wanted by Jacob):** dark and sinister. Tall, narrow houses of
  blackened stone and timber, steep roofs and spires, upper storeys jutting out further with each
  floor so the houses lean over the street and nearly meet overhead, a strip of grey sky between
  them. Gothic windows, iron railings, gas-lamp gloom, wet cobbles. The mood of a gothic horror
  city (Jacob's reference: Yharnam in Bloodborne, for the feeling only), in the game's own style.
- **The districts:**
  1. **The river gate and market:** inns, shops, the crowds, rumours. The first district.
  2. **The old town:** narrow streets, temples, a great library (Aldric Thorne, scholar), the
     poor, Odo Brakk burying the dead.
  3. **The hill:** the noble houses behind walls and guards. The sect's house is here.
  4. **Below:** cellars and old drains, run by Sasska's Nisk smugglers. A way under the hill.
- **The sect's house:** an old family, respected, generous to the temples. Its head is the
  client from the roadside shrine job. They are not in the city at first (out hunting remnants),
  so the house is run by a steward and guarded.
- **Learning who they are:** rumours at the market, records at the library, a servant who talks,
  the Holm seal matched to a crest. Each district gives a piece.
- **The ways into the vault** (every host can find one):
  1. **Stealth:** over the wall at night, lockpicking (Thievery, Stealth).
  2. **An invitation:** a feast at the house; get in with forged papers (Lore) or charm a guest
     (Talk), then slip away during the evening.
  3. **A bribe or a servant:** pay off or win over someone inside (silver, Talk, a task).
  4. **From below:** Sasska's smugglers know an old drain under the hill, for a price or a favour.
  5. **Force:** fight in. Possible, but the city watch hunts the party afterwards.
- **Aldric Thorne** offers to help: he knows the house, the vault, the guards. He is secretly
  the sect's agent. Without Insight he seems Loyal; **with R2 Insight the spirit sees he is
  Deceitful**, so the power just gained pays off at once. Taking his help anyway sets up his
  betrayal at a key moment.
- **The third remnant's power:** R1 **free travel** (jump between followers in different towns),
  which a world with several cities now needs.
- **Followers to place in the city:** Edrin Calloway (the minstrel with the lover's melody, a
  sharp moment once the spirit knows its past), Ysolde Marrin, Brannoc Hale, Tamsin Rook, Piet
  Dunmore, Odo Brakk, Sasska; Aldric Thorne as above.
- **The Aeldroe city, briefly** (worked out when its chapter comes): Ithrae's homecoming and her
  brother Saelith; Veylin at the border; Miraen chasing "the secret"; Thaelis tending the
  faded; Liraeth, who must not see the spirit for what it is; the beloved's tomb and its
  remnant (R4 dream-sending is a candidate).

**Build order (proposed):** 1. the trail north and the world map (the city appears, the road
north) (built); 2. the first district (gate and market) (built); 3. the old town and the library (Aldric) (built); 4.
the hill and the sect's house (built); 5. the Docks (built) and Below (the smugglers); 6. the heist and the third remnant.

**The Docks** (agreed, not built; Jacob's idea: Aubermont lies at the mouth of the Aube, by the
sea, so it needs a harbour)
- **Sasska's home, merged with step 5:** the Docks are the smugglers' quarter, a fifth district.
  Wharves, warehouses, boathouses and net sheds, and a waterfront tavern. The way Below starts
  here: a drain outlet or sea-cave under the wharves leads into the old drains that run under
  the hill (to the grate with Sasska's three-claw mark).
- **Open from the river gate:** anyone can walk down along the Aube to the harbour, like the old
  town arch. No gate, no guard.
- **The sea in view:** open grey water at the end of the piers, moored ships with masts and
  rigging, fog, gulls. The same leaning gothic houses, more tarred timber and salt-stained.
- **A second inn:** a rough sailors' tavern where the party can rest and leave followers, like
  the Lamplighter (its own roster, `Game.inn_here()` gets a third inn).
- **A recruit** who can join there. Proposed: Sasska herself (Nisk smuggler, already on the list
  of followers to place), once the party has earned her trust. Open: Sasska, or a sailor.
- **A heist lead by ship:** proposed, a Morvane-chartered ship in from the south unloads sealed
  crates (what the grey men dug up while hunting remnants). Dockhands talk; the crates go up to
  the hill before Founders' Night, which gives a way in as porters or a look at the manifest.
  Open: the details.
- **A mini quest of the harbour's own: the thing in the warehouse.** Dockhands won't go into a
  warehouse; something wet moves in there at night ("a sea monster"). It is an undead fishman
  that escaped from a sewer dungeon below the docks. Following its trail down leads into that
  dungeon: flooded tunnels with more undead fishmen, some treasure, and a lore piece tied to the
  main story. The dungeon sits beside the smugglers' Below but is its own place; Sasska's people
  avoid it.
- **The lore piece (dark on purpose):** the fishmen were collateral victims of the spirit's
  wrath, long ago. They fled whatever it did and hid in the sewers, where they died one by one,
  and came back as the undead the party now fights. The spirit finds out it made these monsters;
  the host and the party react to that each in their own way.
- **Its purpose in the story:** the first clear hint that the spirit is not only the victim of
  its nobles' plot, but did cruel things in its time. Until now the story frames it as betrayed
  and buried; the fishmen show innocents paid for its wrath, so the overthrow may have had its
  reasons (the old question "Was the sealing just?"). The hint stays a hint: the player learns
  what happened to the fishmen, not yet why the spirit raged, and can weigh it against the
  sect's view later.

**As built (step 1)**
- At the basin, after the merge, the spirit feels the next piece "north, behind iron, in a house
  that knows my name", and Aubermont appears on the world map (a larger city mark on the north
  coast, four days from Lehan). The broken ward's boot prints are city boots, hobnailed.
- The first trip north has two scenes (`scripts/data/north_road.gd`): **the toll bridge** over
  the Aube on day 2 (3 silver a head, by order of "the House"; the toll men are told to note
  anyone from Lehan or asking about shrines; pay, talk past as pilgrims, or ford upstream: a
  Thuug swims a rope across, otherwise Survival), and **Odo Brakk** burying a dead servant by the
  road on day 3 (help dig, a Pious companion says the words, or rob the dead: 8 silver and a crest
  of a tower and a key; Odo then wants nothing to do with you). Odo tells of the grey cloaks
  asking about southern shrines, and where to find him in the old town.
- The first sight of the city is dark: soot-black walls on four hills, spires and steep roofs,
  the great houses behind a second wall on the highest hill. The streets are step 2.
- The quest log has "A House That Knows My Name". "Start at..." has "The north road".

**As built (step 2)**
- **The river gate district** (`scripts/areas/aubermont_streets.gd`, `scripts/screens/city.gd`,
  `scripts/data/aubermont.gd`): narrow streets and a small market square. Houses of 3 to 5
  storeys: a soot-black stone ground floor, then dark timber storeys that each jut out further
  and lean outward as they rise (up to 0.78 m), so across a street the eaves nearly meet; steep
  slate roofs, spires on some corners, sides closed where a tall house stands over a lower one.
  Lit gothic windows (glow masks), wall lanterns and lamp posts, wet cobbles, fog, a low grey sky.
- **The Founders:** five lords round a broken crown. Five crests; under the tower and the key the
  name is chiselled off. Lore finds the missed line: "...who keep the key, and the oath, and the
  door" (`aub_crest=read`).
- **People:** Nan Grebe (a servant ran from the house of the tower and the key; the grey cloaks,
  "the Quiet"), Sergeant Voss at the hill gate (Founders' Night in nine days, guest lists, passes;
  Nisk need a watch token), the crier (the feast, the curfew, a reward for the runaway), Edrin
  Calloway (his family's nameless tune, made for someone who lost her; the spirit knows it), and
  Wick (a silver for how the city lies: the old town, the hill, and Below, Sasska's).
- **Corvin's Arms** (the shop screen with `{"shop": "aubermont"}`; steel, a Ward-Etched Shield,
  lockpicks, at 1.2× prices) and **the Lamplighter**, the same inn screen as Lehan's (muster,
  dismiss, rest a night at 2 silver a head, provisions, save; the "city" checkpoint, where a beaten
  party wakes). **Each inn keeps its own followers** (`Game.inn_roster()`, a follower's `inn`):
  those dismissed at one inn wait there and can't be mustered at the other, until free travel
  (R1). Followers in older saves are at Lehan's.
- **The plan of the district** (Map, M), like Lehan's: click a place to walk to its entrance.
- **The inn screen** shows the inn's own room instead of the old portrait (generated by
  `tools/make_textures.py`): Lehan's warm wood and plaster, the Lamplighter's dark stone and gothic
  window; tables with candles, the bar, and flames flickering in the hearth.
- The old town arch and the hill gate say what lies beyond; they are steps 3 and 4.
- "Start at..." has "Aubermont, the river gate".

**As built (step 3)**
- **The sect family is House Morvane** (decided by Jacob). A Morvane carried the king's keys and
  locked his door from the other side.
- **Districts:** `AubermontStreets.DISTRICTS` holds each district's map, exits and entrances; the
  city screen takes `{"district": ...}` and remembers it (`Game.story.aub_district`). Grand flat
  fronts (the library, the temple) have no jutting storeys. The plan (Map) shows the district.
- **The old town:** a crooked street, a square with a well, the library forecourt, the temple and
  its graveyard (grass, leaning headstones, a dead yew), and a dead-end alley.
- **The Great Library:** the Founders' roll names "House Morvane, Keepers of the Key, to whom the
  oath and the door were given". Three ways: a reader's token (5 silver) and Lore (the token is
  kept on a failure), Aldric Thorne's help (he then knows what the party is after:
  `aub_aldric_told`), or the closed stacks by Stealth (thrown out on a failure).
- **Aldric Thorne** offers to come (Human Mage; Deceitful, Bookish, Calm). With Insight the spirit
  says plainly that he is lying about why. Take him, take him and watch him (`aub_aldric_watched`,
  for the heist), or refuse. Recruits who join on the spot go into the party, or wait at the
  Lamplighter if it is full (`AubermontData.join`).
- **The Temple of the Hours:** Sister Amsel. The Morvanes pay for the bells; the old lord has been
  away south since the spring (the shrine job); the choir sings at the Morvane feast on Founders'
  Night, twelve hooded voices through the servants' gate, and she is short of voices
  (`aub_singers`: a way in).
- **Odo Brakk** in the graveyard: names the runaway (Pell, a Morvane footman) and says the Quiet
  stand about the oldest stones at night. Joins if the party helped him on the road (a Pious
  companion, or Talk). Robbed, he wants nothing to do with you.
- **Mother Hesk,** Pell's mother at the well: told of his death, she tells of the iron door with no
  keyhole in the Morvane cellars, opened with something the steward wears on a chain, and the
  whisper behind it that frightened Pell into running (`aub_vault`).
- **A man in grey,** one of the Quiet, watching from the alley (he checks faces against a list if
  Aldric was told what the party wants).

**As built (step 4)**
- **Up the hill:** Sergeant Voss lets the party up for a bribe (15 silver), a story (hired swords
  for the Lion house's feast, Talk Hard), or Aldric's scholar's seal (and his masters learn where
  the party goes). After that the gate is open to them (`aub_hill`).
- **The hill** (`AubermontStreets.DISTRICTS.hill`): blind garden walls up from the gate, then an
  avenue between the great houses: grand flat fronts of pale stone with crested iron gates (ship,
  wheel, sheaf; the Lion house), and House Morvane, five storeys of soot-black stone with barred
  slits, its gate lit by two lanterns, and the old tower rising behind with one window lit.
- **The Morvane gate:** the gatekeeper turns everyone away (and says they were expected, if
  Aldric told). Watching the gate (Perception) shows Steward Hallam and the vault's key on his
  chain: a ward-stone disc with a tiny crown, cut from the king's own wards (`aub_chain`).
- **The servants' gate** in the side lane: Bett from the kitchens (Talk, or 3 silver): on
  Founders' Night the choir comes in at the second bell through this door, the guards are in the
  kitchen for cider at midnight, the steward goes up and down to the old tower's cellar, and an
  old grating leads from that cellar to the drains (`aub_servants`).
- **The drain grate** at the lane's end: Sasska's three-claw mark; Below reaches under the hill.
- **Ysolde Marrin** at the Lion house: the Lions' guest champion, scornful of the Morvanes; she
  seats some of the Lions' feast guests and invites the party to come back if they find something
  rotten (`aub_invite=offered`: the invitation route).
- **A watchman** on the avenue (Nisk watched; rats in the drains).

**As built (step 5, part 1: the Docks)**
- **The docks** (`AubermontStreets.DISTRICTS.docks`): down steps from the river gate (K on its
  map). A quay with the Gull and Anchor and Grell's warehouse (tarred timber, lanterns at its
  chained door), two piers (`=`) out over the harbour (`~`; rows from `sea_row` on are sea, also
  past the map), the Patient Gull moored at one and the black Morvane ship, the Vigil, at the
  other. Past the map: the open sea (a water plane with a slow swell), the city going on along
  the shore, a breakwater with a lighthouse, gulls wheeling. Thinner mist than up in the city.
- **The Gull and Anchor:** a third inn (`Game.inn_here()` is "docks" when the party is on the
  docks), its own followers, 1 silver a head a night, an interior with a porthole, a net and an
  anchor. Its checkpoint wakes the party there.
- **Wat Finney**, dockhand: the Vigil came in five nights ago, unloaded in the dark by its own crew
  and grey men; long crates, heavy and cold right through. They go up to House Morvane the night
  before Founders' Night by the cart road, carried by porters hired off the quay (`aub_crates`).
- **The black ship:** sign on with the mate as porters (Talk; Hard if Aldric told the house about
  the party, and then the mate knows your faces; no Nisk on his pier) (`aub_porters=signed`), or
  watch them work (Perception): a crate splits and holds a shrine stone like the roadside shrine's
  (`aub_ship=seen`). The house is pulling down the old shrines and bringing them home.
- **The Patient Gull:** a sailor saw the Vigil come from the marsh coast, digging there for two days.
- **Old Henne** at the pier's end: the Tidefolk of the mudflats, drowned in one night "when the old
  king was angry"; some say they hid in the drains (the first hint about the fishmen, and the
  spirit doesn't want to remember). Sasska's people come and go under the wharves at low tide
  (`aub_henne`).
- **Grell Hobbe and the warehouse:** a new quest, "The Thing in the Warehouse" (`aub_thing`):
  something eats his salt fish at night and bit a man; thirty silver to kill it or drive it off.
  With his key, the party sees a tall scaled shape go down the broken sewer grating
  (`aub_thing=trail`), shown as a short paper-cutout animation (Jacob's idea): a toy-theatre
  warehouse of flat card, the shape rising from behind the barrels, scuttling for the grating on
  its trembling stick and pulled down into it, with a splash (`CutoutScene`, played by the scene
  effect "cutout:fishman"; the dialogue waits for it, a click skips it). Part 2, the fishmen's
  sewer dungeon, follows it down.
- Wick now mentions the docks.

**Step 5, part 2: the Tidefolk's drains (agreed, Jacob's story)**
- **The sad story:** long ago the Tidefolk, the fishmen of the mudflats, out of kindness helped
  the spirit's beloved **and her lover** escape the city by boat at night, not asking who they
  were. In his rage the king (the spirit) punished the whole Tidefolk people cruelly: the sea rose
  over their houses in one night. Some escaped into the drains under the docks, where they soon
  perished, of cold, hunger and grief. Some came back from the dead as living monstrosities, but
  stayed below, behind the wall they had built themselves, until now: the old wall has crumbled,
  and one of them found the way up into Grell's warehouse.
- **Vague on purpose:** the drains only show that both escaped by sea. Where the two went and how
  they ended stays open; their frantic flight and their fate give later chapters hints and places
  to explore (Jacob). Proposed: the elder's record says only "she asked the way to the islands;
  he said west, and she did not argue".
- **Clues to the story** all through the dungeon: tally marks scratched by the survivors, fewer
  names each time; a child's shell boat by small bones; a soot drawing of a tall pale woman and a
  man in a boat, rowed out past the harbour by the Tidefolk; the inner wall bricked up from the
  inside; and, in the flooded deep, the elder's record and the spirit's own memory (a cutscene in
  gold ink: the king on the sea wall, raising his hand, and the sea rising over the stilt houses).
- **Partly flooded (Jacob):** some parts are under water, and only Thuug can go there (turtle folk,
  strong swimmers who hold their breath). The whole party must be able to go: a Thuug and a human
  together can't, a party of only Thuug can (leave the others at the Gull and Anchor). **A shell
  charm** found in the dry part, on a dead Tidefolk, lets its one wearer breathe under water, so a
  host who is not a Thuug can go too, with Thuug companions or alone.
- **In the flooded parts:** the key lore, treasure, and the undead's source.
- **The source (proposed):** the Tidefolk give their dead back to the sea. Down in the deep, the
  drowned elder still holds the old sea gate shut, so the king's sea can't reach them; with the
  sea shut out, the dead can't rest. She knows the king in the host. What the spirit tells her
  (the truth, a plea, a lie) is the host's to choose; then she lets go, or has to be fought.
- **Endings (Jacob: all three):** every ending earns Grell's thirty silver; going the extra mile
  unlocks the important lore and unique equipment.
  - **Fight them all:** clear the dead in the dry part, the escaped one too.
  - **Seal the breach:** heave the crumbled wall back up (or bring the arch down on it). Fast; they
    stay below, nothing is learned.
  - **Lay them to rest:** open the sea gate in the deep: the tide comes in and carries the dead out
    to sea, the funeral they never had. Rewards: the elder's record and the memory, the
    Tidefolk's treasure, and the beloved's gift to them (a story item, a clue for later).

**As built (step 5, part 2: the drains)**
- **Getting there:** Grell's warehouse, after the cutscene, offers to climb down after the thing,
  and later the grating is always there to climb down. `DrainsArea` (the map, two levels) and
  `DrainsQuest` (the story), walked by the dungeon screen like the mines and the shrine
  (`Game.site == "drains"`). No camp: a fallen party wakes at its inn. Wandering: rats and the dead.
- **The old drains (level 1):** the city's drain, a channel of black water with a crossing; the
  trail (Grell's salt fish, eaten); the breach in the crooked inner wall (climbed through either
  way, or sealed from outside: Toughness to heave the bricks back, or Perception to bring the
  arch down on it). Behind it, the Tidefolk's rooms: the soot drawing (the spirit sees itself on
  the wall, its hand raised), the tally (the last name nobody struck out), the wall bricked from
  inside with webbed hands in the mortar, the child's shell boat, a dead Tidefolk with the **Shell
  Charm** (neck, breathe under water), their store (old coins, the king's face on every one), and
  three groups of the **Tidefolk Dead** (one with **the Tall One**). All three beaten ends it by
  fighting.
- **The sump:** only those who can breathe under water go down: Thuug, and whoever wears a breath
  charm. The party can split right there: the divers go down, and the others wait by the sump and
  join again when the divers swim back up (or when the party wakes after a wipe). The host must
  be among the divers; the spirit can't send the others where its own body can't follow.
- **The flooded deep (level 2):** green-blue gloom, weed, drifting motes, a wavering light. The
  elder's record (read by a Thuug, by the spirit at a cost to its host, or with Lore): the night
  of the boat ("she asked the way to the islands; he said west"), the morning of the sea, the
  count of the living down to two, and "we hold the gate". The last of them, curled round eggs.
  The Tidefolk's pearls in a great clam. Two more groups of the dead.
- **The drowned elder** (a Tidefolk portrait of her own) knows the king in the host. The truth,
  a plea (Talk; on a failure she fights), a lie (she lets go, calling him a liar), or taking the
  wheel by force (the Drowned Elder and two of the dead; then the party turns the wheel). The gate
  opens, the tide carries the dead out, the memory plays ("tide"), and on her empty seat: **the
  Lady's Comb** (★, two letters twined and a third scratched out) and **the Elder's Pearl** (a ring:
  breathe under water, +1 defence). The flooded deep's dead are gone, and so are level 1's.
- **Grell** pays thirty silver for any ending, and says something different for each (after the
  tide: every grating on the quay breathed last night, and the lads swore it was singing).
- Values: see `DrainsQuest`. The quest log keeps the drains under "The Thing in the Warehouse".
- **The Lady's Comb removes the heat in the Aeldroe valley** (Jacob): shown to an Aeldroe of the
  beloved's family, with the right words; then Thuug and Nisk may come in too. An optional find, so never needed, but it makes the valley easy. See "The forest, the hut and the cave".
- **Open:** the Lady's Comb as a clue later (the letters: the beloved's and her lover's?); the
  islands to the west; whether the elder's words (truth, plea, lie) count toward redemption or
  relapse.

**Doubt in Aubermont: whom to trust (agreed; built, see "As built" at its end)**
Jacob, after earlier runs: the Morvanes are too obvious. Nearly every point in the city (Nan, the
crest, the library roll, Amsel, Odo, Hesk, the gate, Bett, Wat, the grey man, Ysolde) points
straight at them, and the house looks the part. Wanted: the tension of Bögenhafen in *The Enemy
Within*, where the party doesn't know which respectable family to trust or blame.
- **Decided: many suspects, one guilty.** House Morvane stays the sect. The clues are rewritten so
  that three or four of the Founder houses look guilty, each of something, and the Morvanes look
  the least suspicious of all, until the threads only meet late (the steward's chain, where the
  crates really go, what is behind the iron door).
- **Decided, the tools:**
  - **The party as suspects.** Strangers from Lehan asking about shrines, a dead footman on the
    road (worse if robbed), the reward for the runaway: the watch and the town come to suspect the
    party.
  - **Insight is not allegiance.** Insight shows a person's nature, not whose side they are on: an
    honest servant can serve the sect faithfully, a liar can be on the party's side. The spirit
    says so the first time ("Honest, yes. But honest to whom?").
  - **Witnesses who contradict each other,** each sincere.
  - **A real countdown:** Founders' Night in nine days, counted by days passed, and the suspects
    act on their own while the party hesitates.

**Proposals (to settle)**
- **Every house guilty of something** (the Bögenhafen trick: real secrets, just not this one):
  - **The Ship:** merchants. The black ship sails under their charter, her name painted out. They
    carry anything for a fee and ask nothing, and they smuggle with Sasska's people. The crates are
    theirs on paper.
  - **The Wheel:** bankers. They own the toll bridge ("by order of the House": the toll men note
    anyone from Lehan because Lehan's council owes them), and Aldric reads in their library. Their
    secret: they are nearly ruined, and the feast is a show for a marriage that would save them.
  - **The Lion:** the loudest accusers. Old rivals of the Morvanes, and they hire swords for
    Founders' Night ("they trust nobody"). Their secret: they mean to shame or break the Morvanes
    that night and take the first seat at the Founders' table. Ysolde believes in them, and is
    used by them.
  - **The Sheaf:** gentle, pious, patrons of the poor. They look most like the sect (a hidden
    chapel with the king's face, men in grey at night, old shrine carvings), but they are the
    opposite: the king's mourners, a quiet cult who keep his memory and believe he was wronged.
    Possible allies of the spirit, and dangerous ones (they would want him back as he was).
    Their grey is mourning grey, so "men in grey" no longer means one thing.
  - **The Morvanes:** an old, kindly-seeming house. Alms at the gate every morning, the temple's
    bells, servants who love the old lord. Their gloom is only age. The chiselled crest is told as
    an old shame everybody knows ("a Morvane let a king die"), not as a secret.
- **Rewritten clues (proposed):**
  - The library roll: the fifth house's line is scraped off the roll too. The Founders' oath is
    split among the houses ("the key, the oath, the door") and claimed by more than one.
  - Pell served two houses (lent servants for the feasts): Nan says he ran from the Sheaf's
    kitchens, Odo says he was a Morvane footman. Both are sincere.
  - Wat says the crates go "up the hill"; which gate only shows on the night, or by following the
    carts.
  - The grey men are seen at the Sheaf's chapel and at the Morvane tower alike.
  - The tower and the key from the dead man's pack: several houses have towers; the key is on the
    city's own arms.
- **The party as suspects (proposed): "heat".** Asking loudly, failed checks, Aldric telling his
  masters, robbing the dead, being seen at two gates raise it. At steps: the crier names
  "strangers from the south"; the hill gate closes to the party; the watch stops them in the
  street (talk, pay, run, or a night in the cells, out by Sasska's help or a friend's word).
  Lying low (a day at the inn, Stealth, the docks) cools it.
- **The countdown (proposed):** each day the city moves: a witness leaves town or is found dead,
  a house closes its gate, the crates go up, the Lions arm. Waiting closes doors, and some leads
  are gone for good.
- **As built** (Jacob: "the house secrets work, build it", and a Heat indicator on the quest
  log's Aubermont page):
  - The three other gates on the hill are now the Ship (Master Quayle, Deceitful; the bales carry
    Sasska's chalk), the Wheel (a clerk who notes names; Lehan's debt; Aldric reads there; the
    house is nearly ruined and the feast seals a match with the Lions) and the Sheaf (Almoner
    Wenna in grey, giving bread; asked, the mourning and a glimpse of the chapel with the king's
    crowned face). Ysolde, once the Lions arm, tells their plot.
  - Rewritten: Nan (Pell in the Sheaf's coat), Odo (two sorts of grey), Hesk (he served the
    Sheaf and the Morvanes; which tower he never said), the Founders' roll (each house's oath, and
    the key given up by the Morvanes to an unnamed house), Amsel (the Morvanes' kindness, the
    Sheaf's mourning), the Morvane gate (bread through the grille), Bett (a good house), Wat, the
    sailor and the mate (the Ship's pennant; up the hill, to which house only the night tells),
    the toll bridge (by order of the House of the Wheel). The spirit sheet's clues follow.
  - Heat (`aub_heat`, cooling a point a day; Calm, Noticed, Watched, Wanted at 3, 6, 9): +3 for a
    dead man robbed on the road, +2 each time Aldric reports (the library, his seal at the gate),
    +1 for standing at the Morvane gate, watching it and failing, the stacks, the Lion lie, the
    black ship, the grey man (when Aldric told), pressing Quayle, and names given at the Wheel.
    The quest log shows four cards filling, the level, and the days to Founders' Night.
  - The countdown (`aub_founders`, nine days from the first day in the city): Hesk dead at 5
    days left if not yet told, the Lions armed at 6, the Sheaf shut at 4, no more porters at 2,
    and on the day Wat saw the carts go in at the Morvanes' back (if the party weren't porters).
    The day stays "tonight" until the heist is built.
- **The hill made more of** (Jacob: "the Hill is a little boring, just one long road and a few
  doors"; built: the winding climb, the square and the garden lanes): the road climbs in
  switchbacks up steps, the houses by rank (the Ship and the Wheel low, the Lion and the Sheaf on
  Founders' Square halfway up, the Morvanes alone at the top), two lookouts over the city (the
  black ship from the first; carts at the pier in the last days), the square filling up as the
  countdown runs (stands, then pennants), Master Tobbs and Fennick's Players with gossip, and the
  garden lanes behind the houses: no watch, but gardeners and dogs (Heat if caught), and kitchen
  doors to listen at (each house's secret, overheard). Still open from the same talk: more people
  on the hill (a nursemaid, chair bearers, a wine merchant, a watch-house), and a neutral place,
  a Founders' Hall shared by all five houses.
- **Family names, and entrances of their own** (Jacob: "it is a little too obvious that House
  Morvane has a non-item name", and the entrances were "just a door in a long flat wall"; built):
  the four other houses have family names too, and keep their crests: **House Calder** (the ship;
  merchants), **House Ferrant** (the wheel; bankers), **House Aldane** (the lion; the Morvanes'
  rivals), **House Hollin** (the sheaf; the mourners). The Morvanes' crest is the tower and the
  key. Each house's stone has its own tint, and each entrance is its own, set back from the street:
  the Calders' porch of tarred timber with a ship's lantern; the Ferrants' iron railings, lawn and
  path to a portico of two columns; the Hollins' cloister arch (grey cloth across it in their
  week of mourning) and the bread hatch by their door; the Aldanes' gatehouse of two towers with
  battlements, the lion over the arch and bars down to the yard of sand; the Morvanes' deep black
  arch, an iron grille in it and the iron door at its end. (Below, "the Ship", "the Wheel", "the
  Lions" and "the Sheaf" are the older names for the same houses.)
- **The garden lanes look off limits, and getting caught gets you put out** (Jacob; built): each
  way into the lanes from the street is a gate of stone posts and an arch, its iron gate standing
  open, a chain across the way and a board hung on it: PRIVATE. The houses' gardens. Keep out.
  A gardener who catches the party and isn't fooled (a failed Stealth or Talk) marches them to the
  nearest gate and puts them out into the street, with the Heat as before (and if they're Wanted,
  the watch is waiting there). Slipping away or a good story still lets them stay.
  The lanes look like gardens (Jacob: "not just green grass floor"): raked gravel, low garden
  walls with a stone coping, apple trees in the gardens beyond hanging over them, pear trees
  trained flat on wires and ivy in flower against the walls, beds of flowers at their foot, an
  apple tree where a lane turns, and a bee skep here and there.
- **Wenna keeps the Hollins' secret** (Jacob: "it is too easy to get their opinion on the old
  king; if it was treason, she would not tell a stranger without a hard skill test"; built): asking
  about the grey is a Hard Talk try (one try each), +1 with a Pious companion, +1 once the party
  has put 3 silver in the alms box; the pilgrims' token makes it a Normal try of its own. On a
  success she adds that her life is in their hands now. Short of that, she lets things slip:
  small talk at the bread line (the bread is for a man once kept where nobody fed him; grey is for
  remembering, the week before Founders' Night; asked about drinking to the broken crown, she
  draws a crown in a ring in the air) and a Lore try at the carving over the chapel door (the old
  king, in shrine stone). What she let slip goes on the spirit's sheet as "House Hollin?".
- **Open:** whether the Sheaf's mourners are a later ally (and the Lions' plot a scene of its own
  on Founders' Night); what Founders' Night itself does with the porters, the Lions and the
  heist (step 6).

**Founders' Night: the ways in (built up to the iron door; step 6)**
Jacob: the Temple of the Hours is confusing; it hints at joining the choir and nothing comes of
it. Every way into the feast so far is only a hint. Decided:
- **One table, and the Morvanes host it.** The Founders' table goes round the five houses, and
  this year it is House Morvane's turn. Every way in leads into the same house on the same night,
  where the iron door is. (This settles "the Morvane feast" and "when the five sit down".)
- **The party splits across the ways in** (uses "Splitting the party at obstacles"): each way has
  its own limits and starts somewhere different, with different problems; the party can send
  some one way and some another, and meet up inside (at the old tower's cellar, the iron door).
  Proposed limits:
  - **The choir:** two hooded voices, through the servants' gate at the second bell, into the hall
    to sing; slipping away from it is noticed if they're gone when the hymn starts.
  - **Ysolde's guests:** two chairs at the Aldanes' end of the table, in silk; seen by everyone,
    searched by no one.
  - **Porters:** up to four, the night before, carrying the cold crates in at the back by the cart
    road; they spend the night in the yard or a store, already inside.
  - **Hired swords:** anyone, by the Lion token or by signing on; but they come in with the
    Aldanes' raid at the second bell, in the middle of the trouble.
  - **Below:** anyone, through Sasska's drains to the grating under the tower cellar (Bett's old
    grating), once Below is built.
  - **Bett's midnight:** the guards drink cider in the kitchen at midnight: the servants' gate is
    unwatched for a while, whichever way you came.
- **The choir, at the Temple of the Hours** (Sister Amsel; all four agreed):
  - **Practice at dusk:** the choir practises in the evenings; coming to practise costs a day of
    the countdown each time, and it takes two evenings before Founders' Night to be taken on.
  - **A singing check:** there is no singing skill, so Talk (presence) or Lore (the old hymns);
    one try each, as usual.
  - **Who can sing:** a hood hides a Human or an Aeldroe; a Thuug or a Nisk would be noticed.
    Two places at most (the fever took two voices this winter).
  - **A price later:** Amsel trusts the party. If her choir is used for a crime, she pays for it
    (the watch, the house, her place at the temple), unless the party protects her. A cost to
    weigh, and perhaps a scene after the night.
  - Her scene should say plainly what it offers: a place in the choir, practice at dusk.
- **Built together, not one by one** (Jacob): all the ways in at once, so they can be playtested
  as a whole; the choir waits for that.
- **The quest log shows who has a place at the feast** (Jacob): on "A House That Knows My Name",
  a list of the ways in found so far and who in the party has secured a place by each (the two
  singers, the guests, the porters...), so the player can see what to do to get on.
- **The feast is passive** (Jacob): no fighting or choices at the table; dialogue and description
  of the guests and how they behave (the five houses at one table, the Aldanes' swords waiting,
  the Hollins in grey, the Ferrants' match, the choir), while those inside go about their business.
- **As built** (FoundersNight, `scripts/data/founders_night.gd`): the quest log's Aubermont page
  opens with "Founders' Night: places at the feast", each way in found so far, who has a place
  and what to do next. Sister Amsel offers the choir outright; an audition (Talk or Lore, one try
  each, only Humans and Aeldroe) counts as the first evening, and a second evening at dusk takes
  the voice on (each evening a day of the countdown; no auditions with fewer than two days
  left). Ysolde gives her two chairs for something true (the steward's chain, the shrine stones,
  the iron door); once the Aldanes arm, their captain signs on swords (the Lion token, or a Talk
  try). The mate's porters: whoever signs on puts up to four names on the slate (no Nisk). Below
  shows as "not open yet". On the day itself the hill gate stands open, and House Morvane's gate
  asks "Go: it's time": three scenes follow (up the hill, by whichever ways each went in; the
  Founders' table, passive, with the Aldanes' accusation at the second bell and the uproar; under
  the tower, everyone arriving at the iron door) and stop at "To be continued"
  (aub_night = "door"; aub_choir_used marks Amsel's debt for later).
- **Missable, but harder after** (Jacob: the player may not notice the countdown, wander off and
  miss the feast; decided: missable, with all four warnings; built except the hard ways in):
  - **Warnings:** leaving by the river gate asks first, saying how long is left and whether anyone
    has a place; at the end of every day (on the road or at an inn), from four days out or
    whenever the party is away from the city, a line with the days left and who has a place;
    the spirit's unease with it, a pull "the wrong way" when away, "I can taste the iron" on the
    last day; and the city itself (the crier, the stands, the black ship unloading).
  - **Missed:** the day after, a line on the road ("come and gone, without you"); back in the
    city, the lanterns coming down, the talk of the Aldanes' failed accusation, the watch asking
    after the strangers (heat +3, aub_night = "missed"). The Morvane gate is shut and barred with
    four guards (heat +1 each visit). The quest log lists the hard ways left.
  - **The hard ways in, later (to build):** Below, by Sasska's drains to the grating under the
    tower cellar; a break-in by night; a friend on the hill who lets the party in (Ysolde, or the
    Hollins). The remnant stays under the tower, further off "as if wrapped in more iron".

**Open questions**
- The sect family's name (the dead servant's crest: a tower and a key).
- Does the sect leader appear in person this chapter (a near miss), or only after the heist?
- What happens after the heist: does the sect know who robbed them, and hunt the party?
- How long should the chapter be compared with the mines and the shrine?

### Splitting the party at obstacles (Jacob's idea; first part built at the sump)

Some obstacles only part of the party can pass: the sump in Grell's drains (only those who can
breathe under water), and later perhaps a narrow crawl only a Nisk fits through, or a climb only
some can make. At such a spot the party can split: those who can go on, go; the others wait on
that square. There is no general "split" command; only obstacles offer it.

- **The host always goes**: the spirit can't send the others where its own body can't follow.
- **Regrouping is automatic**: when the active group comes back to the square where the others
  wait, they join again, in their old order. A wipe also gathers them (everyone wakes at the
  checkpoint).
- **Leaving without them**: if the active group leaves the dungeon without going back for them,
  the waiting ones make their own way to the nearest inn and wait there (like the Lehan split).
- **They wait a few days** (Jacob): about 3 in-game days, as long as the food they carry lasts.
  Then they give up and walk to the nearest inn, and leave a sign at the spot saying where they
  went (a scratched note, a cairn). So a short trip past the obstacle doesn't mean a long walk
  back to town to fetch them, but a long one does.
- **Seen in the view**: the waiting ones stand on their square as paper figures, so the player
  can see where they left them, and on the map as a marker.

Built so far: the split at the sump and the automatic rejoin when the divers swim back up (or
after a wipe). The flooded deep's only way out is the sump, so there the "leaving without them"
case can't happen yet. Not built: the paper figures, the map marker, the walk to the inn, and
other obstacles.

Needed later for **the secret way into the Aeldroe valley** (see "The forest, the hut and the
cave"): only those who can pass as Aeldroe (Aeldroe, and Humans in Aeldroe clothes) go on into
the valley; the Thuug and Nisk wait at the way in (a few days, then they make their way to the
nearest inn).

### The start screen: Continue, and the latest save's progress (agreed; built)

Jacob wants a Continue button on the start screen for the last saved game, and the start screen
to show how far that game has got. Agreed:
- **Continue** loads the most recently written save (any slot, the automatic one included) and
  goes on from it. It is there only when there is a save; New, Load, Quit and "Start at..." stay.
- **The scene follows the chapter** of that save: the roadside shrine (the prologue and the road),
  Lehan's wall and gate, the mines' timbered mouth, Oggal's huts on stilts (the marshes and the
  drowned shrine), Aubermont's leaning houses and spire by the sea (the city and its drains).
- **The travellers round the fire are the saved party**: one cut-out each, by race, and for
  humans by calling (sword, bow, or hooded robe), the nearest lit warmest by the fire. With no
  save, the five of the prologue.
- **A paper note** under the menu gives where the party is, the day, and who is in it, the fallen
  in grey.
- As built: `scripts/screens/title.gd` (`latest_slot`, `chapter`, `_seat_party`, `_save_note`);
  the scenes `paper_title_<chapter>` and the cut-outs `paper_sitter_<kind>` from
  `tools/paper_textures.py` (`title_and_faces`). Tour shots `02_title` (no save) and
  `45h0_title_continue`.


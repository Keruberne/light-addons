-- Made by source/tank.py from source/tips.txt.
local _, ns = ...
-- D name, map ids, levels, F checked against a Forever guide or O from the original game, other names. I before you start,
-- T trash. B names, encounter ids, kind, npc ids; then W the way, C be careful, A what it does, Y what the tank does,
-- H a healer, S who does damage. {you} is the tank. In raids Y is the main tank,
-- O the off tank, K a line for some classes. D with R: a raid.
ns.Text = [==[
D	Ragefire Chasm	389	13-18	F	
I	Short and simple: a good first dungeon. Pull the packs back, away from the next one.
T	Ragefire Troggs and Shamans stand close together on the first ramp: small pulls, a few steps back.
T	Searing Blade orcs line the walkways over the lava. Patrols join in: wait for them to pass.
T	Molten Elementals and Earthborers roam the caverns: look around before you pull.
B	Oggleflint	2732		11517
W	After the first ramp take the path to the right and follow it round, next to the ramp you came down. He is in the small chamber at the end.
A	Two trogg helpers. He has nothing special.
Y	Hit all three so none runs to the healer. Let the group kill the two helpers first.
H	The helpers may come to you: walk to the tank with them.
S	The two helpers first, then him.
B	Taragaman the Hungerer	2733		11520
W	Go on to the big lava cavern. He stands on the platform in the middle.
C	Clear the orcs around the platform first: patrols can join.
A	Uppercut throws you into the air. Fire around him.
Y	Stand so that the throw can't send you into the lava: solid ground behind you.
H	The throw hurts whoever is near him. Stand back, on solid ground and not near the lava.
S	Melee: solid ground behind you, the throw can send you into the lava.
B	Jergosh the Invoker	2734		11518
W	Fight on through the Searing Blade orcs to the back of the main level.
A	Two helpers. Immolate burns hard.
Y	Interrupt Immolate when you can. Helpers die first.
H	Immolate burns hard: heal whoever has it at once.
S	Helpers first. Interrupt Immolate.
B	Bazzalan	2735		11519
W	Behind Jergosh, step up on the low wall and follow it to the upper level. He is at the very end.
A	Two helpers. Puts poison on {you}.
Y	Easy, but he hits a bit harder. Let the healer be ready before you pull.
H	Full mana before the pull. The tank gets poison: cure it if you can.
S	Helpers first.
D	Wailing Caverns	43	17-24	F	
I	Easy to get lost: agree on the way before you start. All four druid Lords must die before the last boss. A slow, steady run is fine here.
T	Druid of the Fang: puts someone to sleep, often the healer, and heals itself. Interrupt it and kill it first. It turns into a snake when low.
T	Deviate Shambler: heals itself and others. Interrupt that.
T	Deviate Dreadfang: fears and bites hard. Pull it alone.
T	Deviate Viper: poison on {you}, no drama.
B	Lady Anacondra	585		3671
W	In the first big cavern, up on one of the ledges. She changes place: look at the ritual circles.
C	A Druid of the Fang and a Guardian often stand near her.
A	Lightning Bolt, heals herself, puts someone in the group to sleep. Thorns hurt who hits her.
Y	Pull her away from the others. Interrupt Sleep first, then the heal.
H	You may be put to sleep. Heal the tank up early, so that it lasts.
S	Interrupt the sleep first, then her heal. Melee get hurt by her thorns.
B	Lord Cobrahn	586		3669
W	From the big cavern take the left wing and climb to the Pit of Fangs. Afterwards jump down and go back to the big cavern.
C	Three pythons around him: kill them first, they die fast.
A	Puts people to sleep, also the healer. At half health he becomes a snake and bites harder.
Y	Interrupt the sleep, it matters more than his heal. Save your cooldown for when the healer sleeps.
H	He likes to put the healer to sleep: keep the tank high. He bites harder as a snake.
S	The three pythons first. Interrupt the sleep.
B	Kresh	587		3653
W	He walks up and down the stream in the big cavern.
A	A big turtle with thick armour. Just hits hard.
Y	Turn him away from the group and be patient: it takes a while.
H	Easy and long. Save mana.
S	Stand behind him. Patience, thick armour.
B	Lord Pythas	588		3670
W	Take the larger wing from the big cavern and follow it.
C	A Druid of the Fang and a Shambler come with him.
A	Lightning Bolt, sleep, heal, and a Thunderclap that slows everybody near.
Y	Grab all three, helpers die first, interrupt the sleep.
H	You may be put to sleep: keep the tank high from the start.
S	Helpers first. Interrupt the sleep, then the heal.
B	Skum	589		3674
W	On through the winding passage of the same wing.
C	Two Druids of the Fang guard his pen. They can be pulled before him.
A	Lightning that jumps from one to the next.
Y	Turn him away. The others should spread out.
H	Stand far from the others: the lightning jumps.
S	Spread out: the lightning jumps from one to the next.
B	Deviate Faerie Dragon		rare	5912
W	Not always there. If it is, just past Skum.
C	Its Druids of the Fang are the dangerous part: they first.
A	Nothing special.
Y	Easy.
S	The Druids of the Fang first, and interrupt their sleep.
B	Lord Serpentis	590		3673
W	Follow the same wing on, up along the ledges. There is one gap to jump.
C	Druids and a Venomwing near him. Keep your distance from the next pack.
A	Lightning Bolt, sleep, heal.
Y	Helpers first. Interrupt the sleep, then the heal.
H	You may be put to sleep: keep the tank high.
S	Helpers first. Interrupt the sleep, then the heal.
B	Verdan the Everliving	591		5775
W	Just past Serpentis, by the waterfall.
A	Hits very hard. Grasping Vines hold and stun everybody within 10 yards.
Y	Use a cooldown when the vines come. The healer and ranged stay far out.
H	Stay more than 10 yards away, or the vines hold you too. Big heals on the tank when they come.
S	Ranged stay far out. Melee are held by the vines now and then: normal.
B	Mutanus the Devourer	592		3654
W	Jump into the pool behind Verdan: it brings you back to the start. Talk to the Disciple of Naralex there and walk with him to the last room.
C	Everybody drinks before you talk to him. Waves of small ones come during the ritual: gather them at your feet.
A	Thundercrack stuns those near for 2 seconds, he fears one, and puts one to sleep.
Y	Hold him away from the Disciple. Pick him up at once when he rises from the water.
H	Drink before the ritual starts. He puts to sleep and fears: keep the tank high.
S	Kill the waves at the tank. Ranged stay out of the Thundercrack.
D	The Hall of Thanes	3065	13-18	F	
I	Under Ironforge. A good place to learn: few bosses and a clear way.
T	Bloodhound Runts: a disease that makes you take more damage. Have it cured.
T	Dark Iron Summoners: interrupt the summoning and kill them first.
T	Dark Iron Engineers throw dynamite. Powder kegs along the way can be shot when the dwarves stand by them.
B	Faldrim Anvilmar	3493		261306
W	Take the west corridor, through the room with the Ghostly Attendant, to the big chamber with the tomb.
C	Clear the ghosts in the room first.
A	Mind Blast, and a curse that slows {you} down.
Y	Nothing hard. Have the curse removed if somebody can.
H	Remove the curse if you can.
S	Remove the curse on the tank if you can.
B	Magmatus;Infurnus	3495		261316
W	Leave by the south-east corridor and go up the tunnel to the cavern.
C	Clear some dwarves around him first. The Summoner beside him dies first.
A	Fire in pulses around him, on everybody close.
Y	Ranged stay out. If the healer struggles, melee step out as well.
H	Stay out of the pulses. All melee take damage: ask them to step out if it is too much.
S	The Summoner first. Ranged stay out. Melee step out when the healer struggles.
B	Plunder	3494		261311
W	Up the tunnel and back into the hall. Four dwarves at the end stand by two kegs. He walks the hallway behind.
A	Knocks {you} back and charges others who are close.
Y	Your back against a wall. Pull him away from the other packs.
H	He charges those who are near: stay far out.
S	Melee behind him. Ranged stay far out: he charges those near.
B	Durgen Dirgehammer	3496		261319
W	North over the bridge with the small golems, to the Reliquary of Kings.
C	Clear the room first, or the rest joins in.
A	Two stone golems help him. Fears the whole group.
Y	Golems first. Hold him in the middle, so the fear runs into nothing. Pick him up again at once.
H	He fears the whole group. Heal the tank up when the fear ends.
S	Golems first. After the fear give the tank a moment before you hit again.
D	Ruins of Lordaeron	2999	15-22	F	
I	Six bosses, some optional. A few shortcuts are jumps: Hunters and Warlocks put their pets away before them.
T	Stone Watchers on the upper floors wake when you come near. While they turn to stone only magic hurts them.
T	Skeletal Mages: Frost Armor on themselves, dispel it. Wailing Banshees: a curse that makes you miss.
T	Ghoul Plague: slows you and lowers your damage for 30 minutes. Have it cured at once.
B	Witherfang	3353		250483
W	Down the stairs to the east. The window on the right side skips some packs. Clear the small spiders first.
A	Poison on {you}. Walks with small spiders.
Y	Pull her from far away, she can come alone. If the small ones come too, they die first.
H	Poison on the tank: cure it if you can.
S	If the small spiders come too, they die first.
B	The Baron;The Butcher	3355		250660
W	South along the left wall. At the three Ghostly Citizens turn right, into the passage west.
A	Hits everybody in front of him. A hard knock back that also stuns {you}.
Y	Your back against a wall, his face away from the group. Take him back quickly after the stun.
H	Stand behind him, never in front. A big heal when he stuns the tank.
S	Behind him, never in front. Ease off when the tank is stunned.
B	Viktor the Vile	3411	opt	256035
W	Over the broken pillar behind the Baron. Past the graveyard to the burned house. The fireplace starts it.
C	Five waves come before him and cost a lot of mana: everybody drinks first.
A	Poison, nothing else.
Y	Gather each wave quickly. He is the easy part.
H	Five waves cost mana: drink before, and don't heal small scratches.
S	Kill the waves one by one, the ones at the tank. Drink before.
B	The Abandoned	3357	opt	250631
W	The statue with glowing eyes in the courtyard past the graveyard starts it.
C	Three waves, from the corridors on both sides. If some get stuck, go and fetch them.
A	Frost Nova around himself. Drains life from {you}.
Y	Interrupt the drain. Hold the waves near the middle.
H	Three waves first. Heal whoever is drained.
S	Interrupt the drain. Ranged stay out of the Frost Nova.
B	Bjork	3412		256097
W	Through the narrow stairs, out at the far end, right, and jump through the big window. He is in the north-west.
C	Clear the undead that walk around there first.
A	A shield that stops all magic for a while.
Y	Hold him. Casters wait until the shield is gone.
S	Casters: wait while his shield stops magic, or use a wand.
B	Rath'mael	3354		250657
W	Straight south from Bjork, to the fenced graveyard.
A	Flamestrike under {you}.
Y	Interrupt it if you can. Otherwise move him out of the fire when the cast is done.
H	The fire lies under the tank: heal through it until it is left.
S	Interrupt Flamestrike. Step out of the fire.
B	Lordaeron Captain	3408	rare	255699
W	Sometimes on the west side.
A	An enemy of the Horde.
Y	Look whether he is there before you pull near him.
D	The Deadmines	36	17-26	O	
I	The way is one long line: no need to know it. Doors open with the bosses or a switch.
T	Defias Miners and Overseers patrol: wait for them. Some enemies run for help when low: slow or stun them.
T	Goblin Engineers and the Shredders: engineers first.
B	Rhahk'Zor	2741		644,274298
W	Follow the mine to the first big door.
A	Slam that knocks people down. Two helpers.
Y	Helpers first, then an easy fight.
H	He knocks people down: big heals on the tank then.
S	Helpers first.
B	Miner Johnson	3676	rare	3586
W	Sometimes in the mine tunnels off the main way.
A	Nothing special.
Y	Easy.
B	Sneed;Sneed's Shredder	2742		643,642
W	On through the mine to the Mast Room.
A	First his machine, which fears one of you. Then he jumps out himself and takes your weapon.
Y	Pick him up at once when he jumps out.
H	One of you is feared by the machine. Be ready again: Sneed himself jumps out after it.
S	Don't stop after the machine: Sneed jumps out. Let the tank grab him first.
B	Gilnid	2743		1763
W	Through the next door, down round the Foundry.
A	Goblin helpers around him.
Y	Clear the way down first, then gather the helpers.
H	The helpers may run to you: stand by the tank.
S	Helpers first.
B	Mr. Smite	2745		646
W	Shoot the door open with the cannon and go up on the ship. He stands on the way up.
C	Two pirates come when the door opens.
A	Stuns everybody twice and changes weapon each time. With the hammer he hits hardest.
Y	Take him back after each stun. Save your cooldown for the last part.
H	Everybody is stunned twice: have the tank high before it. He hits hardest with the hammer, at the end.
S	Stop hitting when he walks to his chest, until the tank has him again.
B	Captain Greenskin	2744		647
W	Up on the ship.
C	Several helpers and a patrol stand close.
A	Cleave in front, and a poison harpoon.
Y	Turn him away from the group. Helpers first.
H	Stand behind or far away. The harpoon poisons.
S	Helpers first. Never in front of him.
B	Edwin VanCleef	2747		639
W	At the cabin on the top deck.
A	Calls two Blackguards when he is hurt. Hits fast.
Y	Save your cooldown for when the guards come. Pick them up.
H	Save mana for when the two guards come.
S	When the guards come: kill them first, or finish him when he is nearly dead.
B	Cookie	2746	opt	645
W	Around the cabin on the deck.
A	A small murloc who heals himself.
Y	Easy.
S	Interrupt his heal.
D	Shadowfang Keep	33	20-30	F	
I	The way goes up through the castle, one floor after the other. Curses and stuns are common: a careful pace helps the healer.
T	Wailing Guardsman: silences the healer and casters. Kill it first or turn it away.
T	Worgen hit hard. Pull them one pack at a time, back to a cleared room.
T	Tormented Officers and the ghosts stand close: small pulls.
B	Rethilgore	2748		3914
W	In the prison, right after the start. When he dies the prisoner opens the courtyard door.
C	Two worgs and a worgen come with him.
A	Drains {you} while he holds {you}, and slows the attacks.
Y	Helpers first.
H	The tank is drained and held: steady heals.
S	Helpers first.
B	Razorclaw the Butcher	2749	opt	3886
W	In the kitchen off the courtyard. You can skip him by going up the stairs instead.
C	Clear the servants in the kitchen first.
A	Just hits hard.
Y	Easy, with the room cleared.
B	Baron Silverlaine	2750	opt	3887
W	In the dining room next to the kitchen.
C	Ghosts and worgen in the room first.
A	A curse that cuts the healing on {you} by three quarters.
Y	Interrupt it, or have the curse removed. Use a cooldown if it stays on.
H	His curse cuts your healing on the tank to a quarter: remove it, or start big heals early.
S	Interrupt the curse, or remove it from the tank at once.
B	Commander Springvale	2751		4278
W	Up through the castle to the hall full of ghosts.
C	Small pulls here: the hall is packed.
A	Stuns {you}. At 30% he becomes untouchable for a while and heals himself.
Y	Interrupt the heal when the shield is gone. Guardsmen silence: they first.
H	The tank is stunned now and then. The Guardsmen silence you: stay far from them.
S	Guardsmen first. Stop when he is untouchable, then interrupt his heal.
B	Odo the Blindwatcher	2752		4279
W	Out on the walls and up.
C	Two bats fly with him.
A	Gets angrier and hits harder the longer it takes.
Y	Interrupt the howl. Keep your cooldowns for the second half.
H	He hits harder the longer it takes: save mana for the end.
S	Interrupt the howl. The faster he dies, the better.
B	Deathsworn Captain		rare	3872
W	Sometimes on the walkway above the courtyard.
A	Cleave in front.
Y	Turn him away from the group.
H	Not in front of him.
S	Behind him.
B	Fenrus the Devourer	2753		4274
W	On to the entrance of Arugal's tower.
C	Voidwalkers appear shortly after he dies: don't sit down to drink at once.
A	A big wolf that bites hard.
Y	Use a cooldown. Then gather the Voidwalkers.
H	Don't sit down to drink when he dies: Voidwalkers come. Drink after them.
S	Stay ready when he dies: Voidwalkers come.
B	Wolf Master Nandos	2754		3927
W	Up the tower, in front of Arugal's door.
C	Four wolves. He joins when the last one dies, and calls more.
A	Not dangerous himself.
Y	Kill the wolves one by one, and be ready to grab him.
H	Wolves may run to you: go to the tank.
S	The wolves one by one, the tank's first.
B	Archmage Arugal	2755		4275
W	Through the door behind Nandos.
C	The three worgen in the room first.
A	Void Bolt hits hard and can't be interrupted. Jumps to other places and takes over one of you.
Y	Run after him when he jumps. Don't kill the friend he controls: stun or root. Step behind a corner to stop a bolt.
H	His bolts can't be stopped: keep everybody high. Follow when he jumps.
S	Never kill the friend he controls: polymorph, stun or root them. Follow when he jumps.
D	The Stockade	34	24-32	O	
I	One corridor with cells on both sides. Bosses stand in the cells.
T	Defias prisoners run for help and pull the next cell: stun or slow them when low.
T	Clear every cell as you pass it, never fight in the middle of the corridor crossing.
B	Targorr the Dread	2756		1696
W	In one of the first cells.
A	Hits fast, faster when he is low.
Y	A cooldown near the end.
H	He hits faster when low: keep mana for that.
B	Kam Deepfury	2757		1666
W	In a cell along the corridor.
A	Shield Slam.
Y	Easy.
B	Hamhock	2758		1717
W	Where the corridor splits.
A	Lightning that jumps between you, and Bloodlust on his helpers.
Y	Interrupt the lightning. Helpers first.
H	Spread out, the lightning jumps.
S	Interrupt the lightning. Helpers first, and spread out.
B	Dextren Ward	2759		1663
W	At the end of one side.
A	Fears everybody near.
Y	Clear all cells around first, so nobody runs into more.
H	Stand far out, he fears those near.
S	Ranged stay far out: he fears those near.
B	Bazil Thredd	2760		1716
W	At the end of the other side.
A	Smoke bomb that stuns everybody, and helpers.
Y	Grab the helpers before the smoke, and pick them up again after.
H	The smoke stuns everybody: have the tank high before it.
S	Helpers first, those on the healer before others.
D	Blackfathom Deeps	48	24-32	F	
I	Partly under water. Mostly one line through caves. Runners are the danger here, with Naga and murlocs close to each other.
T	Naga casters and murloc oracles heal and hit from far: go behind a corner so they come to you.
T	Murlocs run for help: stun or slow them.
B	Ghamoo-ra	2916,2761,2697		4887,201722,214468
W	Down through the first caves to the turtle's pool.
A	Tramples somebody now and then.
Y	Turn him away. Easy but long: thick shell.
H	Long: save mana.
S	Behind him. Patience, a thick shell.
B	Lady Sarevess	2915,2762,2699		4831,204068,214469
W	On past the pool, up the side.
C	Two helpers. Hold one with crowd control.
A	Lightning in a cone in front, Frost Nova, slows.
Y	Turn her away from the group. Interrupt the lightning.
H	Never in front of her.
S	Interrupt the lightning, and never stand in front. Hold one helper with crowd control if you can.
B	Gelihast;Geilhast	2914,2763,2704	opt	6243,204921,214524
W	In the murlocs' camp.
C	Pull the murlocs a few at a time, far back, before him.
A	Nets people.
Y	Click the stone behind him afterwards: it gives the group a blessing.
H	Don't forget the blessing from the stone afterwards.
S	Click the stone behind him afterwards for the blessing.
B	Lorgus Jett	2913,2764,2710		12902,207356,214525
W	On the way to the temple. He is not always in the same spot.
A	Lightning Shield hurts those who hit him.
Y	Easy.
S	Melee get hurt by his shield. Casters don't.
B	Baron Aquanis	2694	opt	12876,202699,214458
W	Appears when a Horde player with the quest takes the Fathom Stone under water.
A	Hits from far with water.
Y	Easy: just be ready when somebody clicks the stone.
S	Say so before you click the stone: that calls him.
B	Twilight Lord Kelris	2911,2766,2825		4832,209678,214526
W	In the temple, before the last room.
C	Clear the Twilight people around him first.
A	Puts people to sleep, also {you}, and hits with Mind Blast. Neither can be interrupted.
Y	Have the sleep dispelled. If you slept, taunt him back at once.
H	Dispel the sleep on the tank first. You may sleep as well: keep everybody high.
S	Clear his people first. When the tank sleeps, ease off.
B	Old Serra'kis	2912,2765	opt	4830,212159
W	Under water in the pools by the temple.
A	Bites, and you run out of air.
Y	Go up for air in good time. Easy to skip.
H	Go up for air in good time.
S	Go up for air in good time.
B	Aku'mai	2910,2767,2891		4829,213334,214527
W	Light the four braziers in the temple one at a time: each brings a wave. Then the door opens.
C	Everybody drinks between the braziers.
A	A poison cloud, and for 5 seconds at a time it attacks much faster.
Y	Interrupt the cloud, or move out. Cooldown or stun when it goes wild.
H	Stay out of the poison cloud. For 5 seconds at a time it hits very fast: big heals then.
S	Interrupt the cloud. Step out of it, and stun when it goes wild.
D	Gnomeregan	90	29-38	F	
I	Big and winding, on several floors. Stay close together and never fall down. Enemies below can be pulled from above.
T	Alarm bots call others: kill them first.
T	Mechanical ones can't be put to sleep. Leper gnomes stand in big groups: pull them back.
T	Radiation from the slimes hurts over time: have it cured.
B	Grubbis;Chomper	2768,2925	opt	7361,217280,6215,217956
W	Near the start, at the end of the first side way on the left. Talking to Blastmaster Emi Shortfuse starts it.
C	Waves of troggs come first.
A	He has a pet with him.
Y	Hold both. The pet dies first.
H	Waves first: save mana.
S	The pet first.
B	Viscous Fallout	2769,2928		7079,220007
W	Down in the Hall of Gears, among the slimes.
A	Nothing special. Frost does nothing to it.
Y	Pull it away from the irradiated ones.
S	Frost does nothing to it: mages use fire or arcane.
B	Electrocutioner 6000	2770,2927		6235,220072
W	On the platform at the top of the Launch Bay.
A	Lightning that jumps between you. Can't be interrupted.
Y	Stand as far out as you still can hit. The others spread out.
H	Far from the others: the lightning jumps.
S	Spread out: the lightning jumps.
B	Crowd Pummeler 9-60	2771,2899		6229,215728
W	In the Engineering Labs.
A	Smashes and knocks people away.
Y	Your back against a wall, and not near an edge.
H	Stay far out, not near an edge.
S	A wall behind you, not near an edge.
B	Dark Iron Ambassador		rare	6228
W	Sometimes near Tinker's Court.
A	Fireball, and calls burning helpers.
Y	Interrupt Fireball. Pick up the helpers.
H	Fireball hurts: keep everybody high.
S	Interrupt Fireball, kill the burning helpers.
B	Mekgineer Thermaplugg	2772,2940		7800,218537
W	In Tinker's Court, at the bottom.
A	Knocks {you} away and forgets {you}. Bombs walk out of the machines, more often when he is hurt.
Y	Middle of the room. Taunt after each knock. One ranged player presses the buttons on the pillars that spit bombs.
H	Stay away from bombs. Heal whoever they catch.
S	One ranged player presses the buttons on the pillars that spit bombs. Shoot bombs before they reach anybody.
D	Razorfen Kraul	47	29-38	F	
I	Paths cross over and under each other. Follow the wider way, and keep fights away from the edges.
T	Death's Head Seers and healers of the quilboars first. Interrupt their heals.
T	Many call boars or run: pull back, never forward.
B	Roogug	2773		6168
W	Up on the first paths.
C	A Death's Head Seer and a stone helper with him.
A	Lightning.
Y	Hold all. The Seer dies first.
S	The Seer first.
B	Aggem Thorncurse	2774		4424
W	On along the path, among his boars.
A	Keeps calling weak boar spirits.
Y	Stay on him, and taunt spirits off the healer.
H	Boar spirits run to you: go to the tank.
S	Kill the spirits that run to the healer.
B	Death Speaker Jargba	2775		4428
W	In the camp of the Death's Head.
C	An Acolyte and a Groundshaker beside him. Order: Acolyte, Groundshaker, then him.
A	Takes over one of you. Shadow Bolt, more when nobody is close to him.
Y	Stay close to him. Keep the Groundshaker away from the healer: it stuns. Interrupt Mana Burn.
H	The Groundshaker stuns: stay far from it. Watch who is taken over.
S	Acolyte, Groundshaker, then him. Interrupt Mana Burn. Don't hurt the friend he controls.
B	Overlord Ramtusk	2776		4420
W	Further up, in his hut.
C	Two Spearhides guard him.
A	Whirls and hits everybody near.
Y	Pull the Spearhides to you, away from the healer. Melee step out when he spins.
H	Stay far out when he spins.
S	Spearhides first. Melee step out when he spins.
B	Earthcaller Halmgar		rare	4842
W	Sometimes on a ledge after Ramtusk.
A	Lightning Bolt, a stone helper, weak totems.
Y	Interrupt the bolt.
S	Interrupt the bolt. Kill the totems when you are near.
B	Agathelos the Raging	2777		4422
W	In the pen, sealed by guards: a Seer and two Ward Guardians.
A	Hits very hard, and charges. Can play dead.
Y	Keep a potion ready. Keep hitting if he falls with health left.
H	He hits very hard: full mana and big heals.
S	Let the tank have him first. Keep hitting if he plays dead.
B	Blind Hunter		rare	4425
W	Sometimes at the end of the bat cave past Agathelos.
C	Clear the bats first.
A	Silences everybody near for 10 seconds.
Y	Keep him away from the healer and casters.
H	He silences all near for 10 seconds: stay far out, and keep the tank high.
S	Casters far out: he silences those near.
B	Charlga Razorflank	2778		4421
W	At the top, in her hut at the end of the way.
A	Lightning that jumps, and a time when nothing hurts her. She jumps back to her hut.
Y	Hold her halfway down the ramp. Run after her when she jumps.
H	Spread out, the lightning jumps. Follow when she jumps.
S	Stop when nothing hurts her. Spread out, and follow when she jumps.
D	Scarlet Monastery: Graveyard	189	30-38	O	
I	The short wing. One building, then the graveyard and the crypt.
T	Undead in the graveyard are spread out: easy to pull one group at a time.
T	Rare ghosts can walk here: Azshir, the Fallen Champion and Ironspine. They are fine one at a time.
B	Interrogator Vishas	444		3983,241770
W	In the torture chamber, soon after the start.
A	Shadow Word: Pain.
Y	Easy.
H	Dispel Shadow Word: Pain if you can.
B	Bloodmage Thalnos	2779		4543
W	Over the graveyard and down in the crypt, at the end.
A	Fire, Shadow Bolt and Frost Nova.
Y	Go behind a corner when you pull: he will come to you. Interrupt Shadow Bolt.
H	Out of the Frost Nova.
S	Interrupt Shadow Bolt.
D	Scarlet Monastery: Library	189	33-41	O	
I	Humans who heal and run for help. Interrupt, and stop the runners.
T	Scarlet monks kick casters. Chaplains heal: interrupt and kill first.
T	Dogs come in packs: hit all of them early.
B	Houndmaster Loksey	446		3974
W	In the courtyard after the cloister.
A	Three dogs, and Bloodlust.
Y	Grab the dogs before anything else: they run to the healer.
H	The dogs run to the healer first: stand right beside the tank.
S	The dogs first, those on the healer before all.
B	Arcanist Doan	447		6487,241769
W	Through the library halls, at the end. The chest behind him holds the key to Armory and Cathedral.
A	Silence, polymorph, Arcane Explosion. At half health he shields himself and then explodes.
Y	When the shield comes up, everybody runs out of the room. You too.
H	At half health he shields himself: run out of the room at once. He silences: heal early.
S	At half health he shields himself: everybody runs out of the room at once.
D	Scarlet Monastery: Armory	189	36-44	O	
I	Close halls and big packs. Pull back round corners.
T	Scarlet Defenders and Myrmidons: hit harder when low. Evokers cast fire: interrupt.
T	Runners bring the next pack: slow or stun them.
B	Herod	448		3975,240795,241768,242564,242828
W	Through the training halls, to the round room at the end.
A	Whirlwind: he spins and hits everybody hard. Charges, and gets angry when low.
Y	Everybody else walks out when he spins, and you may too. When he dies a crowd of trainees storms in: weak, gather them.
H	Heal the tank while he spins. Stay far out.
S	Walk away from him when he spins, at once. Then kill the trainees at the tank.
D	Scarlet Monastery: Cathedral	189	38-46	O	
I	The hardest wing. Clear the yard and the whole church before the last fight.
T	Monks, chaplains and wizards in packs. Healers first, always interrupt.
T	In the church everything near comes along. Pull from the door, a side at a time.
B	High Inquisitor Fairbanks	449	opt	4542
W	In a hidden room off the cathedral: a torch opens it.
A	Puts somebody to sleep, fears, heals himself.
Y	Interrupt the heal.
H	You may be put to sleep: keep the tank high.
S	Interrupt the heal.
B	High Inquisitor Whitemane;&Scarlet Commander Mograine	450		3977,3976
W	At the altar.
C	The church must be empty.
A	Mograine first. When he dies she comes, puts everybody to sleep and brings him back.
Y	Save cooldowns for after the sleep. Hold both, she dies first. Interrupt her heals.
H	She puts everybody to sleep: have the tank high when Mograine dies. She wakes him again: the hard part comes after.
S	Mograine first. When she comes she dies first, then him again. Interrupt her heals.
D	Excavation Site: Wetlands	2998	26-33	F	
I	Half outside, with wide spaces. Beasts hide in the high grass.
T	Raptors in the thicket: some are hidden, they call others and make you bleed. Clear before the boss.
T	Dragonmaw Warders: nets, and a strike that halves the healing on {you}. Thaumaturgists call fire elementals. Saboteurs throw bombs. One pack at a time.
T	Highland Spiders: poison, and a disease that slows. Have it cured.
B	Saltspine	3480		260322
W	Down the slope into the Lost Marsh.
C	Clear the marsh around and fight on dry ground.
A	Slows {you}. A dust storm that hurts and makes you miss.
Y	Healer and ranged stay away from the dust.
H	Stay out of the dust storm.
S	Ranged stay away from the dust. Stand on dry ground.
B	Shadetooth	3481		260325
W	Across the marsh to Stalker's Thicket.
C	Clear the raptors first, and fight at the edge of the thicket.
A	Fears everybody. Gets wild when low.
Y	Keep your cooldown for the end.
H	He fears everybody. Save mana: he goes wild at the end.
S	After the fear give the tank a moment.
B	Highland Horror	3644	opt	260808
W	North of the Lost Dig Site.
C	The slimes around it can be pulled first.
A	Roots everybody, heals itself.
Y	Interrupt the heal.
H	Everybody is rooted: stand where you reach all.
S	Interrupt the heal.
B	Relic Guardian	3482		260326
W	South from the dig site past the spiders. The Archival Panel by the column on the right wakes it.
A	Thunderclap, and knocks {you} back now and then.
Y	Stay away from the edge. No helpers: only you and the healer are tested.
H	Only the tank needs you.
S	Not near the edge: it knocks back.
D	City of Dalaran	2959	28-35	F	
I	Starts in the sewers, then up into the city. The Violet Hold lies to the left, the landing to the right.
T	Mindless Horror: fears you into other packs. Clear around first.
T	Necromancers call skeletons: hold those, kill the caster.
T	Mana Fiend explodes when it dies: step away. Mana Phantom: interrupt Mana Burn.
B	Atrexis the Grave Knight	3311		247126
W	In the sewers.
C	Clear the undead around without waking him.
A	Calls skeletons, and goes into a frenzy.
Y	Gather the skeletons. A cooldown in the frenzy.
H	In his frenzy the tank needs big heals.
S	Skeletons first, then him.
B	Lyn the Ignored	3310	opt	247032
W	Only with a Tome of Dalaran, on the circle in the square chamber by the sewer exit.
A	Skeletons, damage around her, and a curse of thorns on {you}.
Y	Gather the skeletons. Have the curse removed.
H	Remove the curse of thorns from the tank.
S	Skeletons first. Remove the curse if you can.
B	Mana Devourer	3300		246008
W	Left from the sewer exit, in the Violet Hold.
C	Empty the hold first: everything left joins in.
A	Drains mana from all, and drains you all the time.
Y	Hold on: it is a test for the healer.
H	Your hardest one: it drains everybody and takes mana. Full mana before, a potion ready.
S	Every second counts, the healer runs dry: use all you have. Bandage yourself.
B	Arcane Anomaly	3298		245999
W	Right from the hold, at the old landing.
A	A beam in front of it that turns.
Y	Stay behind it with the others, and move along as it turns.
H	Behind it, and move along as the beam turns.
S	Behind it, and move along as the beam turns.
B	Fel Ancient	3299		246003
W	In Runeweaver Square. Magus Fansy Goodbringer lowers the barrier.
A	Roots people and drops bad ground under them.
Y	Move him out of the bad ground. Changing form frees a druid from roots.
H	Off the bad ground at once.
S	Off the bad ground at once.
B	Arcanic Enigma			246016
W	North-east, on the Path of Renewal.
C	Two Mana Phantoms with it: they first.
A	Polymorphs people, silences all near, calls small ones.
Y	Pick up the small ones. Casters stay far out.
H	Stay far out, it silences those near. Dispel the polymorph.
S	Mana Phantoms first. Casters far out: it silences.
B	Unstable Sentinel	3302		246017
W	West through the city, in the corner of the Magus Commerce Exchange.
A	Malfunction: heavy damage all around it.
Y	You stay, the others step out. Cooldown.
H	Big heals on the tank in the malfunction. The others step out.
S	Step out when it malfunctions.
B	Shade of the Archmage	3303		246020
W	Archmage Modera on the steps of the Citadel opens the portal.
A	Slow balls that bounce round the room. When out of mana: polymorphs all of you and drinks.
Y	Watch the balls and step aside.
H	Watch the balls. Heal up when all are polymorphed.
S	Watch the balls and step aside. Interrupt its drinking if you can.
D	The Drowned City	2970	37-44	F	
I	Water in the middle, with ways round it. Swimming into the pool costs lives: a big shark lives there.
T	Naga packs fear and run for help. Pull back and look for patrols.
T	Pirates stand in big groups. Crystals explode when hit.
B	Zul'Alai			258905,270882
W	Clear the start and go up the hill.
A	A slam you can see coming: stuns for 3 seconds. At 30% he heals and hits faster.
Y	Step out of the slam. Cooldown at 30%.
H	At 30% he hits faster: save mana.
S	Out of the slam you see coming. Interrupt the heal at 30%.
B	Primeval Elemental		opt	263886,270887,273738
W	Down the stairs and left. Then dive into the southern pool, and kill the floating offerings in the round chamber.
A	Slows all, shoots water at you.
Y	Interrupt Waterbolt. Only with water breathing.
S	Interrupt Waterbolt. Water breathing on.
B	Var'Taka			258924,270883
W	Up the stairs to the naga platform.
C	Two priestesses heal him: interrupt, and kill them first.
A	Hits all in front. Pulls somebody to him.
Y	Turn him away. Click the Glowing Pearl behind him afterwards.
H	He pulls people to him: move away again.
S	The two priestesses first, interrupt their heals. Never in front of him.
B	Captain Dreadrise			260042,270884
W	Jump down to the right, back to the middle pool, and go round it clockwise to the north side.
A	Locks somebody in a bubble. Water on everybody.
Y	All hit the bubble at once. Interrupt the water. The second Glowing Pearl is under his ship.
H	Heal whoever is in the bubble.
S	Break the bubble at once, everybody. Interrupt the water.
B	Deathless Marrow			260202,269586,270885
W	With both pearls clicked the western way opens. He is at the altar.
A	Waves of naga. Each one that dies makes your group hit him harder.
Y	Gather the naga on him, Guardians first: they stun. Then all on him.
H	Waves cost mana: drink before.
S	The naga first, Guardians before others. Each one makes you hit him harder. Then all on him.
B	Min'loth the Serpent			260243,260274,267852,269466,270886
W	Far west.
A	Hits hard. At no health he becomes a serpent: poison on all, and fear.
Y	Keep a cooldown for the serpent.
H	The second part is yours: poison on all, and fear. Save mana.
S	Save your best for the serpent. After the fear give the tank a moment.
D	Razorfen Downs	129	37-46	F	
I	Undead and quilboars on a winding way up to the spiral. Curses and diseases are common.
T	Death's Head casters: interrupt, and kill first.
T	Skeletons come in crowds: weak, but gather them all.
B	Tuten'kash	2780		7355
W	In the hall with the gong. Ring it three times.
C	The first two rings bring spiders, the third the boss. Drink between.
A	Webs in front, poison and a curse.
Y	Turn him away from the group.
H	Not in front of him. Remove poison or curse if you can.
S	Behind him. Kill the spiders at the tank.
B	Mordresh Fire Eye	2782		7357
W	On the pile of bones.
A	Many weak skeletons. Fireball and Fire Nova.
Y	Gather the skeletons first, then him. Interrupt Fireball.
H	Many skeletons may run to you: stand by the tank.
S	Skeletons first, best all at once. Interrupt Fireball.
B	Glutton	2784		8567
W	He walks below the Spiral of Thorns.
A	A disease cloud around him, and gets angry when low.
Y	Turn him away. Cooldown at the end.
H	Out of the disease cloud. He hits harder at the end.
S	Ranged stay out of the cloud.
B	Ragglesnout	2783	rare	7354
W	Sometimes on the spiral.
A	Shadow Bolt, heals himself, takes over one of you.
Y	Interrupt the heal first.
H	Watch who is taken over.
S	Interrupt the heal first. Don't hurt the friend he controls.
B	Amnennar the Coldbringer	2785		7358
W	At the top of the spiral.
A	Frost Nova, knocks {you} back, calls Frost Spectres.
Y	Nothing but wall behind you. Ranged kill the spectres.
H	Far out: Frost Nova, and he knocks back.
S	Ranged kill the Frost Spectres. A wall behind you.
B	Plaguemaw the Rotting	2781	event	7356
W	Only with the escort of Belnistrasz.
C	Many come in a short time, and Belnistrasz can't be healed.
A	Easy himself.
Y	Keep them off Belnistrasz and the healer.
H	Belnistrasz can't be healed: heal who protects him.
S	Whatever goes for Belnistrasz or the healer dies first.
D	Uldaman	70	41-51	F	
I	Halls and tunnels. Two keys from the first bosses open the door to the middle.
T	Stone Stewards and guardians hit hard. Pull them one at a time.
T	Shadowforge dwarves run and cast. Jadespine Basilisks stun: turn them away, kill them early.
T	Troggs come in crowds: Geomancers first.
B	The Lost Dwarves;Baelog;Olaf	548		6906,6908
W	In the side hall: an enemy only for the Horde. The chest behind them holds the medallion.
A	Baelog shoots, Eric charges, Olaf slams with his shield.
Y	Hit all three. Order: Eric, Olaf, Baelog.
H	Three to hold: the tank needs steady heals.
S	Eric, Olaf, then Baelog.
B	Revelosh	547		6910
W	In the hall of the troggs. He has the shaft for the staff.
A	Lightning that jumps. Two weak helpers.
Y	Helpers first. Interrupt the lightning.
H	Spread out, the lightning jumps.
S	Helpers first. Interrupt the lightning.
B	Ironaya	549		7228
W	Join the shaft and the medallion, and use the staff in the map room.
A	Knocks {you} away, and smashes in front.
Y	Your back against a wall, her face away from the group.
H	Never in front of her.
S	Behind her.
B	Obsidian Sentinel	1887		7023
W	Behind her door and on.
A	Splits off two shards at two thirds and at one third.
Y	Pick up the shards: they die first.
S	The shards first, at two thirds and one third.
B	Ancient Stone Keeper	551		7206
W	Further in, on the way of the dwarves.
A	Sand storms that slow and silence.
Y	Easy. Casters far out.
H	Far out: the sand silences.
S	Casters far out: the sand silences.
B	Galgann Firehammer	552		7291
W	Among the Shadowforge.
C	Two geologists: they first.
A	Much fire, on all near, and makes {you} burn more.
Y	Turn him away. Have Amplify Flames dispelled.
H	Fire on all near: stay far out. Dispel Amplify Flames.
S	The two geologists first. Ranged far out.
B	Grimlok	553		4854
W	With the troggs, on the other side of the hall.
C	A Basilisk, a Geomancer and a Brawler with him. Hold as many as you can with crowd control.
A	Lightning and Bloodlust.
Y	Against the near wall. The Basilisk first: it stuns.
H	Many enemies: full mana. Stay by the tank.
S	Basilisk first: it stuns. Hold the others with crowd control.
B	Archaedas	554		2748
W	Through the big doors at the end. The altar wakes him.
C	Drink first: this is long.
A	Stuns all near. Stone guards wake up all the time. Four big ones at 20%.
Y	Stand near the middle, pick up what wakes. The big ones fall apart when he dies: then all on him.
H	Long: drink before. Far out, he stuns those near.
S	Guards that wake first. When the four big ones come: all on him.
D	Maraudon	349	46-55	F	
I	Purple side to the left, orange side to the right. Both meet at the falls. With the Scepter you can start at the falls.
T	Slimes and plants poison: have it cured.
T	Satyrs on the purple side hide in stealth: walk slowly.
B	Noxxion	422		13282
W	Orange side.
A	Splits into several small ones.
Y	Pull him out of the water. Pick up the small ones.
S	The small ones first, near the tank.
B	Razorlash	423		12258
W	Orange side, further in.
A	Cleave, and a bleed.
Y	Turn him away from the group.
H	The tank bleeds: steady heals.
S	Behind him.
B	Lord Vyletongue	424		12236
W	Purple side.
C	Two helpers.
A	Smoke that stuns all, then jumps away and shoots.
Y	Run after him when he jumps. He dies before the helpers.
H	The smoke stuns: have the tank high.
S	Him before the helpers. Follow when he jumps.
B	Meshlok the Harvester		rare	12237
W	Sometimes on the top of the Poison Falls. Looks like the others there.
A	War Stomp.
Y	Turn him away.
H	Far out of the War Stomp.
S	Ranged stay out of the War Stomp.
B	Celebras the Cursed	425		12225
W	Where both sides meet, at the Poison Falls.
A	Calls plants, roots people.
Y	Hold him and the plants. All on him: a dead plant only brings a new one.
S	All on him: a dead plant only brings a new one.
B	Landslide	426		12203
W	Down at Earth Song Falls. At the ramps go right, up the spiral.
A	Knocks {you} back, stuns, calls small ones.
Y	Your back against a wall. Pick up the small ones.
S	The small ones first. A wall behind you.
B	Tinkerer Gizlock	427		13601
W	At the foot of the ramp before the Princess.
A	Fire in front, bombs, shoots.
Y	Turn him away. All others stay close behind him.
H	Close behind him, not in front.
S	Close behind him, never in front.
B	Rotgrip	428	opt	13596
W	In the water under the Princess's platform.
C	Clear the hydras in the water first.
A	Bites hard and makes {you} bleed.
Y	Pull him to shallow ground. Cooldown for the bite.
H	He bites hard and makes the tank bleed: big heals.
B	Princess Theradras	429		12201
W	On the platform at the end.
A	Dust that pushes and hurts, throws rocks, fears {you}.
Y	Stand at the back of the platform. Taunt her back after the fear.
H	She fears you, and the dust hurts: keep everybody high before it.
S	After the fear give the tank a moment. Out of the dust.
D	Zul'Farrak	209	44-54	O	
I	Open sand and few walls. Clear one side at a time, and look for patrols.
T	Sandfury Blood Drinkers and Shadowcasters: interrupt, kill first. Witch doctors put down wards: kill the ward.
T	Runners bring half the city: stop them.
B	Antu'sul	595		8127
W	In the cave with the basilisks.
C	His small ones come when you go close to him.
A	Heals himself, calls many weak basilisks and totems.
Y	Gather the small ones. Kill the healing totem, interrupt the heal.
H	Many small ones: stay by the tank.
S	The healing totem at once. Interrupt the heal.
B	Theka the Martyr	596		7272
W	By the scarabs near the outer wall.
A	A plague. Turns into a beetle that weapons can't hurt.
Y	Just hold him. Casters do the work as a beetle.
H	Cure the plague if you can.
S	As a beetle weapons can't hurt him: melee wait, casters go on.
B	Witch Doctor Zum'rah	597		7271,220076
W	In the graveyard.
C	Going near him makes him hostile. Don't click the graves.
A	Shadow Bolts and zombies.
Y	Interrupt. Pick up the zombies.
H	Zombies may run to you: go to the tank.
S	Interrupt. Don't click the graves.
B	Nekrum Gutchewer	598		7796
W	On the pyramid: kill the executioner on top, and open the cages. Waves come up the stairs.
C	Stay on the stairs with the prisoners and drink whenever you can.
A	He comes with Sezz'ziz after the waves.
Y	Hold him while the group kills Sezz'ziz.
H	Waves before: drink when you can.
S	Sezz'ziz first, then him.
B	Shadowpriest Sezz'ziz	599		7275
W	At the foot of the pyramid, with Nekrum.
A	Heals, fears all.
Y	He dies first. Interrupt the heals.
H	She fears all: keep the tank high.
S	She dies first. Interrupt every heal.
B	Chief Ukorz Sandscalp	600		7267
W	Weegli blows the door open, or somebody has the key.
C	Ruuzlu stands beside him.
A	Cleave. Very angry when low.
Y	Turn both away. Ruuzlu first, cooldown at the end.
H	He hits very hard when low: save mana.
S	Ruuzlu first. Behind both of them.
B	Hydromancer Velratha	593		7795
W	By the holy pool.
A	Water that hits all, and heals.
Y	Interrupt the heal.
H	Water hits everybody.
S	Interrupt the heal.
B	Gahz'rilla	594	opt	7273
W	The Mallet of Zul'Farrak on the gong at the pool.
A	Throws all into the air, freezes one, hits hard.
Y	Your back to the wall at the pool. The healer far out.
H	Far out. She hits hard and freezes one.
S	Ranged far out. Melee: the wall at your back.
D	Krol'dok Stronghold	3039	40-47	F	
I	Far more enemies than you need. Follow the road, and choose which packs you leave alone.
T	Twilight Peons run for help: slow and kill them fast.
T	Twilight Grunts spin: others step out. Lieutenants take your weapon. Outriders root you and shoot.
T	Krol'dok Centurions: a strike that halves the healing on {you}. One at a time.
B	Slavecrusher Grox			258966
W	Along the paved road, right, and down into the quarry.
C	Wait until he has walked away, clear a place, then pull.
A	Calls prisoners, and stuns {you} now and then.
Y	Gather the prisoners.
H	Prisoners may run to you: go to the tank.
S	The prisoners first.
B	Twilight Commander Zarmok			258972
W	Out of the quarry, on along the road, down into the camp.
C	Clear a place while he is away from it. Pull from the wall on the left.
A	Spins and makes all bleed. Charges somebody.
Y	Take him back after a charge. The gate opens when he dies.
H	All bleed when he spins: heal the group.
S	Step out when he spins. Wait until the tank has him after a charge.
B	War Handler Ashka			259281
W	Through the gate, in the wolf pen.
C	Clear the peons round about: her fear sends you there.
A	Two wolves, which she sends at people. Fears all.
Y	Wolves first.
H	Wolves may come at you. She fears all.
S	Wolves first, those on the healer before all.
B	Nar'gurk			258964
W	Past the smith and take the left ways, up to the summoning circle.
C	His warlocks and curseweavers first.
A	Heavy damage on all. Takes over one of you.
Y	Stun or hurt the friend he controls to free them.
H	The hard one for healers: damage on everybody. Full mana before.
S	Warlocks and curseweavers first. Stun the friend he controls, or hurt them a little to free them.
B	Bossman Toof			264773
W	Back a bit, on the main road round the houses to the two bridges. The Centurions on the first bridge start it.
A	Sends brutes in pairs, then fights with two shamans.
Y	Pick up each pair. Let the healer drink when it is calm.
H	Drink between the pairs.
S	The brutes at the tank first, then the shamans: interrupt them.
B	Overlord Mugg			258968
W	The house at the very end of the road.
C	Two Centurions: hold or kill them first.
A	Jumps on people. Takes a stronger weapon each time he is hurt.
Y	Run after his jumps. Cooldowns at the end.
H	He jumps on people: heal whoever he lands on. He hits harder and harder.
S	Centurions first. Wait for the tank when he jumps.
D	Sunken Temple	109	50-60	O	
I	A round temple on three floors. Three parts: the balconies, the pit below, and the dragons at the end.
T	Atal'ai priests and witch doctors heal and hex: interrupt, kill first.
T	Dragons sleep and breathe: turn them away. Clear all whelps before you stand still.
B	Atal'alarion	2952,2814,3582	opt	8580,218624
W	In the pit at the bottom. The six statues must be touched in the right order.
A	Throws you into the air. Pillars fall.
Y	Your back against a wall.
H	Look out for the pillars.
S	A wall behind you. Look out for the pillars.
B	Atal'ai Defenders;Zolo;Gasher;Loro;Hukku;Zul'Lor;Mijan	2954		5712,221639,221836,5713,221637,221759,223588,5714,221638,221834,5715,218922,221833,223586,5716,221640,221837,5717,218868,221835,223587
W	Six trolls on the balconies all round. All must die to open the way to the prophet.
A	Each has a trick: Mijan heals, Hukku calls demons, Zolo uses totems, Loro has thorns.
Y	Easy one at a time, with the packs around cleared.
S	Mijan: interrupt the heals. Zolo: his totems. Loro: melee get hurt by the thorns.
B	Jammal'an the Prophet;&Ogom the Wretched	488,2957,3589		5710,218721,5711,218718
W	Behind the green barrier.
C	Ogom stands with him: he dies first.
A	Fire, heals, and takes over one of you.
Y	Hold him near you. Interrupt the heal.
H	Watch who is taken over.
S	Ogom first. Interrupt the heal. Don't hurt the friend he controls.
B	Avatar of Hakkar	492,2956,3583	opt	8443,221394
W	A quest event in the round hall: the egg starts it. Blood from the keepers puts out the flames.
C	Waves without end: gather and stay calm.
A	Takes over people, silences.
Y	Pick up the Avatar when he appears.
H	Waves without end: save mana, small heals.
S	Kill the waves at the tank. Interrupt what you can.
B	Dreamscythe;&Weaver	486,487,2955,3588,3587		5721,220833,5720,220864,232380
W	In the dragon hall. The two fly round together.
A	Breath in front, wings that knock back.
Y	Turn both away from the group.
H	Never in front or right behind: stand at the side.
S	At the side: breath in front, wings behind.
B	Morphaz;&Hazzas	490,491,2958,3586,3585		5719,221942,5722,221943
W	Further into the dragon part, in front of Eranikus.
A	Breath, wings.
Y	Turn both away. One at a time.
H	Stand at the side, not in front.
S	One at a time, from the side.
B	Shade of Eranikus	493,2959,3584		5709,218571
W	In the last chamber.
C	Clear all dragons in the room before.
A	Puts {you} to sleep for long, a breath, War Stomp.
Y	Somebody else must take him while you sleep. Taunt him back.
H	The tank sleeps for long: dispel, or heal who has him then.
S	From the side. When the tank sleeps, ease off until somebody has him.
D	Alcaz Prison	2994	50-60	F	
I	Everything starts from the entrance: straight on, left, then right with the key.
T	Strashaz Enchantress: interrupt Polymorph.
T	Strashaz Soldier charges those who stand far away.
T	Slavering Hound: diseases that pile up. Have them cured.
B	Tidemistress Ca'zass			255997
W	Straight ahead, to the end of the main corridor.
C	Two Enchantresses: they first.
A	Frost on all, Polymorph, and Blizzard on the ground.
Y	Interrupt Polymorph. Move her out of the Blizzard.
H	Out of the Blizzard. Dispel Polymorph.
S	Enchantresses first. Interrupt Polymorph, and out of the Blizzard.
B	Overseer Wrex			255391
W	Back to the entrance and left, to the round room with three cells.
C	He walks around and wakes everything. Wait until he is away, clear the cells, then pull him alone.
A	Nothing special. He has the keys to the right side.
Y	Easy when he is alone.
B	Katerina the Cleaner			257016
W	Back and right: down the passage on the left, the stairs on the left, left again through Maximum Security, then the room on the right.
C	Two priests with her: they first.
A	Jumps behind people and stabs.
Y	Keep hitting her. Little damage.
H	She jumps behind people: heal whoever she stabs.
S	The two priests first.
B	Zarla Ober;Blazeroar			255707,*255702
W	On past Katerina's room to the biggest chamber.
A	Fire. When low she becomes a dragon: fire breath and fear.
Y	Turn the dragon away at once.
H	She becomes a dragon when low: fire and fear. Save mana.
S	When she turns into a dragon get out of the front.
B	The Questioner			256236
W	The barred door on the right from the entrance. Take him on the way out.
C	Helpers around him first.
A	Drains life.
Y	Interrupt the drain.
H	Heal whoever is drained.
S	Helpers first. Interrupt the drain.
D	Blackrock Depths	230	52-60	O	
I	Huge: nobody does it all in one go. Ask what the group is here for. For the Emperor somebody needs the Shadowforge Key.
T	Anvilrage packs: the Medic and Marshal types heal and call. Interrupt, kill first.
T	Fireguards and golems hit hard. In the Lyceum the crowd never ends: run to the torches, stay together.
B	High Interrogator Gerstahn	227	opt	9018
W	In the prison cells near the start.
A	Shadow Word: Pain, mana burn, fear, shield.
Y	Clear the cells near first.
H	She burns your mana: stay far out.
S	Interrupt Mana Burn.
B	Lord Roccor	228	opt	9025
W	Walks the way toward the Ring of Law.
A	Earth and flame shocks.
Y	Interrupt when you can.
S	Interrupt when you can.
B	Houndmaster Grebmar	229	opt	9319
W	On the way to the Ring of Law.
A	Dogs around him.
Y	Hit all the dogs first.
H	Dogs may run to you: stand by the tank.
S	The dogs first.
B	Ring of Law	230		
W	Walk into the middle of the arena, the gate opens.
C	Drink first.
A	A wave of beasts, then one boss out of six.
Y	Your back to the wall. Gather the beasts.
H	Drink first. Stay by the tank when the beasts come.
S	The beasts at the tank first, then the boss.
B	Pyromancer Loregrain	231	opt	9024
W	Past the arena.
A	Fire.
Y	Interrupt.
S	Interrupt.
B	Lord Incendius	232	opt	9017
W	On the platform over the lava, at the Black Anvil.
A	Fire on all, knocks you off.
Y	Your back against the anvil, never an edge.
H	Fire on everybody. Never near an edge.
S	Never near an edge: he knocks you off.
B	Fineous Darkvire	234	opt	9056
W	In the Hall of Crafting.
A	Hits like a paladin, heals.
Y	Interrupt the heal.
S	Interrupt the heal.
B	Warder Stilgiss;&Verek	233	opt	9041,9042
W	In front of the vault.
A	Frost, with his dog Verek.
Y	Hold both. The mage first.
S	The mage first, then the dog.
B	The Vault;Watchman Doomgrip	2791	opt	9476
W	In the vault, when the chests are opened.
A	Golems and Doomgrip.
Y	Gather all.
H	Many at once: steady heals.
S	One at a time, the tank's target.
B	Bael'Gar	235	opt	9016
W	At the big door toward the East Garrison.
A	Fire, and small ones split from him.
Y	Turn him away.
H	Not in front.
S	Behind him. The small ones when they split off.
B	General Angerforge	236		9033
W	In the West Garrison, at the end.
C	Clear the whole room, far back.
A	Gets angry when low and calls many helpers.
Y	Cooldown at 30%. Gather the helpers, he dies first.
H	At 30% many helpers come: save mana.
S	At 30%: all on him, he dies first.
B	Golem Lord Argelmach	237		8983
W	In the Manufactory.
C	His golems are linked to him: clear the hall first.
A	Lightning that jumps, two golems.
Y	Interrupt. Hold the golems.
H	Spread out, the lightning jumps.
S	Interrupt the lightning, and spread out.
B	Hurley Blackbreath	238	opt	9537
W	Grim Guzzler: break the kegs in the back.
A	Breath in front, drunk rage.
Y	Turn him away.
H	Never in front.
S	Behind him.
B	Phalanx	239	opt	9502
W	Grim Guzzler, by the back door.
A	Thunderclap, fire.
Y	Your back against a wall.
B	Ribbly Screwspigot	240	opt	9543
W	Grim Guzzler, at the bar.
A	His gang attacks with him.
Y	Hold the gang.
H	A whole gang: stay by the tank.
S	One at a time, the tank's target.
B	Plugger Spazzring	241	opt	9499
W	Behind the bar.
C	Hitting him angers the whole bar.
A	Curses, Shadow Bolt.
Y	Interrupt.
S	Interrupt. Don't hit anybody else in the bar.
B	Ambassador Flamelash	242		9156
W	Out at the back of the bar, over the bridge.
A	Burning spirits walk to him and make him stronger.
Y	Hold him in the middle. The others kill the spirits.
H	The more spirits reach him, the harder he hits.
S	The burning spirits before they reach him: that is your whole job.
B	The Seven	243		
W	The tomb after Flamelash. Talking to Doom'rel starts it.
C	Seven dwarves, one after the other, with little time between.
A	All sorts: Doom'rel, the last, calls demons.
Y	Pick up each as he wakes. Save cooldowns for the last two.
H	Little time between: drink whenever you can, save mana for the last two.
S	One after the other. Demons of the last one: hold them or kill him fast.
B	Magmus	244		9938
W	After the Lyceum: two torch bearers must die at the same time.
A	Stomps and stuns. The statues in the hall breathe fire.
Y	Stay out of the fire of the statues.
H	Out of the fire of the statues.
S	Out of the fire of the statues.
B	Emperor Dagran Thaurissan;&Princess Moira Bronzebeard	2790,2789		9019,8929
W	In the throne room behind Magmus.
A	He hits hard and stuns. She heals him.
Y	Hold him away from her. Interrupt her heals. For the quest she must live.
H	He hits hard and stuns the tank.
S	All on him. Interrupt her heals, and don't kill her if you are here for the quest.
D	Lower Blackrock Spire	229	55-60	O	
I	Bridges and edges everywhere. Everybody behind the tank, and the tank walks slowly.
T	Every tribe has healers and runners. Interrupt, stop the runner.
T	Scouts and patrols on the bridges: wait. Look down before you pull near an edge.
B	Highlord Omokk	267		9196
W	Among the ogres, up the first way.
A	Knocks {you} away, hits hard.
Y	Your back against a wall.
S	A wall behind you.
B	Shadow Hunter Vosh'gajin	268		9236
W	Down with the Smolderthorn trolls.
A	Curses, turns one into a frog, cleave.
Y	Turn her away. Interrupt Hex.
H	Remove curses. A frog can't heal: have the tank high.
S	Interrupt Hex. Behind her.
B	War Master Voone	269		9237
W	Deeper with the trolls.
A	Kicks, uppercut, throws axes.
Y	Your back against a wall.
S	A wall behind you.
B	Mother Smolderweb	270		10596
W	In the spider caves below.
A	Poison, webs, stuns.
Y	Clear the small spiders first.
H	Cure the poison. You may be webbed: keep the tank high.
B	Urok Doomhowl	271	opt	10584
W	An event with waves at his pile. Only if the group wants it.
A	Waves of ogres first.
Y	Gather them quickly.
H	Waves: save mana.
S	The ogres at the tank, one at a time.
B	Quartermaster Zigris	272	opt	9736
W	In the orc camp above the spiders.
A	Shoots, stuns, drinks potions.
Y	Go behind a corner so he comes.
H	He shoots: heal whoever he hits.
B	Halycon	274		10220
W	In the worg den.
A	Bites. When she dies Gizrul comes.
Y	Don't rest: be ready for the next one.
H	Don't sit down when she dies: the next one comes.
S	Stay ready: the next one comes at once.
B	Gizrul the Slavener	273		10268
W	Comes when Halycon dies.
A	Bites hard, a disease.
Y	Cooldown if the healer is low on mana.
H	He bites hard. Cure the disease if you can.
B	Overlord Wyrmthalak	275		9568
W	At the end of the upper way.
A	Breath-like blast in front, helpers at half health.
Y	Turn him away. Pick up the two helpers.
H	Not in front. Two helpers at half health may come to you.
S	Never in front. The two helpers at half health: first.
D	Upper Blackrock Spire	229	58-60	O	
I	Often done with more than five. Somebody must be able to open the door at the start.
T	Rookery eggs: walk round them, each one broken brings whelps.
T	Blackhand packs: the Summoner and the Iron Guards. Summoner first.
B	Pyroguard Emberseer	3062		9816
W	After the seven rooms: use the altar.
C	His jailers first, all at once.
A	Fire on all.
Y	Hold him in the middle.
H	Fire on everybody: heal the group.
S	The jailers all at once.
B	Solakar Flamewreath		opt	10264
W	In the rookery, if somebody touches the Father Flame.
A	Waves of whelps and guards first.
Y	Gather each wave at the door.
H	Whelps may run to you: stand by the tank.
S	The whelps at the tank first.
B	Warchief Rend Blackhand;&Gyth	3063		10429,10339
W	In the arena.
C	Waves of dragonkin come first.
A	First his dragon Gyth with him on it, then he jumps down. Whirlwind, cleave.
Y	Turn both away. Others step out of the Whirlwind.
H	Far out of the Whirlwind, not in front.
S	Out of the Whirlwind. Behind the dragon, not in front.
B	The Beast	3068		10430
W	In the hall after the arena.
A	Fears, charges, fire on one.
Y	Your back against a wall. Taunt after the fear.
H	He fears and charges. One gets fire: heal them at once.
S	A wall behind you. After the fear give the tank a moment.
B	General Drakkisath	3069		10363
W	At the end, down the ramp.
C	Two elite guards beside him: another tank or crowd control.
A	Holds {you} in fire, cleave.
Y	Turn him away. Somebody must take over when you are held.
H	Fire holds one: big heals. Not in front.
S	The guards as agreed. Behind him.
B	Lord Valthalak	3070	opt	16042
W	Only with the item from his quest.
A	A test for good gear.
Y	Agree on it first.
D	Scholomance	289	58-60	O	
I	Down through a school of the undead, then six rooms, each with a teacher. All must die for the last one.
T	Risen and Dark casters: interrupt, use crowd control. Necromancers fear and put up shields.
T	Corpses explode or poison: move out of green clouds.
B	Kirtonos	2805	opt	
W	On the porch, only with the blood for the brazier.
A	Flies, fire and shadow, takes over one of you.
Y	Interrupt.
S	Interrupt. Don't hurt the friend he controls.
B	Jandice Barov	2804		10503
W	Down to the left early on.
A	Makes many false copies of herself. A curse of blood.
Y	Hit the copies: the real one hurts more. Pick her up again.
H	Remove the curse of blood.
S	Hit the copies till you find the real one. Remove the curse if you can.
B	Rattlegore	2811		11622
W	At the bottom of the bone pit.
A	Knocks away, stomps.
Y	Your back against a wall.
H	Far out of the stomp.
S	A wall behind you.
B	Marduk Blackpool;&Vectus	2809,2813	opt	10433,10432
W	On the stage in the viewing room.
C	Clear the students first, or don't touch them at all.
A	Vectus burns all, Marduk hits {you}.
Y	Hold both.
H	Vectus burns everybody: heal the group.
S	One at a time, the tank's target.
B	Ras Frostwhisperer	2810	opt	
W	In the ice room beside.
A	Frost, fear, freezes you.
Y	Clear the room first.
H	He freezes and fears: keep everybody high.
S	Interrupt Frostbolt if you can.
B	Instructor Malicia	2803		10505
W	One of the six rooms.
A	Curses all, calls for more damage.
Y	Easy.
H	Remove curses.
S	Remove curses if you can.
B	Doctor Theolen Krastinov	2802		11261
W	One of the six rooms.
A	Bleeds hard, frenzy when low.
Y	Cooldown at the end.
H	The tank bleeds hard, worse at the end: save mana.
S	Finish him fast when he is low.
B	Lorekeeper Polkelt	2808		10901
W	One of the six rooms.
A	Disease that hurts armour, a poison bolt.
Y	Clear the small ones first.
H	Cure the disease.
S	The small ones first.
B	The Ravenian	2812		10507
W	One of the six rooms.
A	Cleave, knocks away.
Y	Turn him away, a wall behind you.
S	Behind him, never in front.
B	Lord Alexei Barov	2807		10504
W	One of the six rooms.
A	Burns, a cloud of shadow around him.
Y	The others stay out.
H	Stay out of the shadow cloud.
S	Stay out of the shadow cloud.
B	Lady Illucia Barov	2806		10502
W	One of the six rooms.
A	Fears one, takes over one, silences.
Y	Dispel.
H	Dispel. She silences and takes people over.
S	Don't hurt the friend she controls.
B	Darkmaster Gandling	2801		1853
W	In the middle, when all six are dead.
C	Clear the rooms well: he sends people there.
A	Sends one of you into a side room with skeletons.
Y	Fight your way out and take him back. Don't chase: stay in the middle.
H	One of you is sent away: if it is the tank, heal who has him.
S	Sent away? Fight your way out and come back.
D	Stratholme: Living Side	329	58-60	O	
I	Streets with gates, then the Scarlet bastion. Rats and gates can shut you in: stay together.
T	Scarlet priests and mages: interrupt, crowd control.
T	Ghosts in the streets: Shades and Banshees curse. Skeletons in crowds: gather.
B	Hearthsinger Forresten	473	opt	10558
W	In the streets, in one of a few places.
A	Puts people to sleep, shoots.
Y	Go behind a corner.
H	You may be put to sleep: keep everybody high.
S	Interrupt the sleep if you can.
B	Timmy the Cruel	474		10808
W	In the yard before the bastion: he comes when the guards are dead.
A	Hits fast, gets angry.
Y	Cooldown.
H	He hits very fast: big heals.
B	Malor the Zealous	476	opt	11032
W	First hall of the bastion, to the side.
A	Hits hard, heals once.
Y	Interrupt.
S	Interrupt the heal.
B	Cannon Master Willey	475		10997
W	In the cannon room.
A	Knocks away, shoots. Riflemen come all the time.
Y	A wall behind you. One player uses the cannon at them.
H	Riflemen shoot the group: heal all.
S	One uses the cannon at the riflemen, the others go on.
B	Archivist Galford	477		10811
W	In the archive.
A	Fire on all.
Y	Easy.
H	Fire on everybody.
B	Balnazzar	478		10813,218616,235843,240811,241492,278370
W	The last hall. He looks like the Grand Crusader first.
A	First a knight who shields and hits. At 40% the demon: fear, sleep, takes over people.
Y	Pick him up again when he changes. Dispel the sleep.
H	At 40% the demon: dispel the sleep, he takes people over.
S	At 40% wait until the tank has the demon.
D	Stratholme: Undead Side	329	58-60	O	
I	By the service gate. Three towers, then the slaughter yard, then the Baron. Some groups run it on time, for a quest: say no if that is too fast for you.
T	Crypt Crawlers web, Gargoyles shoot from the air: go behind a corner.
T	Plague Ghouls and thuzadins: Necromancers and Acolytes first.
B	Baroness Anastari	479		10436
W	First tower.
A	Takes over one of you, silences.
Y	Hurt the friend to half to free them.
H	She silences and takes people over.
S	Hurt the friend she controls to half, that frees them. Not to death.
B	Nerub'enkan	480		10437
W	Second tower.
A	Webs {you}, calls bugs.
Y	Pick up the bugs.
H	The tank is webbed: keep him high.
S	The bugs first.
B	Maleki the Pallid	481		10438
W	Third tower.
A	Frost Bolts, freezes one, drains.
Y	Interrupt.
S	Interrupt the bolts and the drain.
B	Magistrate Barthilas	482		10435
W	Runs to the slaughter yard when he sees you.
A	Hits harder the longer it takes. Knocks away.
Y	Your back against a wall.
H	He hits harder the longer it takes: save mana.
S	As fast as you can. A wall behind you.
B	Ramstein the Gorger	483		10439
W	In the slaughter yard, after the abominations.
A	Stuns and hits very hard. When he dies a crowd of small undead comes, then five guards.
Y	Cooldown. Then gather the crowd in the doorway, so that nobody is reached from behind.
H	The hardest hits here: big heals. Then stand behind the tank in the doorway.
S	Behind the tank in the doorway when the crowd comes: hit them all.
B	Baron Rivendare	484		10440
W	In the big hall behind the yard.
A	Shadow damage on all, cleave, calls skeletons and uses them to heal.
Y	Turn him away. Others kill the skeletons.
H	Shadow on everybody near him: stay out.
S	The skeletons at once: he uses them to heal. Never in front.
D	Dire Maul: East	429	54-60	O	
I	Plants and satyrs. Pusillin the imp runs with the key: follow him if the group wants it.
T	Wildspawn satyrs hide: walk slowly. Hellcallers rain fire: interrupt.
T	Warpwood trees: crushers hit hard, a few at a time. Lashers in crowds are weak.
B	Pusillin	2792	opt	14354
W	Runs away several times, then fights at the end.
A	Fire, small imps.
Y	Easy.
B	Zevrim Thornhoof	343		11490
W	Down the ramp in the satyr part.
A	Hits hard, picks a victim for the altar.
Y	Hold him.
H	He picks a victim for the altar: big heals on them.
B	Hydrospawn	344		13280
W	In the water below.
A	Knocks up, small water ones.
Y	Pick up the small ones.
S	The small ones first.
B	Lethtendris	345		14327
W	Up in the web by the bridge.
A	Shadow and fire, with her imp Pimgib.
Y	Interrupt. The imp first.
S	The imp first. Interrupt.
B	Alzzin the Wildshaper	346		11492
W	When Ironbark opens the door, at the end.
A	Changes shape: a wolf bites, a tree slows and has thorns. Small ones late in the fight.
Y	Dispel his thorns. Pick up the small ones.
H	The wolf bites hard. Dispel his thorns.
S	Melee wait while he has thorns. The small ones at the end.
D	Dire Maul: West	429	56-60	O	
I	Ghosts of elves and trees. Five pylons must be shut down for the demon: their guards first.
T	Ghosts fear and burn mana. Eldreth casters: interrupt.
T	Arcane elementals guard the pylons: arcane damage on all.
B	Tendris Warpwood	350	opt	11489
W	On the first ramp among the trees.
C	All ancient trees near join him: clear them first.
A	Roots, stomps.
Y	A long fight. Cooldown.
H	Long: save mana. You are rooted: stand where you reach all.
S	Patience.
B	Illyanna Ravenoak	347		11488
W	Upper hall. With her bear Ferra.
A	Shoots many, and the bear charges.
Y	Go behind a corner. Hold both.
H	She shoots many at once: heal the group.
B	Magister Kalendris	348		11487
W	Further in the upper halls.
A	Shadow, takes over one.
Y	Interrupt.
S	Interrupt. Don't hurt the friend he controls.
B	Tsu'zee	2794	rare	11467
W	Sometimes in the halls outside.
A	Jumps behind, stuns.
Y	Easy.
B	Immol'thar	349		11496
W	In the middle, when the five pylons are off.
A	Eyes appear and people are moved to him. Tramples.
Y	Turn him away. Others kill the eyes.
H	People are moved to him: heal them, and get out again.
S	The eyes at once. Get away from him when you are moved there.
B	Prince Tortheldrin	361		11486
W	In the library, when Immol'thar is dead.
C	His guards die with the demon.
A	Whirlwind, Thrash, arcane blast.
Y	Cooldown. Others out of the Whirlwind.
H	He hits very hard. Stay out of the Whirlwind.
S	Out of the Whirlwind.
D	Dire Maul: North	429	56-60	O	
I	Ogres. Leave the guards alive for the tribute and the chest is better: agree on it before you start.
T	Ogre packs with mages: Mage-Lords first, interrupt.
T	Mastiffs smell people in stealth. Patrols are long: wait.
B	Guard Mol'dar	362	opt	14326
W	In the first yard.
A	Shield, knocks away, charge.
Y	A wall behind you.
S	A wall behind you.
B	Stomper Kreeg	363	opt	14322
W	In the side yard.
A	Drunk: Whirlwind, breath.
Y	Others stay out.
H	Far out of the Whirlwind.
S	Out of the Whirlwind.
B	Guard Fengus	364	opt	14321
W	On the ramp to the upper floor.
A	Shield, knocks away.
Y	A wall behind you.
S	A wall behind you.
B	Guard Slip'kik	365	opt	14323
W	In the hall inside.
A	Shield, knocks away.
Y	A wall behind you. A trap can freeze him instead.
S	A wall behind you.
B	Captain Kromcrush	366	opt	14325
W	On the stairs to the King.
A	Fears, calls two helpers when low.
Y	Pick up the helpers.
H	He fears. Two helpers when he is low: save mana.
S	The two helpers when they come.
B	King Gordok;&Cho'Rush the Observer	368,367		11501,14324
W	At the end.
A	The King hits very hard and charges. Cho'Rush heals or casts.
Y	Hold the King away. Cho'Rush: interrupt. For the tribute he must live.
H	The King hits very hard: big heals.
S	The King only, if you want the tribute. Interrupt Cho'Rush.
D	Blackmaw Hold	2974	55-60	F	
I	Outside first, then in over the bridge. Fear is common: a Shaman or Priest helps much.
T	Bloated Grizzly explodes when it dies: step away, have the disease cured.
T	Legashi Plaguebringer calls rats and can't be interrupted: kill first.
T	Nets and fear: clear a wide place before you pull.
B	Impaan the Imprisoner			247206
W	East, and up the spiral path to Defiled Peak.
C	Clear a wide place.
A	Calls imps: nearly nothing hurts him while they live. Fears all.
Y	Gather the imps. They die first.
H	He fears all: keep the tank high.
S	The imps first: he can hardly be hurt while they live.
B	Withermaw			247195
W	Back to the main way and east, to the Festering Grotto.
A	Maggots all the time, fear, diseases.
Y	Pick up the maggots.
H	Cure diseases. Maggots may run to you.
S	The maggots, those on the healer first.
B	Bonesnout the Unbroken			247198
W	A bit south-east of the grotto, down in the thicket.
C	Four Ritualists protect him: each one dead makes him weaker.
A	Stomps and stuns all near.
Y	Ritualists first. Healer far out.
H	Far out: he stuns all near.
S	The four Ritualists first. Ranged far out.
B	Unbound Spirit			247231
W	Over the hanging bridge into the hold. Left, over the hollow tree, then south. Elder Bramblesnap starts it.
A	Three totems must be cleansed and broken while spirit beasts attack.
Y	Gather the beasts and leave the totems to the others.
H	Heal who works on the totems.
S	Cleanse and break the three totems, the tank holds the beasts.
B	Elder Shaman Bloodmane			247209
W	Back, then north-east with the wall on your right, to the wide chamber.
C	The Devotees first.
A	Two spirit wolves, and lightning that jumps.
Y	Interrupt the lightning. Hold the wolves.
H	Spread out, the lightning jumps.
S	Devotees first, then the wolves. Interrupt the lightning.
B	Blackmaw Behemoth;&Clawbert			247207,247996
W	Out on the far side and north, up the ramp, then right.
A	Clawbert heals the big one to full, and that can't be stopped. Alone, the Behemoth stuns all with a roar.
Y	Hold the Behemoth, everybody kills Clawbert first. Then interrupt the roars.
H	The roar stuns everybody: have the tank high.
S	Clawbert first: he heals the big one to full. Then interrupt the roars.
B	Varrox Bleakhoof			247234
W	Jump into the glittering hole behind the Behemoth.
A	Pulls one of you to him, who explodes and leaves bad ground.
Y	Keep moving him away from the bad ground.
H	Heal whoever he pulls to him.
S	Pulled to him? Run away from the others: you explode. Off the bad ground.
D	The Shaper's Terrace	0	58-60	F	Shaper's Terrace;Shapers Terrace
I	A crater. Any order works, this is a round clockwise. Four panels each want 15 crystals of their colour, and then the last boss wakes.
T	Raptors along the dirt path, fire elementals on the mountain: clear before the boss.
T	Stone Guardians stand by the middle.
B	Cinder			261974
W	Jump into the pond, go west along the crater, up the mountain path. Red panel, 15 red crystals.
C	The fire elementals on the path first.
A	Fire.
Y	Simple once the path is empty.
B	Titanosaur			253201
W	Down again and into the crater, on the wide road.
C	Clear all around: extra ones can ruin it.
A	Fears all.
Y	Taunt it back after the fear.
H	It fears all: keep the tank high.
S	After the fear give the tank a moment.
B	Snowtalon			262297
W	North past the blue crystals. The cave behind the left waterfall, blue panel.
A	Frost Nova, and cold in front.
Y	Turn it away from the group.
H	Not in front, and far out of the Frost Nova.
S	Behind it.
B	Tor'Rel;&Izha'Rel			*261811,*253218
W	The main road east, then the dirt path up.
A	One of fire, one of ice with Frost Armor.
Y	Hold both. Tor'Rel, the fire one, first.
H	Two to hold: steady heals.
S	Tor'Rel first, the one of fire.
B	Vitrix			272561
W	Through the gate in the mountain near the raptors. Green panel in the cave.
A	Poison on {you}, and heavy damage round about.
Y	Cooldown. The others out when they can.
H	Heavy damage all around it: stay out. Cure the poison.
S	Ranged far out. Melee out when you can.
B	Direhorn Matriarch			262127
W	On along the dirt path to the eastern edge.
C	The others near first.
A	Hits with the tail behind her, charges somebody.
Y	Nobody straight behind her. Take her back after a charge.
H	Never behind her. Heal whoever she charges.
S	At her side: her tail hits behind her.
B	Thunderhoof			261812
W	Round the crater, through the narrow way by the lake. Don't fall: you would leave the dungeon.
A	Lightning.
Y	Interrupt all you can.
S	Interrupt all you can.
B	Venomridge			261813
W	South of the big crystal, in the tar pits.
A	Poison on all.
Y	Hold it, the healer has the work.
H	Poison on everybody: this one is yours. Full mana before.
S	Kill it fast, the poison never stops. Cure poison if you can.
B	Bolt			262081
W	Right behind Venomridge. Yellow panel.
A	Lightning that jumps between people.
Y	Others spread out.
H	Far from the others: the lightning jumps.
S	Spread out: the lightning jumps.
B	Nanaya			261809
W	Back to the pillar in the middle and use the Titan panel, when all four are on.
A	Takes power from the crystals and changes her damage. Stuns all near.
Y	Cooldown when she changes. The healer far out.
H	Far out: she stuns those near.
S	Ranged far out: she stuns those near.
D	Onyxia's Lair	249	60	R	
I	40 players. In Dustwallow Marsh, in the south. Everybody needs the Drakefire Amulet in the bags.
I	Fire protection helps everybody.
T	Onyxian Warders: four of them on the way in, one at a time. Fire Nova hurts all near: ranged stay out, melee may wait for the first one.
B	Onyxia	1084		10184
W	One way in, past the four Warders.
A	On the ground until 65%: fire breath in front, tail behind, and she knocks {you} away. In the air until 40%: whelps, guards, and a Deep Breath across the whole room. Then on the ground again, with fear and lava from the cracks.
Y	Run in first, bring her to the back wall, her face away from everybody, your back to the wall. Each knock costs you threat. In the air: take the guards. When she lands she has forgotten you: cooldowns and threat at once, then back to the same place.
O	On the ground: at her side with the others. In the air: go to the eggs along the edge, gather the whelps, and take a guard. Be ready to taunt when the main tank is feared.
H	Two or three stay on the main tank. Never in front or behind her. Everybody full before each fear, some run into the lava.
S	At her side, never in front or behind. Keep your threat well below the tank. In the air: whelps first, melee too, ranged on her. She hovers at one edge before the Deep Breath: get out of the line across the room. Hold back when she lands.
K	SHAMAN	Tremor Totem for the last part, every one of you.
K	PRIEST	Fear Ward on the main tank, take turns.
K	HUNTER	Track Dragonkin shows on the minimap where she is in the air: tell the others.
D	Barrow Deeps	0	60	R	The Barrow Deeps
I	10 players: 2 tanks, 2 or 3 healers. Ways in: Mount Hyjal, Winterspring, and behind the last boss of Blackmaw Hold.
I	The first five bosses are open to all, in any order. The last four are behind a door that needs the Brooch of the Wardens, from pieces those five drop and reputation with The Watchers.
T	Ask what the others know about the packs here: the guides say little about them yet.
B	Chillhowl			
W	The first one you meet when you come in from Winterspring.
A	Rime Slam puts a mark on {you} that never goes away, and each one makes the next hit harder. Throws a snowball at one of you, shown before. Pulls all in for a Blizzard, and leaves an ice patch.
Y	Near a wall. Give him to the off tank at about 10 marks. After the Blizzard drag him off the ice.
O	Take him at about 10 marks. You keep him to the end or until yours grow too many: save your big cooldowns for that.
H	The hits on the tank grow all the time: save mana for the end. Out of the Blizzard.
S	The snowball is aimed at you? Step aside. Run out when he pulls you in, the Blizzard comes.
B	Elder Tangleclaw			
A	Calls totems, two at a time and all four at 30%. Fire: hits all, harder each time. Wind: he hits faster and faster. Water: locks one of you in a bubble. Earth: small helpers. His lightning jumps.
Y	One tank is enough. A cooldown while the wind totem stands.
O	You do damage here: the totems first.
H	Stand 5 yards from others. In the bubble you can't heal: call for help. Save mana for 30%.
S	Totems one at a time: fire, wind, water, earth. Then break the bubble too, it stays when the totem dies. Ranged 5 yards apart.
B	Khalith the Dreadspinner			
A	Two spiders. The small one, Khalith, runs after people and webs them. The big one hits {you} very hard every 15 seconds or so. Poison on everybody.
Y	Hold the big one. A cooldown for each of the hard hits.
O	You do damage. Help to slow the small one.
H	A shield or a big heal on the tank for each hard hit, about every 15 seconds. Cure the poison.
S	Khalith after you? Run round the big one, so that both get hit. Cut webbed friends free. Both should die at the same time.
K	WARRIOR	Hamstring on the small spider, all the time.
K	ROGUE	Crippling Poison on the small spider.
K	SHAMAN	Earthbind Totem or Frost Shock on the small spider, and Poison Cleansing Totem.
K	PALADIN,DRUID	Take the poison off people.
B	Well of Sorrow;Corrupted Tear			
A	A race: it goes wild after some minutes. Three of you get Power Overwhelming: great power, but frost on yourself and all near, more every 3 seconds. Three oozes leave green puddles that take it away.
Y	One tank is enough. With the power on you: into a puddle at about 18.
O	Come as damage. Help to taunt the oozes, they run to the healers.
H	Two healers, and it hurts all the time. Stay 5 yards from others. You can't outheal the power for long: send people to the puddles.
S	Everybody 5 yards apart. With the power: hit with all you have, then into a puddle. Oozes die apart from each other, one puddle for each. Below 30% forget the puddles and burn it.
K	PALADIN	Frost Resistance Aura.
B	Amethrax			
A	Hits all of you twice in a row. Pulls you to a crystal that burns. Crystal Breaker: a very hard blow in front, three times, each one makes the next worse. The room fills with crystals.
Y	Outside, your back to the wall, his face to you alone. Change after each Crystal Breaker.
O	Behind him with the others until it is your turn: taunt after each Crystal Breaker. One of you two takes two of them.
H	The double hit on all is the test: everybody full before it. Behind him.
S	Behind him. Walk away from the big crystal when it pulls you. Be quick: the room fills up.
B	Del'lynar Songwood			
W	Behind the locked door.
A	Four images of him that can't be hurt. An orb that hits everybody once for each charge it has left. About once a minute he jumps with his images. Below 10% he stuns all for 12 seconds.
Y	Hold him away from the images, 8 yards or more. When he jumps: to the far side with the others, out of the pools.
O	You take the orb with one of the two groups.
H	Everybody full before 10%: all are stunned then. Heal those who took the orb.
S	Never near an image, 8 yards. Two groups take turns: 3 or 4 of you walk into the orb. Runic Tempest on you? 5 yards from everybody for 12 seconds.
B	Ravus and Darlissa;Ravus;Darlissa			
W	Behind the locked door.
A	Two demons with one health. A very hard hit on each tank. Something hits all within 30 yards. One is marked and explodes. The one farthest away is charmed and walks to them.
Y	One each, more than 30 yards apart. A dead tank loses the fight: a cooldown for Ravish.
O	The other one is yours, more than 30 yards away from the first. A cooldown for Ravish.
H	This is your hardest one behind the door. One tank each, and heal the group. Not the farthest away: that one gets charmed.
S	Hit either, it counts for both. Marked? To the edge of the room at once. A charmed friend: stop them with a stun, root or slow, before they come within 15 yards.
B	Sonya Darkhallow			
W	Behind the locked door, the last one for the achievement.
A	Shadow Strike takes {your} armour. Jumps to somebody and makes all near bleed. Shadow blows that push you and leave pools. Two ghosts chase one of you. At about 20% a helper comes: the Avatar of Vengeance.
Y	Change when Shadow Strike is on you. The blows should push towards a wall.
O	Taunt when the main tank has Shadow Strike. The Avatar at 20% is yours.
H	Everybody who was near her jump bleeds. Save mana and cooldowns for the last 20%.
S	Not close together. Ghosts after you? Put something between them and you for 15 seconds. At 20%: she can hardly be hurt while the Avatar lives. Kill it within a minute, with all you have.
B	Umbrinoth		opt	
W	Hidden: bring Sonya back to life after the fight, and she opens the way.
A	A blow that is shared by all in front, harder each time. Fire from the sky. Marks two of you. Portals at 80, 60, 40 and 20%. Goes wild after about 8 and a half minutes.
Y	Face him to one of the two groups, never to both.
O	Pick up what comes from the portals: imps, a felguard, felhunters, and at 20% all of it.
H	Mark of Doom: dispel it only when that player stands all alone, it explodes. Fire from the sky costs the most: heal all.
S	Two groups take turns in front of him. Marked? Step out, away from everybody. Portals: kill what comes.
K	PALADIN,SHAMAN	Fire resistance for the group.
D	Hyjal Summit	0	60	R	
I	20 players: 2 tanks, 4 or 5 healers. The way in is at the top of Mount Hyjal, near the World Tree.
I	Bandalar first. Then three wings in any order: Verdant Labyrinth, Undergrove, Southern Peaks. All three open the way down to the last three bosses.
T	Ask what the others know about the packs here: the guides say little about them yet.
B	Bandalar;Treant			
W	Right at the start.
A	Seeds grow into treants, about seven at a time. Roots people. Thorns hurt melee.
Y	Hold him still, apart from the treants.
O	The treants are yours: gather them so that they can be hit together.
H	The melee get hurt by his thorns. Free the rooted from magic if you can.
S	Treants first, all at once. Interrupt when you can. Free rooted friends.
K	PRIEST,PALADIN	Dispel magic here: it is needed.
B	Ancient of Decay			
W	Verdant Labyrinth.
A	Breath of Decay hits all within 40 yards and makes nature damage worse. Spores explode around him after 5 seconds.
Y	Hold him still. A cooldown when the breath has piled up.
O	Be ready to take over when the main tank has too much on them.
H	More than 40 yards away if you can still reach. The melee must be full before Mycosis hurts.
S	Ranged more than 40 yards away. Melee out when the spores swell: 5 seconds.
B	Time-Lost Battalion;Vaelorian;Basaltus;Astraea			
W	Verdant Labyrinth.
A	Three leaders come in turn, twice: Vaelorian, Basaltus, Astraea. The next one comes at 50%, the old one leaves at 40%. Three helpers at a time all through the fight.
Y	Vaelorian: he burns {you} and leaves fire on the ground, so keep walking along the outer edge. Agree who takes Astraea, and be ready for him again after her.
O	Basaltus when Vaelorian is near 50%. Gather the helpers too.
H	Basaltus throws everybody into the air: all full before. Astraea in her shield hurts all, that is the hardest part.
S	Spread out for Vaelorian's meteors. Astraea's shield must be broken before she can be hurt. Arcane Bloom on you? Away from the group before it is dispelled.
K	MAGE,DRUID	Remove Curse of the Mountain: it holds people in place.
K	PRIEST,PALADIN	Dispel Fel Kindling. Arcane Bloom only when that player stands alone.
K	SHAMAN	Cure the poison from the dryads' spears.
B	Sylvestris Dusksong;Stormwraith			
W	Verdant Labyrinth.
A	She and her beast Stormwraith share one health. Charged Shot throws {you} back. First he flies, then he lands and she kneels, and from about 60% they fight together.
Y	Your back to something. After Charged Shot the off tank has her: come back and be ready.
O	Take her at once after each Charged Shot.
H	The tank bleeds. Lightning on somebody hurts all near: they must step away.
S	Spread out. One of them is shielded? Hit the other. Lightning on you? Away from the others. Out of the rain of arrows.
K	MAGE,DRUID	Remove the curse Ruination.
K	SHAMAN,HUNTER	Nature resistance for the group.
B	Old Gloomlurker			
W	Undergrove.
A	A wail that hits all within 30 yards. A fog that heals him while he stands near it.
Y	Pull him away from the fog as soon as it comes.
O	Do damage, and be ready.
H	More than 30 yards away.
S	Ranged more than 30 yards away. Tell the tank if his health goes up.
B	Gharalis the Abyssal			
W	Undergrove.
C	He swims at first. Carry the Pearls of Elune from the bottom up to the empty stands: then he comes out.
A	Bites and makes {you} bleed. A scream that makes all bleed. A stink on one of you. At zero Kathris comes, goes into him, and he stands up again: he hits harder but takes more damage.
Y	Change when you bleed. Middle of the platform.
O	Taunt when the main tank bleeds. Kathris must be picked up at once when she comes.
H	The whole raid bleeds nearly all the time: this is a long one for your mana.
S	Out of the purple pools. The stink on you? Jump into the water. Save your cooldowns for when he stands up the second time.
K	DRUID	Aquatic Form: you are the best to fetch the pearls.
B	Kathris the Haunted			
W	Undergrove, after Gharalis. She starts at 40%.
A	Shrouding Bolt on {you}, twice as hard each time. Fear. A silence. At 30, 20 and 10% she jumps to the middle and pulls souls out of 5, 8 and then 10 of you: they walk to her, and each one that comes there hurts all.
Y	Hold her at the edge of the room, so that all are far away when she jumps to the middle.
O	One tank is enough, but take a bolt now and then so that it doesn't pile up. Else damage.
H	Save mana: it gets worse at each step. She silences: heal early.
S	Interrupt Shriek, every time. Soul on you? Drop it apart from the others' but not far, step out of the puddle, then slow, stun and kill the souls together.
K	SHAMAN	Tremor Totem.
K	PRIEST	Fear Ward, and Shadow Protection for all.
K	PALADIN	Shadow Resistance Aura if there is no Priest.
B	Anara Chillwind			
W	Southern Peaks.
A	Changes between arcane and shadow. Fire on {you} hits all within 20 yards when it ends. Marks on some of you leave bad places where they end. At the end of each part she throws all about, or a black hole pulls all in and kills.
Y	Fire on you? Run away from the group, the off tank takes her. Then the other way round.
O	Taunt at once when the main tank gets the fire. Then it is your turn to run with yours.
H	Dispel the marks only at the outer edge of the room. Everybody full before Starfall.
S	Mark on you? To the edge. Don't hit her shield before a change, it takes your mana. Black hole: run under the ramp behind her.
K	PRIEST,PALADIN	Dispel the marks, but at the edge. Shadow resistance for all.
B	Elder Minderel;Huntress Sylandris;Huntress Aelandra			
W	Southern Peaks.
C	He can't be hurt until his friend Ala'ro is healed to full.
A	First two huntresses and druids. Then he joins: takes {your} armour with Faerie Fire, puts all sorts on people, and sends a whirlwind the way he looks.
Y	Gather what comes. Later change with the off tank at each Faerie Fire. Never face him to the group.
O	Gather the other half. Taunt him when the main tank has Faerie Fire.
H	Heal Ala'ro too, whenever you can: he must be full. A long fight, watch your mana.
S	The two huntresses first, then the bear druid, then the druids on the ice platforms. A huntress at half health begins Lunar Rage: everybody runs away from her. Never in front of him.
K	MAGE	Remove curses. Your fire counts most when he freezes: save it for that.
K	WARLOCK	Your fire counts most when he freezes: save it for that.
K	DRUID,SHAMAN,PALADIN,PRIEST	He puts all kinds of things on people: take off what you can.
B	Tracker Stillwind			
W	Southern Peaks.
A	A barbed arrow that hits hard and bleeds. Traps on the ground. Shoots several at once.
Y	Look where you walk: traps.
O	Do damage, and be ready.
H	Heal whoever gets the barbed arrow at once.
S	Spread out, and look for traps on the ground.
K	HUNTER	He teaches Tranquilizing Shot. You need it for the Council of Thorns.
B	Council of Thorns;Mave Whisperwind;Baelin Ashleaf;Lady Starsong;Elder Sendariel			
W	The Rootspire, after all three wings.
A	Four druids with one health. Mave heals. Baelin hits hardest and makes the others stronger. Starsong weakens all within 20 yards. Sendariel calls six treants at a time.
Y	Agree before who has whom: up to four tanks. Baelin round a pillar or up the ramp, where the others can't see him.
O	Sendariel and his treants, Mave can stand there too. Or Starsong: keep her more than 20 yards from everybody.
H	Not near Sendariel: heals are weaker there. Cure the swarm of insects.
S	Sendariel, and all treants at once. Interrupt Mave's Tranquility before anything else. Sendariel has bark on? Take another one. Out of the storm cloud.
K	HUNTER	Tranquilizing Shot on Baelin when he has Tiger's Fury.
K	PRIEST,SHAMAN	Dispel Mave's Rejuvenation from the four.
K	WARLOCK	With much Stamina you can hold Starsong from far away.
B	Nythus the Dreambound			
W	The Rootspire.
A	A breath in front that makes nature damage worse each time. Roots people: after 20 seconds they die. Lightning at the one farthest away, which jumps to all within 12 yards. When his mana is full: all of you are faster, and 30 seconds later he is stunned and takes double damage.
Y	His face to one side, the raid on the other. Change every two breaths.
O	Taunt after every two breaths.
H	Everybody is hurt all the time: steady healing.
S	Brambles at once: they kill whoever they hold. Two ranged stand far out alone for the lightning, all others together, more than 12 yards from them. Save all for when he is stunned.
K	HUNTER,SHAMAN	Nature resistance for the group.
B	The Wild King;Wild Spirit			
W	The Rootspire, the last one.
A	Changes shape every 30 seconds, and stays wild from 45%. A bleed that makes heals on {you} weaker. Fear. Poison on five. Cocoons round five. Lightning that jumps, and a charge. From 85% all are hurt all the time, from 65% spirits chase people.
Y	Change at each bleed (Dire Laceration). Pull him out of the pools at the end: they heal him.
O	Taunt at each Dire Laceration.
H	It never stops after 85%: save mana for the last third. Cure the poison fast.
S	Spider: stand together and cut the cocoons open. Lizard: spread out. A spirit after you? Run round near the boss so that melee can hit it, never let it touch you. Never stand in a pool: he heals from it.
K	SHAMAN	You are strong here: Poison Cleansing, Tremor, Nature Resistance and Grounding Totem.
K	PRIEST	Fear Ward. Dispel.
K	DRUID,PALADIN	Take the poison off people.
]==]

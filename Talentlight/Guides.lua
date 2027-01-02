-- How each class and talent plan fights. Made by guides.py. GPL-3.0-only.
-- B: class, plan, name. H: a heading. A: spell, level (t: a talent), name, when to use it. S: a sentence.
local _, ns = ...
ns.Guides = [==[
B	DRUID	feral	Feral: cat
H	Before the fight
A	1126		Mark of the Wild	Keep it on the whole group
A	467	6	Thorns	Keep it on yourself
A	5215		Prowl	Before the fight, to get close
H	One enemy
A	6785	32	Ravage	From stealth, to start the fight
A	770	18	Faerie Fire	Keep it on a strong enemy
A	1322605	t	Shifting Power	When you are low on energy
A	1822	24	Rake	Keep it running on the enemy
A	1079		Rip	At four or five combo points
A	22568	32	Ferocious Bite	When the enemy is almost dead
A	5221	22	Shred	Instead of Claw, when you are behind the enemy
A	1082		Claw	To build combo points
H	Several enemies
A	5487		Bear Form	With two or more enemies
A	779	16	Swipe	In between, to fill the time
H	Good to know
S	Rip needs about 12 seconds. If the enemy dies sooner, use Ferocious Bite, or just Claw on.
B	DRUID	bear	Feral: bear tank
H	Before the fight
A	1126		Mark of the Wild	Keep it on the whole group
A	467	6	Thorns	Keep it on yourself
A	5229	12	Enrage	To start the fight
H	One enemy
A	770	18	Faerie Fire	From far away, to start the fight
A	407995	t	Primal Bite	Whenever it is ready
A	0	t	Lacerate	Until it is there five times, then keep it there
A	99	10	Demoralizing Roar	Keep it on them: they hit less hard
A	6807		Maul	Only with rage to spare
H	Several enemies
A	99	10	Demoralizing Roar	Keep it on them: they hit less hard
A	779	16	Swipe	In between, to fill the time
A	407995	t	Primal Bite	Whenever it is ready
A	6807		Maul	Only with rage to spare
H	In trouble
A	6795		Growl	When an enemy runs to somebody else
A	5211	14	Bash	To stop a spell
A	22812	44	Barkskin	When you are in trouble
A	22842	36	Frenzied Regeneration	When you are in trouble
H	Good to know
S	Hit every enemy once at the start, so that none runs to the healer. Before you learn Lacerate, use Swipe in its place.
B	DRUID	both	Feral: bear and cat
H	Which form?
S	Cat for one enemy. Bear for two or more, for an elite, and when your health is low.
H	As a cat
A	6785	32	Ravage	From stealth, to start the fight
A	1822	24	Rake	Keep it running on the enemy
A	1079		Rip	At four or five combo points
A	22568	32	Ferocious Bite	When the enemy is almost dead
A	5221	22	Shred	Instead of Claw, when you are behind the enemy
A	1082		Claw	To build combo points
H	As a bear, one enemy
A	770	18	Faerie Fire	From far away, to start the fight
A	407995	t	Primal Bite	Whenever it is ready
A	0	t	Lacerate	Until it is there five times, then keep it there
A	6807		Maul	Only with rage to spare
H	As a bear, several
A	99	10	Demoralizing Roar	Keep it on them: they hit less hard
A	779	16	Swipe	In between, to fill the time
A	6807		Maul	Only with rage to spare
H	In trouble
A	5211	14	Bash	To stop a spell
A	22812	44	Barkskin	When you are in trouble
A	8936	12	Regrowth	When you are in trouble
H	Good to know
S	Bash the enemy, leave the form, heal, and change back. Keep enough mana to change back first.
B	DRUID	balance	Balance
H	Before the fight
A	1126		Mark of the Wild	Keep it on the whole group
A	467	6	Thorns	Keep it on yourself
A	24858	t	Moonkin Form	Keep it on yourself
H	One enemy
A	2912	20	Starfire	From far away, to start the fight
A	5570	t	Insect Swarm	Keep it running on the enemy
A	8921	4	Moonfire	Keep it running on the enemy
A	2912	20	Starfire	When it is free or faster
A	5176		Wrath	In between, to fill the time
H	Several enemies
A	339	8	Entangling Roots	Takes one enemy out of the fight
A	8921	4	Moonfire	Keep it running on the enemy
A	16914	40	Hurricane	With three or more enemies close together
H	In trouble
A	22812	44	Barkskin	When you are in trouble
A	8936	12	Regrowth	When you are in trouble
B	DRUID	restoration	Restoration
H	Healing
A	774	4	Rejuvenation	On the tank, before the damage comes
A	18562	t	Swiftmend	When it has to be fast
A	8936	12	Regrowth	When it has to be fast
A	5185		Healing Touch	When somebody is badly hurt
A	408120	t	Wild Growth	When several are hurt
A	740	30	Tranquility	When several are hurt
H	Help for the group
A	29166	40	Innervate	When you are low on mana
A	2893	26	Abolish Poison	When somebody is poisoned or ill
A	20484	20	Rebirth	Brings a dead player back during a fight
H	Alone
A	5176		Wrath	From far away, to start the fight
A	8921	4	Moonfire	Keep it running on the enemy
A	5176		Wrath	In between, to fill the time
B	HUNTER	beastmastery	Beast Mastery
H	Before the fight
A	13165	10	Aspect of the Hawk	Keep it on yourself
A	136	12	Mend Pet	Heals your pet
H	One enemy
A	1130	6	Hunter's Mark	Keep it on a strong enemy
A	1978	4	Serpent Sting	Keep it running on the enemy
A	19574	t	Bestial Wrath	Whenever it is ready
A	3044	6	Arcane Shot	Whenever it is ready
A	19434	20	Aimed Shot	Whenever it is ready
A	3045	26	Rapid Fire	For strong enemies and bosses
H	Several enemies
A	2643	18	Multi-Shot	With two or more enemies
A	1499	20	Freezing Trap	Takes one enemy out of the fight
H	In trouble
A	5116	8	Concussive Shot	When enemies leave your pet and come to you
A	2974	12	Wing Clip	When an enemy gets too close
A	136	12	Mend Pet	Heals your pet
A	5384	30	Feign Death	When you are in trouble
H	Good to know
S	Send your pet first and count to two before you shoot. Keep your pet fed and happy: it hits harder.
B	HUNTER	marksmanship	Marksmanship
H	Before the fight
A	13165	10	Aspect of the Hawk	Keep it on yourself
A	1299346	t	Trueshot Aura	Keep it on yourself
H	One enemy
A	1130	6	Hunter's Mark	Keep it on a strong enemy
A	1310687	t	Sniper Shot	Whenever it is ready
A	1978	4	Serpent Sting	Keep it running on the enemy
A	19434	20	Aimed Shot	Whenever it is ready
A	3044	6	Arcane Shot	Whenever it is ready
A	3045	26	Rapid Fire	For strong enemies and bosses
H	Several enemies
A	2643	18	Multi-Shot	With two or more enemies
A	1499	20	Freezing Trap	Takes one enemy out of the fight
A	1510	40	Volley	With three or more enemies close together
H	In trouble
A	0	t	Scatter Shot	When an enemy gets too close
A	5116	8	Concussive Shot	When enemies leave your pet and come to you
A	2974	12	Wing Clip	When an enemy gets too close
A	5384	30	Feign Death	When you are in trouble
B	HUNTER	survival	Survival
H	Before the fight
A	13161	30	Aspect of the Beast	Keep it on yourself
A	13795	16	Immolation Trap	To start the fight
H	One enemy
A	1978	4	Serpent Sting	From far away, to start the fight
A	3044	6	Arcane Shot	From far away, to start the fight
A	2973		Raptor Strike	Whenever it is ready
A	1495	16	Mongoose Bite	Whenever it lights up
A	1317257	t	Strider Kick	Whenever it is ready
A	2974	12	Wing Clip	So that he can't run away
H	Several enemies
A	13813	34	Explosive Trap	With two or more enemies
A	1499	20	Freezing Trap	Takes one enemy out of the fight
A	2643	18	Multi-Shot	With two or more enemies
H	In trouble
A	19263	t	Deterrence	When you are in trouble
A	781	20	Disengage	When an enemy gets too close
A	5384	30	Feign Death	When you are in trouble
B	MAGE	frost	Frost
H	Before the fight
A	1459	1	Arcane Intellect	Keep it on the whole group
A	7302	30	Ice Armor	Keep it on yourself
A	11426	t	Ice Barrier	Keep it on yourself
H	One enemy
A	116	4	Frostbolt	In between, to fill the time
A	1312002	t	Ice Lance	On frozen enemies
A	5143	8	Arcane Missiles	Whenever it lights up
A	122	10	Frost Nova	When an enemy gets too close
A	120	26	Cone of Cold	When an enemy gets too close
A	2136	6	Fire Blast	When the enemy is almost dead
H	Several enemies
A	118	8	Polymorph	Takes one enemy out of the fight
A	122	10	Frost Nova	With three or more enemies close together
A	10	20	Blizzard	With three or more enemies close together
A	1449	14	Arcane Explosion	With three or more enemies close together
H	In trouble
A	2139	24	Counterspell	To stop a spell
A	1953	20	Blink	When an enemy gets too close
A	11958	t	Ice Block	When you are in trouble
A	12051	20	Evocation	When you are low on mana
H	Good to know
S	Freeze the enemy, step back, and shoot again: most enemies never reach you.
B	MAGE	fire	Fire
H	Before the fight
A	1459	1	Arcane Intellect	Keep it on the whole group
A	7302	30	Ice Armor	Keep it on yourself
H	One enemy
A	11366	t	Pyroblast	From far away, to start the fight
A	11366	t	Pyroblast	With three stacks of Heating Up
A	2948	22	Scorch	For a boss: keep it on him
A	2136	6	Fire Blast	Whenever it is ready
A	133		Fireball	In between, to fill the time
A	5143	8	Arcane Missiles	Whenever it lights up
H	Several enemies
A	118	8	Polymorph	Takes one enemy out of the fight
A	2120	16	Flamestrike	With three or more enemies close together
A	11113	t	Blast Wave	With three or more enemies close together
A	1449	14	Arcane Explosion	With three or more enemies close together
H	In trouble
A	2139	24	Counterspell	To stop a spell
A	122	10	Frost Nova	When an enemy gets too close
A	1953	20	Blink	When an enemy gets too close
A	12051	20	Evocation	When you are low on mana
B	MAGE	arcane	Arcane
H	Before the fight
A	1459	1	Arcane Intellect	Keep it on the whole group
A	6117	34	Mage Armor	Keep it on yourself
H	One enemy
A	400574	t	Arcane Blast	In between, to fill the time
A	5143	8	Arcane Missiles	Whenever it lights up
A	1326079	t	Arcane Wrath	After three or four Arcane Blasts
A	12042	t	Arcane Power	For strong enemies and bosses
A	2136	6	Fire Blast	When the enemy is almost dead
H	Several enemies
A	118	8	Polymorph	Takes one enemy out of the fight
A	1449	14	Arcane Explosion	With three or more enemies close together
H	In trouble
A	2139	24	Counterspell	To stop a spell
A	122	10	Frost Nova	When an enemy gets too close
A	1953	20	Blink	When an enemy gets too close
A	12051	20	Evocation	When you are low on mana
H	Good to know
S	Each Arcane Blast costs more mana than the one before. After four of them use something else.
B	PALADIN	retribution	Retribution
H	Before the fight
A	19740		Blessing of Might	Keep it on yourself
A	7294	16	Retribution Aura	Keep it on the whole group
A	20375	t	Seal of Command	Before the fight, and again when it is gone
H	One enemy
A	10321	4	Judgement	While you run to the enemy
A	0		Holy Strike	Whenever it is ready
A	10321	4	Judgement	Whenever it is ready
A	24275	44	Hammer of Wrath	When the enemy is almost dead
H	Several enemies
A	26573	20	Consecration	With two or more enemies
H	In trouble
A	853		Hammer of Justice	To stop a spell
A	498	6	Divine Protection	When you are in trouble
A	633	10	Lay on Hands	When you are in trouble
H	Good to know
S	Judgement uses up your seal: put it on again at once.
B	PALADIN	protection	Protection
H	Before the fight
A	25780	16	Righteous Fury	Keep it on yourself
A	0		Seal of Fury	Before the fight, and again when it is gone
H	One enemy
A	10321	4	Judgement	While you run to the enemy
A	0		Holy Strike	Whenever it is ready
A	26573	20	Consecration	Whenever it is ready
A	20925	t	Holy Shield	Whenever it is ready
A	10321	4	Judgement	Whenever it is ready
H	Several enemies
A	26573	20	Consecration	With two or more enemies
A	20925	t	Holy Shield	Whenever it is ready
H	In trouble
A	853		Hammer of Justice	To stop a spell
A	498	6	Divine Protection	When you are in trouble
A	633	10	Lay on Hands	When you are in trouble
B	PALADIN	holy	Holy
H	Healing
A	19750	20	Flash of Light	When somebody is a little hurt
A	635		Holy Light	When somebody is badly hurt
A	1311606	t	Holy Shock	When it has to be fast
A	633	10	Lay on Hands	When you are in trouble
A	4987	42	Cleanse	When somebody is poisoned or ill
H	Alone
A	20154		Seal of Righteousness	Before the fight, and again when it is gone
A	1311606	t	Holy Shock	From far away, to start the fight
A	10321	4	Judgement	Whenever it is ready
A	26573	20	Consecration	With two or more enemies
A	0		Holy Strike	Whenever it is ready
B	PRIEST	shadow	Shadow
H	Before the fight
A	1243	1	Power Word: Fortitude	Keep it on the whole group
A	588	12	Inner Fire	Keep it on yourself
A	15473	t	Shadowform	Keep it on yourself
A	17	6	Power Word: Shield	To start the fight
H	One enemy
A	8092	10	Mind Blast	From far away, to start the fight
A	589	4	Shadow Word: Pain	Keep it running on the enemy
A	2944	20	Devouring Plague	Whenever it is ready
A	8092	10	Mind Blast	Whenever it is ready
A	15407	t	Mind Flay	In between, to fill the time
A	0		Shadow Word: Death	When the enemy is almost dead
A	5019		Shoot	To save mana, or to finish the enemy
H	Several enemies
A	589	4	Shadow Word: Pain	Keep it running on the enemy
A	8122	14	Psychic Scream	When you are in trouble
H	In trouble
A	17	6	Power Word: Shield	When you are in trouble
A	8122	14	Psychic Scream	When an enemy gets too close
A	0	t	Silence	To stop a spell
H	Good to know
S	Spirit Tap gives mana back after a kill. Finish with the wand while your spells still burn on the enemy.
B	PRIEST	discipline	Discipline
H	Healing
A	17	6	Power Word: Shield	On the tank, before the damage comes
A	402174	t	Penance	When it has to be fast
A	139	8	Renew	When somebody is a little hurt
A	2061	20	Flash Heal	When it has to be fast
A	2060	40	Greater Heal	When somebody is badly hurt
A	596	30	Prayer of Healing	When several are hurt
H	Alone
A	585		Smite	From far away, to start the fight
A	589	4	Shadow Word: Pain	Keep it running on the enemy
A	402174	t	Penance	Whenever it is ready
A	5019		Shoot	To save mana, or to finish the enemy
B	PRIEST	holy	Holy
H	Healing
A	139	8	Renew	When somebody is a little hurt
A	401859	t	Prayer of Mending	On the tank, before the damage comes
A	2061	20	Flash Heal	When it has to be fast
A	2060	40	Greater Heal	When somebody is badly hurt
A	596	30	Prayer of Healing	When several are hurt
A	17	6	Power Word: Shield	When it has to be fast
H	Alone
A	585		Smite	From far away, to start the fight
A	589	4	Shadow Word: Pain	Keep it running on the enemy
A	5019		Shoot	To save mana, or to finish the enemy
H	Good to know
S	Let your mana come back: after five seconds without a spell it grows much faster.
B	ROGUE	combat	Combat
H	Before the fight
A	1784	1	Stealth	Before the fight, to get close
A	8681		Instant Poison	Keep it on your weapon
H	One enemy
A	1833	26	Cheap Shot	From stealth, to start the fight
A	1752		Sinister Strike	To build combo points
A	5171	10	Slice and Dice	Keep it up in every fight
A	0		Shank	When you are low on energy
A	14251	t	Riposte	Whenever it lights up
A	2098		Eviscerate	At four or five combo points
A	13750	t	Adrenaline Rush	For strong enemies and bosses
H	Several enemies
A	13877	t	Blade Flurry	With two or more enemies
A	6770	10	Sap	Takes one enemy out of the fight
H	In trouble
A	1766	12	Kick	To stop a spell
A	1776	6	Gouge	To stop a spell
A	5277	8	Evasion	When you are in trouble
A	1856	22	Vanish	When you are in trouble
B	ROGUE	assassination	Assassination
H	Before the fight
A	1784	1	Stealth	Before the fight, to get close
A	8681		Instant Poison	Keep it on your weapon
H	One enemy
A	8676	18	Ambush	From stealth, to start the fight
A	1310707	t	Mutilate	To build combo points
A	5171	10	Slice and Dice	Keep it up in every fight
A	0		Shank	When you are low on energy
A	8647	14	Expose Armor	For a boss: keep it on him
A	2098		Eviscerate	At four or five combo points
H	Several enemies
A	6770	10	Sap	Takes one enemy out of the fight
A	2094	34	Blind	Takes one enemy out of the fight
H	In trouble
A	1766	12	Kick	To stop a spell
A	408	30	Kidney Shot	To stop a spell
A	5277	8	Evasion	When you are in trouble
A	1856	22	Vanish	When you are in trouble
H	Good to know
S	Ambush, Backstab and Mutilate need daggers.
B	ROGUE	subtlety	Subtlety
H	Before the fight
A	1784	1	Stealth	Before the fight, to get close
A	8681		Instant Poison	Keep it on your weapon
H	One enemy
A	8676	18	Ambush	From stealth, to start the fight
A	16511	t	Hemorrhage	To build combo points
A	14278	t	Ghostly Strike	Whenever it is ready
A	0		Shank	When you are low on energy
A	5171	10	Slice and Dice	For strong enemies and bosses
A	1943	20	Rupture	For strong enemies and bosses
A	0	t	Death Mark	For strong enemies and bosses
A	2098		Eviscerate	At four or five combo points
H	Several enemies
A	6770	10	Sap	Takes one enemy out of the fight
A	2094	34	Blind	Takes one enemy out of the fight
H	In trouble
A	1766	12	Kick	To stop a spell
A	5277	8	Evasion	When you are in trouble
A	1856	22	Vanish	When you are in trouble
B	SHAMAN	enhancement	Enhancement
H	Before the fight
A	324	8	Lightning Shield	Keep it on yourself
A	8232	30	Windfury Weapon	Keep it on your weapon
H	Totems
A	8075	10	Strength of Earth Totem	Keep it up in every fight
A	3599		Searing Totem	Keep it up in every fight
A	8512	32	Windfury Totem	Keep it up in every fight
H	One enemy
A	403		Lightning Bolt	From far away, to start the fight
A	8050	10	Flame Shock	Keep it running on the enemy
A	17364	t	Stormstrike	Whenever it is ready
A	8042	4	Earth Shock	Whenever it is ready
A	403		Lightning Bolt	With five stacks of Maelstrom Weapon
H	Several enemies
A	8190	26	Magma Totem	With three or more enemies close together
A	5730	8	Stoneclaw Totem	When you are in trouble
H	In trouble
A	8042	4	Earth Shock	To stop a spell
A	2484	6	Earthbind Totem	When an enemy gets too close
A	331		Healing Wave	When you are in trouble
H	Good to know
S	All shocks share one wait. Keep Earth Shock ready when the enemy casts spells.
B	SHAMAN	elemental	Elemental
H	Before the fight
A	408510	t	Water Shield	Keep it on yourself
A	5675	26	Mana Spring Totem	Keep it up in every fight
A	3599		Searing Totem	Keep it up in every fight
H	One enemy
A	403		Lightning Bolt	From far away, to start the fight
A	8050	10	Flame Shock	Keep it running on the enemy
A	0		Lava Burst	Whenever it is ready
A	16166	t	Lightning Mastery	For strong enemies and bosses
A	403		Lightning Bolt	In between, to fill the time
H	Several enemies
A	421	32	Chain Lightning	With two or more enemies
A	8190	26	Magma Totem	With three or more enemies close together
H	In trouble
A	8042	4	Earth Shock	To stop a spell
A	2484	6	Earthbind Totem	When an enemy gets too close
A	8056	20	Frost Shock	When an enemy gets too close
A	331		Healing Wave	When you are in trouble
B	SHAMAN	restoration	Restoration
H	Healing
A	408510	t	Water Shield	Keep it on yourself
A	408521	t	Riptide	On the tank, before the damage comes
A	331		Healing Wave	When somebody is a little hurt
A	8004	20	Lesser Healing Wave	When it has to be fast
A	1064	40	Chain Heal	When several are hurt
A	5394		Healing Stream Totem	Keep it up in every fight
H	Alone
A	3599		Searing Totem	Keep it up in every fight
A	403		Lightning Bolt	From far away, to start the fight
A	8050	10	Flame Shock	Keep it running on the enemy
A	403		Lightning Bolt	In between, to fill the time
B	WARLOCK	affliction	Affliction
H	Your demon
A	697		Summon Voidwalker	Takes the hits for you
A	755	12	Health Funnel	Heals your demon
H	One enemy
A	980	8	Curse of Agony	From far away, to start the fight
A	172	4	Corruption	Keep it running on the enemy
A	348	1	Immolate	Keep it running, if the enemy lives long enough
A	18265	t	Siphon Life	Keep it running, if the enemy lives long enough
A	1316697	t	Wrack	In between, to fill the time
A	689	14	Drain Life	In between, to fill the time
A	5019		Shoot	To save mana, or to finish the enemy
H	Several enemies
A	5782	8	Fear	Takes one enemy out of the fight
A	172	4	Corruption	Keep it running on the enemy
A	980	8	Curse of Agony	Keep it running on the enemy
H	Mana and trouble
A	1454	6	Life Tap	When you have more health than mana
A	689	14	Drain Life	When you are in trouble
A	5782	8	Fear	When you are in trouble
A	6789	42	Death Coil	When you are in trouble
H	Good to know
S	Let your demon hit first. Put your curses on, and heal yourself with Drain Life while they work. Use Drain Soul at the end when you need shards.
B	WARLOCK	demonology	Demonology
H	Your demon
A	19028	t	Soul Link	Keep it on yourself
A	755	12	Health Funnel	Heals your demon
H	One enemy
A	5676	18	Searing Pain	On your demon's target, and again when it ends
A	980	8	Curse of Agony	Keep it running, if the enemy lives long enough
A	172	4	Corruption	Keep it running, if the enemy lives long enough
A	348	1	Immolate	Keep it running, if the enemy lives long enough
A	689	14	Drain Life	In between, to fill the time
H	Several enemies
A	5782	8	Fear	Takes one enemy out of the fight
A	172	4	Corruption	Keep it running on the enemy
H	Mana and trouble
A	1454	6	Life Tap	When you have more health than mana
A	5782	8	Fear	When you are in trouble
A	6789	42	Death Coil	When you are in trouble
H	Good to know
S	Before you have Demonic Brand leave Searing Pain alone: it pulls the enemy to you.
B	WARLOCK	destruction	Destruction
H	Your demon
A	688		Summon Imp	In a dungeon: more health for the group
A	697		Summon Voidwalker	Takes the hits for you
H	One enemy
A	348	1	Immolate	From far away, to start the fight
A	980	8	Curse of Agony	Keep it running, if the enemy lives long enough
A	1293817	t	Conflagrate	Just before Immolate ends
A	412758	t	Incinerate	In between, to fill the time
A	686		Shadow Bolt	In between, to fill the time
A	17877	t	Shadowburn	When the enemy is almost dead
H	Several enemies
A	5782	8	Fear	Takes one enemy out of the fight
A	5740	20	Rain of Fire	With three or more enemies close together
H	Mana and trouble
A	1454	6	Life Tap	When you have more health than mana
A	5782	8	Fear	When you are in trouble
A	6789	42	Death Coil	When you are in trouble
H	Good to know
S	In a dungeon give the tank a few seconds first: you hit hard, and the enemies notice.
B	WARRIOR	arms	Arms
H	Before the fight
A	6673	1	Battle Shout	Keep it up in every fight
A	100	4	Charge	To get to the enemy
H	One enemy
A	7384	12	Overpower	Right after the enemy dodges
A	12294	t	Mortal Strike	Whenever it is ready
A	772	4	Rend	Keep it running, if the enemy lives long enough
A	5308	24	Execute	When the enemy is almost dead
A	1715	8	Hamstring	So that he can't run away
A	78		Heroic Strike	Only with rage to spare
H	Several enemies
A	12292	t	Sweeping Strikes	With two enemies
A	6343	6	Thunder Clap	With two or more enemies
A	845	20	Cleave	With two enemies
H	In trouble
A	72	12	Shield Bash	To stop a spell
A	20230	20	Retaliation	When you are in trouble
A	5246	22	Intimidating Shout	When you are in trouble
H	Good to know
S	Hamstring keeps enemies from running for help.
B	WARRIOR	fury	Fury
H	Before the fight
A	6673	1	Battle Shout	Keep it up in every fight
A	100	4	Charge	To get to the enemy
H	One enemy
A	23881	t	Bloodthirst	Whenever it is ready
A	1680	36	Whirlwind	Needs Berserker Stance
A	7384	12	Overpower	Right after the enemy dodges
A	12328	t	Death Wish	For strong enemies and bosses
A	5308	24	Execute	When the enemy is almost dead
A	78		Heroic Strike	Only with rage to spare
H	Several enemies
A	1680	36	Whirlwind	Needs Berserker Stance
A	845	20	Cleave	With two enemies
H	In trouble
A	6552	38	Pummel	To stop a spell
A	5246	22	Intimidating Shout	When you are in trouble
B	WARRIOR	protection	Protection
H	Before the fight
A	6673	1	Battle Shout	Keep it up in every fight
A	100	4	Charge	To get to the enemy
A	2687	10	Bloodrage	To start the fight
H	One enemy
A	23922	t	Shield Slam	Whenever it is ready
A	6572	14	Revenge	Right after you block, dodge or parry
A	7386		Sunder Armor	Until it is there five times, then keep it there
A	772	4	Rend	Keep it running, if the enemy lives long enough
A	78		Heroic Strike	Only with rage to spare
H	Several enemies
A	6343	6	Thunder Clap	Whenever it is ready
A	1160	14	Demoralizing Shout	Keep it on them: they hit less hard
A	845	20	Cleave	With two enemies
A	6572	14	Revenge	Right after you block, dodge or parry
H	In trouble
A	355		Taunt	When an enemy runs to somebody else
A	2565	16	Shield Block	When you are in trouble
A	72	12	Shield Bash	To stop a spell
A	871	28	Shield Wall	When you are in trouble
A	12975	t	Last Stand	When you are in trouble
]==]

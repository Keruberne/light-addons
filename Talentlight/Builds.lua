-- Levelling builds for the live game (1.60.1.71309), in the order to pick. Written by talents.py and live.py. From Polestar's
-- talents/forever/*.json, in part after ForeverDB's builds (https://foreverdb.net), Copyright (C) the Polestar authors,
-- GPL-3.0-only; redone in December 2026 where the game had changed.
-- T: the talents of each tree. B: key, name, tree. P: spell, up to which rank, highest rank, name, why.
local _, ns = ...
local B = {}
ns.Builds = B
B.DRUID = { 1089, [==[
T	1	Genesis;Moonglow;Improved Entangling Roots;Nature's Majesty;Nature's Splendor;Nature's Reach;Insect Swarm;Vengeance;Improved Starfire;Nature's Grace;Eclipse;Moonkin Form;Overgrowth;Starlight Wrath;Moon and Stars;Dreamstate
T	2	Ferocity;Feral Instinct;Brutal Impact;Thick Hide;Feral Swiftness;Feral Charge;Shredding Attacks;Sharpened Claws;Blood Frenzy;Savage Fury;Primal Bite;Natural Instinct;Shifting Power;Predatory Strikes;Rend and Tear;Natural Reaction;Leader of the Pack;Furor;Lacerate;Predatory Discipline
T	3	Improved Tranquility;Wild Growth;Living Spirit;Swiftmend;Improved Regrowth;Improved Rejuvenation;Tranquil Spirit;Gift of Nature;Reflection;Natural Shapeshifter;Subtlety;Nature's Swiftness;Naturalist;Heart of the Wild;Nature's Focus;Bloom
B	feral	Feral: cat	2
P	16934	5	5	Ferocity	Ferocity first: cheaper Claw, Rake and Maul in both forms.
P	17056	3	5	Furor	
P	17002	2	2	Feral Swiftness	
P	16998	2	2	Savage Fury	Savage Fury and Sharpened Claws add damage and crit in Cat and Bear Form.
P	16942	2	2	Sharpened Claws	
P	16966	1	3	Shredding Attacks	
P	0	1	1	Predatory Discipline	
P	16972	3	3	Predatory Strikes	Predatory Strikes adds attack power in forms; it scales with your level, not your gear.
P	16958	1	2	Blood Frenzy	
P	17007	1	1	Leader of the Pack	Leader of the Pack adds crit for you and your group.
P	16958	2	2	Blood Frenzy	
P	1223242	2	2	Natural Instinct	
P	16966	2	3	Shredding Attacks	
P	1223246	5	5	Rend and Tear	
P	1322605	1	1	Shifting Power	
P	17003	5	5	Heart of the Wild	
P	17069	5	5	Naturalist	
P	16833	3	3	Natural Shapeshifter	
P	17056	5	5	Furor	
P	16966	3	3	Shredding Attacks	
P	17106	3	3	Reflection	
P	16947	1	3	Feral Instinct	
B	bear	Feral: bear tank	2
P	16934	5	5	Ferocity	Ferocity first: Maul and Swipe cost less Rage.
P	17002	2	2	Feral Swiftness	Feral Swiftness: more dodge in every form, and a faster cat between quests.
P	16947	3	3	Feral Instinct	Feral Instinct makes Swipe hit harder: that holds a group.
P	16998	2	2	Savage Fury	Savage Fury: stronger Maul and Swipe, and it opens Lacerate.
P	16929	3	3	Thick Hide	Thick Hide: more armor as a bear.
P	0	1	1	Lacerate	Lacerate: a bleed that holds one enemy on you.
P	16972	3	3	Predatory Strikes	
P	1238122	1	1	Feral Charge	
P	17007	1	1	Leader of the Pack	
P	16942	2	2	Sharpened Claws	
P	16958	2	2	Blood Frenzy	
P	417051	5	5	Natural Reaction	Natural Reaction: more dodge.
P	407995	1	1	Primal Bite	Primal Bite: your strongest hit for holding a boss.
P	17003	5	5	Heart of the Wild	Heart of the Wild: more Stamina as a bear.
P	1223246	5	5	Rend and Tear	
P	1223242	2	2	Natural Instinct	
P	17069	5	5	Naturalist	
P	17056	3	5	Furor	
B	both	Feral: bear and cat	2
P	16934	5	5	Ferocity	Ferocity first: your attacks cost less in both forms.
P	17002	2	2	Feral Swiftness	Feral Swiftness: more dodge in every form, and a faster cat.
P	16947	3	3	Feral Instinct	Feral Instinct makes Swipe hit harder: that holds a group.
P	16998	2	2	Savage Fury	Savage Fury: stronger attacks in both forms, and it opens Lacerate.
P	16942	2	2	Sharpened Claws	Sharpened Claws: more critical hits in both forms.
P	1238122	1	1	Feral Charge	Feral Charge: to the enemy at once, in both forms.
P	0	1	1	Lacerate	Lacerate: a bleed that holds one enemy on you as a bear.
P	16958	1	2	Blood Frenzy	
P	16972	3	3	Predatory Strikes	
P	17007	1	1	Leader of the Pack	
P	1223242	2	2	Natural Instinct	
P	16929	2	3	Thick Hide	Thick Hide: more armor in both forms.
P	1223246	5	5	Rend and Tear	Rend and Tear: you hit bleeding enemies harder in both forms.
P	407995	1	1	Primal Bite	Primal Bite: a strong hit as a bear.
P	17003	5	5	Heart of the Wild	Heart of the Wild: more Stamina as a bear, more Strength as a cat.
P	17069	5	5	Naturalist	
P	1223081	5	5	Genesis	
P	16819	2	2	Nature's Reach	
P	1223082	2	2	Nature's Majesty	
P	16929	3	3	Thick Hide	
B	balance	Balance	1
P	16814	5	5	Starlight Wrath	
P	16845	3	3	Moonglow	Moonglow and Nature's Majesty: cheaper spells and more crit.
P	1223082	2	2	Nature's Majesty	
P	1223083	1	1	Nature's Splendor	
P	16821	2	2	Moon and Stars	
P	16819	2	2	Nature's Reach	
P	5570	1	1	Insect Swarm	
P	16850	2	2	Improved Starfire	
P	16909	2	5	Vengeance	
P	16880	1	1	Nature's Grace	Nature's Grace speeds up your next spell after a crit.
P	408248	3	3	Eclipse	
P	16909	5	5	Vengeance	
P	16918	3	3	Improved Entangling Roots	Improved Entangling Roots holds a mob in place while you nuke it from range.
P	24858	1	1	Moonkin Form	
P	17063	5	5	Nature's Focus	
P	17069	5	5	Naturalist	
P	17106	3	3	Reflection	
P	17104	5	5	Gift of Nature	
P	0	1	1	Bloom	
P	16833	1	3	Natural Shapeshifter	
B	restoration	Restoration	3
P	17063	5	5	Nature's Focus	Nature's Focus first: your casts go through while a mob hits you.
P	17069	5	5	Naturalist	
P	17106	3	3	Reflection	
P	0	1	1	Bloom	
P	17118	1	3	Subtlety	
P	17111	3	3	Improved Rejuvenation	
P	18562	1	1	Swiftmend	Swiftmend uses up a Rejuvenation or Regrowth for a big instant heal.
P	17118	2	3	Subtlety	
P	17116	1	1	Nature's Swiftness	
P	1309631	3	3	Living Spirit	
P	24968	1	5	Tranquil Spirit	
P	17074	5	5	Improved Regrowth	
P	408120	1	1	Wild Growth	
P	16814	5	5	Starlight Wrath	
P	16845	3	3	Moonglow	
P	1223082	2	2	Nature's Majesty	
P	1223083	1	1	Nature's Splendor	
P	16918	3	3	Improved Entangling Roots	
P	1223081	5	5	Genesis	
P	5570	1	1	Insect Swarm	
]==] }
B.HUNTER = { 1091, [==[
T	1	Deadly Aspects;Bestial Wrath;Frenzy;Bestial Discipline;Intimidation;Spirit Bond;Summon Hawk;Ferocity;Improved Mend Pet;Unleashed Fury;Bestial Swiftness;Improved Revive Pet;Pathfinding;Improved Aspect of the Monkey;Focused Fire;Endurance Training
T	2	Sniper Shot;Ranged Weapon Specialization;Rapid Recuperation;Scatter Shot;Barrage;Mortal Shots;Improved Serpent Sting;Trueshot Aura;Rapid Killing;Improved Arcane Shot;Lone Wolf;Careful Aim;Efficiency;Lethal Attacks;Improved Concussive Shot;Hawk Eye;Improved Stings
T	3	Strider Kick;Resourcefulness;Lacerating Strikes;Expose Prey;Deterrence;Surefooted;Survival Tactics;Counterattack;Improved Wing Clip;Clever Traps;Survivalist;Savage Strikes;Entrapment;Deflection;Improved Tracking;Lightning Reflexes;Survivalist's Discipline;Predator's Edge
B	beastmastery	Beast Mastery	1
P	19552	5	5	Deadly Aspects	Deadly Aspects first: more from Aspect of the Hawk while your pet holds the mob.
P	1223755	2	2	Focused Fire	
P	19583	3	5	Endurance Training	
P	19616	5	5	Unleashed Fury	Unleashed Fury adds pet damage, and your pet is most of your damage.
P	19596	1	1	Bestial Swiftness	
P	19598	5	5	Ferocity	
P	19577	1	1	Intimidation	Intimidation stuns through your pet: a breather when a mob turns on you.
P	19578	2	2	Spirit Bond	
P	19583	4	5	Endurance Training	
P	19621	5	5	Frenzy	
P	19574	1	1	Bestial Wrath	
P	19426	5	5	Lethal Attacks	
P	1223984	5	5	Careful Aim	
P	415405	2	2	Rapid Killing	
P	19416	3	5	Efficiency	
P	19485	5	5	Mortal Shots	
B	marksmanship	Marksmanship	2
P	19426	5	5	Lethal Attacks	Lethal Attacks first: crit for every shot.
P	1223984	5	5	Careful Aim	Careful Aim adds attack power from your Intellect.
P	415405	2	2	Rapid Killing	
P	1310661	3	3	Improved Stings	
P	19485	5	5	Mortal Shots	Mortal Shots makes your ranged crits hit much harder.
P	1299346	1	1	Trueshot Aura	
P	1223987	2	2	Rapid Recuperation	
P	19461	2	3	Barrage	
P	19507	5	5	Ranged Weapon Specialization	
P	1310687	1	1	Sniper Shot	
P	19552	5	5	Deadly Aspects	
P	19583	5	5	Endurance Training	
P	1223755	2	2	Focused Fire	
P	19616	5	5	Unleashed Fury	
P	19596	1	1	Bestial Swiftness	
P	19559	2	2	Pathfinding	
B	survival	Survival	3
P	24293	5	5	Improved Tracking	Improved Tracking first: keep tracking on for its bonus against the mobs you quest on.
P	19255	5	5	Survivalist	
P	19263	1	1	Deterrence	Deterrence is a dodge and parry cooldown for melee fights that go wrong.
P	19290	3	3	Surefooted	
P	19159	2	2	Savage Strikes	
P	19306	1	1	Counterattack	
P	1310627	3	5	Predator's Edge	
P	1310532	2	2	Expose Prey	
P	1310627	5	5	Predator's Edge	
P	1317257	1	1	Strider Kick	
P	19168	5	5	Lightning Reflexes	Lightning Reflexes adds Agility: more attack power, crit and dodge.
P	1310533	1	1	Lacerating Strikes	
P	19426	5	5	Lethal Attacks	
P	1223984	5	5	Careful Aim	
P	415405	2	2	Rapid Killing	
P	19416	3	5	Efficiency	
P	19485	5	5	Mortal Shots	
]==] }
B.MAGE = { 1112, [==[
T	1	Arcane Power;Arcane Instability;Arcane Mind;Presence of Mind;Missile Barrage;Arcane Meditation;Improved Counterspell;Arcane Shielding;Arcane Blast;Arcane Impact;Arcane Geometry;Arcane Resilience;Arcane Concentration;Magic Absorption;Arcane Subtlety;Improved Channeling;Wand Specialization;Arcane Wrath
T	2	Combustion;Fire Power;Blast Wave;Critical Mass;Master of Elements;Heating Up;Improved Fire Ward;Improved Scorch;Burning Soul;Pyroblast;Improved Flamestrike;Impact;Flame Throwing;Ignite;Incineration;Improved Fire Blast;Accelerant
T	3	Ice Barrier;Winter's Chill;Fingers of Frost;Improved Cone of Cold;Cold Snap;Ice Lance;Shatter;Ice Block;Arctic Reach;Improved Blizzard;Frost Channeling;Frostbite;Improved Frost Nova;Permafrost;Ice Shards;Improved Frostbolt;Frost Warding;Precision
B	frost	Frost	3
P	11070	5	5	Improved Frostbolt	Improved Frostbolt first: a faster Frostbolt is your main gain for the early levels.
P	11207	5	5	Ice Shards	Ice Shards makes Frost crits hit much harder.
P	29438	3	3	Precision	
P	11165	2	2	Improved Frost Nova	Improved Frost Nova and Ice Block are your escapes: freeze, step back, keep casting.
P	11958	1	1	Ice Block	
P	11170	3	3	Shatter	Shatter adds a large crit chance against frozen targets: Frost Nova, then Frostbolt or Ice Lance.
P	11175	1	3	Permafrost	
P	12472	1	1	Cold Snap	
P	11160	3	3	Frost Channeling	
P	1312002	1	1	Ice Lance	
P	11180	5	5	Winter's Chill	
P	11426	1	1	Ice Barrier	
P	6057	2	2	Wand Specialization	
P	28574	3	3	Arcane Resilience	
P	11213	5	5	Arcane Concentration	
P	11210	2	2	Arcane Subtlety	
P	29441	2	2	Magic Absorption	
P	11237	1	5	Improved Channeling	
P	18462	3	3	Arcane Meditation	
P	11237	2	5	Improved Channeling	
P	11252	1	2	Arcane Shielding	
B	arcane	Arcane	1
P	11237	5	5	Improved Channeling	Improved Channeling first: Arcane Missiles, and later Arcane Blast, keep going when a mob hits you.
P	11213	5	5	Arcane Concentration	Arcane Concentration gives free casts now and then, and opens Arcane Meditation.
P	400574	1	1	Arcane Blast	Arcane Blast is Forever's Arcane builder: each cast adds spell power for the next.
P	11242	3	3	Arcane Impact	
P	400588	1	2	Missile Barrage	
P	18462	3	3	Arcane Meditation	Arcane Meditation keeps mana coming back while you cast, so you drink less.
P	1326079	1	1	Arcane Wrath	Arcane Wrath, opened by Arcane Blast, is a nuke that grows with your maximum mana. Its point does not count toward the Arcane tiers, so the plan spends 32 points in Arcane.
P	11210	1	2	Arcane Subtlety	
P	400588	2	2	Missile Barrage	
P	12043	1	1	Presence of Mind	Presence of Mind makes one spell instant: an opener, or a finisher on a runner.
P	11232	5	5	Arcane Mind	
P	15058	3	3	Arcane Instability	
P	11210	2	2	Arcane Subtlety	
P	12042	1	1	Arcane Power	
P	11070	5	5	Improved Frostbolt	
P	11165	2	2	Improved Frost Nova	
P	11175	3	3	Permafrost	
P	11160	3	3	Frost Channeling	
P	29438	3	3	Precision	
P	11958	1	1	Ice Block	
P	16757	1	2	Arctic Reach	
P	1312002	1	1	Ice Lance	
B	fire	Fire	2
P	11069	5	5	Accelerant	
P	11119	5	5	Ignite	Ignite adds burn damage to every Fire crit.
P	11366	1	1	Pyroblast	Pyroblast is a big opener from range; cast it first, then Fireball.
P	18459	3	5	Incineration	
P	11103	1	3	Impact	
P	29074	3	3	Master of Elements	Master of Elements gives mana back on crits, so you rest less.
P	400624	1	1	Heating Up	
P	11103	2	3	Impact	
P	11115	3	3	Critical Mass	
P	11113	1	1	Blast Wave	
P	11103	3	3	Impact	
P	18459	5	5	Incineration	
P	11124	3	3	Fire Power	Fire Power raises your Fire damage for each of your Fire effects on the target: Ignite, Pyroblast's burn and the like.
P	11129	1	1	Combustion	
P	6057	2	2	Wand Specialization	
P	28574	3	3	Arcane Resilience	
P	11213	5	5	Arcane Concentration	
P	11210	2	2	Arcane Subtlety	
P	29441	2	2	Magic Absorption	
P	11237	1	5	Improved Channeling	
P	18462	3	3	Arcane Meditation	
P	11237	2	5	Improved Channeling	
P	11252	1	2	Arcane Shielding	
]==] }
B.PALADIN = { 1100, [==[
T	1	Light's Vigil;Holy Power;Holy Shock;Divine Precision;Divine Favor;Purifying Power;Illumination;Healing Light;Improved Seals;Spiritual Focus;Divine Strength;Holy Conduit;Reverence;Consecrated Ground;Infusion of Light;Boundless Light;Oath of Light
T	2	Divine Intellect;Templar's Bulwark;Redoubt;Reckoning;Holy Shield;Toughness;Sacred Duty;Improved Hammer of Justice;Improved Righteous Fury;Anticipation;Guardian's Favor;Precision;Shield Specialization;Swift Judgement;Iron Creed;Shieldsworn;Stoicism
T	3	Unyielding Faith;Vengeance;Repentance;Seal of Command;Two-Handed Weapon Specialization;Eye for an Eye;Pursuit of Justice;Sacred Arbiter;Sanctified Judgement;Vindication;Conviction;Improved Judgement;Benediction;Deflection;Champion of the Light;Unsealed Wrath;Turn Evil
B	retribution	Retribution	3
P	20101	5	5	Benediction	Benediction lowers the mana cost of Judgement, Holy Strike and seals, so you rest less between fights.
P	25956	2	2	Improved Judgement	
P	20117	3	3	Conviction	
P	20375	1	1	Seal of Command	Seal of Command is the main two-hander seal for leveling; take it as soon as it opens.
P	1311074	3	3	Sanctified Judgement	
P	9452	1	3	Vindication	
P	1311087	1	1	Sacred Arbiter	
P	20111	3	3	Two-Handed Weapon Specialization	
P	9452	2	3	Vindication	
P	20049	3	3	Vengeance	
P	20066	1	1	Repentance	
P	9452	3	3	Vindication	
P	1311084	5	5	Champion of the Light	
P	1310735	1	1	Unsealed Wrath	
P	26022	2	2	Pursuit of Justice	
P	20262	5	5	Divine Strength	
P	20224	5	5	Improved Seals	
P	20060	5	5	Deflection	
P	9799	2	2	Eye for an Eye	
P	9453	1	2	Unyielding Faith	
B	holy	Holy	1
P	20205	5	5	Spiritual Focus	
P	20224	5	5	Improved Seals	
P	1310899	2	2	Reverence	
P	20210	5	5	Illumination	
P	20216	1	1	Divine Favor	
P	426065	2	2	Infusion of Light	
P	1311606	1	1	Holy Shock	Holy Shock is a talent on Forever: an instant heal or Holy hit, handy for emergencies and for pulling.
P	20237	3	3	Healing Light	
P	1237268	1	2	Holy Conduit	
P	5923	5	5	Holy Power	
P	1310911	1	1	Light's Vigil	Light's Vigil turns Holy Shock into a group-heal burst; this is the signature Forever Holy talent.
P	20101	5	5	Benediction	
P	25956	2	2	Improved Judgement	
P	20117	3	3	Conviction	
P	20375	1	1	Seal of Command	
P	1311074	3	3	Sanctified Judgement	
P	26022	2	2	Pursuit of Justice	
P	9452	3	3	Vindication	
P	9453	1	2	Unyielding Faith	
B	protection	Protection	2
P	20127	5	5	Redoubt	
P	20189	3	3	Precision	
P	1224697	2	2	Sacred Duty	
P	20150	2	2	Shield Specialization	
P	1311015	1	1	Templar's Bulwark	
P	20143	2	5	Toughness	
P	20468	3	3	Improved Righteous Fury	
P	1310994	1	1	Swift Judgement	
P	20096	1	5	Anticipation	
P	20925	1	1	Holy Shield	
P	20096	5	5	Anticipation	
P	1311034	3	3	Iron Creed	
P	20143	4	5	Toughness	
P	0	1	1	Shieldsworn	
P	20143	5	5	Toughness	
P	20487	3	3	Improved Hammer of Justice	
P	20177	5	5	Reckoning	
P	20174	1	2	Guardian's Favor	
P	20262	5	5	Divine Strength	
P	20224	5	5	Improved Seals	
]==] }
B.PRIEST = { 1114, [==[
T	1	Penance;Renewed Hope;Power Infusion;Mental Strength;Improved Mana Burn;Soul Warding;Divine Aegis;Improved Inner Fire;Mental Agility;Meditation;Inner Focus;Martyrdom;Improved Power Word: Shield;Silent Resolve;Twin Disciplines;Wand Specialization;Holy Precision;Power in Light
T	2	Prayer of Mending;Spiritual Healing;Spiritual Guidance;Spirit of Redemption;Litany of Light;Searing Light;Improved Healing;Holy Reach;Inspiration;Blessed Recovery;Holy Nova;Divine Fury;Spell Warding;Improved Renew;Twilight Focus;Holy Specialization;Holy Binding
T	3	Shadowform;Darkness;Devouring Contagion;Vampiric Embrace;Shadow Weaving;Dark Inspiration;Silence;Improved Mind Flay;Mind Flay;Improved Psychic Scream;Shadow Reach;Improved Shadow Word: Pain;Improved Mind Blast;Blackout;Spirit Tap;Shadow Focus;Early Demise
B	shadow	Shadow	3
P	15270	5	5	Spirit Tap	Spirit Tap first: after each kill your regen jumps, so you drink far less.
P	15275	2	2	Improved Shadow Word: Pain	
P	15273	3	5	Improved Mind Blast	
P	15407	1	1	Mind Flay	Mind Flay is your main damage and slow from here; Improved Mind Flay makes it hit harder.
P	1225139	2	2	Improved Mind Flay	
P	15273	5	5	Improved Mind Blast	
P	15260	3	5	Shadow Focus	
P	15286	1	1	Vampiric Embrace	Vampiric Embrace heals you from your Shadow damage.
P	15257	3	3	Shadow Weaving	
P	1309950	2	2	Devouring Contagion	
P	15260	4	5	Shadow Focus	
P	15259	5	5	Darkness	
P	15473	1	1	Shadowform	
P	14524	2	2	Wand Specialization	
P	1225132	5	5	Twin Disciplines	
P	14531	2	2	Martyrdom	
P	1309957	1	3	Holy Precision	
P	14748	3	3	Improved Power Word: Shield	
P	14521	3	3	Meditation	
P	402000	1	1	Soul Warding	
P	14751	1	1	Inner Focus	
P	18551	2	5	Mental Strength	Mental Strength comes last: on Forever its points do not count toward the Discipline tiers.
B	discipline	Discipline	1
P	1309969	5	5	Power in Light	Power in Light first: more Smite damage, your main attack as Discipline, on targets with your Holy Fire or Shadow Word: Pain.
P	1225132	5	5	Twin Disciplines	
P	14748	3	3	Improved Power Word: Shield	Improved Power Word: Shield: a bigger shield is fewer interrupted casts and less healing.
P	14520	3	3	Mental Agility	
P	402000	1	1	Soul Warding	
P	14521	3	3	Meditation	
P	402174	1	1	Penance	Penance is a channelled burst of Holy damage or healing: use it on every mob.
P	425280	5	5	Renewed Hope	
P	431622	3	3	Divine Aegis	
P	14751	1	1	Inner Focus	
P	10060	1	1	Power Infusion	
P	15270	5	5	Spirit Tap	
P	15275	2	2	Improved Shadow Word: Pain	
P	15260	3	5	Shadow Focus	
P	15407	1	1	Mind Flay	
P	1225139	2	2	Improved Mind Flay	
P	15273	5	5	Improved Mind Blast	
P	15326	2	5	Blackout	
B	holy	Holy	2
P	14889	5	5	Holy Specialization	Holy Specialization first: more crits on Smite and on your heals.
P	18530	5	5	Divine Fury	Divine Fury speeds up Smite, Holy Fire and your big heals.
P	15237	1	1	Holy Nova	
P	14892	1	3	Inspiration	
P	14908	3	3	Improved Renew	
P	14909	2	2	Searing Light	
P	14912	3	3	Improved Healing	
P	20711	1	1	Spirit of Redemption	
P	401937	1	1	Holy Binding	
P	14901	5	5	Spiritual Guidance	Spiritual Guidance adds 25% of your Spirit to your healing but only 8% to your damage: Spirit gear helps your heals most.
P	14898	3	3	Spiritual Healing	
P	401859	1	1	Prayer of Mending	
P	14524	2	2	Wand Specialization	
P	1225132	5	5	Twin Disciplines	
P	14531	2	2	Martyrdom	
P	1309957	1	3	Holy Precision	
P	14748	3	3	Improved Power Word: Shield	
P	14521	3	3	Meditation	
P	402000	1	1	Soul Warding	
P	14751	1	1	Inner Focus	
P	18551	2	5	Mental Strength	Mental Strength comes last: on Forever its points do not count toward the Discipline tiers.
]==] }
B.ROGUE = { 1111, [==[
T	1	Mutilate;Seal Fate;Improved Kidney Shot;Venom;Improved Poisons;Vile Poisons;Cold Blood;Lethality;Improved Expose Armor;Vigor;Ruthlessness;Malice;Remorseless Attacks;Improved Slice and Dice;Improved Gouge;Relentless Strikes;Blood Splatter
T	2	Puncturing Wounds;Adrenaline Rush;Weapon Expertise;Hack and Slash;Blade Flurry;Aggression;Improved Sprint;Improved Kick;Riposte;Endurance;Precision;Deflection;Dual Wield Specialization;Flawless Execution;Lightning Reflexes;Coup de Grace;Efficient Strikes;Composure;Flash of Steel
T	3	Premeditation;Dirty Deeds;Preparation;Heightened Senses;Hemorrhage;Improved Ambush;Setup;Serrated Blades;Elusiveness;Ghostly Strike;Initiative;Camouflage;Dirty Tricks;Opportunity;Master of Deception;Quick Getaway;Boot Knife;Death Mark
B	combat	Combat	2
P	13732	2	2	Efficient Strikes	
P	14162	3	3	Coup de Grace	
P	13705	3	3	Precision	
P	13713	3	3	Deflection	
P	14251	1	1	Riposte	Riposte follows each parry with a heavy strike that also disarms.
P	1224716	3	3	Puncturing Wounds	
P	30919	2	2	Weapon Expertise	
P	18427	3	3	Aggression	
P	13877	1	1	Blade Flurry	Blade Flurry is faster attacks and cleave on demand; Hack and Slash then adds extra attacks with swords and axes.
P	13715	2	2	Dual Wield Specialization	
P	13960	5	5	Hack and Slash	
P	0	2	5	Flash of Steel	
P	13750	1	1	Adrenaline Rush	
P	14138	5	5	Malice	
P	14156	3	3	Ruthlessness	
P	14144	2	2	Remorseless Attacks	
P	14128	2	2	Lethality	
P	14983	2	2	Vigor	
P	0	1	1	Blood Splatter	
P	14113	3	5	Improved Poisons	
P	14165	2	3	Improved Slice and Dice	
B	assassination	Assassination	1
P	14138	5	5	Malice	
P	14156	3	3	Ruthlessness	
P	14144	2	2	Remorseless Attacks	
P	14128	2	2	Lethality	
P	14983	2	2	Vigor	
P	0	1	1	Blood Splatter	
P	14177	1	1	Cold Blood	
P	14113	4	5	Improved Poisons	Improved Poisons puts poisons on more often and makes charges last; take them as soon as you train poisons.
P	1310703	1	1	Venom	
P	14179	4	5	Relentless Strikes	
P	14186	3	3	Seal Fate	
P	14179	5	5	Relentless Strikes	
P	14113	5	5	Improved Poisons	
P	1310707	1	1	Mutilate	
P	13732	2	2	Efficient Strikes	
P	14162	3	3	Coup de Grace	
P	13705	3	3	Precision	
P	13713	3	3	Deflection	
P	14251	1	1	Riposte	
P	1224716	3	3	Puncturing Wounds	
P	30919	2	2	Weapon Expertise	
P	18427	3	3	Aggression	
B	subtlety	Subtlety	3
P	14057	5	5	Opportunity	
P	13975	3	3	Camouflage	
P	14082	2	2	Dirty Deeds	
P	14171	3	3	Serrated Blades	
P	13976	2	3	Initiative	
P	14278	1	1	Ghostly Strike	
P	13976	3	3	Initiative	
P	14079	3	3	Improved Ambush	Improved Ambush and Initiative make the opener the fight: a likely crit and extra combo points.
P	16511	1	1	Hemorrhage	Hemorrhage is your main builder from here, with any weapon, and it adds to Rupture damage.
P	14185	1	1	Preparation	
P	14183	1	1	Premeditation	
P	13983	2	3	Setup	
P	0	5	5	Boot Knife	
P	0	1	1	Death Mark	
P	13732	2	2	Efficient Strikes	
P	14162	3	3	Coup de Grace	
P	13705	3	3	Precision	
P	13713	3	3	Deflection	
P	14251	1	1	Riposte	
P	1224716	3	3	Puncturing Wounds	
P	30919	2	2	Weapon Expertise	
P	18427	3	3	Aggression	
]==] }
B.SHAMAN = { 1082, [==[
T	1	Lightning Overload;Elemental Reach;Earthbound;Eye of the Storm;Trial by Fire;Elemental Warding;Elemental Fury;Reverberation;Elemental Focus;Elemental Devastation;Call of Flame;Elemental Alacrity;Concussion;Convection;Call of Thunder;Lightning Mastery
T	2	Rage of the Farseer;Maelstrom Weapon;Improved Stormstrike;Stormstrike;Mental Quickness;Spirit Weapons;Toughness;Flurry;Anticipation;Shamanistic Focus;Elemental Weapons;Improved Lightning Shield;Improved Ghost Wolf;Thundering Strikes;Guardian Totems;Mental Dexterity;Ancestral Knowledge;Earth's Grasp
T	3	Riptide;Purification;Nature's Swiftness;Healing Way;Mana Tide Totem;Tidal Focus;Restorative Totems;Ancestral Healing;Water Shield;Healing Focus;Mindfulness;Totemic Focus;Natural Grace;Improved Reincarnation;Tidal Mastery;Improved Healing Wave
B	enhancement	Enhancement	2
P	16255	5	5	Thundering Strikes	Thundering Strikes first: crit for spells and attacks, and the way into the tree.
P	415140	3	3	Mental Dexterity	Mental Dexterity turns your Intellect into attack power, so mana gear helps your melee too; it also opens Flurry.
P	16261	3	3	Improved Lightning Shield	
P	16266	3	3	Elemental Weapons	
P	1223030	1	1	Shamanistic Focus	
P	16256	5	5	Flurry	Flurry speeds up your swings after a crit and is the core of Enhancement's damage.
P	17364	1	1	Stormstrike	Stormstrike is an instant strike that raises the damage your next spells do.
P	30812	2	2	Mental Quickness	
P	1223031	2	2	Improved Stormstrike	
P	408498	5	5	Maelstrom Weapon	Maelstrom Weapon makes your next Lightning Bolt faster and cheaper as you hit.
P	425336	1	1	Rage of the Farseer	
P	16035	5	5	Concussion	
P	16040	5	5	Reverberation	
P	16164	1	1	Elemental Focus	
P	16038	3	3	Call of Flame	
P	30160	3	3	Elemental Devastation	
P	16578	3	3	Elemental Alacrity	
B	elemental	Elemental	1
P	16035	5	5	Concussion	Concussion first: more damage from Lightning Bolt and Earth Shock, your two main spells.
P	16038	3	3	Call of Flame	
P	16040	2	5	Reverberation	
P	16164	1	1	Elemental Focus	Elemental Focus makes some casts free, which is the main mana saver for the early levels.
P	16578	3	3	Elemental Alacrity	
P	16040	5	5	Reverberation	
P	29062	3	3	Eye of the Storm	
P	408490	1	1	Call of Thunder	
P	408438	3	3	Lightning Overload	Lightning Overload sometimes casts a second, smaller Lightning Bolt for free.
P	28999	1	2	Elemental Reach	
P	16089	5	5	Elemental Fury	
P	16166	1	1	Lightning Mastery	
P	17485	5	5	Ancestral Knowledge	
P	16255	5	5	Thundering Strikes	
P	16261	3	3	Improved Lightning Shield	
P	1223030	1	1	Shamanistic Focus	
P	16258	2	2	Guardian Totems	
P	16262	2	2	Improved Ghost Wolf	
P	16043	2	2	Earth's Grasp	
B	restoration	Restoration	3
P	16179	5	5	Tidal Focus	Tidal Focus first: cheaper heals, and more hit for your Lightning Bolts while you quest.
P	16173	5	5	Totemic Focus	Totemic Focus: cheaper totems, which you drop on every pull while leveling.
P	408510	1	1	Water Shield	
P	1223033	3	3	Mindfulness	Mindfulness keeps half your mana regeneration going while casting.
P	16181	1	3	Healing Focus	
P	16187	5	5	Restorative Totems	
P	16188	1	1	Nature's Swiftness	Nature's Swiftness makes one heal instant: your emergency button.
P	29206	3	3	Healing Way	
P	16190	1	1	Mana Tide Totem	
P	16178	5	5	Purification	
P	408521	1	1	Riptide	
P	16035	5	5	Concussion	
P	16039	5	5	Convection	
P	16038	3	3	Call of Flame	
P	16164	1	1	Elemental Focus	
P	16578	3	3	Elemental Alacrity	
P	16040	3	5	Reverberation	
]==] }
B.WARLOCK = { 1116, [==[
T	1	Wrack;Shadow Mastery;Soul Siphon;Siphon Life;Curse of Exhaustion;Nightfall;Amplify Curse;Pandemic;Fel Concentration;Improved Bane of Agony;Improved Drains;Improved Life Tap;Soul Harvest;Grim Reach;Improved Corruption;Suppression;Malevolence
T	2	Demonic Pact;Master Demonologist;Soul Link;Demonic Knowledge;Improved Felhunter;Fel Domination;Demonic Brand;Decimation;Master Summoner;Demonic Energies;Demonic Sacrifice;Improved Sayaad;Demonic Aegis;Fel Vitality;Improved Voidwalker;Improved Health Funnel;Unholy Power;Demonic Embrace;Improved Imp
T	3	Incinerate;Shadow and Flame;Bane of Havoc;Fire and Brimstone;Pyroclasm;Agonizing Flames;Conflagrate;Destructive Reach;Intensity;Ruin;Shadowburn;Molten Skin;Aftermath;Cataclysm;Bane;Improved Shadow Bolt
B	affliction	Affliction	1
P	17810	5	5	Improved Corruption	Improved Corruption makes Corruption instant: the core of Affliction leveling.
P	18182	2	2	Improved Life Tap	
P	403511	3	3	Improved Drains	Improved Drains and Soul Harvest make Drain Life a heal and Drain Soul a mana return on kills.
P	437032	2	2	Soul Harvest	
P	18827	2	2	Improved Bane of Agony	
P	18288	1	1	Amplify Curse	
P	18094	2	2	Nightfall	Nightfall gives an instant Shadow Bolt now and then while your damage over time ticks.
P	17783	3	3	Fel Concentration	
P	18265	1	1	Siphon Life	Siphon Life adds another self-heal over time to the rotation.
P	17804	3	3	Soul Siphon	
P	18223	1	1	Curse of Exhaustion	
P	18271	5	5	Shadow Mastery	Shadow Mastery adds damage to every Shadow spell.
P	1316697	1	1	Wrack	
P	18697	5	5	Demonic Embrace	
P	18705	3	3	Improved Voidwalker	
P	18703	2	2	Improved Health Funnel	
P	18788	1	1	Demonic Sacrifice	
P	18709	2	2	Master Summoner	
P	18731	3	3	Fel Vitality	
P	18708	1	1	Fel Domination	
P	1235316	2	2	Demonic Aegis	
P	18769	1	5	Unholy Power	
B	demonology	Demonology	2
P	18697	5	5	Demonic Embrace	Demonic Embrace first: more Stamina means more Life Taps and fewer deaths.
P	18705	3	3	Improved Voidwalker	Improved Voidwalker makes your tank pet hold mobs better and shield you.
P	1235316	2	2	Demonic Aegis	
P	18788	1	1	Demonic Sacrifice	
P	18731	3	3	Fel Vitality	
P	18703	1	2	Improved Health Funnel	
P	18709	2	2	Master Summoner	
P	18708	1	1	Fel Domination	
P	1225214	2	2	Demonic Energies	
P	19028	1	1	Soul Link	Soul Link shares your damage with your pet: with a Voidwalker you rarely die.
P	412732	3	3	Demonic Knowledge	
P	1225217	1	3	Improved Felhunter	
P	23785	5	5	Master Demonologist	
P	425464	1	1	Demonic Pact	
P	17810	5	5	Improved Corruption	The rest goes to Affliction: an instant Corruption, stronger drains and Life Tap, and Nightfall's free Shadow Bolts.
P	403511	3	3	Improved Drains	
P	18182	2	2	Improved Life Tap	
P	437032	2	2	Soul Harvest	
P	18827	2	2	Improved Bane of Agony	
P	18288	1	1	Amplify Curse	
P	18094	2	2	Nightfall	
P	17783	3	3	Fel Concentration	
B	destruction	Destruction	3
P	17788	5	5	Bane	Bane first: faster Shadow Bolts and Immolates.
P	17778	3	3	Cataclysm	
P	1225220	2	5	Molten Skin	
P	17877	1	1	Shadowburn	
P	17959	5	5	Ruin	Ruin makes Destruction crits hit much harder.
P	1293817	1	1	Conflagrate	Conflagrate turns your Immolate into burst damage; open with Immolate, then Conflagrate.
P	18135	3	3	Intensity	
P	1225228	1	1	Bane of Havoc	
P	18073	2	2	Pyroclasm	
P	412751	3	3	Fire and Brimstone	
P	426316	5	5	Shadow and Flame	
P	412758	1	1	Incinerate	
P	17810	5	5	Improved Corruption	The rest goes to Affliction: an instant Corruption, stronger drains and Life Tap, and Nightfall's free Shadow Bolts.
P	403511	3	3	Improved Drains	
P	18182	2	2	Improved Life Tap	
P	437032	2	2	Soul Harvest	
P	18827	2	2	Improved Bane of Agony	
P	18288	1	1	Amplify Curse	
P	18094	2	2	Nightfall	
P	17783	2	3	Fel Concentration	
]==] }
B.WARRIOR = { 1117, [==[
T	1	Mortal Strike;Improved Hamstring;Weaponmaster;Sweeping Strikes;Impale;Two-Handed Weapon Specialization;Spearing Strike;Deep Wounds;Anger Management;Improved Overpower;Improved Tactical Mastery;Improved Charge;Improved Rend;Deflection;Improved Heroic Strike;Bloodthrill;Improved Slam
T	2	Improved Intercept;Death Wish;Flurry;Bloodthirst;Enrage;Improved Execute;Dual Wield Specialization;Blood Craze;Piercing Howl;Unbridled Wrath;Booming Voice;Cruelty;Furious Precision;Improved Whirlwind;Improved Berserker Rage;Lingering Rage;Gore Drinker;Reckless Swings
T	3	Shield Slam;Focused Rage;Bastion;Improved Shield Bash;Improved Shield Wall;Concussion Blow;Vanguard;Improved Disarm;Improved Sunder Armor;Improved Revenge;Last Stand;Master of Defense;Improved Thunder Clap;Improved Bloodrage;Anticipation;Shield Specialization;Defiance;Iron Will
B	arms	Arms	1
P	12282	3	3	Improved Heroic Strike	Improved Heroic Strike first: Heroic Strike is your main rage dump, and a cheaper one means more of them.
P	16462	2	5	Deflection	
P	12295	3	3	Improved Tactical Mastery	Improved Tactical Mastery keeps rage when you swap stances, so Charge, Overpower and Battle Stance openers cost you nothing.
P	16462	4	5	Deflection	
P	12296	1	1	Anger Management	Anger Management is a steady rage trickle in every fight; on Forever it also slows rage loss between pulls.
P	12286	3	3	Improved Rend	
P	12834	3	3	Deep Wounds	Improved Rend and Deep Wounds turn your crits into bleeds; Deep Wounds also opens Impale.
P	12163	3	3	Two-Handed Weapon Specialization	
P	16493	2	2	Impale	
P	12292	1	1	Sweeping Strikes	Sweeping Strikes makes two-mob pulls quick; Weaponmaster then adds crit, armor penetration or extra attacks for your weapon type.
P	1290261	5	5	Weaponmaster	
P	12862	2	2	Improved Slam	Improved Slam stops Slam from resetting your swing: a free hit between big two-hander swings.
P	12294	1	1	Mortal Strike	
P	12320	5	5	Cruelty	
P	12322	5	5	Unbridled Wrath	
P	12323	1	1	Piercing Howl	
P	16487	3	3	Blood Craze	
P	12321	1	5	Booming Voice	
P	12317	5	5	Enrage	Enrage finishes the plan: a damage boost that is often up while you take hits.
B	fury	Fury	2
P	12320	5	5	Cruelty	Cruelty first: more crit for every build, and the way into the Fury tree.
P	12322	5	5	Unbridled Wrath	Unbridled Wrath means more rage from every swing, which matters most with two fast weapons.
P	12323	1	1	Piercing Howl	Piercing Howl stops runners and lets you walk away from a bad pull.
P	16487	3	3	Blood Craze	
P	1323964	1	5	Lingering Rage	
P	12317	5	5	Enrage	Enrage raises your physical damage after you are hit, so it is often up while you take hits.
P	12328	1	1	Death Wish	Death Wish is a big cooldown for elites and a fear breaker. It also opens Bloodthirst.
P	23584	5	5	Dual Wield Specialization	Dual Wield Specialization: more off-hand damage and rage now that you carry two weapons.
P	12319	3	3	Flurry	
P	1310315	2	2	Improved Whirlwind	
P	23881	1	1	Bloodthirst	
P	1323967	2	2	Gore Drinker	Gore Drinker turns your rage cooldowns into self-healing, so you rest less.
P	12282	3	3	Improved Heroic Strike	Spare points go to Arms for cheaper Heroic Strikes, stance-swap rage, Anger Management and Deep Wounds.
P	16462	2	5	Deflection	
P	12295	3	3	Improved Tactical Mastery	
P	16462	4	5	Deflection	
P	12296	1	1	Anger Management	
P	12286	3	3	Improved Rend	
P	12834	3	3	Deep Wounds	
B	protection	Protection	3
P	12298	5	5	Shield Specialization	Shield Specialization: more blocks, and on Forever each block also gives rage.
P	12797	3	3	Improved Revenge	Improved Revenge makes Revenge, which you can use after each block, a real damage hit.
P	12301	2	2	Improved Bloodrage	
P	12975	1	1	Last Stand	Last Stand is your emergency cooldown when a pull goes wrong.
P	1310316	2	2	Master of Defense	
P	12297	3	5	Anticipation	
P	1310317	1	1	Vanguard	Vanguard lets you Charge from Defensive Stance: no stance dance to open a pull.
P	12308	3	3	Improved Sunder Armor	
P	12809	1	1	Concussion Blow	Concussion Blow is a stun on demand, for an interrupt or to reach a runner.
P	29787	3	3	Focused Rage	
P	12297	5	5	Anticipation	
P	16538	5	5	Bastion	Bastion adds damage to everything you do with a shield on; it is what makes Protection level well.
P	23922	1	1	Shield Slam	
P	12792	3	3	Defiance	Defiance, Improved Thunder Clap and Improved Shield Wall round out the tank kit for dungeons.
P	12287	3	3	Improved Thunder Clap	
P	12312	2	2	Improved Shield Wall	
P	12311	1	2	Improved Shield Bash	
P	12282	3	3	Improved Heroic Strike	
P	16462	2	5	Deflection	
P	12295	3	3	Improved Tactical Mastery	
P	16462	4	5	Deflection	
]==] }

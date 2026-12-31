-- Written by source/prof.py from the profession guides and game data of Polestar, Copyright (C) the Polestar authors, GPL-3.0.
local _, ns = ...
ns.Data = {}
ns.Name = {}
ns.Name[171] = "Alchemy"
ns.Data[171] = [==[
R	Apprentice	0	75	1	t	1386,2132,2391,2837,3009,3184,3347,4609,4611,11044,11046,11047,257005,257019	
C	1	10	1245250	Elixir of Minor Force	9	765:9,3371:9				
C	10	55	7183	Elixir of Minor Defense	45	765:45,2447:45,3371:45				
R	Journeyman	50	150	10	t	3347,4609,3009	
C	55	65	2331	Minor Mana Potion	10	785:10,2447:10,3371:10	3347,4609,3009			
C	65	90	2334	Elixir of Minor Fortitude	28	2449:56,2447:28,3371:28	3347,4609,3009	No points past 75 until Journeyman is trained.		
C	90	120	3171	Elixir of Wisdom	30	785:30,2450:60,3371:30	3347,4609,3009			
C	120	130	3173	Lesser Mana Potion	10	785:10,3820:10,3371:10	3347,4609,3009			
C	130	150	7837	Fire Oil	20	6359:40,3371:20	259585,4611	Each craft makes 2 oils.		
R	Expert	125	225	20	t	4611,259585	
C	150	165	7845	Elixir of Fire Power	15	6371:30,3356:15,3372:15	259585,4611			
C	165	195	3452	Mana Potion	36	3820:36,3356:36,3372:36	259585,4611			
C	195	225	7259	Nature Protection Potion	36	3357:36,3820:36,3372:36	p5594,2848,8158			
R	Artisan	200	300	35	t	1386,259585	
C	225	235	7259	Nature Protection Potion	26	3357:26,3820:26,3372:26	p5594,2848,8158	Green for the last 5 points: a few extra may be needed.		
C	235	250	11465	Elixir of Greater Intellect	15	8839:15,3358:15,8925:15	259585,1386			
C	250	260	17551	Stonescale Oil	47	13422:47,3372:47	259585,1386	Each craft makes 2 oils.		
C	260	265	11465	Elixir of Greater Intellect	10	8839:10,3358:10,8925:10	259585,1386			
C	265	300	17554	Elixir of Greater Defense	44	13423:88,8838:44,8925:44		Yellow from 280: short of 300? A few more do it.		
]==]
ns.Name[164] = "Blacksmithing"
ns.Data[164] = [==[
R	Apprentice	0	75	1	t	10266,4605,10278,3174,276067,252479,251913	
C	1	25	2660	Rough Sharpening Stone	30	2835:30				
C	25	75	3320	Rough Grinding Stone	84	2835:168	252479,251913,10266,4605,10278,3174,276067			
R	Journeyman	50	150	10	t	1383,4596,2998,276067,252479	
C	75	84	3326	Coarse Grinding Stone	60	2836:120	252479,1383,4596,2998,276067			
C	84	95	2668	Rough Bronze Leggings	11	2841:66	252479,1383,4596,2998,276067	These carry on from wherever the stones left you.		
C	95	100	2672	Patterned Bronze Bracers	5	2841:25,3478:10	252479,1383,4596,2998,276067			
C	100	115	3337	Heavy Grinding Stone	30	2838:90	2836			
C	115	125	2672	Patterned Bronze Bracers	10	2841:50,3478:20	252479,1383,4596,2998,276067			
C	125	140	3333	Silvered Bronze Gauntlets	15	2841:120,2842:15,3478:30	252479,1383,4596,2998,276067	Silver Bar dear? 15 Bronze Warhammers reach 140 too.		
R	Expert	125	225	20	t	3355	
C	140	175	3501	Green Iron Bracers	40	3575:240,2605:40	3355			
C	175	180	9920	Solid Grinding Stone	8	7912:32	2836			
C	180	185	9918	Solid Sharpening Stone	28	7912:28	3355	Green from 180: short of 185? A few more do it.		
C	185	195	7223	Golden Scale Bracers	15	3859:75,3486:30	2836	The Alliance Armorsmithing quest asks for 6 of these.		
C	195	210	9931	Mithril Plate Pants	17	3860:204	3355			
R	Artisan	200	300	35	t	2836	
C	210	215	9993	Heavy Mithril Axe	6	3860:72,3864:12,7966:6,4234:24	2836	The Weaponsmithing quest asks for 2 of these.		
C	215	225	9961	Mithril Coif	10	3860:100,4338:60	2836	The Armorsmithing quest asks for 2 of these.		
C	225	235	16641	Dense Sharpening Stone	16	12365:16	2836			
C	235	240	9968	Heavy Mithril Boots	11	3860:154,4304:44	2836	The Armorsmithing quest asks for 2 of these.		
C	240	245	16647	Imperial Plate Belt	5	12359:110,8170:30,7909:5				
C	245	270	16649	Imperial Plate Bracers	27	12359:540,7910:27				
C	270	290	16657	Imperial Plate Boots	20	12359:680,7910:20,7909:20				
C	290	300	16730	Imperial Plate Leggings	10	12359:440,7910:20				
]==]
ns.Name[333] = "Enchanting"
ns.Data[333] = [==[
R	Apprentice	0	75	1	t	11066,11067,11071,266881,5695,3345,4616,3011,257004,257020	
C	1	2	7421	Runed Copper Rod	1	6217:1,247786:1		A tool: it stays in your bags; every enchant needs it.		
D	2	20
C	2	20	7418	Enchant Bracer - Inferior Stamina	18	247786:18		Any bracer you wear or carry takes them all.		
C	20	70	7420	Enchant Chest - Inferior Stamina	50	10940:50	3345,4616,3011	Any chest piece you wear or carry takes them all.		
R	Journeyman	50	150	10	t	3345,4616,3011	
C	70	85	7420	Enchant Chest - Inferior Stamina	21	10940:21	3345,4616,3011			
C	85	100	7457	Enchant Bracer - Minor Stamina	15	10940:30	3345,4616,3011			
C	100	109	7771	Enchant Cloak - Minor Protection	9	10940:18	3345,4616,3011	Any cloak you wear or carry takes them all.		
C	109	110	7795	Runed Silver Rod	1	6338:1,10940:3,10938:4,1210:1	3345,4616,3011	A tool: the enchants from 130 need it in your bags.		
C	110	130	7771	Enchant Cloak - Minor Protection	29	10940:58	3345,4616,3011	Short of 130? The boots next carry on from there.		
C	130	150	7863	Enchant Boots - Minor Stamina	20	10940:80	3345,4616,3011	Any boots you wear or carry take them all.		
R	Expert	125	225	20	t	11074	
C	150	151	13628	Runed Golden Rod	1	11128:1,5500:1,11082:1,11083:1	11074	A tool: the enchants from 160 need it in your bags.		
C	151	165	25125	Minor Mana Oil	16	11083:16,17034:32,3372:16	p3346,3012,4617,5757,5758,15419,257020			
C	165	200	13637	Enchant Boots - Lesser Agility	44	11083:44	11074	Yellow from 180: short of 200? A few more do it.		
C	200	201	13702	Runed Truesilver Rod	1	11144:1,7971:1,11135:1,11137:1	11074	A tool: the enchants from 205 need it in your bags.		
C	201	220	25126	Lesser Wizard Oil	25	11137:25,17035:50,3372:25	p3346,3012,4617,5757,5758,15419,257020			
C	220	225	13746	Enchant Cloak - Greater Defense	5	11137:5	11074			
R	Artisan	200	300	35	t		
C	225	250	13815	Enchant Gloves - Agility	34	11137:34		Yellow from 230: short of 250? A few more do it.		
C	250	270	25127	Lesser Mana Oil	26	11176:26,8831:26,8925:26	p15419			
C	270	275	20017	Enchant Shield - Greater Stamina	5	11176:30	p4561	Any shield takes them all; they come back at 295.		
C	275	295	25128	Wizard Oil	26	16204:78,4625:52,8925:26	p15419			
C	295	299	20017	Enchant Shield - Greater Stamina	8	11176:48	p4561	No use for the rod yet? One more shield does it.		
C	299	300	20051	Runed Arcanite Rod	1	16206:1,13926:1,16204:10,16203:4,14343:4,14344:2	p12022	A tool: many enchants at 300 need this rod.		
]==]
ns.Name[202] = "Engineering"
ns.Data[202] = [==[
R	Apprentice	0	75	1	t	2857,4586,11025,10993,251684,11017,11031	
C	1	35	3918	Rough Blasting Powder	56	2835:56				
C	35	55	3922	Handful of Copper Bolts	28	2840:28	11017,11031			
C	55	56	7430	Arclight Spanner	1	2840:6	251684,2857,4586,11025,10993,11017,11031	A tool: it stays in your bags; many recipes need it.		
R	Journeyman	50	150	10	t	11017,11031	
C	56	75	3923	Rough Copper Bomb	28	2840:28,4359:28,4357:56,2589:28	11017,11031			
C	75	90	3929	Coarse Blasting Powder	51	2836:51	11017,11031			
C	90	100	3931	Coarse Dynamite	17	4364:51,2589:17	11017,11031	Green from 97; the Silver Contacts next carry on.		
C	100	105	3973	Silver Contact	5	2842:5	8736			
C	105	125	3938	Bronze Tube	25	2841:50,2880:25	8736			
C	125	135	3978	Standard Scope	10	4371:10,1206:10	11017,11031			
M			3945	Heavy Blasting Powder	40	2838:40	8736	These give points too.		
C	135	150	3942	Whirring Bronze Gizmo	15	2841:30,2592:15	8736			
R	Expert	125	225	20	t	11017	
C	150	160	3953	Bronze Framework	15	2841:30,2319:15,2592:15	8736			
C	160	175	3955	Explosive Sheep	15	4382:15,4375:15,4377:30,2592:30	8736	Goblin Engineering at 200 asks for 5 of these.		
C	175	193	12585	Solid Blasting Powder	61	7912:122	8736			
C	193	194	12590	Gyromatic Micro-Adjustor	1	3859:4	11017	A tool: some Engineering recipes need it in your bags.		
C	194	195	3962	Iron Grenade	3	3575:3,4377:3,4306:3	11017			
C	195	200	12589	Mithril Tube	6	3860:18	8736	Gnomish Engineering at 200 asks for 6 of these.		
R	Artisan	200	300	35	t	8736	
C	200	215	12591	Unstable Trigger	21	3860:21,4338:21,10505:21	8736			
C	215	238	12599	Mithril Casing	40	3860:120	8736			
C	238	250	12619	Hi-Explosive Bomb	20	10561:40,10560:20,10505:40	8736			
C	250	260	19788	Dense Blasting Powder	44	12365:88	8736	The Thorium Shells at 286 use 14, with those plans.		
C	260	286	19791	Thorium Widget	28	12359:84,14047:28	p3413			
C	286	300	19795	Thorium Tube	15	12359:90	p11185	Yellow from 295: short of 300? A few more do it.		
]==]
ns.Name[182] = "Herbalism"
ns.Data[182] = [==[
R	Apprentice	0	75	1	t	908,2114,2390,2856,3013,3185,3404,4614,8146,12025,254345,257021,267326,267332	
G	15	Gather Peacebloom and Silverleaf	Starting-area herbs are everywhere and come back fast.	2521;42.9;74.8;9;9;9;83.7;Overlook Standing Stones;Skyborne;2991;2182;1845|2521;48.1;25.3;3;3;3;79;Thendal Grove;Skyborne;2991;4018;1556|1420;28.3;69.6;3;3;3;67.4;Deathknell;;0;1741;1755|2521;33.1;55.8;6;6;6;64.4;West Pylon Watchtower;;2991;2887;2390|2521;47.1;23.1;2;2;2;59.4;Thendal Grove;Skyborne;2991;4100;1611|1411;44.6;73.6;1;1;1;50.6;Valley of Trials;;1;-786;-4321|2521;45.7;54.9;7;7;7;40.8;Falaath Village;Skyborne;2991;2920;1689|2521;41.0;54.2;7;7;7;36.7;Shen'dar Highlands;;2991;2946;1951|1421;46.7;20.6;11;11;11;22;Malden's Orchard;;0;1090;1489|1421;55.2;26.3;12;12;12;11.6;The Shining Strand;;0;930;1132|1421;55.4;25.9;12;12;12;10;The Dead Field;;0;941;1123
G	50	Gather Peacebloom, Silverleaf and Earthroot	Herbs come back fast here.	2521;35.8;30.3;5;5;5;70.9;Thendal Grove;Skyborne;2991;3833;2240|2521;42.9;74.8;9;9;9;66.2;Windfield Orchard;Skyborne;2991;2182;1845|2521;42.5;69.0;9;9;9;55.2;Overlook Standing Stones;;2991;2398;1867|2521;40.6;23.9;3;3;3;48.5;Thendal Grove;Skyborne;2991;4070;1973|2521;48.8;25.9;3;3;3;46.4;Thendal Village;;2991;3996;1517|2521;45.2;62.4;7;7;7;43.4;West Pylon Watchtower;Skyborne;2991;2642;1717|1411;44.6;73.6;1;1;1;36.6;Valley of Trials;;1;-786;-4321|1421;54.4;28.7;12;12;12;15;The Shining Strand;;0;863;1165|1421;41.2;31.5;12;12;12;8;Deep Elem Mine;;0;785;1720
R	Journeyman	50	150	1	t	908,2114,2390,2856,3013,3185,3404,4614,8146,12025,254345,257021,267326,267332	
G	70	Gather Peacebloom, Silverleaf, Earthroot and Mageroyal		2521;41.2;64.3;9;9;9;20.4;Overlook Standing Stones;Skyborne;2991;2572;1939|2521;42.5;69.0;9;9;9;18.4;Overlook Standing Stones;;2991;2398;1867|2521;40.6;23.9;3;3;3;14.9;Thendal Grove;Skyborne;2991;4070;1973|2521;44.8;76.8;9;9;9;13.9;Windfield Orchard;;2991;2108;1739|2521;45.1;81.0;9;9;9;13.7;Windfield Orchard;Skyborne;2991;1953;1723|1413;38.9;31.0;13;13;13;3.5;Honor's Stand;;1;-482;-1319
G	100	Gather Peacebloom, Silverleaf, Earthroot and Mageroyal	The areas get busier with herbs as the skill rises.	2521;42.9;74.8;9;9;9;13.2;Windfield Orchard;Skyborne;2991;2182;1845|2521;42.5;69.0;9;9;9;10.8;Overlook Standing Stones;;2991;2398;1867|2521;44.8;76.8;9;9;9;10.1;Windfield Orchard;;2991;2108;1739|2521;40.6;23.9;3;3;3;9.7;Thendal Grove;Skyborne;2991;4070;1973|2521;45.2;62.4;7;7;7;8.6;West Pylon Watchtower;Skyborne;2991;2642;1717|1421;43.7;49.3;12;12;12;7.7;Deep Elem Mine;;0;286;1615|1413;42.6;24.2;13;13;13;4.3;The Forgotten Pools;;1;-23;-1694|1413;56.6;40.4;15;15;15;4.2;The Stagnant Oasis;;1;-1117;-3113|1413;38.6;30.4;14;14;14;2.9;Honor's Stand;;1;-441;-1289
G	115	Gather Silverleaf, Earthroot, Mageroyal, Briarthorn, Stranglekelp and Bruiseweed	Stranglekelp grows underwater along the shore.	1434;26.2;31.7;30;30;30;20.8;Gurubashi Arena;;0;-12517;549|1434;21.2;68.9;30;30;30;18.4;Nek'mani Wellspring;;0;-14100;868|1434;35.2;86.1;30;30;30;14.6;Jaguero Isle;;0;-14832;-25|1425;77.4;73.1;49;49;49;10.6;The Overlook Cliffs;;0;-410;-4555|1442;83.3;91.9;16;16;16;9.1;Camp Aparaje;;1;-76;-822|1442;81.4;83.8;15;15;15;7;Camp Aparaje;;1;188;-729|1413;64.7;41.7;10;10;10;5.8;The Merchant Coast;;1;-1205;-3933|1442;61.4;47.3;19;19;19;5.5;Windshear Crag;;1;1376;247|1421;67.3;36.5;13;13;13;4.5;Olsen's Farthing;;0;645;623|1413;64.7;50.8;14;14;14;4.3;The Merchant Coast;;1;-1820;-3933|1421;48.1;46.7;11;11;11;3.8;Deep Elem Mine;;0;359;1430
G	125	Gather Mageroyal, Briarthorn, Stranglekelp, Bruiseweed and Wild Steelbloom		1434;20.4;53.0;30;30;30;13;Bloodsail Compound;;0;-13423;919|1442;74.2;83.6;16;16;16;12.4;Camp Aparaje;;1;194;-378|1434;31.5;30.9;30;30;30;11.2;Grom'gol Base Camp;;0;-12483;211|1434;35.2;86.1;30;30;30;10.2;Jaguero Isle;;0;-14832;-25|1425;77.4;73.1;49;49;49;7.4;The Overlook Cliffs;;0;-410;-4555|1424;83.0;49.2;23;23;23;6.9;Durnholde Keep;;0;-650;-1589|1442;53.8;53.5;19;19;19;6.8;Windshear Crag;;1;1175;619|1442;68.7;91.1;15;15;15;6.6;Grimtotem Post;;1;-50;-109|1424;86.7;42.5;20;20;20;4.9;Durnholde Keep;;0;-507;-1708|1424;69.8;22.8;20;20;20;4.9;Tarren Mill;;0;-86;-1167|1413;64.7;41.7;10;10;10;3.9;The Merchant Coast;;1;-1205;-3933|1413;64.7;50.8;14;14;14;3.7;The Merchant Coast;;1;-1820;-3933|1421;59.9;12.8;15;15;15;1.3;Fenris Isle;;0;1308;934
R	Expert	125	225	1	t	908,2114,2390,2856,3013,3185,3404,4614,8146,12025,254345,257021,267326,267332	
G	150	Gather Mageroyal, Briarthorn, Stranglekelp, Bruiseweed, Wild Steelbloom and Kingsblood		2548;62.7;57.7;38;38;38;11.7;Terral's Watch;;0;-8332;-4933|1442;84.2;89.5;15;15;15;8.8;Camp Aparaje;;1;2;-866|1413;45.0;79.1;24;24;24;8.2;Blackthorn Ridge;;1;-3732;-1937|1413;41.9;72.0;22;22;22;6.7;Field of Giants;;1;-3252;-1623|2548;48.6;41.2;38;38;38;6.5;Sunnyglade;;0;-7799;-4249|1442;34.7;47.1;24;24;24;6.3;The Charred Vale;;1;1383;1551|1440;73.6;58.1;26;26;26;5.7;Night Run;;1;2440;-2544|1413;51.1;51.2;18;18;18;3.9;Raptor Grounds;;1;-1847;-2555|1440;47.5;61.5;22;22;22;3.8;Iris Lake;;1;2309;-1039|2548;71.7;59.7;38;38;38;3.6;Powderfuse Port;;0;-8397;-5369|1440;19.0;26.2;19;19;19;1.7;The Zoram Strand;;1;3666;604
G	160	Gather Briarthorn, Stranglekelp, Bruiseweed, Wild Steelbloom, Kingsblood and Liferoot		2548;62.7;57.7;38;38;38;7.7;Terral's Watch;;0;-8332;-4933|2548;40.1;51.0;39;39;39;6.7;Sunnyglade;;0;-8116;-3837|1424;81.9;53.2;25;25;25;4.4;Nethander Stead;;0;-735;-1554|1442;75.1;82.4;16;16;16;4.3;Grimtotem Post;;1;234;-422|1413;41.8;82.8;23;23;23;4.3;Blackthorn Ridge;;1;-3982;-1613|1440;68.5;48.5;26;26;26;4.2;Night Run;;1;2809;-2250|1413;41.9;72.0;21;21;21;4.1;Field of Giants;;1;-3252;-1623|2548;48.6;41.2;38;38;38;3.9;Sunnyglade;;0;-7799;-4249|1440;47.4;41.7;22;22;22;3.2;Iris Lake;;1;3070;-1033|1442;58.3;84.4;16;16;16;2.9;Webwinder Path;;1;168;399|1413;52.6;50.8;18;18;18;2.7;Raptor Grounds;;1;-1820;-2707
G	170	Gather Briarthorn, Stranglekelp, Bruiseweed, Wild Steelbloom, Kingsblood, Liferoot and Fadeleaf		1434;32.6;22.7;36;36;36;10.1;Kal'ai Ruins;;0;-12134;141|1435;25.1;34.7;36;36;36;9.8;The Harborage;;0;-10151;-2799|1435;48.7;43.2;38;38;38;6.7;Fallow Sanctuary;;0;-10281;-3340|1435;31.9;35.6;36;36;36;5.9;Itharius's Cave;;0;-10165;-2955|1434;20.7;6.4;34;34;34;5;Ruins of Zul'Kunda;;0;-11441;900|1416;78.3;42.6;30;30;30;4.9;Strahnbrad;;0;705;-1409|1434;22.5;69.3;30;30;30;4.3;Nek'mani Wellspring;;0;-14117;785|1442;83.3;91.9;16;16;16;4.2;Camp Aparaje;;1;-76;-822|1440;73.9;44.6;26;26;26;3.9;Night Run;;1;2959;-2562|1424;81.9;53.2;25;25;25;3.8;Nethander Stead;;0;-735;-1554|1442;44.2;33.7;23;23;23;3.4;Mirkfallon Lake;;1;1819;1087|1443;63.5;35.1;31;31;31;3.1;Kolkar Village;;1;-600;1378|1440;47.4;41.7;22;22;22;2.9;Iris Lake;;1;3070;-1033|1440;39.8;71.8;22;22;22;2.5;The Ruins of Stardust;;1;1913;-595|1442;66.8;82.8;16;16;16;2.2;Webwinder Path;;1;220;-16
G	185	Gather Stranglekelp, Bruiseweed, Wild Steelbloom, Kingsblood, Liferoot, Fadeleaf and Goldthorn		1435;40.0;47.7;37;37;37;9.9;Splinterspear Junction;;0;-10350;-3140|1434;33.7;24.4;36;36;36;8.7;Kal'ai Ruins;;0;-12207;70|1435;47.8;25.0;38;38;38;7.6;Fallow Sanctuary;;0;-10003;-3319|1417;80.4;32.5;35;35;35;7.6;Hammerfall;;0;-913;-3761|1417;77.6;32.2;32;32;32;6.6;Hammerfall;;0;-906;-3660|1416;83.8;50.9;30;30;30;6.1;Chillwind Point;;0;550;-1563|1417;41.7;26.0;32;32;32;5.9;Northfold Manor;;0;-757;-2368|1434;36.2;74.7;30;30;30;3.2;Booty Bay;;0;-14347;-89|1442;84.2;89.5;15;15;15;2.4;Camp Aparaje;;1;2;-866|1440;78.5;70.8;27;27;27;2.3;Felfire Hill;;1;1952;-2827|1442;55.4;36.7;23;23;23;2;Mirkfallon Lake;;1;1722;540|1440;78.9;51.9;25;25;25;1.9;Night Run;;1;2678;-2850|1440;32.3;40.2;23;23;23;1.6;Thistlefur Village;;1;3128;-163|1442;37.6;21.7;15;15;15;1;Stonetalon Peak;;1;2210;1410|1424;89.6;36.9;23;23;23;0.9;Durnholde Keep;;0;-387;-1801
G	200	Gather Bruiseweed, Wild Steelbloom, Kingsblood, Liferoot, Fadeleaf, Goldthorn and Khadgar's Whisker		1425;60.8;52.3;47;47;47;14.2;Shaol'watha;;0;124;-3916|1418;25.5;58.4;41;41;41;9.8;Apocryphan's Rest;;0;-6858;-2713|1435;23.5;27.5;37;37;37;8.6;The Shifting Mire;;0;-10041;-2762|1434;29.6;18.1;36;36;36;8.4;Kal'ai Ruins;;0;-11939;332|2548;20.7;64.2;38;38;38;8.2;Bristle Hills;;0;-8542;-2896|1435;30.7;29.9;36;36;36;6.4;Splinterspear Junction;;0;-10078;-2927|1417;40.1;41.8;33;33;33;6;Northfold Manor;;0;-1137;-2310|1417;39.2;43.5;32;32;32;5.9;Northfold Manor;;0;-1177;-2278|1434;45.8;17.4;32;32;32;4.8;Nesingwary's Expedition;;0;-11909;-702|1425;74.5;57.0;40;40;40;4.5;The Overlook Cliffs;;0;4;-4443|1425;28.4;57.9;43;43;43;4.5;Valorwind Lake;;0;-19;-2668|1424;62.1;34.7;30;30;30;3.1;Durnholde Keep;;0;-340;-921|1440;80.0;61.6;25;25;25;2.4;Night Run;;1;2305;-2913|1440;78.5;70.5;29;29;29;2.3;Felfire Hill;;1;1963;-2827|1440;83.2;45.7;28;28;28;2.1;Satyrnaar;;1;2916;-3098|1442;75.0;82.6;15;15;15;1.9;Grimtotem Post;;1;227;-417|1442;55.4;36.7;23;23;23;1.5;Mirkfallon Lake;;1;1722;540|1442;68.8;91.2;15;15;15;1.1;Webwinder Path;;1;-53;-114|1424;89.6;36.9;23;23;23;0.9;Durnholde Keep;;0;-387;-1801
R	Artisan	200	300	1	t	908,2114,2390,2856,3013,3185,3404,4614,8146,12025,254345,257021,267326,267332	
G	210	Gather Wild Steelbloom, Kingsblood, Liferoot, Fadeleaf, Goldthorn and Khadgar's Whisker	Tanaris comes at 210, once its areas suit your level.	1425;60.8;52.3;47;47;47;10.8;Shaol'watha;;0;124;-3916|1418;25.5;58.4;41;41;41;9;Apocryphan's Rest;;0;-6858;-2713|2548;30.4;69.1;41;41;41;7.3;Bristle Hills;;0;-8701;-3366|2548;46.1;49.7;39;39;39;7;Sunnyglade;;0;-8074;-4128|1435;23.5;27.5;37;37;37;6.5;The Shifting Mire;;0;-10041;-2762|1425;33.7;62.6;44;44;44;6;Shadra'Alor;;0;-140;-2872|1434;27.6;17.9;34;34;34;5.5;Nesingwary's Expedition;;0;-11930;460|1434;38.3;15.0;36;36;36;5;Venture Co. Base Camp;;0;-11807;-223|1434;45.8;17.4;32;32;32;3.7;Nesingwary's Expedition;;0;-11909;-702|1442;78.8;49.8;19;19;19;1.2;Windshear Crag;;1;1295;-602|1442;61.0;54.1;21;21;21;1.1;Mirkfallon Lake;;1;1155;267|1443;80.1;33.9;31;31;31;1;Kolkar Village;;1;-564;632|1440;42.3;39.1;23;23;23;1;Thistlefur Village;;1;3170;-739|1440;73.3;46.6;25;25;25;1;Night Run;;1;2882;-2527|1442;68.0;42.1;18;18;18;0.8;Windshear Crag;;1;1546;-75|1424;62.2;34.5;25;25;25;0.8;Durnholde Keep;;0;-336;-924|1443;59.7;81.4;30;30;30;0.8;Mannoroc Coven;;1;-1988;1549
G	230	Gather Wild Steelbloom, Kingsblood, Liferoot, Fadeleaf, Goldthorn, Khadgar's Whisker and Purple Lotus		1446;66.0;29.5;41;41;41;8.9;Noonshade Ruins;;1;-7232;-4773|1444;25.0;51.7;42;42;42;8.6;Sardor Isle;;1;-4762;3704|1425;26.5;63.7;43;43;43;8.1;Hiri'watha;;0;-168;-2595|1425;60.8;52.3;47;47;47;6.5;Shaol'watha;;0;124;-3916|1446;67.0;40.9;40;40;40;4.9;Broken Pillar;;1;-7756;-4842|1434;42.0;36.1;39;39;39;4.4;Ruins of Zul'Mamwe;;0;-12705;-459|1434;23.7;16.6;34;34;34;4.1;Ruins of Zul'Kunda;;0;-11875;708|1435;69.7;29.2;38;38;38;3.7;The Shifting Mire;;0;-10067;-3822|1434;27.6;17.9;34;34;34;3.7;Nesingwary's Expedition;;0;-11930;460|1434;45.8;17.4;32;32;32;2.1;Nesingwary's Expedition;;0;-11909;-702|1443;39.9;86.6;34;34;34;0.7;Gelkis Village;;1;-2144;2439
G	260	Gather Liferoot, Fadeleaf, Goldthorn, Khadgar's Whisker, Purple Lotus and Sungrass	Many herbs here grow in caves.	1425;37.1;64.0;46;46;46;13.6;The Altar of Zul;;0;-176;-3003|1425;44.6;63.9;47;47;47;9.1;Valorwind Lake;;0;-173;-3292|1425;26.4;63.5;43;43;43;9;Hiri'watha;;0;-163;-2591|1446;66.0;29.5;41;41;41;5.4;Noonshade Ruins;;1;-7232;-4773|1444;70.0;38.2;40;40;40;4.6;Lower Wilds;;1;-4137;577|1446;44.1;74.8;47;47;47;4.2;Southmoon Ruins;;1;-9316;-3262|1447;32.1;50.9;48;48;48;4.1;Ruins of Eldarath;;1;3621;-4905|1444;25.0;51.9;42;42;42;3.2;Sardor Isle;;1;-4771;3704|1434;34.1;12.6;34;34;34;2.6;Ruins of Zul'Kunda;;0;-11705;45|1434;43.7;39.6;39;39;39;2.6;Mosh'Ogg Ogre Mound;;0;-12853;-568|1445;60.8;24.4;36;36;36;1.6;Witch Hill;;1;-2887;-4167|1434;36.8;23.8;34;34;34;1.3;Lake Nazferiti;;0;-12181;-127
G	285	Gather Khadgar's Whisker, Purple Lotus, Sungrass, Gromsblood, Golden Sansam, Dreamfoil and Mountain Silversage		1449;61.4;20.5;51;51;51;7.3;Lakkari Tar Pits;;1;-6472;-1738|1449;59.1;75.6;49;49;49;6.3;The Marshlands;;1;-7831;-1653|1448;48.1;74.0;48;48;48;6.2;Deadwood Village;;1;4297;-1124|1447;56.4;29.6;52;52;52;6.1;Thalassian Base Camp;;1;4341;-6137|1448;41.0;80.4;48;48;48;5.8;Morlos'Aran;;1;4051;-716|1449;63.5;34.5;53;53;53;5.4;Lakkari Tar Pits;;1;-6818;-1816|1425;32.1;63.7;42;42;42;3.8;Hiri'watha;;0;-168;-2811|1425;45.2;63.0;44;44;44;3.2;Valorwind Lake;;0;-150;-3315|1444;68.2;56.9;44;44;44;3;The Writhing Deep;;1;-5003;702|1444;60.1;57.8;44;44;44;2.8;Ruins of Isildien;;1;-5045;1265
G	300	Gather Purple Lotus, Sungrass, Gromsblood, Golden Sansam, Dreamfoil, Mountain Silversage and Plaguebloom		1448;54.1;13.7;52;52;52;7.9;Irontree Woods;;1;6608;-1469|1448;38.4;72.6;50;50;50;7.8;Jadefire Glen;;1;4350;-566|1448;38.8;84.0;49;49;49;7.6;Jadefire Glen;;1;3913;-589|1448;41.0;80.8;48;48;48;7.3;Jadefire Glen;;1;4036;-716|1447;55.8;25.8;52;52;52;5.7;Thalassian Base Camp;;1;4469;-6107|1425;40.9;65.9;45;45;45;4.7;Hiri'watha;;0;-225;-3150|1425;54.2;46.2;46;46;46;3;The Creeping Ruin;;0;281;-3662
]==]
ns.Name[165] = "Leatherworking"
ns.Data[165] = [==[
R	Apprentice	0	75	1	t	223,1385,3007,3008,3069,3365,3549,3703,4588,5811,11084,11098,251993,252376	
C	1	30	2881	Light Leather	35	2934:105				
C	30	40	3816	Cured Light Hide	10	783:10,4289:10	3365,4588,11084			
C	40	60	3756	Embossed Leather Gloves	20	2318:60,2320:40	3365,4588,11084			
R	Journeyman	50	150	10	t	3365,4588,11084	
C	60	70	3756	Embossed Leather Gloves	10	2318:30,2320:20	3365,4588,11084			
C	70	80	3759	Embossed Leather Pants	10	4231:10,2318:60,2320:20	3365,4588,11084	No points past 75 until Journeyman is trained.		
C	80	95	3817	Cured Medium Hide	20	4232:20,4289:20	3365,4588,11084			
C	95	105	3763	Fine Leather Belt	22	2318:132,2320:44	3365,4588,11084			
C	105	125	3766	Dark Leather Belt	20	4246:20,4233:20,2321:40,4340:20	3365,4588,11084			
C	125	130	20649	Heavy Leather	8	2319:40	3365,4588,11084			
C	130	143	3818	Cured Heavy Hide	25	4235:25,4289:75	3007			
C	143	150	3764	Hillman's Leather Gloves	8	2319:112,2321:32	3365,4588,11084			
R	Expert	125	225	20	t	3007	
C	150	165	7151	Barbaric Shoulders	15	4234:120,4236:15,2321:30	3007			
C	165	175	7156	Guardian Gloves	10	4234:40,4236:10,4291:10	3007	Orange to 185: they can stand in for the harness.		
C	175	185	6661	Barbaric Harness	10	4234:140,2321:20,7071:10	3007			
C	185	205	10507	Nightscape Headband	22	4304:110,4291:44	11098			
R	Artisan	200	300	35	t	11098	
C	205	235	10548	Nightscape Pants	36	4304:504,4291:144	11098	No points past 225 until Artisan is trained.		
C	235	265	19049	Wicked Leather Gauntlets	36	8170:288,2325:36,14341:36	p12943			
C	265	300	19082	Runic Leather Headband	49	8170:686,14047:490,14341:49	p12941	Yellow from 285, green from 295.		
]==]
ns.Name[186] = "Mining"
ns.Data[186] = [==[
R	Apprentice	0	75	1	t	3001,3175,3357,3555,4598,8128,251913,252388,267325,267331	
T	2901	Mining Pick
G	65	Mine 140 Copper Ore, then smelt it at a forge	A point a bar to 25; Bronze takes a Copper Bar each.	2521;50.6;23.4;2;2;2;74.3;Thendal Grove;Skyborne;2991;4089;1417|2521;49.4;28.3;1;1;1;73.3;Thendal Grove;Skyborne;2991;3907;1483|2521;50.6;23.4;2;2;2;69.3;Thendal Standing Stones;Skyborne;2991;4089;1417|2521;34.8;23.1;3;3;3;69.2;Thendal Grove;Skyborne;2991;4100;2296|2521;39.5;32.5;6;6;6;54.6;Thendal Grove;;2991;3751;2034|1411;39.5;68.3;6;6;6;45;Valley of Trials;;1;-599;-4051|2521;33.0;54.0;6;6;6;43;Shen'dar Highlands;Skyborne;2991;2954;2396|2521;51.8;53.1;8;8;8;39;Falaath Village;;2991;2987;1350|2521;57.5;53.9;10;10;10;14.6;Shrine of Akir;Skyborne;2991;2957;1033|1421;38.0;16.2;12;12;12;13.7;The Skittering Dark;;0;1213;1854|1413;44.8;23.5;13;13;13;12.3;The Forgotten Pools;;1;25;-1917|1413;42.7;21.1;12;12;12;10.1;The Forgotten Pools;;1;187;-1704|1413;50.8;57.3;19;19;19;9.2;Raptor Grounds;;1;-2259;-2525
G	65	Mine Chunk of Amber and Copper	Only if the smelting left you short of 65.	2521;49.4;28.3;1;1;1;13.3;Thendal Grove;Skyborne;2991;3907;1483|2521;50.6;23.4;2;2;2;12.7;Thendal Standing Stones;Skyborne;2991;4089;1417|2521;34.8;23.1;3;3;3;12.6;Thendal Grove;Skyborne;2991;4100;2296|2521;39.5;32.5;6;6;6;10;Thendal Grove;;2991;3751;2034|1411;39.5;68.3;6;6;6;8.2;Valley of Trials;;1;-599;-4051|2521;33.0;54.0;6;6;6;8;Shen'dar Highlands;Skyborne;2991;2954;2396|2521;51.8;53.1;8;8;8;7.2;Falaath Village;;2991;2987;1350|1420;28.2;68.7;1;1;1;3.3;Deathknell;;0;1768;1759|1421;38.0;16.2;12;12;12;2.5;The Skittering Dark;;0;1213;1854|1411;45.3;31.6;10;10;10;2.2;Drygulch Ravine;;1;694;-4358|1413;42.7;21.1;12;12;12;1.9;The Forgotten Pools;;1;187;-1704
R	Journeyman	50	150	1	t	3001,3175,3357,3555,4598,8128,251913,252388,267325,267331	
G	75	Mine 70 Tin Ore, then smelt it at a forge	Tin stops giving points at 75; Bronze needs all 70.	1424;76.2;50.1;22;22;22;7.1;Tarren Mill;;0;-669;-1372|1421;49.2;40.6;14;14;14;3.3;Deep Elem Mine;;0;530;1384|1424;64.3;31.6;24;24;24;2.7;Tarren Mill;;0;-274;-991|1413;40.3;14.5;17;17;17;2.5;The Dry Hills;;1;633;-1461|1413;39.6;20.6;13;13;13;2.2;The Forgotten Pools;;1;221;-1390|1424;71.2;40.1;24;24;24;1.9;Nethander Stead;;0;-455;-1212|1413;48.8;14.5;12;12;12;1.6;The Forgotten Pools;;1;633;-2322|1421;60.9;20.8;10;10;10;1.1;Fenris Isle;;0;1084;892|1421;62.7;6.9;10;10;10;1.1;Malden's Orchard;;0;1473;817
G	105	Smelt 70 Bronze Bars at a forge	A Copper Bar and a Tin Bar each. You end up near 105.	
G	125	Mine Copper and Tin	Cave mobs respawn fast: best well above their level.	1424;76.2;50.1;22;22;22;5.1;Tarren Mill;;0;-669;-1372|1421;49.2;40.6;14;14;14;3.3;Deep Elem Mine;;0;530;1384|1440;9.1;23.7;20;20;20;2.2;The Zoram Strand;;1;3762;1175|1413;39.6;20.6;13;13;13;2;The Forgotten Pools;;1;221;-1390|1424;64.3;31.6;24;24;24;1.9;Tarren Mill;;0;-274;-991|1421;47.4;15.8;11;11;11;1.6;North Tide's Hollow;;0;1224;1459|1421;44.9;14.9;12;12;12;1.6;The Dead Field;;0;1249;1564|1424;71.2;40.1;24;24;24;1.5;Nethander Stead;;0;-455;-1212|1440;21.4;30.1;19;19;19;1.4;The Zoram Strand;;1;3516;466|1440;23.3;27.5;18;18;18;1;The Zoram Strand;;1;3616;356|1421;60.9;20.8;10;10;10;0.8;Fenris Isle;;0;1084;892
R	Expert	125	225	1	t	3001,3175,3357,3555,4598,8128,251913,252388,267325,267331	
G	138	Mine 20 Iron Ore, then smelt it at a forge	A point every time up to 130; you end near 138.	1417;73.4;66.7;36;36;36;10.2;Boulderfist Hall;;0;-1734;-3509|1418;42.4;66.3;40;40;40;10.1;The Dustbowl;;0;-6989;-3134|1418;42.3;66.4;39;39;39;8.6;The Dustbowl;;0;-6991;-3131|1417;73.4;66.9;34;34;34;6.6;Witherbark Village;;0;-1739;-3509|1417;73.4;66.6;35;35;35;5.2;Witherbark Village;;0;-1732;-3509|1441;26.7;49.3;29;29;29;2.8;The Screeching Canyon;;1;-5413;-1608|1441;90.1;76.8;34;34;34;2.1;The Shimmering Flats;;1;-6219;-4398|1417;39.0;23.0;30;30;30;2.1;Northfold Manor;;0;-685;-2271|1418;18.4;76.5;40;40;40;2;Apocryphan's Rest;;0;-7158;-2537|1441;22.1;25.8;28;28;28;1.6;Camp E'thok;;1;-4723;-1406|1440;70.4;50.7;25;25;25;1.5;Night Run;;1;2724;-2360|1440;91.7;66.4;29;29;29;1.3;Felfire Hill;;1;2121;-3588|1424;89.6;31.2;20;20;20;1.3;Tarren Mill;;0;-266;-1801|1424;64.3;31.3;24;24;24;1.3;Durnholde Keep;;0;-268;-991|1441;42.1;59.5;25;25;25;1.1;Freewind Post;;1;-5712;-2286
G	155	Mine Tin, Silver and Iron	No smelt gives points from 140 to 155.	1418;42.4;66.3;40;40;40;9.6;The Dustbowl;;0;-6989;-3134|1418;42.3;66.4;39;39;39;8.1;The Dustbowl;;0;-6991;-3131|1417;73.4;66.9;34;34;34;6.6;Witherbark Village;;0;-1739;-3509|2548;73.2;58.5;38;38;38;5.5;Terral's Watch;;0;-8358;-5442|1418;50.4;59.1;38;38;38;3.9;Valley of Fangs;;0;-6870;-3333|1417;80.5;42.9;32;32;32;3.8;Hammerfall;;0;-1163;-3765|1443;81.9;37.3;33;33;33;3.6;Kormek's Hut;;1;-666;551|1441;26.7;49.3;29;29;29;2.9;The Screeching Canyon;;1;-5413;-1608|1417;39.0;23.0;30;30;30;2.1;Northfold Manor;;0;-685;-2271|1440;70.4;50.7;25;25;25;1.8;Night Run;;1;2724;-2360|1424;64.3;31.3;24;24;24;1.8;Durnholde Keep;;0;-268;-991|1440;91.7;66.4;29;29;29;1.6;Felfire Hill;;1;2121;-3588|1424;89.6;31.2;20;20;20;1.6;Tarren Mill;;0;-266;-1801|1441;42.1;59.5;25;25;25;1.3;Freewind Post;;1;-5712;-2286|1440;43.4;41.6;21;21;21;0.5;The Howling Vale;;1;3074;-803|1440;23.8;33.4;19;19;19;0.5;Lake Falathim;;1;3389;328
G	175	Mine Tin, Silver and Iron	Iron still gives points all the way to 175.	1418;36.1;37.5;40;40;40;7;The Dustbowl;;0;-6511;-2977|2548;73.2;58.5;38;38;38;3.6;Terral's Watch;;0;-8358;-5442|1443;73.0;40.2;34;34;34;2.9;Kolkar Village;;1;-753;951|1418;52.6;52.9;38;38;38;2.8;Valley of Fangs;;0;-6767;-3388|1417;80.5;43.3;32;32;32;2.3;Hammerfall;;0;-1173;-3765|1440;91.4;68.4;29;29;29;2.3;Felfire Hill;;1;2044;-3571|1441;26.8;52.2;29;29;29;2.1;The Screeching Canyon;;1;-5498;-1613|1443;31.5;20.7;33;33;33;1.8;Ethel Rethor;;1;-168;2817|1418;34.7;55.2;38;38;38;1.2;The Dustbowl;;0;-6805;-2942|1441;22.1;25.8;28;28;28;1.1;Camp E'thok;;1;-4723;-1406|1440;70.4;50.7;25;25;25;1.1;Night Run;;1;2724;-2360|1441;42.1;59.5;25;25;25;0.8;Freewind Post;;1;-5712;-2286
G	200	Mine Iron, Gold and Mithril	Mithril Deposits need Mining skill 175.	1444;72.7;65.1;45;45;45;6.9;The Writhing Deep;;1;-5383;389|1418;35.8;37.3;39;39;39;5.4;Agmond's End;;0;-6508;-2970|1444;28.9;67.7;44;44;44;4.1;Isle of Dread;;1;-5503;3433|1416;36.8;32.1;35;35;35;4;Crushridge Hold;;0;901;-247|1425;35.7;76.1;45;45;45;3.6;Shadra'Alor;;0;-487;-2949|1444;72.1;52.3;43;43;43;3;The Writhing Deep;;1;-4790;431|1418;62.2;54.8;38;38;38;2.8;Camp Boff;;0;-6798;-3626|1443;60.4;20.9;35;35;35;2.7;Thunder Axe Fortress;;1;-174;1518|1425;83.0;82.5;40;40;40;2.3;The Overlook Cliffs;;0;-651;-4770|1443;27.4;73.4;34;34;34;2.1;Gelkis Village;;1;-1748;3001|1443;48.7;30.3;34;34;34;2.1;Thunder Axe Fortress;;1;-456;2044|1443;36.1;15.9;30;30;30;1.6;Thunder Axe Fortress;;1;-25;2610
R	Artisan	200	300	1	t	3001,3175,3357,3555,4598,8128,251913,252388,267325,267331	
G	230	Mine Iron, Gold and Mithril		1444;72.7;65.1;45;45;45;3.5;The Writhing Deep;;1;-5383;389|1418;35.8;37.3;39;39;39;3;Agmond's End;;0;-6508;-2970|1418;22.0;82.4;43;43;43;2.4;Camp Cagg;;0;-7256;-2626|1416;36.8;32.1;35;35;35;2.3;Crushridge Hold;;0;901;-247|1444;28.9;67.7;44;44;44;2.1;Isle of Dread;;1;-5503;3433|1425;35.7;76.1;45;45;45;1.8;Shadra'Alor;;0;-487;-2949|1418;62.2;54.8;38;38;38;1.5;Camp Boff;;0;-6798;-3626|1443;60.4;20.9;35;35;35;1.5;Thunder Axe Fortress;;1;-174;1518|1443;48.7;30.3;34;34;34;1.3;Thunder Axe Fortress;;1;-456;2044|1425;83.0;82.5;40;40;40;1.2;The Overlook Cliffs;;0;-651;-4770|1443;27.4;73.4;34;34;34;1.2;Gelkis Village;;1;-1748;3001|1443;36.1;15.9;30;30;30;1;Thunder Axe Fortress;;1;-25;2610
G	245	Mine Gold, Mithril and Truesilver	Truesilver Deposits need Mining skill 230.	1444;72.6;65.1;45;45;45;1.4;The Writhing Deep;;1;-5383;396|1425;56.3;34.5;50;50;50;1.4;Skulk Rock;;0;581;-3743|1416;65.4;34.6;35;35;35;1.1;Crushridge Hold;;0;854;-1048|1444;28.9;67.7;44;44;44;0.8;Isle of Dread;;1;-5503;3433|1425;38.2;68.2;44;44;44;0.7;Shadra'Alor;;0;-284;-3046|1444;72.1;52.3;43;43;43;0.7;The Writhing Deep;;1;-4790;431|1446;28.5;77.3;40;40;40;0.5;Thistleshrub Valley;;1;-9431;-2185|1425;83.0;82.5;40;40;40;0.5;The Overlook Cliffs;;0;-651;-4770|1416;36.9;31.8;35;35;35;0.3;The Uplands;;0;906;-250
G	275	Mine Mithril, Truesilver and Small Thorium	Small Thorium Veins need Mining skill 245.	1449;63.2;34.6;52;52;52;4.7;Lakkari Tar Pits;;1;-6820;-1805|1422;63.7;45.1;56;56;56;3;The Weeping Cave;;0;2074;-2322|1422;63.8;44.8;55;55;55;2.3;The Weeping Cave;;0;2082;-2327|1448;45.7;66.3;51;51;51;2.1;Ruins of Constellas;;1;4592;-986|1444;68.8;62.4;45;45;45;1.9;The Writhing Deep;;1;-5258;660|1449;54.7;64.9;49;49;49;1.6;The Marshlands;;1;-7568;-1491|1449;61.5;85.9;48;48;48;1.5;The Marshlands;;1;-8086;-1742|1444;64.4;68.8;46;46;46;1.5;Ruins of Isildien;;1;-5554;966|1444;72.1;52.3;43;43;43;0.7;The Writhing Deep;;1;-4790;431|1419;56.6;35.9;59;59;59;0.5;Serpent's Coil;;0;-11368;-3138
G	300	Mine Dark Iron, Truesilver, Small Thorium and Rich Thorium	Rich Thorium Veins need Mining skill 275.	1423;65.1;22.2;58;58;58;4.1;Northpass Tower;;0;3054;-5058|1423;78.1;35.2;55;55;55;3.6;Northdale;;0;2682;-5615|1422;63.6;45.3;55;55;55;2.8;The Weeping Cave;;0;2068;-2318|1428;84.0;38.3;52;52;52;2.3;Dreadmaul Rock;;0;-7779;-2727|1447;54.0;64.1;53;53;53;1.8;Southridge Beach;;1;3174;-6015|1447;69.5;58.1;45;45;45;1.7;Bay of Storms;;1;3377;-6801|1428;54.1;33.6;57;57;57;1.6;Ruins of Thaurissan;;0;-7687;-1851
]==]
ns.Name[393] = "Skinning"
ns.Data[393] = [==[
R	Apprentice	0	75	1	t	6289,6290,6387,7087,7088,7089,8144,12030,254087,257003,257020,257024,267324,267330	
T	7005	Skinning Knife
G	50	Skin beasts of level 1-10	Starting-area beasts give points all the way to 75.	2521;43.3;67.5;7;5;7;53.6;Shen'dar Highlands;Skyborne;2991;2453;1823|2521;34.9;51.7;6;5;6;53;Shen'dar Highlands;;2991;3039;2290|2521;50.2;37.9;6;1;6;52.8;Windsong Standing Stones;;2991;3551;1439|2521;42.3;55.9;6;5;6;52.5;Shen'dar Highlands;Skyborne;2991;2883;1878|2521;46.8;78.9;9;8;10;50.6;Fairweather Stables;;2991;2030;1628|1411;48.3;63.9;2;1;3;46.4;Valley of Trials;;1;-444;-4516|2521;47.1;22.9;2;1;1;40.7;Thendal Village;Skyborne;2991;4107;1611|1411;47.7;65.0;1;1;1;40.2;Valley of Trials;;1;-483;-4485|1412;46.9;87.5;1;1;1;39.9;Red Cloud Mesa;;1;-3321;-408|1421;65.2;4.7;10;10;10;24.4;Malden's Orchard;;0;1535;712|1421;46.0;51.2;11;10;10;10.8;Olsen's Farthing;;0;233;1518
R	Journeyman	50	150	1	t	6289,6290,6387,7087,7088,7089,8144,12030,254087,257003,257020,257024,267324,267330	
G	75	Skin beasts of level 1-15		1413;58.9;13.7;15;11;15;41.5;Grol'dom Farm;;1;687;-3346|1413;45.0;33.4;15;12;15;35.3;Lushwater Oasis;;1;-644;-1937|1413;40.0;20.3;15;13;14;29.2;The Forgotten Pools;;1;241;-1430|1413;48.8;17.7;14;11;14;28.2;Grol'dom Farm;;1;417;-2322|1413;47.5;27.7;11;11;11;14.2;The Crossroads;;1;-259;-2190|1421;48.4;13.9;12;10;11;13.9;The Dead Field;;0;1277;1417|2521;43.3;67.5;7;5;7;11.2;Shen'dar Highlands;Skyborne;2991;2453;1823|2521;34.9;51.7;6;5;6;11.1;Shen'dar Highlands;;2991;3039;2290|2521;50.2;37.9;6;1;6;11;Windsong Standing Stones;;2991;3551;1439|2521;42.3;55.9;6;5;6;11;Shen'dar Highlands;Skyborne;2991;2883;1878|2521;46.8;78.9;9;8;10;10.6;Fairweather Stables;;2991;2030;1628|1411;48.3;63.9;2;1;3;9.7;Valley of Trials;;1;-444;-4516|1411;47.7;65.0;1;1;1;8.4;Valley of Trials;;1;-483;-4485|1420;27.2;67.7;1;1;1;7.4;Deathknell;;0;1798;1804
G	100	Skin beasts of level 1-17	Higher beasts become skinnable as the skill rises.	1442;82.9;91.9;16;15;15;16;Grimtotem Post;;1;-76;-802|1413;41.5;33.0;15;12;14;12.8;Lushwater Oasis;;1;-617;-1582|1413;40.0;20.3;15;13;14;12.5;The Forgotten Pools;;1;241;-1430|1413;48.8;17.6;14;11;14;11.5;Grol'dom Farm;;1;423;-2322|1411;34.4;43.4;9;6;9;8.8;Razormane Grounds;;1;278;-3781|1412;43.7;39.4;9;6;9;8.8;The Golden Plains;;1;-1348;-213|1411;48.3;63.9;2;1;3;8.7;Valley of Trials;;1;-444;-4516|1412;63.2;69.0;9;5;9;8;The Rolling Plains;;1;-2564;-1410|1411;35.2;37.7;8;6;7;7.7;Razormane Grounds;;1;479;-3824|1411;47.7;65.0;1;1;1;7.5;Valley of Trials;;1;-483;-4485|1412;44.9;69.6;7;5;5;6.4;Palemane Rock;;1;-2588;-285|1411;56.1;42.5;6;5;5;4.8;Razor Hill;;1;310;-4929
G	125	Skin beasts of level 10-20		1440;14.8;30.7;19;18;18;27.2;Lake Falathim;;1;3493;847|1440;38.2;36.9;21;20;20;25.6;Thistlefur Village;;1;3255;-503|1440;40.0;61.8;21;19;20;25.4;The Ruins of Stardust;;1;2297;-607|1440;29.1;14.5;19;18;19;23.3;Maestra's Post;;1;4116;22|1413;47.5;27.7;11;11;11;2.6;The Crossroads;;1;-259;-2190|1421;48.4;13.9;12;10;11;2.5;The Dead Field;;0;1277;1417|1421;34.5;19.8;12;12;12;2;The Skittering Dark;;0;1112;2001|1421;43.6;48.3;11;10;11;1.8;The Sepulcher;;0;314;1619
R	Expert	125	225	1	t	6289,6290,6387,7087,7088,7089,8144,12030,254087,257003,257020,257024,267324,267330	
G	150	Skin beasts of level 13-25	They come back fast.	1440;68.6;62.2;25;25;25;40.2;Night Run;;1;2282;-2256|1424;57.2;34.4;21;21;21;20.6;Tarren Mill;;0;-334;-764|1424;67.1;38.5;25;21;25;15.8;Nethander Stead;;0;-421;-1081|1440;38.2;36.9;22;20;20;15.4;Thistlefur Village;;1;3255;-503|1440;40.0;61.8;22;19;20;14.9;The Ruins of Stardust;;1;2297;-607|1440;29.1;14.5;19;18;19;9.3;Maestra's Post;;1;4116;22|1413;51.4;47.4;17;13;17;6.3;Raptor Grounds;;1;-1590;-2586|1413;40.1;20.1;15;13;14;1.9;The Forgotten Pools;;1;254;-1441
G	175	Skin beasts of level 16-30	The cave yetis come back fast.	1434;38.8;15.9;30;29;30;41.8;Nesingwary's Expedition;;0;-11845;-255|1443;79.0;33.1;30;30;30;35.8;Sargeron;;1;-540;682|1440;64.1;55.0;27;25;27;28.8;Night Run;;1;2559;-1996|1440;53.1;34.9;27;26;27;28.5;The Howling Vale;;1;3331;-1362|1440;68.6;62.2;25;25;25;24.1;Night Run;;1;2282;-2256|1431;67.0;39.6;28;23;26;23.6;Brightwood Grove;;0;-10429;-976|1431;11.9;69.7;23;19;23;11.1;Addle's Stead;;0;-10971;512|1424;57.2;34.4;21;21;21;7.2;Tarren Mill;;0;-334;-764|1442;47.4;34.1;22;18;21;6.7;Mirkfallon Lake;;1;1806;931|1413;41.9;45.5;19;16;18;5;Agama'gor;;1;-1462;-1623|1413;45.5;55.3;18;18;18;4.2;Camp Taurajo;;1;-2124;-1988
G	200	Skin beasts of level 18-35		1434;37.4;11.9;35;29;35;38.3;Lake Nazferiti;;0;-11675;-166|1443;36.9;39.4;35;31;35;33.8;Ethel Rethor;;1;-729;2574|1443;36.3;72.6;35;33;35;31.5;Kodo Graveyard;;1;-1724;2601|1434;24.9;15.4;35;30;35;30.8;Zuuldaia Ruins;;0;-11824;632|1441;81.2;64.7;33;27;30;22.4;The Shimmering Flats;;1;-5865;-4006|1443;79.0;33.1;31;30;30;21.5;Sargeron;;1;-540;682|1434;36.2;6.7;31;30;31;12.6;Rebel Camp;;0;-11454;-89|1441;16.5;35.6;28;27;28;11.7;Highperch;;1;-5011;-1159|1440;53.1;34.9;27;26;27;10.3;The Howling Vale;;1;3331;-1362|1431;68.1;18.9;28;19;26;7.1;Brightwood Grove;;0;-10057;-1005|1440;68.6;62.2;25;25;25;6.1;Night Run;;1;2282;-2256|1431;11.9;69.7;23;19;23;4.9;Addle's Stead;;0;-10971;512|1413;45.4;78.0;22;22;22;3.4;Blackthorn Ridge;;1;-3657;-1978|1442;47.4;34.1;22;18;21;3.1;Mirkfallon Lake;;1;1806;931|1442;43.9;23.8;22;21;21;2.9;Stonetalon Peak;;1;2142;1102|1413;41.9;48.8;19;18;18;1.2;Agama'gor;;1;-1685;-1623|1413;53.0;57.0;18;18;18;0.8;Bramblescar;;1;-2239;-2748
R	Artisan	200	300	1	t	6289,6290,6387,7087,7088,7089,8144,12030,254087,257003,257020,257024,267324,267330	
G	225	Skin beasts of level 21-40		1435;79.1;70.6;39;39;39;54.8;Misty Reed Strand;;0;-10700;-4037|1435;90.2;27.0;39;39;39;50.6;Sorrowmurk;;0;-10034;-4292|1444;78.1;45.0;41;40;40;39;Lower Wilds;;1;-4452;14|1445;46.4;49.5;38;37;38;38.8;The Quagmire;;1;-3766;-3411|1445;46.2;15.0;37;35;36;27.5;Witch Hill;;1;-2558;-3401|1435;22.0;45.1;36;35;35;19.4;The Harborage;;0;-10310;-2728|1445;48.3;14.4;36;35;35;19.4;Witch Hill;;1;-2537;-3511|1431;67.0;39.6;28;23;26;5.2;Brightwood Grove;;0;-10429;-976|1424;58.6;36.8;28;21;27;3.7;Tarren Mill;;0;-385;-809|1424;67.3;38.7;30;21;29;3;Nethander Stead;;0;-426;-1087|1431;28.8;61.3;23;23;23;2.6;Addle's Stead;;0;-10820;56|1431;63.6;72.3;27;23;27;2.4;The Rotting Orchard;;0;-11018;-884
G	250	Skin beasts of level 35-45	The cave yetis come back fast.	1445;56.4;60.7;42;39;42;39.8;Theramore Isle;;1;-4158;-3936|1444;54.5;60.9;43;41;43;35;Ruins of Isildien;;1;-5188;1654|1435;76.4;31.5;40;38;39;30.6;Fallow Sanctuary;;0;-10103;-3975|1435;79.1;70.6;39;39;39;30.4;Misty Reed Strand;;0;-10700;-4037|1435;93.6;44.8;39;39;39;30;Sorrowmurk;;0;-10306;-4370|1444;74.9;58.8;44;42;43;25.3;The Writhing Deep;;1;-5091;236|1444;59.1;54.5;44;41;43;25.1;Feral Scar Vale;;1;-4892;1334|1435;63.0;33.8;39;38;38;6.5;Fallow Sanctuary;;0;-10138;-3668|1445;35.8;27.2;35;35;35;2.5;Brackenwall Village;;1;-2985;-2854
G	275	Skin beasts of level 40-50		1449;56.8;77.9;50;48;49;41.1;The Marshlands;;1;-7888;-1568|1447;55.4;13.4;51;50;50;40.3;Legashi Encampment;;1;4889;-6086|1449;49.8;9.9;51;50;50;34.1;Lakkari Tar Pits;;1;-6211;-1309|1449;55.5;88.9;51;48;50;33.6;The Slithering Scar;;1;-8160;-1520|1444;53.2;54.8;45;41;45;21.6;Feral Scar Vale;;1;-4906;1744|1447;17.6;62.8;47;45;46;16.5;Haldarr Encampment;;1;3218;-4170|1444;54.6;64.2;44;41;44;16.3;Frayfeather Highlands;;1;-5341;1647|1447;19.9;64.7;46;45;45;13.5;Haldarr Encampment;;1;3154;-4286|1425;21.3;54.4;41;41;41;2.8;Aerie Peak;;0;70;-2395|1444;26.5;46.0;40;40;40;2.3;Sardor Isle;;1;-4498;3600
G	300	Skin beasts of level 48-55		1422;53.9;51.1;55;53;55;41.8;Gahrron's Withering;;0;1902;-1901|1452;69.3;48.7;56;54;55;37.4;Ice Thistle Hills;;1;6228;-5237|1449;69.9;15.6;52;48;52;36.8;Ironstone Plateau;;1;-6351;-2053|1452;63.8;46.0;56;54;55;34.5;Everlook;;1;6356;-4846|1449;39.4;51.0;53;51;51;32.9;Golakka Hot Springs;;1;-7225;-924|1449;57.3;93.5;51;48;51;23.5;The Slithering Scar;;1;-8273;-1587|1449;56.8;77.9;50;48;49;21.6;The Marshlands;;1;-7888;-1568|1449;60.3;66.0;49;48;48;16;The Marshlands;;1;-7595;-1698
]==]
ns.Name[197] = "Tailoring"
ns.Data[197] = [==[
R	Apprentice	0	75	1	t	2399,2627,2855,3004,3363,3484,3523,3704,4576,11048,11049,11051,251991,252380	
C	1	30	2963	Bolt of Linen Cloth	30	2589:60				
C	30	55	8776	Linen Belt	28	2996:28,2320:28	2627,251991,252380,2399,2855,3004,3363,3484,3523,3704,4576,11048,11049,11051			
R	Journeyman	50	150	10	t	3363,11049,3004	
C	55	80	2964	Bolt of Woolen Cloth	37	2592:111	3363,11049,3004	No points past 75 until Journeyman.		
C	80	95	2402	Woolen Cape	22	2997:22,2321:22	3363,11049,3004	These carry on from wherever the bolts left you.		
C	95	100	3848	Double-stitched Woolen Shoulders	5	2997:15,2321:10	3363,11049,3004			
C	100	120	3839	Bolt of Silk Cloth	55	4306:220	4576			
C	120	125	8760	Azure Silk Hood	5	4305:10,6260:10,2321:5	3363,11049,3004			
C	125	140	3813	Small Silk Pack	15	4305:45,4234:30,2321:45	3363,11049,3004			
R	Expert	125	225	20	t	4576	
C	140	150	3865	Bolt of Mageweave	23	4338:115	2399	Each extra bolt for skill takes 5 more Mageweave Cloth.		
M			3839	Bolt of Silk Cloth	80	4306:320	4576			
C	150	170	8791	Crimson Silk Vest	20	4305:80,2604:40,2321:40	4576			
M			3839	Bolt of Silk Cloth	68	4306:272	4576			
C	170	185	8799	Crimson Silk Pantaloons	17	4305:68,2604:34,4291:34	4576			
M			3865	Bolt of Mageweave	21	4338:105	2399			
C	185	200	12049	Black Mageweave Leggings	22	4339:44,4291:66	4576	Yellow all the way: short of 200? A few more do it.		
R	Artisan	200	300	35	t	2399	
M			3865	Bolt of Mageweave	15	4338:75	2399			
C	200	205	12074	Black Mageweave Shoulders	5	4339:15,8343:10	2399			
C	205	215	18401	Bolt of Runecloth	23	14047:115	2399			
M			3865	Bolt of Mageweave	68	4338:340	2399			
C	215	225	12079	Red Mageweave Bag	17	4339:68,2604:34,8343:34	2399	Yellow all the way; the belts next carry on.		
M			18401	Bolt of Runecloth	49	14047:245	2399			
C	225	240	18402	Runecloth Belt	24	14048:72,14341:24	2399	No points past 225 until Artisan is trained.		
M			18401	Bolt of Runecloth	44	14047:220	2399			
C	240	250	18417	Runecloth Gloves	11	14048:44,8170:44,14341:11	p11189			
M			18401	Bolt of Runecloth	195	14047:975	2399			
C	250	280	1257487	Runecloth Cuffs	39	14048:195,14227:39,14341:39	p266901			
M			18401	Bolt of Runecloth	155	14047:775	2399			
C	280	290	1257487	Runecloth Cuffs	31	14048:155,14227:31,14341:31	p266901	Then only the two Auction House patterns reach 300.		
]==]
ns.Name[185] = "Cooking"
ns.Data[185] = [==[
R	Apprentice	0	75	1	t	3399,4552,3026,3191,3067,265944,251905,257006	
C	1	50	2540	Roasted Boar Meat	55	769:55		Boars near your starting town drop the meat.	Orc,Skyborne,Tauren,Troll	meat
C	1	50	2538	Charred Wolf Meat	55	2672:55		Tirisfal's darkhounds drop the meat.	Scourge,Undead	meat
C	1	50	7751	Brilliant Smallfish	55	6291:55	p3029,4574,5940,3550			fish
R	Journeyman	50	150	1	t	3399,4552,3026,3191,3067,265944,251905,257006	
C	50	100	6416	Strider Stew	55	4536:55,5469:55	p3482	The Barrens' plainstriders drop the meat.		meat
C	100	150	6418	Crispy Lizard Tail	55	2692:55,5470:55	p3482	The Barrens' thunder lizards drop the tails.		meat
C	50	100	7753	Longjaw Mud Snapper	55	6289:55	p3027,4574,5940,5748,257006			fish
C	100	150	7755	Bristle Whisker Catfish	53	6308:53	p3027,4553,2397,3029,3497,260487			fish
R	Expert	125	225	1	b	12033	Expert Cookbook
C	150	175	3398	Hot Lion Chops	28	2692:28,3731:28	p3489	Hillsbrad's mountain lions drop the meat.		meat
C	175	225	15855	Roast Raptor	55	2692:55,12184:55	p2821,4879,1148	Stranglethorn and Arathi raptors drop the flesh.		meat
C	150	175	6500	Goblin Deviled Clams	28	2692:28,5504:28	251905,257006,3399,4552,3026,3191,3067,265944			fish
C	175	225	15855	Roast Raptor	55	2692:55,12184:55	p2821,4879,1148			fish
R	Artisan	225	300	35	q	8125	6610
C	225	275	22480	Tender Wolf Steak	55	3713:55,12208:55	p7733,8125,255894	Feralas and Hinterlands wolves drop the meat.		meat
C	275	300	15933	Monster Omelet	86	3713:172,12207:86	p2806,11187	Hinterlands owlbeasts and rocs drop the eggs.		meat
C	225	285	18238	Spotted Yellowtail	72	4603:72	p8137			fish
C	285	300	18243	Nightfin Soup	18	159:18,13759:18	p8137			fish
]==]
ns.Name[129] = "First Aid"
ns.Data[129] = [==[
R	Apprentice	0	75	1	t	3373,4591,2798,5943,5939,5759,257007,257018	
C	1	40	3275	Linen Bandage	50	2589:50				
C	40	75	3276	Heavy Linen Bandage	47	2589:94	257007,257018,3373,4591,2798,5943,5939,5759			
R	Journeyman	50	150	1	t	3373,4591,2798,5943,5939,5759,257007,257018	
C	75	80	3276	Heavy Linen Bandage	13	2589:26	257007,257018,3373,4591,2798,5943,5939,5759			
C	80	115	3277	Wool Bandage	52	2592:52	257007,257018,3373,4591,2798,5943,5939,5759			
C	115	150	3278	Heavy Wool Bandage	51	2592:102	257007,257018,3373,4591,2798,5943,5939,5759			
R	Expert	125	225	1	b	13476	Expert First Aid - Under Wraps
C	150	180	7928	Silk Bandage	44	4306:44	257007,257018,3373,4591,2798,5943,5939,5759			
C	180	210	7929	Heavy Silk Bandage	44	4306:88	p13476			
C	210	225	10840	Mageweave Bandage	19	4338:19	p13476			
R	Artisan	225	300	35	q	12920	6622
C	225	240	10840	Mageweave Bandage	26	4338:26	p13476	The doctor teaches the next ones at 240, 260 and 290.		
C	240	260	10841	Heavy Mageweave Bandage	30	4338:60	12920			
C	260	290	18629	Runecloth Bandage	47	14047:47	12920			
C	290	300	18630	Heavy Runecloth Bandage	12	14047:24	12920			
]==]
ns.Name[356] = "Fishing"
ns.Data[356] = [==[
R	Apprentice	0	75	1	t	3028,3332,4573,14740	
G	75	Fish lakes and coasts	Every catch gives a point below 75.	1426;36.3;40.3;8;8;8;66.7;Iceflow Lake;Skyborne;0;-5200;14|1429;47.1;66.8;8;8;8;66.7;Crystal Lake;Skyborne;0;-9486;-99|1429;30.7;60.6;8;8;8;66.7;Mirror Lake;Skyborne;0;-9342;470|1429;53.0;15.9;8;8;8;66.7;Elwynn Forest;Skyborne;0;-8308;-304|1412;44.5;57.3;1;1;1;66.7;Stonebull Lake;;1;-2085;-259|1420;66.4;47.6;1;1;1;66.7;Brightwater Lake;;0;2404;33
R	Journeyman	50	150	10	t	3028,3332,4573,14740	
G	150	Fish lakes and coasts	With the lure on, these waters lose no fish.	1442;50.6;41.0;15;15;15;27;Mirkfallon Lake;;1;1582;775|1442;68.0;50.3;19;19;19;27;Blackwolf River;;1;1279;-75|1413;56.0;42.0;15;15;15;27;The Stagnant Oasis;;1;-1225;-3052|1413;45.2;23.6;10;10;10;27;The Forgotten Pools;;1;18;-1957|1413;46.7;37.7;12;12;12;27;Lushwater Oasis;;1;-935;-2109|1413;64.7;35.8;10;10;10;27;Ratchet;;1;-806;-3933|1413;65.2;47.8;10;10;10;27;The Merchant Coast;;1;-1617;-3984|1421;58.3;34.5;15;15;15;27;Lordamere Lake;;0;701;1001|1424;70.2;10.4;20;20;20;27;Tarren Mill;;0;178;-1180|1424;35.3;69.5;29;29;29;27;Western Strand;;0;-1083;-63|1424;68.6;87.9;28;28;28;27;Eastern Strand;;0;-1475;-1129|1424;58.1;76.5;29;29;29;27;Eastern Strand;;0;-1232;-793|1440;10.3;33.4;20;20;20;27;The Zoram Strand;;1;3389;1106|1440;69.7;61.3;25;25;25;27;Falfarren River;;1;2317;-2319|1454;72.9;32.8;1;1;1;27;Orgrimmar;;1;1967;-4703|1456;36.0;61.4;1;1;1;27;Thunder Bluff;;1;-1277;141|1456;20.7;20.8;1;1;1;27;The Pools of Vision;;1;-995;301|1458;61.8;41.7;1;1;1;27;Undercity;;0;1611;280|2521;45.4;48.7;8;8;8;27;Shen'dar Village;Skyborne;2991;3150;1706|1411;54.7;81.7;5;5;5;27;Darkspear Strand;;1;-1072;-4855|1420;66.3;50.9;6;6;6;27;Balnir Farmstead;;0;2304;37|1420;52.8;51.6;6;6;6;27;Stillwater Pond;;0;2283;647
R	Expert	125	225	20	b	3028,3332,4573,14740	Expert Fishing - The Bass and You
G	225	Fish lakes and coasts	With the lure on, these waters lose no fish.	1416;38.2;19.6;35;35;35;12;Dandred's Fold;;0;1134;-286|1416;31.7;34.7;35;35;35;12;Misty Shore;;0;852;-104|1417;31.9;80.9;40;40;40;12;Faldir's Cove;;0;-2075;-2015|1434;40.5;59.8;30;30;30;12;Ruins of Aboraz;;0;-13713;-364|1434;31.1;83.0;30;30;30;12;Booty Bay;;0;-14700;236|1434;33.2;7.0;30;30;30;12;Nesingwary's Expedition;;0;-11467;102|1434;30.5;83.8;30;30;30;12;Wild Shore;;0;-14734;275|1435;73.3;3.9;40;40;40;12;Fallow Sanctuary;;0;-9680;-3904|1435;73.4;54.1;35;35;35;12;Pool of Tears;;0;-10448;-3907|1442;50.6;41.0;15;15;15;12;Mirkfallon Lake;;1;1582;775|1442;68.0;50.3;19;19;19;12;Blackwolf River;;1;1279;-75|1443;26.6;7.4;36;36;36;12;Ranazjar Isle;;1;230;3037|1445;60.2;61.2;42;42;42;12;Tidefury Cove;;1;-4175;-4136|1445;58.5;42.0;42;42;42;12;Dustwallow Bay;;1;-3503;-4046|1424;70.2;10.4;20;20;20;12;Tarren Mill;;0;178;-1180|1440;45.0;70.2;18;18;18;12;Mystral Lake;;1;1975;-895|1440;10.3;33.4;20;20;20;12;The Zoram Strand;;1;3389;1106|1440;69.7;61.3;25;25;25;12;Falfarren River;;1;2317;-2319|1442;45.7;61.5;15;15;15;12;Sun Rock Retreat;;1;914;1014|2521;45.4;48.7;8;8;8;12;Shen'dar Village;Skyborne;2991;3150;1706|2521;45.4;48.9;8;8;8;12;Windsong Lake;Skyborne;2991;3143;1706|1411;54.7;81.7;5;5;5;12;Darkspear Strand;;1;-1072;-4855|1412;44.5;57.3;1;1;1;12;Stonebull Lake;;1;-2085;-259|1420;66.3;50.9;6;6;6;12;Balnir Farmstead;;0;2304;37|1420;66.4;47.6;1;1;1;12;Brightwater Lake;;0;2404;33
R	Artisan	225	300	35	t	3028,3332,4573,14740	
G	300	Fish lakes and coasts	With the lure on, these waters lose no fish.	1416;38.2;19.6;35;35;35;8;Dandred's Fold;;0;1134;-286|1416;31.7;34.7;35;35;35;8;Misty Shore;;0;852;-104|1417;31.9;80.9;40;40;40;8;Faldir's Cove;;0;-2075;-2015|1422;62.2;81.1;51;51;51;8;Darrowmere Lake;;0;1042;-2258|1425;45.2;60.8;45;45;45;8;Valorwind Lake;;0;-94;-3315|1434;40.5;59.8;30;30;30;8;Ruins of Aboraz;;0;-13713;-364|1434;31.1;83.0;30;30;30;8;Booty Bay;;0;-14700;236|1434;33.2;7.0;30;30;30;8;Nesingwary's Expedition;;0;-11467;102|1434;30.5;83.8;30;30;30;8;Wild Shore;;0;-14734;275|1435;73.3;3.9;40;40;40;8;Fallow Sanctuary;;0;-9680;-3904|1435;73.4;54.1;35;35;35;8;Pool of Tears;;0;-10448;-3907|1443;26.6;7.4;36;36;36;8;Ranazjar Isle;;1;230;3037|1444;63.4;51.0;40;40;40;8;Verdantis River;;1;-4730;1035|1444;62.9;53.1;40;40;40;8;Verdantis River;;1;-4827;1070|1446;73.4;50.4;44;44;44;8;Lost Rigger Cove;;1;-8193;-5283|2521;45.4;48.7;8;8;8;8;Shen'dar Village;Skyborne;2991;3150;1706|2521;45.4;48.9;8;8;8;8;Windsong Lake;Skyborne;2991;3143;1706|1411;54.7;81.7;5;5;5;8;Darkspear Strand;;1;-1072;-4855|1412;44.5;57.3;1;1;1;8;Stonebull Lake;;1;-2085;-259|1420;66.3;50.9;6;6;6;8;Balnir Farmstead;;0;2304;37|1420;66.4;47.6;1;1;1;8;Brightwater Lake;;0;2404;33
]==]
-- Camping: profession (0: the fire itself), skill, name, recipe, materials, what it does, whose blueprint, item ids, blueprint.
ns.CampText = [==[
0	1	Basic Campfire Kit	1229737	4470:1	3		279981	0
171	20	Mana Well	1230564	2447:1,3371:1	mana comes back faster		279956	0
171	140	Fermenter		3372:1,3356:1,2452:1	a workplace for some Alchemy recipes	Rath'mael, Ruins of Lordaeron	279970	273085
171	300	Alchemy Laboratory		273125:1,8925:1,13463:2	a workplace for some Alchemy recipes	Ras Frostwhisper, Scholomance	279990	273112
164	20	Sharpening Wheel	1230171	2835:1,2840:1	more Strength		279944	0
164	140	Anvil		2841:5,3478:2,2319:2	an anvil at your camp	Gilnid, The Deadmines	279988	273086
164	300	Master Forge		273127:1,12359:5,8170:2	a workplace for some Blacksmithing recipes	Golem Lord Argelmach, Blackrock Depths	279955	273113
333	20	Enchanted Lute	1230643	4470:1,10940:1	more armor and all stats		279976	0
333	140	Arcane Salvager		11137:2,11174:1	better disenchanting	Shade of the Archmage, City of Dalaran	279985	273103
333	300	Arcane Forge		273128:1,14344:2,16203:4	a workplace for some Enchanting recipes	Nanaya, Shaper's Terrace	279987	273116
202	20	Reagent Bot	1230656	4359:1,4361:1	a small shop at your camp		279950	0
202	140	Repair Bot		4375:2,4371:1,4234:1	sell and repair at your camp	Sneed, The Deadmines	279949	273092
202	300	Anarchist's Workbench		273129:1,15994:2	a workplace for some Engineering recipes	Ezra Grimm, Stratholme	279989	273117
165	20	Camp Tent	1229432	2318:5	rested experience, up to 5% of a level		279978	0
165	140	Tanning Rack		2319:5,2321:3,4470:2	a workplace for some Leatherworking recipes	Razorclaw the Butcher, Shadowfang Keep	279941	273096
165	300	Sewing Machine		273130:1,8170:5,14341:1	a workplace for some Leatherworking recipes	Vectus, Scholomance	279945	273121
197	20	Faction Banner	1229504	2996:1,2320:1	more Spirit		279972,279973	0
197	140	Spinning Wheel		4470:2,4305:5,2321:3	a workplace for some Tailoring recipes	Unstable Sentinel, City of Dalaran	279943	273099
197	300	Loom		273131:1,14048:4,4470:4	a workplace for some Tailoring recipes	Baroness Anastari, Stratholme	279959	273124
182	20	Incense Candle	1229705	2447:1,765:1	more Intellect		279962	0
182	140	Greenhouse		4470:2,8836:1,8831:1	grows herbs from seeds	Shadetooth, Excavation Site: Wetlands	279964	273106
182	300	Seed Hybridizer		8925:1,14047:2,13465:4	more and rarer seeds	Tendris Warpwood, Dire Maul	279947	273120
186	20	Lodestone	1230161	2835:1,2840:1	more Attack Power		279960	0
186	140	Rock Garden		2838:2,2772:1,2842:1	a vein to mine at your camp	Relic Guardian, Excavation Site: Wetlands	279948	273097
186	300	Molten Foundry		12359:5,12365:2,6037:1	a workplace for some smelting	Ambassador Flamelash, Blackrock Depths	279952	273122
393	20	Camp Chair	1229517	2318:3,4470:2	more critical strikes		279979	0
393	140	Field Guide		2319:3,5784:2,2321:1	shows beasts on the minimap	Lady Anacondra, Wailing Caverns	213563,279969	273098
393	300	Trapper's Workbench		4470:2,4234:4,3575:1	a workbench with a trap	The Beast, Upper Blackrock Spire, or Houndmaster Loksey, Scarlet Monastery	279938	273109
185	140	Cookie's Feast		12037:2,12204:1,3713:1	food with Stamina for the camp	Cookie, The Deadmines	279957	273102
185	300	Iron Oven		10284:10,159:5,3713:4	a workplace for some Cooking recipes	Quartermaster Zigris, Lower Blackrock Spire	279982	273115
129	20	First Aid Kit	1230117	1251:3,159:1	more Stamina		279968	0
129	140	Toxin Study		6452:1,8544:2,4470:2	healing potions and anti-venom	Commander Springvale, Shadowfang Keep	279940	273105
129	300	Plague Doctor's Laboratory		4470:2,6453:2,14530:5	healing potions and poultices	Doctor Theolen Krastinov, Scholomance	279951	273118
356	20	Fish Bowl	1229745	6291:1,3371:1	more of every stat		279967	0
356	140	Fishing Rack		4470:2,8925:1,8365:2	lures and uncommon fish	Gelihast, Blackfathom Deeps	279965	273141
356	300	Fishing Hut		4470:5,14048:2,273295:1	lures and rare fish	Jammal'an the Prophet, Sunken Temple	279966	273119
0	90	Journeyman Campfire Kit		11291:1	5	Lord Serpentis, Wailing Caverns	279961	273087
0	220	Expert Campfire Kit		272941:1	10	Slavecrusher Grox, Krol'dok Stronghold	279974	273101
]==]
-- Materials: id, name, where from (v shop, g gathered, d dropped, e disenchanted, a Auction House), sellers.
ns.Items = [==[
159	Refreshing Spring Water	v	11116,11106,982,1149,2115,2134,2140,2388,2397,2401,2664,2806,2820,2832,2908,3027,3072,3076,3158,3164,3186,3313,3350,3400,3411,3481,3498,3621,3689,3708,3881,3882,3883,3884,3934,4082,4553,4554,4555,4571,4875,4876,4879,5611,5688,5814,5871,6739,6741,6746,6747,6791,6807,6928,6929,6930,7485,7714,7731,7733,7737,8125,8137,8139,8143,8152,8307,8362,9356,9501,11118,11187,12019,12021,12026,12027,12033,12196,14731,14738
765	Silverleaf	g	
769	Chunk of Boar Meat	d	
783	Light Hide	s	
785	Mageroyal	g	
1206	Moss Agate	a	
1210	Shadowgem	a	
1251	Linen Bandage	a	
2318	Light Leather	g	
2319	Medium Leather	g	
2320	Coarse Thread	v	3005,4577,2118,989,1148,2393,2394,2670,2699,2819,2821,2846,3081,3168,3187,3364,3366,3367,3482,3485,3499,3556,4561,4589,4775,4877,5817,5944,6567,6568,6574,7854,7940,8145,8363,9636,11189,12022,12028,12043,12943,15179,267324,267330
2321	Fine Thread	v	3005,4577,989,1148,2393,2394,2670,2699,2819,2821,2846,3364,3366,3367,3482,3485,3499,3556,4561,4589,4775,4877,5817,5944,6567,6568,6574,7854,7940,8145,8363,9636,11189,12022,12028,12043,12943,15179
2325	Black Dye	v	3005,4577,989,1148,2394,2670,2699,2819,2821,2846,3364,3366,3367,3485,4561,4589,5817,5944,6567,6568,6574,7854,7940,8145,8363,9636,11189,12022,12028,12943,15179
2447	Peacebloom	g	
2449	Earthroot	g	
2450	Briarthorn	g	
2452	Swiftthistle	g	
2589	Linen Cloth	d	
2592	Wool Cloth	d	
2604	Red Dye	v	3005,4577,989,1148,2118,2394,2670,2699,2819,2821,2846,3081,3168,3187,3364,3366,3367,3482,3485,4561,4589,4775,5817,5944,6567,6568,6574,7854,7940,8145,8363,9636,11189,12022,12028,12943,15179
2605	Green Dye	v	3366,2394,2670,2699,2819,2846,3005,3364,3367,3482,3485,4561,4577,4589,4775,5817,5944,6567,6568,6574,7854,7940,8363,12943
2672	Stringy Wolf Meat	d	
2692	Hot Spices	v	3400,3027,4553,989,1148,2393,2397,2664,2821,3367,3482,3499,3556,4561,4775,4877,5817,8145,8307,8363,9636,11189,12022,12028,12033,12043,14738,15179
2772	Iron Ore	g	
2835	Rough Stone	g	
2836	Coarse Stone	g	
2838	Heavy Stone	g	
2840	Copper Bar	g	
2841	Bronze Bar	g	
2842	Silver Bar	a	
2880	Weak Flux	v	3413,3356,4597,2999,989,1148,2118,2393,2685,2821,2844,2847,3002,3081,3167,3168,3187,3358,3367,3477,3482,3495,3499,3556,4561,4587,4599,4775,4877,5411,5817,8145,8176,8363,9179,9544,9636,11185,11186,11189,12022,12028,12043,14737,15179
2934	Ruined Leather Scraps	g	
2996	Bolt of Linen Cloth	a	
2997	Bolt of Woolen Cloth	a	
3356	Kingsblood	g	
3357	Liferoot	g	
3358	Khadgar's Whisker	g	
3371	Empty Vial	v	3348,4610,3010,983,989,1148,2118,2393,2481,2622,2821,2848,3014,3081,3168,3187,3334,3367,3405,3482,3490,3499,3548,3551,3556,4561,4585,4615,4775,4877,5594,5817,8145,8158,8177,8305,8363,9636,11188,11189,12022,12028,12043,15179
3372	Leaded Vial	v	3348,4610,3010,983,989,1148,2393,2481,2622,2821,2848,3014,3334,3367,3405,3490,3499,3548,3551,3556,4561,4585,4615,4775,4877,5594,5817,8145,8158,8177,8305,8363,9636,11188,11189,12022,12028,12043,15179
3478	Coarse Grinding Stone	a	
3486	Heavy Grinding Stone	a	
3575	Iron Bar	g	
3713	Soothing Spices	v	989,1148,2393,2397,2664,2821,3027,3367,3400,4553,4561,4775,4877,5817,8145,8307,8363,9636,11189,12022,12028,12033,14738,15179
3731	Lion Meat	d	
3820	Stranglekelp	g	
3859	Steel Bar	g	
3860	Mithril Bar	g	
3864	Citrine	a	
4231	Cured Light Hide	a	
4232	Medium Hide	s	
4233	Cured Medium Hide	a	
4234	Heavy Leather	g	
4235	Heavy Hide	s	
4236	Cured Heavy Hide	a	
4246	Fine Leather Belt	a	
4289	Salt	v	2118,3005,989,1148,2393,2699,2819,2821,2846,3081,3168,3187,3366,3367,3482,3499,3556,4561,4589,4775,4877,5817,5944,7854,8145,8363,9636,11189,12022,12028,12043,12943,15179,267324,267330
4291	Silken Thread	v	3005,4577,989,1148,2393,2394,2670,2699,2819,2821,2846,3364,3366,3367,3485,4561,4589,4775,4877,5817,5944,6567,6568,6574,7854,7940,8145,8363,9636,11189,12022,12028,12943,15179
4304	Thick Leather	g	
4305	Bolt of Silk Cloth	a	
4306	Silk Cloth	d	
4338	Mageweave Cloth	d	
4339	Bolt of Mageweave	a	
4340	Gray Dye	v	3005,4577,989,1148,2394,2670,2699,2819,2821,2846,3364,3366,3367,3485,4561,4589,5817,5944,6567,6568,6574,7854,7940,8145,8363,9636,11189,12022,12028,12943,15179
4357	Rough Blasting Powder	a	
4359	Handful of Copper Bolts	a	
4361	Copper Tube	a	
4364	Coarse Blasting Powder	a	
4371	Bronze Tube	a	
4375	Whirring Bronze Gizmo	a	
4377	Heavy Blasting Powder	a	
4382	Bronze Framework	a	
4470	Simple Wood	v	1149,2134,2140,2397,2401,2664,2806,2820,2908,3012,3027,3076,3164,3186,3313,3346,3350,3400,3481,3498,4082,4553,4555,4617,4876,5695,5757,8139,8307,8362,12021,12027,12033,14738
4536	Shiny Red Apple	v	2118,2397,2664,3017,3027,3081,3168,3187,3342,3367,3400,3934,4553,4561,4775,5814,5817,7714,8307,8363,12033,14738
4603	Raw Spotted Yellowtail	f	
4625	Firebloom	g	
5469	Strider Meat	d	
5470	Thunder Lizard Tail	d	
5500	Iridescent Pearl	a	
5504	Tangy Clam Meat	d	
5784	Slimy Murloc Scale	d	
6037	Truesilver Bar	a	
6217	Copper Rod	v	3346,3012,4617,5758,257004,257020,989,1148,2118,2393,2821,3081,3168,3187,3367,3482,3499,3556,4561,4775,4877,5695,5757,5817,8145,8363,9636,11189,12022,12028,12043,15179
6260	Blue Dye	v	3005,4577,2118,2394,2670,2699,2819,2846,3081,3168,3187,3364,3366,3367,3482,3485,4561,4589,4775,5817,5944,6567,6568,6574,7854,7940,8363,12943
6289	Raw Longjaw Mud Snapper	f	
6291	Raw Brilliant Smallfish	f	
6308	Raw Bristle Whisker Catfish	f	
6338	Silver Rod	a	
6359	Firefin Snapper	a	
6371	Fire Oil	a	
6452	Anti-Venom	a	
6453	Strong Anti-Venom	a	
7071	Iron Buckle	a	
7909	Aquamarine	a	
7910	Star Ruby	a	
7912	Solid Stone	g	
7966	Solid Grinding Stone	a	
7971	Black Pearl	a	
8170	Rugged Leather	g	
8343	Heavy Silken Thread	v	3005,4577,989,1148,2394,2670,2699,2819,2821,2846,3364,3366,3367,3485,4561,4589,5817,5944,6567,6568,6574,7854,7940,8145,8363,9636,11189,12022,12028,12943,15179
8365	Raw Mithril Head Trout	g	
8544	Mageweave Bandage	a	
8831	Purple Lotus	g	
8836	Arthas' Tears	g	
8838	Sungrass	g	
8839	Blindweed	g	
8925	Crystal Vial	v	3348,4610,3010,983,989,1148,2481,2622,2821,2848,3014,3334,3405,3490,3548,3551,4585,4615,5594,8145,8158,8177,8305,11188,11189,15179
10284	Simple Flour	v	2397,2664,3027,3400,4553,8307,12033,14738
10505	Solid Blasting Powder	a	
10560	Unstable Trigger	a	
10561	Mithril Casing	a	
10938	Lesser Magic Essence	e	
10940	Strange Dust	e	
11082	Greater Astral Essence	e	
11083	Soul Dust	e	
11128	Golden Rod	a	
11135	Greater Mystic Essence	e	
11137	Vision Dust	e	
11144	Truesilver Rod	a	
11174	Lesser Nether Essence	a	
11176	Dream Dust	e	
11291	Star Wood	c	
12037	Mystery Meat	d	
12184	Raptor Flesh	d	
12204	Heavy Kodo Meat	d	
12207	Giant Egg	d	
12208	Tender Wolf Meat	d	
12359	Thorium Bar	g	
12365	Dense Stone	g	
13422	Stonescale Eel	a	
13423	Stonescale Oil	a	
13463	Dreamfoil	g	
13465	Mountain Silversage	g	
13759	Raw Nightfin Snapper	f	
13926	Golden Pearl	a	
14047	Runecloth	d	
14048	Bolt of Runecloth	a	
14227	Ironweb Spider Silk	d	
14341	Rune Thread	v	3005,4577,2394,2670,2699,2819,2846,3364,3366,3485,4589,5944,6567,6568,6574,7854,7940,12943
14343	Small Brilliant Shard	e	
14344	Large Brilliant Shard	e	
14530	Heavy Runecloth Bandage	a	
15994	Thorium Widget	a	
16203	Greater Eternal Essence	e	
16204	Illusion Dust	e	
16206	Arcanite Rod	a	
17034	Maple Seed	v	4083,983,3323,3335,3351,3490,3500,4562,4575,4878,8361,13476,14739
17035	Stranglethorn Seed	v	4083,983,3323,3335,3351,3490,3500,4562,4575,4878,8361,13476,14739
247786	Mote of Magic	v	3346,3012,4617,5758,257004,257020,5695,5757
272941	Thick Logs	c	
273125	Lich's Index Finger	d	
273127	Golem Heart	d	
273128	Maker's Spark	d	
273129	Essence of Anarchy	d	
273130	Undeath Engine	d	
273131	Bottled Screams	d	
273295	Seasonal Fish Steaks	a	
]==]
-- Quests of the profession trainers: profession, quest, title, level, from level, one of these first, giver, reward.
ns.QuestText = [==[
165	96875	Beasts of Thunder Ridge	10	6		5811	recipe: Light Leather Reagent Bag (6 slots)
165	97558	Hides for the Forsaken	11	6		3549	choose: leather Howlhide Vest (+2 Agility), cloth Patchwing Pants (+2 Intellect) or mail Finscale Soles (+1 Strength)
165	2822	The Mark of Quality	46	40		7854	choose: Jangdor's Handcrafted Gloves or Boots
165	2854	Wild Leather Armor	45	30		7854	opens the Wild Leather patterns
165	2855	Wild Leather Shoulders	45	30	2854	7854	recipe: Wild Leather Shoulders
165	2856	Wild Leather Vest	45	30	2854	7854	recipe: Wild Leather Vest
165	2857	Wild Leather Helmet	45	30	2854	7854	recipe: Wild Leather Helmet
165	2858	Wild Leather Boots	45	30	2855,2856,2857	7854	recipe: Wild Leather Boots
165	2859	Wild Leather Leggings	45	30	2855,2856,2857	7854	recipe: Wild Leather Leggings
165	2860	Master of the Wild Leather	45	30	2855,2856,2857,2858,2859	7854	recipe: Wild Leather Cloak
165	5145	Dragonscale Leatherworking	55	40		7867	makes you a Dragonscale Leatherworker
165	5146	Elemental Leatherworking	55	40		7869	makes you an Elemental Leatherworker
165	5148	Tribal Leatherworking	55	40	2860	7871	makes you a Tribal Leatherworker
164	96874	This Is Spinal Axe	10	6		10266	recipe: Rough Copper Chain Boots
164	2761	Smelt On, Smelt Off	45	40	2760	7802	recipe: Ornate Mithril Pants
164	2762	The Great Silver Deceiver	45	40	2760	7802	recipe: Ornate Mithril Gloves
164	2763	The Art of the Imbue	45	40	2760	7802	recipe: Ornate Mithril Shoulder
164	2764	Galvan's Finest Pupil	45	40	2761	7802	leads to the next one
164	2765	Expert Blacksmith!	45	40	2761,2762,2763	7802	Signet of Expertise
333	96873	A Pain in the Neck	8	5		266881	Orgrimmar reputation; more is not known
171	95314	That Shadowvale Green Elixir	10	7		2132	Undercity reputation; more is not known
171	97242	Yelmak's Medley	15	9		3348	leads to a potion: Whuut's the Rush
171	97275	Whuut's the Rush	15	9	97242	3347	choose: Lesser Mana Potion or Healing Potion
171	96988	Source of Power	33	24		11044	choose: Unstable Power Core (main-hand, +4 Stamina) or Construct Cloak (+5 Strength, +5 Spirit)
202	2842	Chief Engineer Scooty	35	20	2841	3413	leads to the Goblin Transponder
202	2843	Gnomer-gooooone!	35	20	2842	7853	Goblin Transponder: takes you to Gnomeregan
202	3633	Goblin Engineering	47	30		3494	the way to Goblin Engineering
202	3637	Gnome Engineering	47	30		3494	the way to Gnome Engineering
202	3638	The Pledge of Secrecy	47	30	3526,3629,3633,4181	8126	the way to Goblin Engineering
202	3639	Show Your Work	47	30	3638	8126	Goblin Engineer Membership Card
202	3642	The Pledge of Secrecy	47	30	3635,3637	7406	the way to Gnome Engineering
202	3643	Show Your Work	47	30	3642	7406	Gnome Engineer Membership Card
129	97539	Silky Sutures	36	30		12920	40 silver, and leads to Ward Restocking
129	92519	Ward Restocking	36	30	97539	12920	choose: Strong Anti-Venom or Leather Tourniquet
129	6623	Horde Trauma	45	35		3373	leads to Triage, for Artisan First Aid
129	6622	Triage	45	35		12920	Artisan First Aid
185	93317	Crab Season	9	4		257006	recipe: Pincer Bites, and 5 of them
185	6611	To Gadgetzan You Go!	45	35		3399	leads to Artisan Cooking
356	6608	You Too Good.	45	35		3332	leads to Artisan Fishing
]==]
-- People: id, name, continent, north, west, map, x, y.
ns.People = [==[
223	Dan Golthas	0	1504	192	1458	71.0	58.4
908	Flora Silverwind	0	-14481	452	1434	27.7	77.9
982	Thultash	0	-10451	-3290	1435	46.5	54.3
983	Thultazor	0	-10428	-3273	1435	45.8	52.8
989	Banalash	0	-10487	-3250	1435	44.8	56.6
1148	Nerrist	0	-12412	134	1434	32.7	29.2
1149	Uthok	0	-12358	208	1434	31.6	28.0
1383	Snarl	1	2056	-4797	1454	79.6	23.3
1385	Brawn	0	-12398	196	1434	31.7	28.9
1386	Rogvar	0	-10475	-3336	1435	48.5	55.9
2114	Faruza	0	2268	332	1420	59.8	52.1
2115	Joshua Kien	0	1866	1574	1420	32.3	65.4
2118	Abigail Shiel	0	2260	276	1420	61.0	52.4
2132	Carolai Anise	0	2266	348	1420	59.4	52.2
2134	Mrs. Winters	0	2253	270	1420	61.2	52.6
2140	Edwin Harly	0	550	1603	1421	44.0	39.9
2388	Innkeeper Shay	0	-6	-942	1424	62.8	19.1
2390	Aranae Venomblood	0	-16	-908	1424	61.7	19.5
2391	Serge Hinott	0	-10	-905	1424	61.6	19.2
2393	Christoph Jeffcoat	0	-6	-928	1424	62.3	19.1
2394	Mallen Swain	0	-48	-914	1424	61.9	21.0
2397	Derak Nightfall	0	-14	-952	1424	63.1	19.4
2399	Daryl Stack	0	-44	-974	1424	63.8	20.8
2401	Kayren Soothallow	0	-25	-936	1424	62.6	19.9
2481	Bliztik	0	-10695	346	1431	18.0	54.4
2622	Sly Garrett	0	-14437	408	1434	28.4	76.8
2627	Grarnik Goodstitch	0	-14438	385	1434	28.8	76.8
2664	Kelsey Yance	0	-14332	420	1434	28.2	74.3
2670	Xizk Goodstitch	0	-14440	389	1434	28.7	76.9
2685	Mazk Snipeshot	0	-14364	402	1434	28.5	75.1
2699	Rikqiz	0	-14404	403	1434	28.5	76.0
2798	Pand Stonebinder	1	-998	207	1456	29.7	21.2
2806	Bale	1	5093	-356	1448	34.8	53.2
2819	Tunkk	0	-964	-3561	1417	74.8	34.6
2820	Graud	0	-910	-3535	1417	74.1	32.4
2821	Keena	0	-919	-3534	1417	74.1	32.7
2832	Nixxrax Fillamug	0	-14452	496	1434	27.0	77.2
2836	Brikk Keencraft	0	-14383	371	1434	29.0	75.6
2837	Jaxin Chong	0	-14486	432	1434	28.0	78.0
2844	Hurklor	0	-14362	372	1434	29.0	75.1
2846	Blixrez Goodstitch	0	-14468	418	1434	28.3	77.5
2847	Jansen Underwood	0	-14380	366	1434	29.1	75.5
2848	Glyx Brewright	0	-14492	425	1434	28.1	78.1
2855	Snang	1	1814	-4564	1454	62.9	49.2
2856	Angrun	0	-12336	163	1434	32.2	27.4
2857	Thund	1	2048	-4746	1454	76.0	24.1
2908	Grawl	0	-6652	-2157	1418	3.1	45.9
2998	Karn Stonehoof	1	-1234	106	1456	39.4	55.1
2999	Taur Stonehoof	1	-1237	101	1456	39.8	55.6
3001	Brek Stonehoof	1	-1253	158	1456	34.4	57.9
3002	Kurm Stonehoof	1	-1244	158	1456	34.4	56.6
3004	Tepa	1	-1166	52	1456	44.5	45.3
3005	Mahu	1	-1164	60	1456	43.8	45.1
3007	Una	1	-1146	84	1456	41.5	42.5
3008	Mak	1	-1152	78	1456	42.1	43.5
3009	Bena Winterhoof	1	-1081	30	1456	46.6	33.2
3010	Mani Winterhoof	1	-1085	22	1456	47.4	33.8
3011	Teg Dawnstrider	1	-1111	48	1456	44.9	37.5
3012	Nata Dawnstrider	1	-1120	47	1456	45.0	38.7
3013	Komin Winterhoof	1	-1131	-4	1456	49.9	40.4
3014	Nida Winterhoof	1	-1126	0	1456	49.5	39.6
3017	Nan Mistrunner	1	-1146	22	1456	47.3	42.5
3026	Aska Mistrunner	1	-1220	-12	1456	50.7	53.1
3027	Naal Mistrunner	1	-1215	-16	1456	51.0	52.5
3028	Kah Mistrunner	1	-1172	-69	1456	56.1	46.3
3029	Sewa Mistrunner	1	-1177	-66	1456	55.8	47.0
3067	Pyall Silentstride	1	-2263	-286	1412	44.9	61.7
3069	Chaw Stronghide	1	-2254	-286	1412	44.9	61.5
3072	Kawnie Softbreeze	1	-2894	-279	1412	44.8	77.0
3076	Moorat Longstride	1	-2248	-308	1412	45.3	61.3
3081	Wunna Darkmane	1	-2266	-324	1412	45.6	61.7
3158	Duokna	1	-566	-4214	1411	42.6	67.3
3164	Jark	1	322	-4838	1411	54.4	42.2
3167	Wuark	1	358	-4706	1411	51.9	41.1
3168	Flakk	1	329	-4764	1411	53.0	42.0
3174	Dwukk	1	373	-4714	1411	52.0	40.7
3175	Krunn	1	368	-4702	1411	51.8	40.9
3184	Miao'zan	1	-798	-4892	1411	55.4	74.0
3185	Mishiki	1	-838	-4894	1411	55.4	75.1
3186	K'waii	1	-779	-4939	1411	56.3	73.4
3187	Tai'tasi	1	-793	-4945	1411	56.4	73.8
3191	Cook Torka	1	312	-4665	1411	51.1	42.4
3313	Trak'gen	1	1520	-4356	1454	48.1	80.5
3323	Horthus	1	1745	-4318	1454	45.4	56.5
3332	Lumak	1	2000	-4660	1454	69.8	29.2
3334	Rekkul	1	1811	-4271	1454	42.1	49.5
3335	Hagrus	1	1846	-4326	1454	46.0	45.7
3342	Shan'ti	1	1784	-4206	1454	37.4	52.3
3345	Godan	1	1912	-4436	1454	53.9	38.7
3346	Kithas	1	1918	-4436	1454	53.9	38.0
3347	Yelmak	1	1965	-4478	1454	56.9	33.0
3348	Kor'geld	1	1954	-4467	1454	56.1	34.1
3350	Asoran	1	1892	-4327	1454	46.1	40.9
3351	Magenius	1	1891	-4322	1454	45.7	40.9
3355	Saru Steelfury	1	2059	-4836	1454	82.3	23.0
3356	Sumi	1	2050	-4839	1454	82.6	23.9
3357	Makaru	1	2030	-4706	1454	73.1	26.1
3358	Gorina	1	2025	-4709	1454	73.3	26.6
3363	Magar	1	1807	-4574	1454	63.7	49.9
3364	Borya	1	1792	-4566	1454	63.1	51.5
3365	Karolek	1	1861	-4562	1454	62.8	44.1
3366	Tamar	1	1848	-4565	1454	63.1	45.5
3367	Felika	1	1816	-4530	1454	60.6	48.9
3373	Arnok	1	1482	-4160	1454	34.2	84.6
3399	Zamja	1	1769	-4486	1454	57.4	54.0
3400	Xen'to	1	1779	-4488	1454	57.6	52.9
3404	Jandi	1	1905	-4460	1454	55.6	39.4
3405	Zeal'aya	1	1905	-4452	1454	55.0	39.4
3411	Denni'ka	1	-188	-348	1442	73.6	95.4
3413	Sovik	1	2036	-4740	1454	75.5	25.4
3477	Hraq	1	-344	-2558	1413	51.1	29.0
3481	Barg	1	-411	-2613	1413	51.7	30.0
3482	Tari'qa	1	-417	-2614	1413	51.7	30.0
3484	Kil'hala	1	-529	-2666	1413	52.2	31.7
3485	Wrahk	1	-528	-2672	1413	52.3	31.7
3489	Zargh	1	-404	-2709	1413	52.6	29.8
3490	Hula'mahi	1	-428	-2584	1413	51.4	30.2
3494	Tinkerwiz	1	-840	-3728	1413	62.7	36.3
3495	Gagsprocket	1	-838	-3724	1413	62.6	36.3
3497	Kilxx	1	-971	-3738	1413	62.8	38.2
3498	Jazzik	1	-1009	-3652	1413	61.9	38.8
3499	Ranik	1	-1002	-3652	1413	61.9	38.7
3500	Tarhus	1	-4448	254	1444	74.6	44.9
3523	Bowen Brisboise	0	2165	657	1420	52.6	55.5
3548	Selina Weston	0	2330	242	1420	61.8	50.0
3549	Shelene Rhobart	0	2026	76	1420	65.4	60.1
3550	Martine Tramblay	0	2041	58	1420	65.9	59.6
3551	Patrice Dwyer	0	496	1648	1421	42.9	41.8
3555	Johan Focht	0	534	1627	1421	43.4	40.5
3556	Andrew Hilbert	0	528	1635	1421	43.2	40.7
3621	Kurll	1	3580	-4384	1447	21.8	52.1
3689	Laer Stepperunner	1	-4902	-1360	1441	21.1	31.9
3703	Krulmoo Fullmoon	1	-2405	-1921	1413	44.8	59.5
3704	Mahani	1	-2400	-1930	1413	44.9	59.4
3708	Gruna	0	-7498	-2192	1428	65.7	23.9
3881	Grimtak	1	306	-4666	1411	51.1	42.6
3882	Zlagk	1	-560	-4217	1411	42.6	67.2
3883	Moodan Sungrain	1	-2941	-246	1412	44.3	78.2
3884	Jhawna Oatwind	1	-2379	-399	1412	46.8	64.5
3934	Innkeeper Boorand Plainswind	1	-407	-2646	1413	52.0	29.9
4082	Grawnal	1	1006	1006	1442	45.9	58.7
4083	Jeeda	1	911	921	1442	47.6	61.6
4552	Eunice Burch	0	1590	277	1458	62.1	44.9
4553	Ronald Burch	0	1602	276	1458	62.3	43.1
4554	Tawny Grisette	0	1559	248	1458	65.2	49.8
4555	Eleanor Rusk	0	1564	210	1458	69.2	49.0
4561	Daniel Bartlett	0	1638	258	1458	64.1	37.4
4562	Thomas Mordan	0	1628	204	1458	69.7	39.0
4571	Morley Bates	0	1707	174	1458	72.9	26.7
4573	Armand Cromwell	0	1678	99	1458	80.7	31.2
4574	Lizbeth Cromwell	0	1681	96	1458	81.1	30.8
4575	Hannah Akeley	0	1776	79	1458	82.8	15.8
4576	Josef Gregorian	0	1682	194	1458	70.7	30.7
4577	Millie Gregorian	0	1685	196	1458	70.6	30.1
4585	Ezekiel Graves	0	1550	152	1458	75.2	51.2
4586	Graham Van Talen	0	1410	150	1458	75.3	73.1
4587	Elizabeth Van Talen	0	1402	149	1458	75.5	74.4
4588	Arthur Moore	0	1510	200	1458	70.2	57.4
4589	Joseph Moore	0	1504	201	1458	70.1	58.4
4591	Mary Edras	0	1525	172	1458	73.1	55.1
4596	James Van Brunt	0	1682	286	1458	61.3	30.6
4597	Samuel Van Brunt	0	1686	284	1458	61.4	30.1
4598	Brom Killian	0	1638	336	1458	56.0	37.5
4599	Sarah Killian	0	1642	329	1458	56.7	36.9
4605	Basil Frye	0	1692	296	1458	60.2	29.1
4609	Doctor Marsh	0	1400	384	1458	50.9	74.6
4610	Algernon	0	1400	377	1458	51.7	74.7
4611	Doctor Herbert Halsey	0	1408	415	1458	47.8	73.3
4614	Martha Alliestar	0	1561	355	1458	54.0	49.5
4615	Katrina Alliestar	0	1565	348	1458	54.7	48.9
4616	Lavinia Crowe	0	1482	274	1458	62.5	61.8
4617	Thaddeus Webb	0	1488	274	1458	62.4	61.0
4775	Felicia Doan	0	1554	258	1458	64.1	50.5
4875	Turhaw	1	-5468	-2432	1441	45.4	51.2
4876	Jawn Highmesa	1	-5476	-2454	1441	45.9	51.5
4877	Jandia	1	-5478	-2466	1441	46.2	51.5
4878	Montarr	1	-5456	-2420	1441	45.2	50.8
4879	Ogg'marr	1	-3118	-2902	1445	36.7	31.0
5411	Krinkle Goodsteel	1	-7200	-3770	1446	51.5	28.8
5594	Alchemist Pestlezugg	1	-7115	-3730	1446	50.9	27.0
5611	Barkeep Morag	1	1641	-4447	1454	54.6	67.7
5688	Innkeeper Renee	0	2270	244	1420	61.7	52.0
5695	Vance Undergloom	0	2284	242	1420	61.8	51.6
5748	Killian Sanatha	0	1167	2064	1421	33.0	17.8
5757	Lilly	0	244	1643	1421	43.0	50.8
5758	Leo Sarn	0	-635	1186	1421	53.9	82.2
5759	Nurse Neela	0	2246	240	1420	61.8	52.8
5811	Kamari	1	1856	-4568	1454	63.3	44.7
5814	Innkeeper Thulbek	0	-12434	212	1434	31.5	29.8
5817	Shimra	1	1522	-4352	1454	47.9	80.3
5871	Larhka	1	-394	-2642	1413	52.0	29.7
5939	Vira Younghoof	1	-2357	-356	1412	46.1	64.0
5940	Harn Longcast	1	-2159	-393	1412	46.7	59.1
5943	Rawrk	1	330	-4826	1411	54.2	41.9
5944	Yonada	1	-2396	-1938	1413	45.0	59.3
6289	Rand Rhobart	0	2029	70	1420	65.6	60.0
6290	Yonn Deepcut	1	-2252	-288	1412	45.0	61.4
6387	Dranh	1	-2380	-1944	1413	45.1	59.1
6567	Ghok'kah	1	-3112	-2820	1445	35.2	30.8
6568	Vizzklick	1	-7134	-3738	1446	51.0	27.4
6574	Jun'ha	0	-1008	-3484	1417	72.7	36.4
6739	Innkeeper Bates	0	511	1636	1421	43.2	41.3
6741	Innkeeper Norman	0	1636	224	1458	67.7	37.9
6746	Innkeeper Pala	1	-1300	38	1456	45.8	64.7
6747	Innkeeper Kauth	1	-2365	-348	1412	45.9	64.2
6791	Innkeeper Wiley	1	-1050	-3665	1413	62.1	39.4
6807	Innkeeper Skindle	0	-14458	496	1434	27.0	77.3
6928	Innkeeper Grosk	1	340	-4686	1411	51.5	41.6
6929	Innkeeper Gryshka	1	1634	-4440	1454	54.1	68.4
6930	Innkeeper Karakul	0	-10488	-3259	1435	45.2	56.7
7087	Killian Hagey	0	1499	200	1458	70.2	59.2
7088	Thuwd	1	1849	-4570	1454	63.4	45.4
7089	Mooranta	1	-1150	53	1456	44.4	43.2
7406	Oglethorpe Obnoticus	0	-14417	411	1434	28.4	76.4
7485	Nargatt	0	-12414	166	1434	32.2	29.3
7714	Innkeeper Byula	1	-2376	-1996	1413	45.6	59.0
7731	Innkeeper Jayka	1	894	928	1442	47.5	62.1
7733	Innkeeper Fizzgrimble	1	-7159	-3842	1446	52.5	27.9
7737	Innkeeper Greul	1	-4460	243	1444	74.8	45.2
7802	Galvan the Ancient	0	-12040	-1010	1434	50.6	20.5
7853	Scooty	0	-14465	460	1434	27.6	77.5
7854	Jangdor Swiftstrider	1	-4355	269	1444	74.4	42.9
7867	Thorkaf Dragoneye	0	-6842	-3639	1418	62.7	57.4
7869	Brumn Winterhoof	0	-1216	-1884	1417	28.3	45.1
7871	Se'Jib	0	-12619	-112	1434	36.5	34.1
7940	Darnall	1	7980	-2570	1450	51.5	33.2
8125	Dirge Quikcleave	1	-7168	-3850	1446	52.6	28.1
8126	Nixx Sprocketspring	1	-7132	-3840	1446	52.5	27.3
8128	Pikkle	1	-7168	-3744	1446	51.1	28.1
8137	Gikkix	1	-6890	-4817	1446	66.6	22.1
8139	Jabbey	1	-6886	-4842	1446	67.0	22.0
8143	Loorana	1	-4400	194	1444	75.5	43.9
8144	Kulleg Stonehorn	1	-4361	266	1444	74.5	43.0
8145	Sheendra Tallgrass	1	-4346	264	1444	74.5	42.7
8146	Ruw	1	-4374	161	1444	76.0	43.3
8152	Harnor	1	-1145	1932	1443	51.2	53.3
8158	Bronk	1	-4372	156	1444	76.1	43.3
8176	Gharash	0	-10407	-3266	1435	45.5	51.4
8177	Rartar	0	-10490	-3264	1435	45.4	56.9
8305	Kixxle	0	-3188	-2466	1437	50.2	37.7
8307	Tarban Hearthgrain	1	-555	-2966	1413	55.2	32.1
8361	Chepi	1	-1232	137	1456	36.4	54.8
8362	Kuruk	1	-1300	110	1456	38.9	64.7
8363	Shadi Mistrunner	1	-1296	92	1456	40.6	64.0
8736	Buzzek Bracketswing	1	-7150	-3830	1446	52.3	27.7
9179	Jazzrik	0	-6760	-3136	1418	42.5	52.5
9356	Innkeeper Shul'kar	0	-6650	-2150	1418	2.9	45.9
9501	Innkeeper Adegwa	0	-912	-3525	1417	73.8	32.5
9544	Yuka Screwspigot	0	-7460	-2201	1428	66.0	22.0
9636	Kireena	1	-1154	1942	1443	51.0	53.6
10266	Ug'thok	1	2052	-4814	1454	80.8	23.7
10278	Thrag Stonehoof	1	-1244	105	1456	39.4	56.7
10993	Twizwick Sprocketgrind	1	-1348	-1130	1412	58.7	39.4
11017	Roxxik	1	2038	-4749	1454	76.2	25.2
11025	Mukdrak	1	370	-4722	1411	52.2	40.8
11031	Franklin Lloyd	0	1404	143	1458	76.1	74.0
11044	Doctor Martin Felben	0	1404	426	1458	46.6	74.1
11046	Whuut	1	1966	-4463	1454	55.8	32.9
11047	Kray	1	-1090	30	1456	46.7	34.4
11048	Victor Ward	0	1687	201	1458	70.1	29.8
11049	Rhiannon Davis	0	1682	201	1458	70.1	30.5
11051	Vhan	1	-1158	54	1456	44.3	44.3
11066	Jhag	1	1914	-4430	1454	53.5	38.5
11067	Malcomb Wynn	0	1492	273	1458	62.6	60.4
11071	Mot Dawnstrider	1	-1118	51	1456	44.6	38.5
11074	Hgarth	1	1054	844	1442	49.2	57.2
11084	Tarn	1	-1146	75	1456	42.3	42.6
11098	Hahrana Ironhide	1	-4364	274	1444	74.4	43.1
11106	Innkeeper Sikewa	1	-1593	3150	1443	24.1	68.2
11116	Innkeeper Abeqwa	1	-5478	-2460	1441	46.1	51.5
11118	Innkeeper Vizzie	1	6696	-4673	1452	61.4	38.8
11185	Xizzer Fizzbolt	1	6706	-4634	1452	60.8	38.6
11186	Lunnix Sprocketslip	1	6706	-4704	1452	61.8	38.6
11187	Himmik	1	6680	-4671	1452	61.3	39.2
11188	Evie Whirlbrew	1	6745	-4630	1452	60.8	37.8
11189	Qia	1	6772	-4662	1452	61.2	37.2
12019	Dargon	1	7889	-2510	1450	48.9	39.1
12021	Daeolyn Summerleaf	1	7957	-2424	1450	45.2	34.7
12022	Lorelae Wintersong	1	7874	-2495	1450	48.2	40.2
12025	Malvor	1	7768	-2430	1450	45.4	47.0
12026	My'lanna	1	7970	-2408	1450	44.5	33.9
12027	Tukk	1	-1702	3112	1443	24.9	71.8
12028	Lah'Mawhani	1	-1694	3195	1443	23.1	71.6
12030	Malux	1	-1638	3188	1443	23.2	69.7
12033	Wulan	1	-1636	3057	1443	26.2	69.7
12043	Kulwia	1	984	1030	1442	45.4	59.3
12196	Innkeeper Kaylisk	1	2342	-2567	1440	74.0	60.7
12920	Doctor Gregory Victor	0	-1018	-3510	1417	73.4	36.9
12941	Jase Farlane	0	2314	-5304	1423	70.9	48.1
12943	Werg Thickblade	0	1737	-731	1420	83.3	69.7
13476	Balai Lok'Wein	1	-3096	-2890	1445	36.5	30.4
14731	Lard	0	-622	-4584	1425	78.1	81.4
14737	Smith Slagtree	0	-590	-4548	1425	77.2	80.1
14738	Otho Moji'ko	0	-563	-4631	1425	79.4	79.1
14739	Mystic Yayo'jin	0	-542	-4609	1425	78.8	78.2
14740	Katoom the Angler	0	-626	-4668	1425	80.3	81.5
15179	Mishta	1	-6802	800	1451	49.9	36.3
15419	Kania	1	-6880	727	1451	52.0	39.7
251684	Strange Hermit	2991	3514	1230	2521	54.0	38.9
251905	Zerril Softbreeze	2991	3330	1792	2521	43.9	43.8
251913	Aedi Thriceforged	2991	3311	1735	2521	44.9	44.4
251991	Taleen Shimmerthread	2991	3318	1735	2521	44.9	44.2
251993	Indari Sunseam	2991	3306	1746	2521	44.7	44.5
252376	Emerii Tallgust	2991	1964	686	2521	63.7	80.7
252380	Othesia Evengale	2991	1946	648	2521	64.4	81.2
252388	Halavuul Cragwind	2991	1972	591	2521	65.4	80.5
252479	Daeann Steelwind	2991	1979	590	2521	65.5	80.3
254087	Miriaan Mistblade	2991	3352	1831	2521	43.2	43.3
254345	Syriel Nightrain	2991	2158	1010	2521	57.9	75.5
255894	Innkeeper Zizplink	0	-8212	-5712	2548	78.8	54.0
257003	Ishlee Breezewhisper	2991	2136	914	2521	59.6	76.1
257004	Eaysaa Brightgust	2991	2123	939	2521	59.2	76.4
257005	Valiena Swiftgale	2991	2126	936	2521	59.2	76.3
257006	Nyalah Brightfire	2991	2262	858	2521	60.6	72.7
257007	Melasa Fairmend	2991	2266	718	2521	63.2	72.6
257018	Naleeia Tattermend	2991	3239	1835	2521	43.1	46.3
257019	Nyassa Swiftdraught	2991	3346	1801	2521	43.7	43.4
257020	Nasalanna Windsinger	2991	3356	1826	2521	43.2	43.2
257021	Halassa Fernbreeze	2991	3342	1842	2521	43.0	43.5
257024	Mendalass Tattermend	2991	3348	1823	2521	43.3	43.4
259585	Master Mycologist Shurome	1	3990	-1320	1448	51.5	82.0
260487	Gritta Chumwater	0	-8244	-5694	2548	78.4	55.0
265944	William Pickman	0	2288	243	1420	61.8	51.4
266881	Pa'zula	1	-791	-4960	1411	56.7	73.7
266901	Pexmit	1	5524	-2597	2482	48.2	33.7
267324	Margaret Weaver	0	1855	1560	1420	32.6	65.8
267325	Walter Mason	0	1854	1578	1420	32.2	65.8
267326	Florence Nightshade	0	1875	1566	1420	32.5	65.1
267330	Nawka Wildsong	1	-2879	-259	1412	44.5	76.7
267331	Vartha Rockmane	1	-2948	-246	1412	44.3	78.4
267332	Garan Sunstrider	1	-2932	-236	1412	44.1	78.0
276067	Angus Hammerhand	0	2460	2077	1420	21.2	45.7
]==]
-- Where enemies that drop a material stand close together: item; map, x, y, level, from, to, how good, who, -, continent, north, west.
ns.FarmText = [==[
769	1432;63.0;40.0;17;16;17;40.0;Elder Mountain Boar;;0;-5222;-3731|1432;34.8;36.4;11;10;11;40.0;Mountain Boar;;0;-5158;-2954|1431;6.1;11.6;11;10;11;40.0;Longsnout;;0;-9926;668|1411;37.0;28.1;9;8;9;39.6;Elder Mottled Boar;;1;819;-3919|1413;63.5;19.7;9;8;9;32.1;Elder Mottled Boar;;1;284;-3812|1433;23.9;73.3;17;15;17;24.0;Great Goretusk;;0;-9637;-2200|1432;60.2;65.6;15;14;15;22.9;Mangy Mountain Boar;;0;-5694;-3656|1429;55.5;76.6;8;7;8;21.5;Rockhide Boar;;0;-9714;-392|1436;39.1;27.9;13;12;13;20.6;Young Goretusk;;0;-10050;1647|1436;56.1;63.7;17;15;17;20.3;Great Goretusk;;0;-10887;1054|1431;63.5;3.2;8;7;8;19.3;Rockhide Boar;;0;-9774;-882|1431;26.6;14.9;6;5;6;18.5;Stonetusk Boar;;0;-9984;114|1433;12.1;46.9;17;15;17;18.0;Great Goretusk;;0;-9254;-1944|2548;13.6;74.4;17;15;17;18.0;Great Goretusk;;0;-8872;-2552|1411;37.5;55.6;9;8;9;18.0;Elder Mottled Boar;;1;-151;-3944|1426;48.6;58.7;6;5;6;11.4;Crag Boar;;0;-5803;-590|1432;4.1;66.4;10;9;10;10.7;Scarred Crag Boar;;0;-5710;-2108|1436;54.2;42.2;13;12;13;9.2;Young Goretusk;;0;-10384;1120|1429;10.2;80.8;13;12;13;9.2;Young Goretusk;;0;-9810;1183|2548;69.0;33.5;39;37;39;8.0;Mature Paletusk;;0;-7550;-5236
2589	1442;81.9;86.1;15;14;15;40.0;Grimtotem Mercenary;;1;112;-754|1418;34.0;12.4;14;13;14;40.0;Stonesplinter Skullthumper;;0;-6096;-2924|1421;60.9;65.0;15;14;15;40.0;Dalaran Protector;;0;-154;893|1429;48.9;32.8;2;1;2;40.0;Kobold Vermin;;0;-8699;-162|1412;59.6;47.7;10;9;10;40.0;Venture Co. Supervisor;;1;-1692;-1187|1448;25.7;37.7;12;11;12;40.0;Writhing Highborne;;1;5686;165|1420;34.0;63.3;2;1;2;40.0;Wretched Zombie;;0;1931;1499|1432;35.8;22.3;13;12;13;40.0;Tunnel Rat Digger;;0;-4898;-2981|1412;35.2;7.6;17;16;17;40.0;Gogger Rock Keeper;;1;-44;315|1439;46.2;37.9;12;11;12;40.0;Wild Grell;;1;6678;-85|1426;23.9;52.2;9;8;9;40.0;Frostmane Headhunter;;0;-5592;624|1420;77.4;58.7;10;9;10;40.0;Bleeding Horror;;0;2070;-463|1411;52.7;25.4;10;9;10;40.0;Dustwind Savage;;1;914;-4748|1456;2.7;33.1;11;10;11;40.0;Windfury Matriarch;;1;-1080;488|1436;30.5;51.8;15;14;15;40.0;Riverpaw Herbalist;;0;-10608;1949|1429;2.3;83.3;12;11;12;40.0;Riverpaw Gnoll;;0;-9866;1455|1412;58.3;32.2;10;9;10;40.0;Bristleback Interloper;;1;-1056;-1106|1436;41.4;74.7;17;16;17;40.0;Defias Worker;;0;-11144;1566|1426;72.1;55.0;9;8;9;40.0;Rockjaw Skullthumper;;0;-5684;-1749|1411;67.1;85.9;9;8;9;40.0;Hexed Troll;;1;-1221;-5512|1411;58.2;56.8;6;5;6;40.0;Kul Tiras Sailor;;1;-194;-5040|1413;62.5;45.8;15;12;15;40.0;Southsea Cutthroat;;1;-1482;-3710|1438;53.6;48.8;6;5;6;40.0;Shadow Sprite;;1;10175;1086|1413;56.3;8.6;15;14;15;40.0;Venture Co. Drudger;;1;1029;-3078|1420;57.1;40.3;7;6;7;40.0;Rot Hide Graverobber;;0;2623;452|1420;53.3;54.1;7;6;7;40.0;Ravaged Corpse;;0;2206;624|1412;34.6;64.6;6;5;6;39.7;Palemane Tanner;;1;-2385;352|1413;55.1;25.6;11;10;11;39.4;Razormane Water Seeker;;1;-116;-2960|1420;11.7;65.7;12;10;12;38.5;Shadowvale Lurcher;;0;1857;2504|1438;66.1;60.4;7;6;7;38.0;Gnarlpine Warrior;;1;9782;450|1420;48.6;32.0;9;8;9;37.1;Cracked Skull Soldier;;0;2874;837|1413;40.9;16.8;15;14;15;37.1;Witchwing Harpy;;1;479;-1526|1413;48.3;84.2;24;23;24;36.3;Bael'dun Soldier;;1;-4074;-2276|1432;52.2;24.1;16;15;16;33.5;Stonesplinter Shaman;;0;-4930;-3434|1413;62.1;55.1;16;15;16;33.2;Theramore Marine;;1;-2113;-3667|1431;24.5;8.3;6;5;6;33.1;Kobold Tunneler;;0;-9866;170|1436;60.8;72.6;18;17;18;33.0;Riverpaw Taskmaster;;0;-11094;888|1426;22.8;76.3;2;2;2;31.8;Burly Rockjaw Trogg;;0;-6382;682|1438;45.2;54.6;7;6;7;30.1;Gnarlpine Ambusher;;1;9977;1512|1413;48.2;19.2;12;11;12;30.0;Burning Blade Acolyte;;1;318;-2264|1413;60.8;3.8;17;14;17;28.8;Venture Co. Enforcer;;1;1356;-3536|1429;62.0;55.3;7;6;7;28.2;Kobold Miner;;0;-9220;-618|1420;32.8;48.2;7;6;7;26.0;Scarlet Warrior;;0;2385;1552|1433;17.3;20.5;20;19;20;25.5;Redridge Basher;;0;-8872;-2056|1421;56.1;35.2;15;14;15;24.3;Ravenclaw Champion;;0;681;1092|1416;4.1;33.0;19;18;19;24.1;Raging Rot Hide;;0;884;670|1435;42.6;2.0;20;19;20;18.4;Blackrock Grunt;;0;-9651;-3201|1421;46.4;86.5;20;19;20;17.5;Sickly Refugee;;0;-756;1502|1432;68.0;65.8;18;17;18;17.2;Stonesplinter Geomancer;;0;-5698;-3870|1442;32.4;63.7;25;24;25;17.2;Bloodfury Windcaller;;1;841;1663|1442;73.3;56.7;21;20;21;16.5;Windshear Geomancer;;1;1072;-332|1426;32.1;75.1;2;1;2;16.2;Rockjaw Trogg;;0;-6343;220|1440;55.2;62.9;24;23;24;13.9;Foulweald Warrior;;1;2254;-1486|1413;51.0;56.6;19;18;19;13.8;Bristleback Thornweaver;;1;-2214;-2550|1448;28.3;68.1;19;18;19;13.7;Blackwood Ursa;;1;4521;15|1440;37.9;34.2;24;23;24;12.9;Thistlefur Avenger;;1;3358;-486|1437;48.7;77.3;20;19;20;12.4;Dragonmaw Scout;;0;-4278;-2404|1440;32.1;23.3;19;18;19;12.3;Forsaken Seeker;;1;3776;-153|1413;43.8;82.3;23;22;23;11.4;Razormane Stalker;;1;-3950;-1816|1437;37.7;29.8;25;24;25;11.4;Mosshide Brute;;0;-2970;-1947|1431;22.0;70.7;26;25;26;8.0;Defias Night Blade;;0;-10989;240
2592	1424;33.8;41.0;23;22;23;40.0;Hillsbrad Farmhand;;0;-474;-16|2548;7.6;71.1;25;24;25;40.0;Blackrock Champion;;0;-8765;-2258|1413;48.3;84.2;24;23;24;40.0;Bael'dun Soldier;;1;-4074;-2276|1412;35.2;7.6;17;16;17;40.0;Gogger Rock Keeper;;1;-44;315|2548;29.1;86.0;26;25;26;40.0;Shadowhide Darkweaver;;0;-9246;-3304|1440;40.1;34.2;24;23;24;40.0;Thistlefur Totemic;;1;3358;-612|1424;79.6;41.7;21;20;21;40.0;Syndicate Watchman;;0;-490;-1481|1442;73.0;58.3;22;21;22;40.0;Windshear Digger;;1;1018;-321|1436;41.0;77.3;16;15;16;40.0;Defias Digger;;0;-11203;1583|1421;63.0;61.0;17;16;17;40.0;Dalaran Warder;;0;-40;803|1431;21.7;38.3;25;24;25;37.4;Flesh Eater;;0;-10406;248|1413;60.8;3.8;17;14;17;35.6;Venture Co. Enforcer;;1;1356;-3536|1441;41.9;34.3;28;27;28;34.8;Galak Mauler;;1;-4974;-2278|1436;61.7;72.2;18;17;18;34.7;Riverpaw Taskmaster;;0;-11084;857|1442;32.4;63.7;25;24;25;34.3;Bloodfury Windcaller;;1;841;1663|1413;42.9;82.5;23;22;23;33.8;Razormane Stalker;;1;-3964;-1726|1431;80.6;66.7;22;21;22;32.8;Skeletal Warrior;;0;-10916;-1343|1440;55.2;62.9;24;23;24;31.0;Foulweald Warrior;;1;2254;-1486|1421;65.3;27.1;19;18;19;29.8;Rot Hide Savage;;0;908;708|1437;48.7;77.3;20;19;20;24.9;Dragonmaw Scout;;0;-4278;-2404|1440;76.1;73.2;24;23;24;24.9;Ashenvale Outrunner;;1;1860;-2689|1432;69.2;66.0;19;18;19;24.1;Stonesplinter Digger;;0;-5702;-3904|1440;31.7;23.9;19;18;19;23.8;Forsaken Seeker;;1;3754;-129|1437;61.7;61.4;22;21;22;23.6;Mosshide Mongrel;;0;-3842;-2942|1437;37.7;29.8;25;24;25;23.6;Mosshide Brute;;0;-2970;-1947|1440;60.7;53.0;25;24;25;23.5;Laughing Sister;;1;2636;-1802|1413;38.8;15.1;17;16;17;20.0;Witchwing Slayer;;1;592;-1308|1448;27.8;66.2;19;18;19;19.7;Blackwood Ursa;;1;4597;44|1431;36.3;75.2;26;25;26;18.1;Splinter Fist Ogre;;0;-11070;-146|1413;51.0;56.6;19;18;19;17.4;Bristleback Thornweaver;;1;-2214;-2550|1433;23.8;81.2;17;16;17;16.5;Redridge Poacher;;0;-9751;-2198|1440;65.8;75.0;23;22;23;16.2;Silverwing Sentinel;;1;1790;-2095|1413;53.7;2.9;30;29;30;15.4;Felguard;;1;1414;-2821|1439;56.2;26.4;17;16;17;14.7;Dark Strand Fanatic;;1;7182;-740|1447;3.0;84.1;29;28;29;11.9;Horde Shaman;;1;2497;-3428|1442;64.9;50.9;20;19;20;11.4;Venture Co. Deforester;;1;1258;76|1437;48.9;46.8;28;27;28;11.2;Dragonmaw Bonewarder;;0;-3438;-2412|1437;13.9;28.7;28;27;28;10.4;Cursed Marine;;0;-2938;-964|1432;35.1;46.8;30;30;30;8.5;Mountaineer Langarr;;0;-5348;-2962|1424;63.0;63.7;27;26;27;8.1;Mudsnout Gnoll;;0;-959;-948
2672	1420;76.9;68.1;8;7;8;40.0;Cursed Darkhound;;0;1787;-444|1429;60.9;63.5;8;7;8;33.7;Gray Forest Wolf;;0;-9410;-577|1429;48.0;39.6;1;1;1;31.6;Young Wolf;;0;-8856;-132|1412;61.6;65.8;10;9;10;30.3;Prairie Wolf Alpha;;1;-2434;-1309|1421;57.9;14.1;12;11;12;28.6;Mottled Worg;;0;1272;1018|1412;55.6;36.5;10;9;10;26.9;Prairie Wolf Alpha;;1;-1232;-944|1421;46.7;23.3;12;11;12;21.5;Mottled Worg;;0;1013;1488|1431;86.0;0.8;10;9;10;20.4;Prowler;;0;-9732;-1489|1429;34.4;65.2;6;4;6;18.4;Mangy Wolf;;0;-9448;341|1456;19.5;58.4;8;7;8;18.1;Prairie Stalker;;1;-1256;313|1429;74.0;68.9;8;7;8;14.6;Gray Forest Wolf;;0;-9534;-1034|1412;41.7;56.4;6;5;6;10.7;Prairie Wolf;;1;-2047;-88|1420;50.0;47.4;8;7;8;10.5;Cursed Darkhound;;0;2411;774|1420;40.3;42.5;6;5;6;10.3;Decrepit Darkhound;;0;2556;1214|1413;31.7;32.5;10;9;10;10.1;Prairie Wolf Alpha;;1;-584;-586|1456;93.0;70.0;10;9;10;9.7;Prairie Wolf Alpha;;1;-1337;-454|1420;65.1;37.4;8;7;8;8.0;Cursed Darkhound;;0;2711;90
3731	1424;38.8;24.6;33;32;33;32.0;Mountain Lion;;0;-125;-175|1424;52.8;32.2;24;23;24;24.0;Starving Mountain Lion;;0;-287;-624|1416;76.7;51.3;33;32;33;8.0;Mountain Lion;;0;542;-1364
4306	1441;42.8;35.9;28;27;28;40.0;Galak Mauler;;1;-5018;-2315|1434;24.6;10.7;35;34;35;40.0;Bloodscalp Mystic;;0;-11622;653|2548;47.4;49.2;39;38;39;40.0;Empowered Brute;;0;-8056;-4191|1443;55.0;26.2;31;30;31;40.0;Burning Blade Augur;;1;-333;1761|1443;38.5;92.5;35;34;35;40.0;Gelkis Earthcaller;;1;-2322;2504|1416;60.2;41.8;36;35;36;40.0;Syndicate Spy;;0;720;-902|1417;32.3;28.3;31;30;31;40.0;Syndicate Highwayman;;0;-812;-2028|1416;19.2;88.4;32;31;32;40.0;Dalaran Shield Guard;;0;-150;246|1431;17.9;34.2;29;28;29;40.0;Skeletal Warder;;0;-10332;351|1413;54.3;1.5;30;29;30;40.0;Mannoroc Lasher;;1;1511;-2880|1443;76.0;22.5;32;31;32;40.0;Hatefury Trickster;;1;-221;818|1434;46.0;8.7;33;32;33;40.0;Kurzen Medicine Man;;0;-11537;-712|1435;59.9;28.2;37;36;37;40.0;Lost One Muckdweller;;0;-10052;-3598|1417;61.2;58.2;34;33;34;40.0;Hammerfall Peon;;0;-1531;-3070|2548;76.2;28.3;40;39;40;40.0;Twilight Instigator;;0;-7382;-5588|1424;29.3;56.8;27;26;27;40.0;Hillsbrad Miner;;0;-812;128|1416;58.5;69.9;33;31;33;40.0;Syndicate Footpad;;0;195;-854|1417;55.3;41.1;31;30;31;40.0;Dabyrie Laborer;;0;-1120;-2858|1443;70.9;44.3;32;31;32;40.0;Kolkar Mauler;;1;-876;1048|1443;67.8;75.7;35;34;35;40.0;Magram Stormer;;1;-1818;1184|2548;29.9;60.5;36;34;36;40.0;Redridge Scout;;0;-8424;-3341|1443;30.7;56.8;39;38;39;37.0;Maraudine Mauler;;1;-1252;2852|1416;43.0;18.3;39;38;39;34.2;Syndicate Assassin;;0;1158;-421|1440;75.1;72.2;29;28;29;33.9;Forsaken Dark Stalker;;1;1896;-2632|1437;8.9;57.9;42;38;42;30.8;Menethil Sentry;;0;-3744;-760|1434;46.6;40.4;40;39;40;30.6;Skullsplitter Warrior;;0;-12889;-751|1441;20.8;22.0;27;26;27;29.7;Galak Stormer;;1;-4612;-1346|1440;79.3;47.3;30;29;30;29.1;Xavian Hellcaller;;1;2853;-2872|1431;36.5;77.4;29;28;29;28.4;Splinter Fist Firemonger;;0;-11110;-152|1447;3.0;84.1;29;28;29;28.2;Horde Shaman;;1;2497;-3428|1441;32.1;30.1;27;26;27;27.9;Grimtotem Stomper;;1;-4849;-1846|1445;36.3;54.9;37;37;37;27.4;Theramore Deserter;;1;-3954;-2880|1437;47.7;44.9;27;26;27;27.3;Dragonmaw Raider;;0;-3386;-2362|1437;13.9;28.7;28;27;28;25.6;Cursed Marine;;0;-2938;-964|1428;69.9;9.9;41;40;41;25.6;Dustbelcher Wyrmhunter;;0;-7224;-2314|2652;30.5;25.3;45;37;45;23.3;Undead Ravager;;1;-2246;1400|1443;53.1;80.2;40;39;40;21.7;Nether Sorceress;;1;-1953;1844|1424;64.6;65.6;27;26;27;19.9;Mudsnout Gnoll;;0;-1000;-1002|1440;70.5;82.5;28;26;28;19.6;Horde Scout;;1;1500;-2365|2548;27.7;37.1;42;41;42;19.2;Twilight Subjugator;;0;-7668;-3233|1446;73.0;46.2;45;44;45;16.6;Southsea Pirate;;1;-8000;-5252|1412;31.5;54.4;39;38;39;15.2;Burning Blade Summoner;;1;-1966;542|2548;7.4;70.1;24;23;24;14.8;Blackrock Tracker;;0;-8734;-2252|1445;39.0;26.4;36;35;36;14.7;Theramore Infiltrator;;1;-2958;-3020|1444;70.0;54.1;43;42;43;13.6;Woodpaw Reaver;;1;-4871;576|1444;59.6;68.6;46;45;46;12.4;Gordunni Battlemaster;;1;-5546;1298|1444;71.9;37.3;42;41;42;10.7;Woodpaw Trapper;;1;-4097;446|1413;61.2;38.4;57;57;57;10.7;Ratchet Bruiser;;1;-982;-3582|1425;31.5;47.5;46;45;46;10.4;Highvale Marksman;;0;248;-2789|1431;75.1;48.0;55;40;55;9.7;Night Watch Guard;;0;-10582;-1194|1440;66.6;56.8;27;26;27;9.0;Felmusk Shadowstalker;;1;2489;-2139|1446;63.7;37.9;44;43;44;8.7;Wastewander Rogue;;1;-7620;-4614|1434;30.7;90.3;45;43;45;8.5;Bloodsail Sea Dog;;0;-15012;262|1426;23.1;39.5;25;24;25;8.2;Addled Leper;;0;-5174;662
4338	1448;35.9;60.7;52;51;52;40.0;Jaedenar Cultist;;1;4805;-425|1419;65.6;26.7;53;52;53;40.0;Shadowsworn Thug;;0;-11163;-3440|1448;38.1;47.4;54;53;54;40.0;Jaedenar Darkweaver;;1;5317;-548|1427;42.2;43.7;48;46;48;40.0;Dark Iron Taskmaster;;0;-6750;-1264|1446;73.0;46.5;45;44;45;40.0;Southsea Pirate;;1;-8014;-5253|1423;53.0;58.1;57;56;57;40.0;Gibbering Ghoul;;0;2026;-4538|1435;55.9;70.2;48;47;48;40.0;Nethergarde Miner;;0;-10694;-3504|2548;76.2;28.3;41;40;41;40.0;Twilight Firecaller;;0;-7382;-5588|1422;47.1;34.4;56;54;56;40.0;Scarlet Lumberjack;;0;2380;-1606|1448;41.2;20.6;54;53;54;40.0;Jadefire Hellcaller;;1;6342;-728|1425;31.5;47.5;44;43;44;40.0;Highvale Outrunner;;0;248;-2789|1448;48.3;90.9;49;48;49;40.0;Deadwood Warrior;;1;3649;-1138|1444;38.5;13.1;50;49;50;40.0;Northspring Windcaller;;1;-2972;2764|1425;47.0;65.5;47;46;47;39.5;Vilebranch Soothsayer;;0;-214;-3386|1448;40.7;83.8;50;49;50;38.9;Jadefire Satyr;;1;3922;-698|1428;24.2;21.2;48;46;48;38.5;Quarry Slave;;0;-7446;-974|1444;70.0;54.1;43;42;43;36.9;Woodpaw Reaver;;1;-4871;576|1419;64.6;46.9;53;52;53;36.0;Shadowsworn Adept;;0;-11614;-3405|1446;40.2;53.8;47;45;47;36.0;Dunemaul Enforcer;;1;-8348;-2996|1434;46.0;42.6;44;43;44;35.6;Skullsplitter Berserker;;0;-12982;-715|1444;61.2;69.1;47;46;47;35.6;Gordunni Warlord;;1;-5570;1186|2548;27.7;37.4;42;41;42;35.2;Twilight Subjugator;;0;-7676;-3233|1447;16.7;70.8;46;45;46;30.4;Highborne Apparition;;1;2948;-4122|1419;43.3;15.4;46;45;46;30.2;Dreadmaul Ogre;;0;-10910;-2691|1417;46.6;48.2;45;41;45;29.3;Refuge Pointe Defender;;0;-1290;-2544|1428;69.9;14.8;44;43;44;27.9;Dustbelcher Ogre Mage;;0;-7320;-2313|1446;40.5;73.4;46;45;46;25.4;Dunemaul Ogre;;1;-9252;-3016|2548;66.5;16.9;41;40;41;24.4;Bolder'ok Magus;;0;-7014;-5118|1444;71.9;38.5;42;41;42;24.3;Woodpaw Brute;;1;-4150;446|1446;63.7;37.9;44;43;44;23.3;Wastewander Rogue;;1;-7620;-4614|1447;45.4;22.5;51;50;51;23.0;Timbermaw Shaman;;1;4580;-5580|1434;30.6;90.6;45;43;45;21.4;Bloodsail Sea Dog;;0;-15024;270|1444;76.8;56.6;43;42;43;21.2;Woodpaw Reaver;;1;-4988;106|1444;60.4;57.1;44;43;44;20.9;Gordunni Mauler;;1;-5012;1246|1428;80.0;42.6;52;51;52;14.7;Firegut Ogre Mage;;0;-7863;-2611|1429;47.1;47.9;55;55;55;13.1;Northshire Guard;;0;-9048;-101|1431;18.1;57.9;51;49;51;12.4;Unseen;;0;-10760;344|1419;47.0;43.7;55;54;55;11.2;Dreadmaul Warlock;;0;-11542;-2814
5469	1440;22.2;9.6;19;17;19;15.8;Giant Foreststrider;;1;4304;418|1448;33.2;6.9;16;14;16;8.9;Foreststrider;;1;6868;-265|1448;19.6;61.6;19;17;19;8.1;Giant Foreststrider;;1;4770;515
5470	1413;44.7;75.6;23;22;23;13.9;Stormhide;;1;-3498;-1906|1413;47.1;63.0;21;20;21;13.2;Thunderhead;;1;-2646;-2147|1413;42.8;61.2;21;20;21;13.2;Thunderhead;;1;-2520;-1712
5784	1433;52.8;60.8;20;18;20;26.3;Murloc Scout;;0;-9456;-2827|2548;10.9;86.3;20;18;20;22.5;Murloc Scout;;0;-9257;-2420|1416;5.3;58.4;19;18;19;17.0;Vile Fin Lakestalker;;0;410;635|1437;15.8;40.8;21;20;21;14.7;Bluegill Murloc;;0;-3272;-1041|1436;26.5;74.8;19;18;19;14.7;Murloc Tidehunter;;0;-11145;2090|1421;69.1;19.8;19;18;19;12.2;Vile Fin Lakestalker;;0;1114;547
12037	1419;46.4;20.0;51;50;51;40.0;Scorpok Stinger;;0;-11014;-2796|1435;56.6;48.0;39;38;39;20.6;Sawtooth Crocolisk;;0;-10355;-3520|1443;51.7;60.5;37;35;37;20.5;Carrion Horror;;1;-1362;1911|1435;30.4;39.0;36;35;36;20.1;Young Sawtooth Crocolisk;;0;-10216;-2921|1451;69.2;39.8;55;54;55;19.4;Stonelash Scorpid;;1;-6882;126|1419;58.4;42.0;48;46;48;19.1;Black Slayer;;0;-11504;-3198|1434;40.4;19.4;36;35;36;15.8;Snapjaw Crocolisk;;0;-11994;-356|1434;38.6;29.8;36;35;36;14.2;Snapjaw Crocolisk;;0;-12436;-245|1441;72.3;59.7;32;31;32;13.8;Scorpid Reaver;;1;-5717;-3616|1418;15.0;61.8;41;39;41;13.7;Giant Buzzard;;0;-6915;-2454|1443;52.3;8.2;31;30;31;12.0;Scorpashi Snapper;;1;208;1884|1446;54.6;32.8;41;40;41;11.2;Scorpid Hunter;;1;-7384;-3986|1441;87.9;65.3;34;33;34;9.8;Scorpid Terror;;1;-5882;-4303|1441;70.8;76.7;34;33;34;9.6;Scorpid Terror;;1;-6218;-3549|1443;62.5;14.7;31;30;31;8.4;Scorpashi Snapper;;1;10;1423|2548;64.6;53.3;38;37;38;8.3;Low Plains Buzzard;;0;-8188;-5026
12184	1449;61.4;75.8;50;49;50;38.0;Ravasaur Runner;;1;-7837;-1738|1445;34.0;65.1;41;40;41;31.2;Bloodfen Lashtail;;1;-4312;-2758|1417;52.3;68.1;37;36;37;19.4;Highland Fleshstalker;;0;-1768;-2748|1434;32.1;23.8;36;35;36;18.0;Lashtail Raptor;;0;-12181;175|1434;28.9;44.2;41;40;41;16.6;Jungle Stalker;;0;-13048;376|1434;25.7;15.8;34;33;34;16.0;Stranglethorn Raptor;;0;-11842;580|1434;39.1;22.1;36;35;36;13.1;Lashtail Raptor;;0;-12108;-272|1417;41.2;35.3;34;33;34;11.2;Highland Thrasher;;0;-981;-2350|1434;23.2;51.5;41;40;41;10.3;Jungle Stalker;;0;-13360;744
12204	1443;50.5;56.6;35;34;35;29.7;Aged Kodo;;1;-1246;1962|1443;49.4;41.2;35;34;35;9.6;Aged Kodo;;1;-784;2014|1443;58.6;34.4;35;34;35;9.6;Aged Kodo;;1;-580;1598
12207	1452;65.7;22.3;59;58;59;33.0;Berserk Owlbeast;;1;7478;-4979|1458;92.2;88.7;36;34;36;32.0;Marsh Owl;;0;1310;-12|1452;65.3;60.2;58;57;58;28.6;Moontouched Owlbeast;;1;5683;-4956|1419;53.6;39.1;48;46;48;21.3;Black Slayer;;0;-11439;-3036|1416;26.2;48.0;36;34;36;16.0;Marsh Owl;;0;604;50|1452;58.9;34.2;56;54;56;14.8;Raging Owlbeast;;1;6915;-4502|1452;58.7;60.3;59;57;59;14.6;Winterspring Screecher;;1;5678;-4481|1446;41.0;64.6;49;47;49;13.1;Searing Roc;;1;-8848;-3051|1419;46.4;20.0;48;46;48;12.6;Black Slayer;;0;-11014;-2796|1425;58.8;51.0;47;46;47;12.6;Savage Owlbeast;;0;156;-3838|1425;36.6;47.8;43;42;43;10.8;Vicious Owlbeast;;0;239;-2984|1446;49.2;37.1;43;41;43;10.3;Roc;;1;-7584;-3615|1431;99.6;46.5;56;55;56;9.3;Sky Shadow;;0;-10554;-1856|1425;27.9;65.9;43;42;43;8.5;Vicious Owlbeast;;0;-226;-2650|1452;60.1;15.9;59;57;59;8.4;Winterspring Screecher;;1;7781;-4583
12208	1448;55.1;89.2;48;46;48;16.5;Felpaw Wolf;;1;3713;-1526|1423;13.2;67.1;54;53;54;15.7;Plaguehound Runt;;0;1767;-2826|1425;50.5;58.9;46;45;46;12.6;Silvermane Howler;;0;-44;-3518|1419;47.8;23.5;46;45;46;11.5;Starving Snickerfang;;0;-11092;-2842|1423;5.8;45.5;54;53;54;11.2;Plaguehound Runt;;0;2386;-2508|1448;49.0;81.5;48;46;48;9.9;Felpaw Wolf;;1;4010;-1178|1448;53.8;27.7;52;51;52;9.0;Felpaw Ravager;;1;6070;-1452|1425;72.4;56.4;48;47;48;8.0;Silvermane Stalker;;0;20;-4362|1448;38.3;39.7;50;49;50;8.0;Felpaw Scavenger;;1;5610;-560
14047	1422;62.2;59.6;57;56;57;40.0;Wailing Death;;0;1658;-2260|1423;51.6;57.6;57;56;57;40.0;Vile Tutor;;0;2040;-4477|1422;38.2;54.6;52;51;52;40.0;Skeletal Sorcerer;;0;1802;-1224|1423;33.7;44.9;59;58;59;40.0;Dark Adept;;0;2406;-3704|1423;73.6;34.1;59;58;59;40.0;Dark Adept;;0;2714;-5422|1428;81.6;41.3;53;52;53;40.0;Firegut Brute;;0;-7836;-2656|1451;62.7;52.9;57;56;57;40.0;Tortured Sentinel;;1;-7186;355|1444;31.0;44.0;55;55;55;40.0;Feathermoon Sentinel;;1;-4406;3290|1419;66.0;34.5;52;51;52;40.0;Shadowsworn Cultist;;0;-11338;-3454|1422;42.5;70.6;55;53;55;40.0;Skeletal Executioner;;0;1344;-1412|1423;62.0;11.1;59;58;59;40.0;Mossflayer Shadowhunter;;0;3373;-4922|1448;36.7;53.2;55;55;55;40.0;Bloodvenom Post Brave;;1;5092;-468|1451;68.6;17.1;61;59;61;40.0;Twilight Overlord;;1;-6356;147|1452;61.4;39.0;57;57;57;38.4;Everlook Bruiser;;1;6687;-4678|1423;12.2;22.6;60;59;60;36.1;Terrordale Spirit;;0;3044;-2780|1447;58.0;28.2;53;52;53;36.1;Blood Elf Reclaimer;;1;4389;-6219|1444;76.0;42.9;55;55;55;35.6;Camp Mojache Brave;;1;-4353;161|1446;50.9;28.7;57;57;57;35.2;Gadgetzan Bruiser;;1;-7195;-3731|1448;61.1;9.0;55;54;55;34.6;Deadwood Avenger;;1;6787;-1872|1423;46.1;13.7;60;59;60;33.7;Ranger;;0;3298;-4240|1423;57.6;30.3;58;57;58;32.7;Scourge Guard;;0;2823;-4736|1451;20.7;84.3;60;58;60;32.3;Twilight Geolord;;1;-7916;1818|1453;68.9;83.7;55;55;55;31.9;Stormwind City Guard;;0;-8965;526|1451;39.9;44.9;60;58;60;29.5;Twilight Geolord;;1;-7002;1146|1451;27.5;35.6;60;58;60;29.5;Twilight Geolord;;1;-6786;1580|1422;47.1;34.4;56;54;56;28.0;Scarlet Lumberjack;;0;2380;-1606|1422;50.8;80.6;52;50;52;21.8;Slavering Ghoul;;0;1058;-1766
]==]
-- Auction Houses: continent, north, west, map, x, y.
ns.AuctionText = "1;-7239;-3804;1446;52.0;29.7|0;1542;225;1458;67.6;52.4|1;1688;-4464;1454;55.9;62.7|1;-1210;95;1456;40.4;51.7|1;6772;-4680;1452;61.4;37.2|0;-14446;448;1434;27.8;77.0"
-- Ore, herbs and pools: name, profession, skill, what they give, what was found beside it.
ns.NodeText = [==[
Chunk of Amber	186	1	2835:Rough Stone,2770:Copper Ore	275843:Tuft of Hair
Copper Vein	186	1	2770:Copper Ore,2835:Rough Stone	249391:Pyrite,1210:Shadowgem,818:Tigerseye,774:Malachite
Large Chunk of Amber	186	1	2770:Copper Ore,2835:Rough Stone	7096:Plucked Feather,249391:Pyrite
Poor Copper Vein	186	1	2770:Copper Ore,2835:Rough Stone	
Incendicite Mineral Vein	186	65	3340:Incendicite Ore	
Tin Vein	186	65	2771:Tin Ore,2836:Coarse Stone	249391:Pyrite,1206:Moss Agate,1705:Lesser Moonstone,1210:Shadowgem
Lesser Bloodstone Deposit	186	75	4278:Lesser Bloodstone Ore	
Ooze Covered Silver Vein	186	75	2775:Silver Ore	
Silver Vein	186	75	2775:Silver Ore	1206:Moss Agate,249391:Pyrite,1210:Shadowgem
Cold Iron Deposit	186	125	219401:Cold Iron Ore	
Iron Deposit	186	125	2772:Iron Ore,2838:Heavy Stone	1529:Jade,249391:Pyrite,1705:Lesser Moonstone,3864:Citrine
Gold Vein	186	155	2776:Gold Ore	249425:Bauxite,1705:Lesser Moonstone
Ooze Covered Gold Vein	186	155	2776:Gold Ore	
Mithril Deposit	186	175	7912:Solid Stone,3858:Mithril Ore	249425:Bauxite,7909:Aquamarine,3864:Citrine,7910:Star Ruby
Ooze Covered Mithril Deposit	186	175	7912:Solid Stone,3858:Mithril Ore	
Dark Iron Deposit	186	230	11370:Dark Iron Ore	
Ooze Covered Truesilver Deposit	186	230	7911:Truesilver Ore	
Truesilver Deposit	186	230	7911:Truesilver Ore	249426:Pitchblende
Greater Moonstone Formation	186	245	219515:Greater Moonstone	
Small Thorium Vein	186	245	10620:Thorium Ore,12365:Dense Stone	249426:Pitchblende
Starsilver Vein	186	245	219486:Starsilver Ore	
Ooze Covered Rich Thorium Vein	186	275	10620:Thorium Ore,12365:Dense Stone	
Rich Thorium Vein	186	275	10620:Thorium Ore,12365:Dense Stone	249426:Pitchblende
Heavy Thorium Vein	186	300	10620:Thorium Ore,248815:Heavy Thorium Ore,12365:Dense Stone	
Peacebloom	182	1	2447:Peacebloom	268415:Commonplace Herb Seeds,5056:Root Sample
Silverleaf	182	1	765:Silverleaf	268415:Commonplace Herb Seeds,5056:Root Sample
Stunted Silverleaf	182	1	765:Silverleaf	
Tomb Weed	182	1	286204:Tomb Weed	
Wilted Peacebloom	182	1	2447:Peacebloom	
Earthroot	182	15	2449:Earthroot	249399:Frilled Lichen,5056:Root Sample,268415:Commonplace Herb Seeds
Mageroyal	182	50	785:Mageroyal,2452:Swiftthistle	249399:Frilled Lichen,5056:Root Sample,268416:Uncommon Herb Seeds
Briarthorn	182	70	2450:Briarthorn,2452:Swiftthistle	249399:Frilled Lichen,268416:Uncommon Herb Seeds,5056:Root Sample
Stranglekelp	182	85	3820:Stranglekelp	249399:Frilled Lichen,268416:Uncommon Herb Seeds
Bruiseweed	182	100	2453:Bruiseweed	249399:Frilled Lichen,268416:Uncommon Herb Seeds
Wild Steelbloom	182	115	3355:Wild Steelbloom	249399:Frilled Lichen
Grave Moss	182	120	3369:Grave Moss	249399:Frilled Lichen
Kingsblood	182	125	3356:Kingsblood	249399:Frilled Lichen,268416:Uncommon Herb Seeds
Nightmare Moss	182	125	219399:Nightmare Moss	
Liferoot	182	150	3357:Liferoot	249424:Rosecap,268417:Unusual Herb Seeds
Fadeleaf	182	160	3818:Fadeleaf	249424:Rosecap
Goldthorn	182	170	3821:Goldthorn	249424:Rosecap,268418:Scarce Herb Seeds
Khadgar's Whisker	182	185	3358:Khadgar's Whisker	249424:Rosecap,268417:Unusual Herb Seeds
Wintersbite	182	195	3819:Wintersbite	
Dreamroot	182	205	219444:Dreamroot	
Firebloom	182	205	4625:Firebloom	249424:Rosecap
Purple Lotus	182	210	8831:Purple Lotus	249424:Rosecap,8153:Wildvine
Arthas' Tears	182	220	8836:Arthas' Tears	
Sungrass	182	230	8838:Sungrass	249274:Stranglevine
Blindweed	182	235	8839:Blindweed	249274:Stranglevine
Ghost Mushroom	182	245	8845:Ghost Mushroom	
Gromsblood	182	250	8846:Gromsblood	
Moonroot	182	250	219514:Moonroot	
Star Lotus	182	250	219454:Star Lotus	
Golden Sansam	182	260	13464:Golden Sansam	249274:Stranglevine
Dreamfoil	182	270	13463:Dreamfoil	
Mountain Silversage	182	280	13465:Mountain Silversage	249274:Stranglevine
Plaguebloom	182	285	13466:Plaguebloom	
Icecap	182	290	13467:Icecap	
Black Lotus	182	300	13468:Black Lotus	
Demonsage	182	300	248821:Demonsage	
Marefoil	182	300	248823:Marefoil	
Firefin Snapper School	356	1	6359:Firefin Snapper	
Greater Sagefish School	356	1	21153:Raw Greater Sagefish	
Oily Blackmouth School	356	1	6358:Oily Blackmouth	
Patch of Elemental Water	356	1	7070:Elemental Water	
Sagefish School	356	1	21071:Raw Sagefish	
School of Deviate Fish	356	1	6522:Deviate Fish	
Stonescale Eel Swarm	356	1	13422:Stonescale Eel	
]==]
-- Disenchanting: weapon 2 or armor 4, quality, item level from, to, item*chance*from*to; the names.
ns.DustText = "2:2:5:15:10938*80*1*2,10940*20*1*2;2:2:16:20:10939*75*1*2,10940*20*2*3,10978*5*1*1;2:2:21:25:10998*75*1*2,10940*15*4*6,10978*10*1*1;2:2:26:30:11082*75*1*2,11083*20*1*2,11084*5*1*1;2:2:31:35:11134*75*1*2,11083*20*2*5,11138*5*1*1;2:2:36:40:11135*75*1*2,11137*20*1*2,11139*5*1*1;2:2:41:45:11174*75*1*2,11137*20*2*5,11177*5*1*1;2:2:46:50:11175*75*1*2,11176*20*1*2,11178*5*1*1;2:2:51:55:16202*75*1*2,11176*22*2*5,14343*3*1*1;2:2:56:60:16203*75*1*2,16204*22*1*2,14344*3*1*1;2:2:61:99:16203*75*2*3,16204*22*2*5,14344*3*1*1;2:3:5:15:10978*100*1*1;2:3:16:20:10978*100*1*1;2:3:21:25:10978*100*1*1;2:3:26:30:11084*100*1*1;2:3:31:35:11138*100*1*1;2:3:36:40:11139*100*1*1;2:3:41:45:11177*100*1*1;2:3:46:50:11178*100*1*1;2:3:51:55:14343*100*1*1;2:3:56:60:14344*99.5*1*1,20725*0.5*1*1;2:3:61:99:22448*99.5*1*1,20725*0.5*1*1;4:2:5:15:10940*80*1*2,10938*20*1*2;4:2:16:20:10940*75*2*3,10939*20*1*2,10978*5*1*1;4:2:21:25:10940*75*4*6,10998*15*1*2,10978*10*1*1;4:2:26:30:11083*75*1*2,11082*20*1*2,11084*5*1*1;4:2:31:35:11083*75*2*5,11134*20*1*2,11138*5*1*1;4:2:36:40:11137*75*1*2,11135*20*1*2,11139*5*1*1;4:2:41:45:11137*75*2*5,11174*20*1*2,11177*5*1*1;4:2:46:50:11176*75*1*2,11175*20*1*2,11178*5*1*1;4:2:51:55:11176*75*2*5,16202*20*1*2,14343*5*1*1;4:2:56:60:16204*75*1*2,16203*20*1*2,14344*5*1*1;4:2:61:99:16204*75*2*5,16203*20*2*3,14344*5*1*1;4:3:5:15:10978*100*1*1;4:3:16:20:10978*100*1*1;4:3:21:25:10978*100*1*1;4:3:26:30:11084*100*1*1;4:3:31:35:11138*100*1*1;4:3:36:40:11139*100*1*1;4:3:41:45:11177*100*1*1;4:3:46:50:11178*100*1*1;4:3:51:55:14343*100*1*1;4:3:56:60:14344*99.5*1*1,20725*0.5*1*1;4:3:61:99:22448*99.5*1*1,20725*0.5*1*1"
ns.DustNames = "10938=Lesser Magic Essence;10939=Greater Magic Essence;10940=Strange Dust;10978=Small Glimmering Shard;10998=Lesser Astral Essence;11082=Greater Astral Essence;11083=Soul Dust;11084=Large Glimmering Shard;11134=Lesser Mystic Essence;11135=Greater Mystic Essence;11137=Vision Dust;11138=Small Glowing Shard;11139=Large Glowing Shard;11174=Lesser Nether Essence;11175=Greater Nether Essence;11176=Dream Dust;11177=Small Radiant Shard;11178=Large Radiant Shard;14343=Small Brilliant Shard;14344=Large Brilliant Shard;16202=Lesser Eternal Essence;16203=Greater Eternal Essence;16204=Illusion Dust;20725=Nexus Crystal;22448=Small Prismatic Shard"
-- What a material is made from: item:profession:skill:recipe:material*how many of each.
ns.MadeText = "1251:129:1:3275:2589*1;2996:197:1:2963:2589*2;2997:197:55:2964:2592*3;3478:164:75:3326:2836*2;3486:164:100:3337:2838*3;4231:165:30:3816:783*1,4289*1;4233:165:80:3817:4232*1,4289*1;4236:165:130:3818:4235*1,4289*3;4246:165:95:3763:2318*6,2320*2;4305:197:125:3839:4306*4;4339:197:175:3865:4338*5;4357:202:1:3918:2835*1;4359:202:35:3922:2840*1;4364:202:75:3929:2836*1;4371:202:105:3938:2841*2,2880*1;4375:202:135:3942:2841*2,2592*1;4377:202:125:3945:2838*1;4382:202:150:3953:2841*2,2319*1,2592*1;6371:171:130:7837:6359*2,3371*1;7966:164:175:9920:7912*4;8544:129:210:10840:4338*1;10505:202:175:12585:7912*2;10560:202:200:12591:3860*1,4338*1,10505*1;10561:202:215:12599:3860*3;13423:171:250:17551:13422*1,3372*1;14048:197:250:18401:14047*5;14530:129:290:18630:14047*2;15994:202:260:19791:12359*3,14047*1"
-- DISHES (made by source/food.py): spell, dish, skill to learn it, from here a point is not certain, no more points, materials (v: from a shop).
ns.DishText = [==[
7751	Brilliant Smallfish	1	45	85	6291:1:b:Raw Brilliant Smallfish
2538	Charred Wolf Meat	1	45	85	2672:1:b:Stringy Wolf Meat
15935	Crispy Bat Wing	1	45	85	12223:1:b:Meaty Bat Wing,2678:1:v:Mild Spices
8604	Herb Baked Egg	1	45	85	6889:1:b:Small Egg,2678:1:v:Mild Spices
2540	Roasted Boar Meat	1	45	85	769:1:b:Chunk of Boar Meat
7752	Slitherskin Mackerel	1	45	85	6303:1:b:Raw Slitherskin Mackerel
2539	Spiced Wolf Meat	10	50	90	2672:1:b:Stringy Wolf Meat,2678:1:v:Mild Spices
6413	Scorpid Surprise	20	60	100	5466:1:b:Scorpid Stinger
1250156	Tasty Raptor Bites	25	35	75	3685:1:b:Raptor Egg,2678:4:v:Mild Spices
6414	Roasted Kodo Meat	35	75	115	5467:1:b:Kodo Meat,2678:1:v:Mild Spices
8607	Smoked Bear Meat	40	80	120	3173:1:b:Bear Meat
6499	Boiled Clams	50	90	130	5503:1:b:Clam Meat,159:1:v:Refreshing Spring Water
2541	Coyote Steak	50	90	130	2673:1:b:Coyote Meat
7753	Longjaw Mud Snapper	50	90	130	6289:1:b:Raw Longjaw Mud Snapper
7827	Rainbow Fin Albacore	50	90	130	6361:1:b:Raw Rainbow Fin Albacore
6416	Strider Stew	50	90	130	5469:1:b:Strider Meat,4536:1:v:Shiny Red Apple
2544	Crab Cake	75	115	155	2674:1:b:Crawler Meat,2678:1:v:Mild Spices
1250154	Twice-Spiced Raptor Slice	75	115	150	12184:1:b:Raptor Flesh,2678:2:v:Mild Spices
2546	Dry Pork Ribs	80	120	160	2677:1:b:Boar Ribs,2678:1:v:Mild Spices
8238	Savory Deviate Delight	85	125	165	6522:1:b:Deviate Fish,2678:1:v:Mild Spices
6417	Dig Rat Stew	90	130	170	5051:1:b:Dig Rat
7755	Bristle Whisker Catfish	100	140	180	6308:1:b:Raw Bristle Whisker Catfish
6418	Crispy Lizard Tail	100	140	180	5470:1:b:Thunder Lizard Tail,2692:1:v:Hot Spices
3397	Big Bear Steak	110	150	190	3730:1:b:Big Bear Meat,2692:1:v:Hot Spices
6419	Lean Venison	110	150	190	5471:1:b:Stag Meat,2678:4:v:Mild Spices
6500	Goblin Deviled Clams	125	165	205	5504:1:b:Tangy Clam Meat,2692:1:v:Hot Spices
3398	Hot Lion Chops	125	175	215	3731:1:b:Lion Meat,2692:1:v:Hot Spices
15853	Lean Wolf Steak	125	165	205	1015:1:b:Lean Wolf Flank,2678:1:v:Mild Spices
3376	Curiously Tasty Omelet	130	170	210	3685:1:b:Raptor Egg,2692:1:v:Hot Spices
1262978	Cookie's Feast	140	145	150	12037:2:b:Mystery Meat,12204:1:b:Heavy Kodo Meat,3713:1:v:Soothing Spices
3399	Tasty Lion Steak	150	190	230	3731:2:b:Lion Meat,3713:1:v:Soothing Spices
24418	Heavy Crocolisk Stew	150	160	200	3667:2:b:Tender Crocolisk Meat,3713:1:v:Soothing Spices
7828	Rockscale Cod	175	190	230	6362:1:b:Raw Rockscale Cod
1250155	Giant Scrambled Eggs	175	195	220	12207:2:b:Giant Egg,2692:4:v:Hot Spices
1250151	Bear Brisket	175	200	220	3730:2:b:Big Bear Meat,2692:3:v:Hot Spices
4094	Barbecued Buzzard Wing	175	215	255	3404:1:b:Buzzard Wing,2692:1:v:Hot Spices
15863	Carrion Surprise	175	215	255	12037:1:b:Mystery Meat,2692:1:v:Hot Spices
7213	Giant Clam Scorcho	175	215	255	4655:1:b:Giant Clam Meat,2692:1:v:Hot Spices
15856	Hot Wolf Ribs	175	215	255	12203:1:b:Red Wolf Meat,2692:1:v:Hot Spices
15861	Jungle Stew	175	215	255	12202:1:b:Tiger Meat,159:1:v:Refreshing Spring Water,4536:2:v:Shiny Red Apple
20916	Mithril Headed Trout	175	215	255	8365:1:b:Raw Mithril Head Trout
15865	Mystery Stew	175	215	255	12037:1:b:Mystery Meat,2596:1:b:Skin of Dwarven Stout
15855	Roast Raptor	175	215	255	12184:1:b:Raptor Flesh,2692:1:v:Hot Spices
3400	Soothing Turtle Bisque	175	215	255	3712:1:b:Turtle Meat,3713:1:v:Soothing Spices
15906	Dragonbreath Chili	200	240	280	12037:1:b:Mystery Meat,4402:1:b:Small Flame Sac,2692:1:v:Hot Spices
15910	Heavy Kodo Stew	200	240	280	12204:2:b:Heavy Kodo Meat,3713:1:v:Soothing Spices,159:1:v:Refreshing Spring Water
21175	Spider Sausage	200	240	280	12205:2:b:White Spider Meat
1250153	Raptor Rouladen	225	230	245	12184:2:b:Raptor Flesh,2692:4:v:Hot Spices
1250142	Savory Stag Sliders	225	230	245	5471:2:b:Stag Meat,2692:3:v:Hot Spices
18239	Cooked Glossy Mightfish	225	265	305	13754:1:b:Raw Glossy Mightfish,3713:1:v:Soothing Spices
18241	Filet of Redgill	225	265	305	13758:1:b:Raw Redgill
15933	Monster Omelet	225	265	305	12207:1:b:Giant Egg,3713:2:v:Soothing Spices
18238	Spotted Yellowtail	225	265	305	4603:1:b:Raw Spotted Yellowtail
22480	Tender Wolf Steak	225	265	305	12208:1:b:Tender Wolf Meat,3713:1:v:Soothing Spices
20626	Undermine Clam Chowder	225	265	305	7974:2:b:Zesty Clam Meat,2692:1:v:Hot Spices,1179:1:v:Ice Cold Milk
18240	Grilled Squid	240	280	320	13755:1:b:Winter Squid,3713:1:v:Soothing Spices
18242	Hot Smoked Bass	240	280	320	13756:1:b:Raw Summer Bass,2692:2:v:Hot Spices
18243	Nightfin Soup	250	290	330	13759:1:b:Raw Nightfin Snapper,159:1:v:Refreshing Spring Water
18244	Poached Sunscale Salmon	250	290	330	13760:1:b:Raw Sunscale Salmon
]==]

-- Made by recipes.py from the data of Polestar (GPL-3.0) and CMaNGOS classic-db (GPL): material, then for each profession how many recipes and the first three.
local _, ns = ...
ns.RecipeText = [==[
159	129:1:First Aid Kit;185:10:Peace Tea|Venomous Smoothie|Boiled Clams;202:3:Small Seaforium Charge|Large Seaforium Charge|Powerful Seaforium Charge
723	185:1:Goretusk Liver Pie
729	185:1:Westfall Stew
730	171:6:Minor Discolored Healing Potion|Lesser Discolored Healing Potion|Discolored Healing Potion;185:2:Westfall Stew|Briny Seafood Stew
731	185:1:Westfall Stew
765	171:7:Elixir of Minor Force|Minor Spellblasting Potion|Minor Frenzy Potion;333:1:Imbue Chest - Minor Spirit
769	185:2:Roasted Boar Meat|Plain Ol' Paletusk
774	164:4:Copper Battle Axe|Copper Chain Vest|Gemmed Copper Gauntlets;202:4:Crude Scope|Mechanical Squirrel|Gnomish Universal Remote
783	165:1:Cured Light Hide
785	171:11:Minor Mageblood Elixir|Minor Mender's Potion|Minor Cleric's Elixir;185:1:Royal Tea
814	197:1:Phoenix Bindings;202:2:Gnomish Universal Remote|Goblin Jumper Cables
818	164:5:Gemmed Copper Gauntlets|Heavy Copper Broadsword|Big Bronze Knife;202:3:Flying Tiger Goggles|Gnomish Universal Remote|Deepdive Helmet
929	197:1:Truefaith Gloves
1015	185:2:Seasoned Wolf Kabob|Lean Wolf Steak
1080	185:1:Redridge Goulash
1081	185:1:Redridge Goulash
1179	185:5:Egg Nog|Royal Tea|Slimy Smoothie
1205	185:2:Mrrggl Smrrthle|Root Tea
1206	164:5:Heavy Bronze Mace|Shining Silver Breastplate|Glinting Steel Dagger;165:1:Barbaric Leggings;202:5:Standard Scope|Lovingly Crafted Boomstick|Ornate Spyglass
1210	164:7:Runed Copper Breastplate|Rough Bronze Shoulders|Deadly Bronze Poniard;165:1:Shadowskin Gloves;202:2:Shadow Goggles|Goblin Jumper Cables;333:1:Runed Silver Rod
1251	129:1:First Aid Kit
1288	129:1:Strong Anti-Venom;171:1:Potion of Poison Cleansing
1468	129:1:Clever Poultice;185:2:Murloc Fin Soup|Mrrggl Smrrthle
1475	129:1:Anti-Venom;185:1:Venomous Smoothie
1529	164:5:Jade Serpentblade|Green Iron Hauberk|Golden Scale Cuirass;165:3:Gem-studded Leather Belt|Ironfeather Shoulders|Ironfeather Breastplate;197:1:Dreamweave Circlet;202:6:Discombobulator Ray|Accurate Scope|Gnomish Cloaking Device
1645	185:2:Spicy Smoothie|Sunny Tea
1705	164:11:Silvered Bronze Breastplate|Green Iron Boots|Mighty Iron Hammer;202:2:Moonsight Rifle|Gnomish Cloaking Device
1708	185:2:Calcified Smoothie|Triage Tea
2251	185:1:Gooey Spider Cake
2312	165:1:Dark Leather Gloves
2318	164:5:Copper Claymore|Copper Dagger|Copper Battle Axe;165:25:Handstitched Leather Pants|Handstitched Leather Belt|Light Leather Quiver;197:6:Simple Linen Boots|Linen Boots|Barbaric Linen Vest;202:2:Flying Tiger Goggles|Small Seaforium Charge
2319	164:12:Heavy Copper Broadsword|Big Bronze Knife|Bronze Mace;165:22:Black Whelp Cloak|Black Whelp Tunic|Dark Leather Boots;197:3:Reinforced Woolen Shoulders|Spidersilk Boots|Boots of Darkness;202:9:Deadly Blunderbuss|Shadow Goggles|Small Blue Rocket
2320	165:22:Handstitched Leather Pants|Handstitched Leather Belt|Light Leather Quiver;197:21:Brown Linen Shirt|Simple Linen Pants|White Linen Shirt
2321	129:1:Woolen Tourniquet;164:1:Runed Copper Pants
2324	165:1:White Leather Jerkin;197:10:White Linen Shirt|White Linen Robe|Simple Dress
2325	165:9:Dusky Leather Leggings|Dusky Bracers|Dusky Belt;197:3:Black Silk Pack|Black Swashbuckler's Shirt|Simple Black Dress
2447	129:1:Minor Healing Potion;171:10:Minor Arcane Elixir|Elixir of Minor Spirit|Mana Well;185:1:Peace Tea
2449	171:9:Elixir of Minor Spirit|Minor Frenzy Potion|Elixir of Minor Strength
2450	129:1:Lesser Healing Potion;171:7:Lesser Discolored Healing Potion|Rage Potion|Swiftness Potion
2452	171:6:Elixir of Minor Agility|Swiftness Potion|Holy Protection Potion;185:1:Thistle Tea
2453	129:1:Healing Potion;171:7:Minor Mender's Potion|Minor Cleric's Elixir|Holy Protection Potion
2456	171:1:Mildly Irradiated Rejuvenation Potion
2457	165:1:Nimble Leather Gloves
2459	164:1:Deadly Bronze Poniard;165:1:Swift Boots
2589	129:2:Linen Bandage|Heavy Linen Bandage;164:3:Copper Mace|Copper Axe|Copper Shortsword;202:3:Rough Copper Bomb|Copper Modulator|Coarse Dynamite
2592	129:3:Wool Bandage|Heavy Wool Bandage|Woolen Tourniquet;164:2:Coarse Weightstone|Heavy Weightstone;197:1:Bolt of Woolen Cloth;202:7:Target Dummy|EZ-Thro Dynamite|Small Bronze Bomb
2594	129:1:Powerful Poultice
2596	129:1:Superior Poultice;185:1:Mystery Stew
2604	197:25:Red Linen Robe|Red Linen Shirt|Red Linen Vest
2605	164:6:Green Iron Boots|Green Iron Gauntlets|Green Iron Leggings;165:3:Green Leather Armor|Green Leather Belt|Green Leather Bracers;197:9:Green Linen Bracers|Green Linen Shirt|Green Woolen Vest
2672	185:2:Charred Wolf Meat|Spiced Wolf Meat
2673	185:1:Coyote Steak
2674	185:1:Crab Cake
2675	185:2:Pincer Bites|Cooked Crab Claw
2677	185:2:Dry Pork Ribs|Succulent Pork Ribs
2678	129:3:Minor Healing Potion|Lesser Healing Potion|Simple Poultice;185:24:Venomous Smoothie|Tasty Raptor Bites|Crispy Bat Wing
2686	129:1:Clever Poultice
2692	129:4:Healing Potion|Greater Healing Potion|Superior Poultice;185:29:Murloc Fin Soup|Succulent Pork Ribs|Mrrggl Smrrthle
2723	129:1:Simple Poultice
2770	186:1:Smelt Copper
2771	186:1:Smelt Tin
2772	186:2:Smelt Iron|Rock Garden;333:1:Enchant Gloves - Mining
2775	186:1:Smelt Silver
2776	186:1:Smelt Gold
2835	164:1:Rough Grinding Stone;186:1:Lodestone
2836	164:3:Coarse Sharpening Stone|Coarse Weightstone|Coarse Grinding Stone;202:1:Coarse Blasting Powder
2838	164:3:Heavy Grinding Stone|Heavy Sharpening Stone|Heavy Weightstone;186:1:Rock Garden;202:1:Heavy Blasting Powder
2840	164:21:Copper Chain Pants|Copper Mace|Copper Axe;186:2:Lodestone|Smelt Bronze;202:8:Handful of Copper Bolts|Rough Copper Bomb|Arclight Spanner
2841	164:24:Rough Bronze Boots|Big Bronze Knife|Rough Bronze Bracers;202:10:Target Dummy|Practice Lock|Bronze Tube
2842	164:11:Thick War Axe|Silver Rod|Silver Skeleton Key;186:1:Rock Garden;202:2:Silver Contact|Silver-plated Shotgun
2880	164:13:Copper Mace|Copper Axe|Copper Shortsword;202:3:Copper Tube|Practice Lock|Bronze Tube
2886	185:1:Beer Basted Boar Ribs
2894	185:1:Beer Basted Boar Ribs
2924	185:1:Crocolisk Steak
2996	197:27:Brown Linen Shirt|Simple Linen Pants|White Linen Shirt
2997	165:2:Fine Leather Pants|Heavy Earthen Gloves;197:26:Woolen Cape|Woolen Bag|Green Woolen Vest
3172	185:1:Blood Sausage
3173	185:2:Smoked Bear Meat|Blood Sausage
3174	129:1:Simple Poultice;185:2:Blood Sausage|Slimy Smoothie
3182	165:1:Toughened Leather Gloves;197:4:Spidersilk Boots|Lesser Wizard's Robe|Spider Silk Slippers
3355	171:9:Elixir of Lesser Spirit|Minor Magic Resistance Potion|Spellblasting Potion
3356	165:1:Herbalist's Gloves;171:14:Lesser Mageblood Elixir|Lesser Mender's Potion|Elixir of Lesser Intellect;333:1:Enchant Gloves - Herbalism
3357	129:1:Greater Healing Potion;171:5:Lesser Mender's Potion|Lesser Cleric's Elixir|Draught of Water Walking;185:1:Root Tea
3358	171:10:Elixir of Spirit|Elixir of Intellect|Revealing Draught
3369	171:5:Elixir of Coalesced Regret|Spellblasting Potion|Shadow Protection Potion
3371	129:2:Minor Healing Potion|Lesser Healing Potion;171:37:Elixir of Minor Force|Minor Arcane Elixir|Elixir of Minor Spirit;333:1:Minor Wizard Oil
3372	129:2:Healing Potion|Greater Healing Potion;333:2:Minor Mana Oil|Lesser Wizard Oil
3383	165:1:Hillman's Belt;197:1:Gloves of Meditation
3389	165:1:Toughened Leather Gloves
3390	165:1:Dark Leather Shoulders
3391	164:1:Mighty Iron Hammer
3404	185:3:Barbecued Buzzard Wing|Soaring Pamplona|Grand Lobster Banquet
3466	164:17:Pearl-handled Dagger|Bronze Warhammer|Deadly Bronze Poniard
3470	164:15:Copper Claymore|Copper Dagger|Copper Battle Axe
3478	164:18:Pearl-handled Dagger|Rough Bronze Shoulders|Patterned Bronze Bracers
3486	164:27:Golden Skeleton Key|Green Iron Leggings|Solid Iron Maul
3575	164:22:Green Iron Boots|Mighty Iron Hammer|Green Iron Gauntlets;171:2:Philosopher's Stone|Transmute: Iron to Gold;186:1:Smelt Steel;202:7:Iron Strut|Goblin Jumper Cables|Gyrochronatom
3576	186:1:Smelt Bronze
3577	164:15:Golden Rod|Golden Skeleton Key|Golden Iron Destroyer;197:4:Brightcloth Gloves|Brightcloth Robe|Brightcloth Cloak;202:1:Gold Power Core
3667	185:2:Crocolisk Gumbo|Heavy Crocolisk Stew
3685	185:2:Tasty Raptor Bites|Curiously Tasty Omelet
3712	185:3:Soothing Turtle Bisque|Savory Turtle Stew|Grand Lobster Banquet
3713	129:3:Clever Poultice|Superior Healing Potion|Major Healing Potion;185:27:Cookie's Feast|Heavy Crocolisk Stew|Tasty Lion Steak
3730	185:3:Big Bear Steak|Bear Brisket|Bear Bruscitti
3731	185:2:Hot Lion Chops|Tasty Lion Steak
3818	171:9:Frenzy Potion|Lesser Invisibility Potion|Greater Spellblasting Potion;185:1:Triage Tea
3819	171:8:Mender's Potion|Cleric's Elixir|Frost Protection Potion;333:1:Enchant Weapon - Winter's Might
3820	171:8:Elixir of Coalesced Regret|Draught of Water Breathing|Lesser Mana Potion
3821	171:15:Elixir of Fortitude|Elixir of Strength|Elixir of Lesser Fortitude;185:1:Goldthorn Tea
3823	164:1:Phantom Blade
3824	164:1:Shadow Crescent Axe;165:3:Dusky Leather Armor|Guardian Armor|Dusky Boots;171:1:Greater Shadow Protection Potion;197:1:Shadow Hood
3827	197:2:Long Silken Cloak|Crimson Silk Robe
3829	164:2:Edge of Winter|Frost Tiger Blade;197:1:Icy Cloak;202:3:Ice Deflector|SnowMaster 9000|Gyrofreeze Ice Reflector;333:1:Enchant Shield - Frost Resistance
3857	186:2:Smelt Steel|Smelt Azerothium
3858	171:1:Lesser Stoneshield Potion;186:1:Smelt Mithril
3859	164:16:Golden Scale Shoulders|Glinting Steel Dagger|Moonsteel Broadsword;202:1:Gyromatic Micro-Adjustor
3860	164:34:Inlaid Mithril Cylinder|Heavy Mithril Gauntlet|Heavy Mithril Shoulder;171:1:Transmute: Mithril to Truesilver;202:23:SnowMaster 9000|Mithril Tube|Mechanical Repair Kit
3864	164:11:Green Iron Helm|Polished Steel Boots|Golden Scale Boots;165:1:Gem-studded Leather Belt;197:1:Star Belt;202:10:Bright-Eye Goggles|Accurate Scope|Craftsman's Monocle
4096	165:1:Barbaric Belt
4231	165:10:Embossed Leather Pants|Fine Leather Gloves|Fine Leather Tunic
4232	165:1:Cured Medium Hide
4233	165:4:Dark Leather Gloves|Dark Leather Belt|Hillman's Shoulders
4234	164:15:Solid Iron Maul|Hardened Iron Shortsword|Golden Iron Destroyer;165:36:Guardian Cloak|Barbaric Gloves|Heavy Armor Kit;197:7:Azure Silk Gloves|Hands of Darkness|Small Silk Pack;202:15:Blue Firework|Green Firework|Red Firework
4235	165:1:Cured Heavy Hide
4236	165:14:Barbaric Bracers|Green Leather Belt|Guardian Belt
4243	165:1:Hillman's Leather Vest
4246	165:1:Dark Leather Belt
4255	164:1:Green Iron Hauberk
4289	165:3:Cured Light Hide|Cured Medium Hide|Cured Heavy Hide
4291	129:1:Leather Tourniquet;165:23:Guardian Cloak|Dusky Bracers|Gloves of the Greatfather;197:24:White Swashbuckler's Shirt|Green Silk Armor|Shadow Hood
4304	129:1:Leather Tourniquet;164:13:Blue Glittering Axe|Ornate Mithril Shoulders|Wicked Mithril Blade;165:39:Shadowskin Gloves|Thick Armor Kit|Nightscape Headband;197:5:Crimson Silk Gloves|Black Mageweave Boots|Shadoweave Boots;202:8:Deadly Scope|Catseye Ultra Goggles|Blue Rocket Cluster
4305	165:3:Guardian Cloak|Guardian Pants|Dusky Belt;197:42:Spidersilk Boots|Bright Yellow Shirt|Lesser Wizard's Robe
4306	129:2:Silk Bandage|Heavy Silk Bandage;164:1:Solid Weightstone;197:1:Bolt of Silk Cloth;202:5:Discombobulator Ray|Goblin Jumper Cables|Iron Grenade
4337	165:1:Swift Boots;197:4:Enchanter's Cowl|Boots of the Enchanter|Spider Belt;202:1:Gnomish Net-o-Matic Projector
4338	129:2:Mageweave Bandage|Heavy Mageweave Bandage;164:5:Heavy Mithril Gauntlet|Mithril Scale Gloves|Ornate Mithril Gloves;165:1:Nightscape Shoulders;197:1:Bolt of Mageweave;202:5:EZ-Thro Dynamite II|Mechanical Repair Kit|Unstable Trigger
4339	202:1:Parachute Cloak
4340	165:7:Dark Leather Boots|Dark Leather Tunic|Dark Leather Cloak;197:5:Gray Woolen Shirt|Gray Woolen Robe|Stylish Blue Shirt
4341	197:1:Bright Yellow Shirt
4342	171:1:Ghost Dye;197:2:Rich Purple Silk Shirt|Lavender Mageweave Shirt
4357	202:1:Rough Copper Bomb
4359	202:9:Rough Copper Bomb|Rough Boomstick|Crude Scope
4361	202:3:Rough Boomstick|Crude Scope|Deadly Blunderbuss
4363	202:4:Mechanical Squirrel|Target Dummy|Small Seaforium Charge
4364	202:10:Coarse Dynamite|Crafted Heavy Shot|EZ-Thro Dynamite
4368	202:1:Green Tinted Goggles
4371	202:9:Standard Scope|Lovingly Crafted Boomstick|Silver-plated Shotgun
4375	202:10:Flame Deflector|Gnomish Universal Remote|Silver-plated Shotgun
4377	202:16:Crafted Solid Shot|Heavy Dynamite|Big Bronze Bomb
4382	202:4:Explosive Sheep|Compact Harvest Reaper Kit|Advanced Target Dummy
4385	202:1:Fire Goggles
4387	202:4:Portable Bronze Mortar|Compact Harvest Reaper Kit|Advanced Target Dummy
4389	202:8:Compact Harvest Reaper Kit|Advanced Target Dummy|SnowMaster 9000
4394	202:1:Pet Bombling
4399	202:2:Rough Boomstick|Deadly Blunderbuss
4400	202:5:Lovingly Crafted Boomstick|Silver-plated Shotgun|Moonsight Rifle
4402	171:1:Fire Protection Potion;185:2:Spicy Smoothie|Dragonbreath Chili;202:1:Flame Deflector
4404	202:4:Large Copper Bomb|Small Bronze Bomb|Big Bronze Bomb
4407	202:1:Goblin Bomb Dispenser
4461	165:3:Barbaric Bracers|Raptor Hide Belt|Raptor Hide Harness
4470	129:2:Toxin Study|Plague Doctor's Laboratory;185:1:Basic Campfire;333:2:Lesser Magic Wand|Greater Magic Wand
4536	185:2:Strider Stew|Jungle Stew
4589	197:1:Admiral's Hat
4603	185:2:Spotted Yellowtail|Specklefin Feast
4611	202:1:Flash Bomb
4625	171:10:Mender's Potion|Cleric's Elixir|Greater Frenzy Potion;197:2:Festive Red Dress|Festive Red Pant Suit;333:2:Wizard Oil|Brilliant Wizard Oil
4655	185:1:Giant Clam Scorcho
5051	185:1:Dig Rat Stew
5082	165:1:Kodo Hide Bag
5116	165:1:Fletcher's Gloves
5373	165:1:Pilferer's Gloves
5465	185:1:Kaldorei Spider Kabob
5466	185:1:Scorpid Surprise
5467	185:1:Roasted Kodo Meat
5468	185:1:Fillet of Frenzy
5469	185:1:Strider Stew
5470	185:1:Crispy Lizard Tail
5471	185:4:Cleansing Stew|Lean Venison|Savory Stag Sliders
5498	164:2:Pearl-handled Dagger|Green Iron Gauntlets;165:2:Moonglow Vest|Barbaric Bracers;197:2:Pearl-clasped Cloak|Heavy Woolen Cloak
5500	164:2:Iridescent Hammer|Shining Silver Breastplate;165:1:Gem-studded Leather Belt;197:3:Phoenix Gloves|Phoenix Pants|Spidersilk Boots;333:1:Runed Golden Rod
5503	185:2:Boiled Clams|Clam Chowder
5504	185:1:Goblin Deviled Clams
5633	165:1:Barbaric Belt
5635	164:2:Barbaric Iron Shoulders|Barbaric Iron Helm;171:1:Rage Potion
5637	164:3:Barbaric Iron Helm|Barbaric Iron Boots|Barbaric Iron Gloves;165:2:Barbaric Gloves|Barbaric Bracers;171:1:Great Rage Potion;185:1:Calcified Smoothie;333:1:Enchant Weapon - Lesser Beastslayer
5784	165:2:Murloc Scale Belt|Murloc Scale Breastplate
5785	165:2:Thick Murloc Armor|Murloc Scale Bracers
5966	164:1:Truesilver Gauntlets
6037	164:26:Inlaid Mithril Cylinder|Truesilver Rod|Truesilver Skeleton Key;186:1:Molten Foundry;197:1:Dreamweave Circlet;202:11:Lil' Smoky|Gnomish Harm Prevention Belt|Deepdive Helmet;333:1:Enchant Gloves - Advanced Mining
6048	197:2:Boots of Darkness|Hands of Darkness;333:1:Enchant Cloak - Lesser Shadow Resistance
6260	197:13:Blue Linen Shirt|Simple Dress|Blue Linen Vest
6261	197:2:Orange Mageweave Shirt|Orange Martial Shirt
6289	185:1:Longjaw Mud Snapper
6291	185:1:Brilliant Smallfish
6303	185:1:Slitherskin Mackerel
6308	185:1:Bristle Whisker Catfish
6317	185:1:Loch Frenzy Delight
6338	333:1:Runed Silver Rod
6358	171:1:Blackmouth Oil
6359	171:1:Fire Oil
6361	185:1:Rainbow Fin Albacore
6362	185:2:Rockscale Cod|Specklefin Feast
6370	171:4:Draught of Water Breathing|Swim Speed Potion|Free Action Potion;333:1:Enchant Gloves - Fishing
6371	171:3:Elixir of Fire Power|Fire Protection Potion|Elixir of Holy Power;197:3:Crimson Silk Cloak|Crimson Silk Shoulders|Crimson Silk Gloves;333:1:Enchant Cloak - Lesser Fire Resistance
6452	129:1:Toxin Study
6453	129:1:Plague Doctor's Laboratory
6470	165:3:Deviate Scale Cloak|Deviate Scale Gloves|Deviate Scale Belt
6471	165:2:Deviate Scale Gloves|Deviate Scale Belt
6522	171:1:Elixir of Giant Growth;185:1:Savory Deviate Delight
6530	202:1:Aquadynamic Fish Attractor
6889	185:5:Skywall Souffle|Gingerbread Cookie|Herb Baked Egg
7067	164:3:Glinting Steel Dagger|Orcish War Leggings|Elemental Sharpening Stone;165:4:Earthen Leather Shoulders|Heavy Earthen Gloves|Frost Leather Cloak;171:2:Restorative Potion|Greater Nature Protection Potion;197:3:Earthen Vest|Robe of Power|Earthen Silk Belt;202:3:Goblin Mining Helmet|Truesilver Transformer|Field Repair Bot 74A;333:1:Enchant Weapon - Lesser Elemental Slayer
7068	164:1:Searing Golden Blade;171:1:Greater Fire Protection Potion;197:4:Robe of Power|Crimson Silk Robe|Crimson Silk Gloves;202:5:Fire Goggles|Goblin Construction Helmet|Goblin Mortar;333:1:Enchant Cloak - Fire Resistance
7069	164:1:Edge of Winter;171:1:Greater Holy Protection Potion;197:1:Robe of Power;202:1:Truesilver Transformer
7070	129:1:Superior Poultice;164:1:Edge of Winter;165:1:Frost Leather Cloak;171:1:Greater Frost Protection Potion;197:2:Azure Silk Belt|Robe of Power
7071	165:5:Green Leather Belt|Guardian Belt|Barbaric Harness;197:5:Azure Silk Belt|Crimson Silk Belt|Spider Belt
7072	197:1:Azure Shoulders
7075	164:2:The Shatterer|Runed Mithril Hammer;165:3:Gauntlets of the Sea|Helm of Fire|Volcanic Leggings;202:1:Lil' Smoky;333:1:Enchant Cloak - Greater Resistance
7076	164:12:Thorium Shield Spike|Heavy Timbermaw Belt|Enchanted Thorium Breastplate;165:3:Volcanic Breastplate|Molten Belt|Volcanic Shoulders;171:3:Transmute: Earth to Life|Transmute: Earth to Water|Alchemist's Stone;197:3:Wisdom of the Timbermaw|Mantle of the Timbermaw|Robe of the Archmage;202:3:Biznicks 247x128 Accurascope|Flawless Arcanite Rifle|Force Reactive Disk;333:1:Enchant Weapon - Strength
7077	164:14:Ornate Mithril Breastplate|Radiant Belt|Dark Iron Pulverizer;165:1:Helm of Fire;171:1:Transmute: Elemental Fire;197:5:Cindercloth Robe|Cindercloth Boots|Cindercloth Vest;202:2:Pet Bombling|Mithril Mechanical Dragonling;333:1:Enchant Cloak - Greater Resistance
7078	164:3:Blazing Rapier|Fiery Plate Gauntlets|Sulfuron Hammer;165:6:Volcanic Leggings|Volcanic Breastplate|Spitfire Bracers;171:2:Transmute: Fire to Earth|Alchemist's Stone;197:12:Cindercloth Cloak|Cloak of Fire|Cindercloth Pants;202:2:Gyrofreeze Ice Reflector|Flawless Arcanite Rifle;333:5:Enchant Weapon - Fiery Weapon|Smoking Heart of the Mountain|Enchant  Weapon - Spell Power
7079	165:1:Gauntlets of the Sea;197:8:Stormcloth Gloves|Stormcloth Pants|Stormcloth Vest;333:1:Enchant Cloak - Greater Resistance
7080	129:1:Powerful Poultice;164:8:Dawnbringer Shoulders|Storm Gauntlets|Enchanted Thorium Breastplate;165:12:Stormshroud Pants|Stormshroud Armor|Dawn Treaders;171:3:Transmute: Water to Air|Transmute: Water to Undeath|Alchemist's Stone;197:9:Frostweave Gloves|Frostweave Pants|Robe of Winter Night;202:1:Hyper-Radiant Flame Reflector;333:5:Enchant Weapon - Icy Chill|Enchant Bracer - Mana Regeneration|Enchant  Weapon - Healing Power
7081	164:2:Phantom Blade|Truesilver Champion;333:1:Enchant Cloak - Greater Resistance
7082	165:6:Stormshroud Pants|Stormshroud Armor|Stormshroud Shoulders;171:2:Transmute: Air to Fire|Alchemist's Stone;197:1:Robe of the Archmage;202:1:Force Reactive Disk;333:5:Enchant Weapon - Icy Chill|Enchant 2H Weapon - Agility|Enchant Weapon - Agility
7191	202:8:Goblin Jumper Cables|Gnomish Cloaking Device|Mechanical Dragonling
7286	165:2:Black Whelp Cloak|Black Whelp Tunic
7287	165:1:Red Whelp Gloves
7387	202:1:Gnomish Harm Prevention Belt
7392	165:2:Green Whelp Armor|Green Whelp Bracers;333:1:Enchant Gloves - Skinning
7428	165:2:Dusky Boots|Shadowskin Gloves
7909	164:9:Blue Glittering Axe|Ornate Mithril Pants|Truesilver Gauntlets;202:4:Deadly Scope|Gnomish Harm Prevention Belt|Catseye Ultra Goggles;333:1:Enchant Boots - Minor Speed
7910	164:20:Truesilver Breastplate|Ebon Shiv|Truesilver Champion;197:2:Inferno Gloves|Wizardweave Turban;202:9:Spellpower Goggles Xtreme|Rose Colored Goggles|Gnomish Mind Control Cap
7911	186:1:Smelt Truesilver
7912	164:3:Solid Grinding Stone|Solid Sharpening Stone|Solid Weightstone;202:1:Solid Blasting Powder
7966	164:22:Truesilver Skeleton Key|Heavy Mithril Axe|Mithril Shield Spike
7971	164:3:Big Black Mace|Ornate Mithril Helm|Truesilver Breastplate;165:3:Shadowskin Gloves|Feathered Breastplate|Runic Leather Bracers;333:1:Runed Truesilver Rod
7972	164:1:Blight;171:1:Draught of Greater Water Breathing;197:1:Soul Pouch;202:1:Gnomish Death Ray;333:1:Enchant Cloak - Greater Resistance
7974	185:2:Undermine Clam Chowder|Clam Linguine
8146	164:1:Lionheart Helm;165:1:Wolfshead Helm;185:1:Wicked Smoothie
8150	165:1:Cured Thick Hide;185:1:Dirge's Kickin' Chimaerok Chops;202:1:Snake Burst Firework
8151	165:2:Big Voodoo Robe|Big Voodoo Mask;202:2:Gnomish Shrink Ray|Gnomish Goggles
8152	165:2:Big Voodoo Cloak|Big Voodoo Pants
8153	164:2:Bleakwood Hew|Wildthorn Mail;165:6:Wild Leather Shoulders|Wild Leather Helmet|Wild Leather Vest;171:1:Wildvine Potion;197:3:Dreamweave Gloves|Dreamweave Vest|Dreamweave Circlet;202:1:Green Lens;333:1:Enchant Gloves - Minor Haste
8154	165:7:Tough Scorpid Bracers|Tough Scorpid Breastplate|Tough Scorpid Gloves
8165	165:2:Dragonscale Gauntlets|Dragonscale Breastplate
8167	165:5:Turtle Scale Gloves|Turtle Scale Bracers|Turtle Scale Breastplate
8168	164:1:Helm of the Great Chief;165:1:Feathered Breastplate
8169	165:1:Cured Thick Hide
8170	129:1:Surgical Tourniquet;164:13:Thorium Greatsword|Imperial Plate Belt|Imperial Plate Shoulders;197:7:Runecloth Bag|Soul Pouch|Runecloth Gloves;202:9:Alarm-O-Bot|Lifelike Mechanical Toad|Dark Iron Rifle;333:1:Enchanted Leather
8171	165:1:Cured Rugged Hide
8172	165:14:Wild Leather Shoulders|Dragonscale Gauntlets|Quickdraw Quiver
8343	129:1:Surgical Tourniquet;165:20:Shadowskin Gloves|Turtle Scale Gloves|Turtle Scale Bracers;197:40:Black Mageweave Robe|Shadoweave Pants|Black Mageweave Gloves
8365	185:1:Mithril Headed Trout
8368	165:1:Wolfshead Helm
8544	129:1:Toxin Study
8766	185:2:Wicked Smoothie|Sage's Tea
8831	171:9:Elixir of Greater Spirit|Greater Mender's Potion|Greater Cleric's Elixir;197:1:Cenarion Herb Bag;333:2:Lesser Mana Oil|Brilliant Mana Oil
8836	171:7:Elixir of Greater Spirit|Greater Mageblood Elixir|Greater Mender's Potion
8838	129:1:Superior Healing Potion;171:11:Elixir of Greater Fortitude|Superior Discolored Healing Potion|Superior Mender's Potion;185:1:Sunny Tea;333:1:Enchant Gloves - Advanced Herbalism
8839	171:9:Greater Mageblood Elixir|Superior Frenzy Potion|Arcane Elixir
8845	171:7:Invisibility Potion|Ghost Dye|Elixir of Shadow Power
8846	171:14:Distilled Firewater|Elixir of Greater Strength|Draught of Detect Demon
8925	129:2:Superior Healing Potion|Major Healing Potion;333:2:Lesser Mana Oil|Wizard Oil
8949	165:1:Quickdraw Quiver
8951	165:1:Thick Leather Ammo Pouch
8959	185:1:Spinefin Halibut
9060	202:5:Firework Launcher|Gnomish Battle Chicken|Gnomish Death Ray
9061	185:1:Dirge's Kickin' Chimaerok Chops;202:7:Firework Launcher|Goblin Rocket Boots|The Big One
9210	197:7:Ghostweave Belt|Ghostweave Gloves|Ghostweave Vest
9224	333:1:Enchant Weapon - Demonslaying
9260	171:1:Goblin Rocket Fuel
9262	171:2:Philosopher's Stone|Alchemist's Stone
10026	202:2:Gnomish Rocket Boots|Goblin Rocket Boots
10284	185:4:Skywall Souffle|Pincer Bites|Critter Cookie
10285	197:6:Shadoweave Pants|Shadoweave Robe|Shadoweave Gloves;202:2:Gnomish Net-o-Matic Projector|Parachute Cloak
10286	171:2:Living Action Potion|Major Rejuvenation Potion;197:3:Dreamweave Gloves|Dreamweave Vest|Dreamweave Circlet;202:1:Green Lens
10290	197:1:Pink Mageweave Shirt
10500	202:2:Gnomish Goggles|Master Engineer's Goggles
10502	202:1:Spellpower Goggles Xtreme Plus
10505	202:18:Solid Dynamite|EZ-Thro Dynamite II|Large Seaforium Charge
10507	202:1:The Big One
10543	202:1:Goblin Rocket Helmet
10546	202:2:Thorium Rifle|Dark Iron Rifle
10558	202:11:Gyrochronatom|Goblin Mortar|Gnomish Goggles
10559	202:13:Gnomish Shrink Ray|Goblin Mortar|Mithril Blunderbuss
10560	202:17:Gnomish Shrink Ray|Goblin Sapper Charge|Mithril Blunderbuss
10561	202:13:Mithril Frag Bomb|Firework Launcher|Deepdive Helmet
10576	202:1:Arcanite Dragonling
10592	202:1:Catseye Ultra Goggles
10620	171:1:Greater Stoneshield Potion;186:1:Smelt Thorium
10647	202:2:Inlaid Mithril Cylinder Plans|Goblin Rocket Fuel Recipe
10648	202:2:Inlaid Mithril Cylinder Plans|Goblin Rocket Fuel Recipe
10938	333:8:Lesser Magic Wand|Enchant Bracer - Minor Deflect|Enchant Chest - Minor Mana
10939	333:8:Greater Magic Wand|Enchant Bracer - Minor Agility|Enchant Chest - Lesser Mana
10940	333:23:Enchant Chest - Minor Health|Enchant Bracer - Minor Deflect|Enchant Chest - Minor Absorption
10978	333:4:Enchant Weapon - Minor Striking|Enchant 2H Weapon - Minor Impact|Enchant Cloak - Lesser Protection
10998	333:10:Enchant Shield - Minor Stamina|Enchant 2H Weapon - Lesser Spirit|Enchant Cloak - Minor Agility
11040	197:1:Cenarion Herb Bag
11082	333:6:Enchant Cloak - Lesser Shadow Resistance|Enchant Chest - Lesser Absorption|Enchant Chest - Mana
11083	171:1:Elixir of Coalesced Regret;333:18:Enchant Bracer - Lesser Stamina|Enchant Bracer - Lesser Strength|Enchant Weapon - Lesser Striking
11084	333:4:Enchant Chest - Lesser Absorption|Enchant Weapon - Lesser Striking|Enchant 2H Weapon - Lesser Impact
11128	333:1:Runed Golden Rod
11134	333:9:Enchant Shield - Lesser Stamina|Lesser Mystic Wand|Enchant Boots - Lesser Agility
11135	333:9:Greater Mystic Wand|Enchant Shield - Spirit|Enchant Chest - Greater Mana
11137	197:1:Enchanted Mageweave Pouch;333:19:Greater Mystic Wand|Enchant Bracer - Strength|Enchant Shield - Spirit
11138	333:3:Enchant Cloak - Defense|Enchant Weapon - Lesser Beastslayer|Enchant Weapon - Lesser Elemental Slayer
11139	333:5:Enchant Weapon - Winter's Might|Enchant Shield - Lesser Block|Enchant Weapon - Striking
11144	333:1:Runed Truesilver Rod
11174	333:8:Enchant Cloak - Resistance|Enchant Bracer - Intellect|Enchant Gloves - Agility
11175	333:7:Enchant Chest - Superior Mana|Enchant Shield - Greater Spirit|Enchant Boots - Agility
11176	171:1:Greater Arcane Protection Potion;197:3:Wizardweave Leggings|Wizardweave Robe|Wizardweave Turban;333:13:Enchant Shield - Greater Spirit|Enchant Weapon - Demonslaying|Enchant Bracer - Deflection
11177	333:3:Enchant Boots - Minor Speed|Enchant Weapon - Demonslaying|Enchant Weapon - Fiery Weapon
11178	333:6:Enchant Shield - Frost Resistance|Enchant 2H Weapon - Greater Impact|Enchant Chest - Stats
11184	164:1:Thorium Bracers
11185	164:1:Thorium Boots
11186	164:2:Thorium Belt|Thorium Leggings
11188	164:2:Thorium Armor|Thorium Helm
11291	185:1:Journeyman Campfire;333:2:Lesser Mystic Wand|Greater Mystic Wand
11370	186:1:Smelt Dark Iron
11371	164:21:Dark Iron Pulverizer|Dark Iron Mail|Dark Iron Sunderer;202:5:Dark Iron Rifle|Dark Iron Bomb|Hyper-Radiant Flame Reflector
11382	164:5:Black Amnesty|Dark Iron Destroyer|Dark Iron Gauntlets;333:1:Smoking Heart of the Mountain
11754	164:1:Darkrune Helm;165:1:Mongoose Boots;333:1:Enchant Cloak - Subtlety
12037	185:4:Cookie's Feast|Carrion Surprise|Mystery Stew
12184	185:6:Twice-Spiced Raptor Slice|Roast Raptor|Raptor Rouladen
12202	185:3:Jungle Stew|Prowler Steak|Swiftstrike Steak
12203	185:3:Hot Wolf Ribs|Filet o' Flank|Flank au Poivre
12204	185:2:Cookie's Feast|Heavy Kodo Stew
12205	185:1:Spider Sausage
12206	185:2:Briny Seafood Stew|Spiced Chili Crab
12207	185:4:Cleansing Stew|Giant Scrambled Eggs|Sunrise Omelette
12208	185:1:Tender Wolf Steak
12223	185:2:Crispy Bat Wing|Bat Hachee
12359	171:1:Transmute: Arcanite;186:1:Molten Foundry;202:9:Salt Shaker|Thorium Grenade|Thorium Rifle;333:1:Enchanted Thorium
12360	164:38:Arcanite Rod|Arcanite Skeleton Key|Serenity;186:1:Smelt Elementium;197:1:Cloak of Warding;202:4:Delicate Arcanite Converter|Core Marksman Rifle|Flawless Arcanite Rifle
12361	164:11:Thorium Armor|Inlaid Thorium Hammer|Dawn's Edge;202:2:Gyrofreeze Ice Reflector|Dark Iron Rifle
12363	171:1:Transmute: Arcanite
12364	164:14:Wildthorn Mail|Enchanted Battlehammer|Serenity;197:1:Gloves of Spell Mastery;202:1:Master Engineer's Goggles
12365	164:4:Dense Grinding Stone|Dense Sharpening Stone|Dense Weightstone;186:1:Molten Foundry;202:1:Dense Blasting Powder
12607	165:2:Chromatic Cloak|Chromatic Gauntlets
12644	164:18:Thorium Greatsword|Bleakwood Hew|Arcanite Rod
12655	164:25:Wildthorn Mail|Dawn's Edge|Blazing Rapier;186:1:Smelt Obsidian-Infused Thorium Bar;202:1:Arcanite Dragonling
12662	164:3:Demon Forged Breastplate|Corruption|Blood Talon;197:4:Felcloth Gloves|Felcloth Robe|Felcloth Shoulders
12753	164:1:Persuader;165:1:Shifting Cloak
12799	164:13:Bleakwood Hew|Ornate Thorium Handaxe|Rune Edge;202:3:Dark Iron Rifle|Voice Amplification Modulator|Ultra-Flash Shadow Reflector
12800	164:12:Blazing Rapier|Arcanite Champion|Darkspear;197:1:Mooncloth Circlet;202:3:Hyper-Radiant Flame Reflector|Flawless Arcanite Rifle|Ultra-Flash Shadow Reflector
12803	164:7:Bleakwood Hew|Wildthorn Mail|Heavy Timbermaw Belt;165:14:Living Shoulders|Living Leggings|Might of the Timbermaw;171:2:Transmute: Life to Earth|Alchemist's Stone;197:6:Wisdom of the Timbermaw|Gaea's Embrace|Mantle of the Timbermaw;202:3:Lifelike Mechanical Toad|Force Reactive Disk|Ultra-Flash Shadow Reflector;333:4:Enchant  Weapon - Healing Power|Enchant Bracer - Healing Power|Enchant Cloak - Greater Nature Resistance
12804	164:3:Enchanted Battlehammer|Serenity|Darkspear;165:3:Might of the Timbermaw|Girdle of Insight|Timbermaw Brawlers;171:1:Gurubashi Mojo Madness;197:2:Bloodvine Leggings|Bloodvine Vest;202:2:Bloodvine Goggles|Bloodvine Lens
12808	164:3:Corruption|Annihilator|Persuader;171:1:Transmute: Undeath to Water;197:3:Robe of Winter Night|Felcloth Gloves|Robe of the Void;202:2:Gnomish Death Ray|Ultra-Flash Shadow Reflector;333:3:Enchant Weapon - Unholy Weapon|Enchant Gloves - Shadow Power|Enchant Weapon - Lifestealing
12809	164:3:Blackguard|Hammer of the Titans|Obsidian Mail Tunic;165:3:Dawn Treaders|Golden Mantle of the Dawn|Shifting Cloak;197:3:Argent Boots|Argent Shoulders|Cloak of Warding;333:1:Enchant Cloak - Dodge
12810	164:15:Annihilator|Arcanite Champion|Arcanite Reaper;165:19:Blue Dragonscale Shoulders|Stormshroud Shoulders|Black Dragonscale Boots;197:11:Felcloth Bag|Argent Boots|Big Bag of Enchantment;202:6:Spellpower Goggles Xtreme Plus|Master Engineer's Goggles|Arcanite Dragonling
12811	164:3:Girdle of the Dawn|Arcanite Champion|Gloves of the Dawn;197:1:Truefaith Vestments;333:3:Enchant  Weapon - Healing Power|Enchant Gloves - Healing Power|Enchant Weapon - Crusader
12938	171:1:Gurubashi Mojo Madness
13422	171:1:Stonescale Oil
13423	171:4:Elixir of Greater Defense|Greater Stoneshield Potion|Flask of Petrification
13463	171:24:Elixir of Cunning|Elixir of Sages|Elixir of the Whale
13464	129:1:Major Healing Potion;171:7:Elixir of the Phalanx|Elixir of Sages|Elixir of Nature Power
13465	171:11:Dragonfire Potion|Elixir of the Owl|Major Spellblasting Potion;185:1:Sage's Tea
13466	171:11:Potion of Venomous Blood|Elixir of the Sages|Potion of Beast Slaying
13467	171:7:Living Action Potion|Purification Potion|Major Mana Potion;202:1:Gyrofreeze Ice Reflector;333:1:Enchant Weapon - Icy Chill
13468	171:7:Alchemist's Stone|Flask of Chromatic Resistance|Flask of Distilled Wisdom;197:1:Satchel of Cenarius;333:1:Enchant Cloak - Stealth
13510	164:1:Titanic Leggings;171:1:Flask of the Old Gods
13511	171:1:Flask of Unyielding Sorrow
13512	164:2:Black Grasp of the Destroyer|Sageblade;171:1:Flask of Ancient Knowledge
13513	171:1:Flask of Madness
13754	185:1:Cooked Glossy Mightfish
13755	185:1:Grilled Squid
13756	185:1:Hot Smoked Bass
13758	185:2:Filet of Redgill|Smoked Redgill
13759	185:1:Nightfin Soup
13760	185:1:Poached Sunscale Salmon
13888	185:3:Grand Lobster Banquet|Lobster Stew|Darkclaw Bisque
13889	185:1:Baked Salmon
13890	185:1:Plated Armorfish
13893	185:1:Mightfish Steak
13926	197:5:Argent Boots|Gloves of Spell Mastery|Mooncloth Gloves;333:2:Runed Arcanite Rod|Enchant  Weapon - Spell Power
14044	165:1:Onyxia Scale Cloak
14047	129:4:Runecloth Bandage|Surgical Tourniquet|Heavy Runecloth Bandage;164:1:Dense Weightstone;165:7:Runic Leather Gauntlets|Runic Leather Bracers|Runic Leather Belt;197:1:Bolt of Runecloth;202:9:Dense Dynamite|Snake Burst Firework|Thorium Grenade
14227	165:13:Chromatic Gauntlets|Corehound Belt|Dreamscale Breastplate;197:35:Runecloth Robe|Runecloth Tunic|Ghostweave Belt;202:2:Goblin Jumper Cables XL|Delicate Arcanite Converter
14256	165:1:Wicked Leather Armor;197:14:Mooncloth|Felcloth Pants|Felcloth Bag
14342	165:1:Living Breastplate;197:22:Mooncloth Leggings|Argent Shoulders|Belt of the Archmage
14343	333:5:Smoking Heart of the Mountain|Enchant Chest - Major Health|Enchant Weapon - Icy Chill
14344	197:3:Belt of the Archmage|Big Bag of Enchantment|Bottomless Bag;333:30:Enchant 2H Weapon - Agility|Enchant Weapon - Agility|Enchant Weapon - Strength
14530	129:2:Plague Doctor's Laboratory|Dense Runecloth Bandage
15408	165:10:Heavy Scorpid Bracers|Heavy Scorpid Vest|Heavy Scorpid Gauntlets
15409	165:1:Cured Rugged Hide
15410	165:2:Onyxia Scale Breastplate|Onyxia Scale Cloak;171:1:Refined Scale of Onyxia
15412	165:3:Green Dragonscale Breastplate|Green Dragonscale Leggings|Green Dragonscale Gauntlets
15414	165:2:Chromatic Cloak|Red Dragonscale Breastplate
15415	165:3:Blue Dragonscale Breastplate|Blue Dragonscale Shoulders|Blue Dragonscale Leggings
15416	165:6:Black Dragonscale Breastplate|Black Dragonscale Boots|Black Dragonscale Leggings
15417	164:1:Persuader;165:2:Devilsaur Gauntlets|Devilsaur Leggings
15419	165:2:Warbear Harness|Warbear Woolies
15420	165:3:Ironfeather Shoulders|Ironfeather Breastplate|Swift Flight Bracers
15422	165:4:Frostsaber Boots|Frostsaber Leggings|Frostsaber Gloves
15423	165:4:Chimeric Gloves|Chimeric Boots|Chimeric Leggings
15992	202:9:Dense Dynamite|Snake Burst Firework|Thorium Grenade
15994	202:13:Gyrofreeze Ice Reflector|Thorium Grenade|Thorium Rifle
16000	202:6:Dark Iron Rifle|Major Recombobulator|Masterwork Target Dummy
16006	202:8:Voice Amplification Modulator|Arcane Bomb|Arcanite Dragonling
16202	333:6:Enchanted Leather|Enchant Bracer - Greater Intellect|Enchant Cloak - Greater Resistance
16203	171:4:Flask of Ancient Knowledge|Flask of Madness|Flask of Unyielding Sorrow;197:1:Enchanted Runecloth Bag;333:20:Enchant Boots - Spirit|Enchant Shield - Superior Spirit|Enchant 2H Weapon - Agility
16204	333:18:Enchant Gloves - Greater Agility|Enchant Chest - Major Health|Wizard Oil
16206	333:1:Runed Arcanite Rod
17010	164:14:Dark Iron Bracers|Fiery Chain Girdle|Black Amnesty;165:6:Corehound Boots|Black Dragonscale Boots|Chromatic Gauntlets;186:1:Smelt Elementium;197:5:Flarecore Gloves|Flarecore Leggings|Flarecore Mantle;202:1:Core Marksman Rifle
17011	164:14:Dark Iron Bracers|Fiery Chain Girdle|Black Amnesty;165:6:Corehound Boots|Black Dragonscale Boots|Chromatic Gauntlets;197:3:Flarecore Leggings|Flarecore Mantle|Flarecore Robe;202:2:Biznicks 247x128 Accurascope|Core Marksman Rifle
17012	164:2:Dark Iron Boots|Dark Iron Gauntlets;165:5:Corehound Boots|Chromatic Gauntlets|Core Armor Kit;197:2:Bottomless Bag|Core Felcloth Bag
17034	333:2:Minor Wizard Oil|Minor Mana Oil
17035	333:1:Lesser Wizard Oil
17194	185:2:Gingerbread Cookie|Egg Nog
17196	185:1:Egg Nog
17202	202:1:SnowMaster 9000
17203	164:1:Sulfuron Hammer
18255	185:1:Runn Tum Tuber Surprise
18256	171:11:Elixir of Sages|Elixir of the Owl|Major Mender's Potion;333:2:Brilliant Mana Oil|Brilliant Wizard Oil
18512	165:6:Bramblewood Boots|Hide of the Wild|Sandstalker Bracers;333:1:Enchant Gloves - Threat
18562	186:1:Smelt Elementium
18567	186:1:Smelt Elementium
18631	202:6:Gyrofreeze Ice Reflector|Goblin Jumper Cables XL|Firework Cluster Launcher
19441	129:1:Powerful Anti-Venom
19726	164:5:Bloodsoul Breastplate|Bloodsoul Gauntlets|Bloodsoul Shoulders;165:3:Blood Tiger Breastplate|Blood Tiger Shoulders|Bramblewood Helm;197:6:Bloodvine Boots|Bloodvine Leggings|Bloodvine Vest;202:2:Bloodvine Goggles|Bloodvine Lens
19767	165:3:Primal Batskin Bracers|Primal Batskin Gloves|Primal Batskin Jerkin
19768	165:2:Blood Tiger Breastplate|Blood Tiger Shoulders
19774	164:6:Bloodsoul Breastplate|Bloodsoul Gauntlets|Bloodsoul Shoulders;202:2:Bloodvine Goggles|Bloodvine Lens
19943	171:1:Gurubashi Mojo Madness
20381	165:1:Dreamscale Breastplate
20424	185:1:Smoked Desert Dumplings
20498	165:6:Sandstalker Bracers|Sandstalker Breastplate|Sandstalker Gauntlets
20500	165:3:Spitfire Bracers|Spitfire Breastplate|Spitfire Gauntlets
20501	165:3:Sandstalker Bracers|Sandstalker Breastplate|Sandstalker Gauntlets
20520	164:4:Darkrune Breastplate|Darkrune Gauntlets|Darkrune Helm;197:4:Felcloth Bag|Runed Stygian Belt|Runed Stygian Boots
20725	164:1:Sageblade;333:11:Enchant Cloak - Dodge|Enchant Cloak - Greater Fire Resistance|Enchant Cloak - Greater Nature Resistance
21024	185:1:Dirge's Kickin' Chimaerok Chops
21071	185:1:Smoked Sagefish
21153	185:1:Sagefish Delight
22202	164:6:Black Grasp of the Destroyer|Heavy Obsidian Belt|Jagged Obsidian Shield
22203	164:4:Black Grasp of the Destroyer|Jagged Obsidian Shield|Obsidian Mail Tunic;186:1:Smelt Obsidian-Infused Thorium Bar
22682	164:3:Icebane Bracers|Icebane Breastplate|Icebane Gauntlets;165:6:Icy Scale Bracers|Icy Scale Breastplate|Icy Scale Gauntlets;197:4:Glacial Cloak|Glacial Gloves|Glacial Vest
23567	129:1:Crystal Infused Bandage
213371	171:2:Insulating Gniodine|Mildly Irradiated Rejuvenation Potion
215430	171:1:Mildly Irradiated Rejuvenation Potion
220688	171:2:Flask of Everlasting Nightmares|Flask of Restless Dreams
221021	171:3:Flask of Everlasting Nightmares|Flask of Restless Dreams|Jar of Nightmarish Mojo
221312	171:1:Jar of Nightmarish Mojo
227813	185:1:Darkclaw Bisque
234006	171:1:Flask of the Old Gods
234010	171:1:Flask of Madness
234011	171:5:Elixir of Alacrity|Elixir of the Honey Badger|Elixir of the Ironside
234012	171:5:Elixir of Alacrity|Elixir of the Honey Badger|Elixir of the Ironside
239016	185:3:Filet o' Flank|Prowler Steak|Sunrise Omelette
239017	185:2:Grand Lobster Banquet|Specklefin Feast
248815	186:1:Smelt Heavy Thorium
248819	171:1:Transmute: Legionite
248821	171:2:Flask of Natural Accuracy|Flask of Natural Aggression
248822	171:4:Flask of Natural Accuracy|Flask of Natural Aggression|Flask of Natural Precision
248823	171:2:Flask of Natural Precision|Flask of Natural Swiftness
249274	171:1:Viridian Dye
249391	171:1:Sulfuric Acid
249399	171:1:Cerulean Dye
249424	171:1:Magenta Dye
249426	186:1:Smelt Azerothium
249796	185:1:Sweetpaw Jam
251291	171:1:Transmute: Legionite
251524	185:1:Savory Whimsyfin Delight
252948	185:1:Cleansing Stew
255645	129:1:Potent Anti-Venom
272941	185:1:Expert Campfire
273125	171:1:Alchemy Laboratory
]==]

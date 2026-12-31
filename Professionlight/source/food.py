"""Cooking recipes by material, for Lootlight: skill to learn, when points end, and where a Horde cook gets the recipe.
Skills and materials from the game's own tables (by way of Polestar); sources as talentsforever.com and method.gg list them, December 2026."""
import csv,glob,collections
B='/home/claude/src/polestar/rust/tests/golden/*/input/sources/wago/1.60*/'
SRC='''Brilliant Smallfish|1|
Charred Wolf Meat|1|known from the start
Crispy Bat Wing|1|Abigail Shiel, Brill
Herb Baked Egg|1|known from the start
Roasted Boar Meat|1|known from the start
Slitherskin Mackerel|1|
Spiced Wolf Meat|10|any trainer
Scorpid Surprise|20|Grimtak, Razor Hill
Tasty Raptor Bites|25|drops from Sunscale Screechers, The Barrens
Roasted Kodo Meat|35|Wunna Darkmane, Bloodhoof Village
Smoked Bear Meat|40|Andrew Hilbert, the Sepulcher in Silverpine
Boiled Clams|50|any trainer
Coyote Steak|50|any trainer
Longjaw Mud Snapper|50|Naal Mistrunner, Thunder Bluff
Rainbow Fin Albacore|50|Shankys, Orgrimmar
Strider Stew|50|Tari'qa, the Crossroads
Crab Cake|75|any trainer
Twice-Spiced Raptor Slice|75|drops from Young Stranglethorn Raptors
Dry Pork Ribs|80|any trainer
Savory Deviate Delight|85|a rare drop
Dig Rat Stew|90|the quest Dig Rat Stew
Bristle Whisker Catfish|100|Naal Mistrunner, Thunder Bluff
Crispy Lizard Tail|100|Tari'qa, the Crossroads
Big Bear Steak|110|Super-Seller 680, Desolace
Lean Venison|110|Vendor-Tron 1000, Desolace
Goblin Deviled Clams|125|any trainer
Hot Lion Chops|125|Zargh, the Crossroads
Lean Wolf Steak|125|Super-Seller 680, Desolace
Curiously Tasty Omelet|130|Keena, Hammerfall
Cookie's Feast|140|Cookie, The Deadmines
Tasty Lion Steak|150|the quest Costly Menace
Heavy Crocolisk Stew|150|Ogg'marr, Brackenwall Village
Rockscale Cod|175|Kelsey Yance, Booty Bay
Giant Scrambled Eggs|175|drops from Lost One Cooks, Swamp of Sorrows
Bear Brisket|175|drops from Ashenvale Bears
Barbecued Buzzard Wing|175|Super-Seller 680, Desolace
Carrion Surprise|175|Vendor-Tron 1000, Desolace
Giant Clam Scorcho|175|Kelsey Yance, Booty Bay
Hot Wolf Ribs|175|Super-Seller 680, Desolace
Jungle Stew|175|Vendor-Tron 1000, Desolace
Mithril Headed Trout|175|Kelsey Yance, Booty Bay
Mystery Stew|175|Super-Seller 680, Desolace
Roast Raptor|175|Ogg'marr, Brackenwall Village
Soothing Turtle Bisque|175|a quest in Tarren Mill
Dragonbreath Chili|200|Super-Seller 680, Desolace
Heavy Kodo Stew|200|Vendor-Tron 1000, Desolace
Spider Sausage|200|any trainer
Raptor Rouladen|225|drops from Bloodfen Lashtails, Dustwallow Marsh
Savory Stag Sliders|225|Qia, Everlook
Cooked Glossy Mightfish|225|Kelsey Yance, Booty Bay
Filet of Redgill|225|Kelsey Yance, Booty Bay
Monster Omelet|225|Himmik, Everlook
Spotted Yellowtail|225|Gikkix, Steamwheedle Port
Tender Wolf Steak|225|Dirge Quikcleave, Gadgetzan
Undermine Clam Chowder|225|Jabbey, Steamwheedle Port
Grilled Squid|240|Gikkix, Steamwheedle Port
Hot Smoked Bass|240|Kelsey Yance, Booty Bay
Nightfin Soup|250|Gikkix, Steamwheedle Port
Poached Sunscale Salmon|250|Gikkix, Steamwheedle Port'''
sla={};rea={};nm={}
for f in glob.glob(B+'SkillLineAbility.csv'):
    for r in csv.DictReader(open(f,encoding='utf8')):
        if r['SkillLine']=='185': sla[int(r['Spell'])]=int(r['TrivialSkillLineRankHigh'])
for f in glob.glob(B+'SpellReagents.csv'):
    for r in csv.DictReader(open(f,encoding='utf8')): rea[int(r['SpellID'])]=[int(r['Reagent_%d'%k]) for k in range(8) if int(r['Reagent_%d'%k] or 0)>0]
for f in glob.glob(B+'SpellName.csv'):
    for r in csv.DictReader(open(f,encoding='utf8')): nm[int(r['ID'])]=r['Name_lang']
by={nm[s].lower():s for s in sla if s in nm and s in rea}
uses=collections.Counter(i for s in sla for i in rea.get(s,[]))
rows=[]
for l in SRC.split('\n'):
    n,k,w=l.split('|'); s=by[n.lower()]
    # Spices, water and other shop goods go into many: a line for each would say nothing.
    items=[i for i in rea[s] if i not in (2678,2692,3713,159,1179,4536,30817,21153)]
    rows.append('%s\t%s\t%d\t%s\t%s'%(n,k,sla[s],w,','.join(map(str,items)))); assert items and int(k)<sla[s],n
TEXT='-- Cooking recipe, skill to learn it, skill at which it gives no more points, where a Horde cook gets it, materials.\nns.FoodText = [==[\n'+'\n'.join(rows)+'\n]==]\n'
if __name__=='__main__': print(TEXT); print(len(rows),len(TEXT))

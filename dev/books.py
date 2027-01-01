# -> the table in Pathlight/Travel.lua. Places: as given by two guides for Forever (conquestcapped.com and lfcarry.com, read 31 Dec 2026).
# item, quest, map, x, y, from which level it is wise, side ("" both), where exactly
B='''203755|79092|1429|65.4,70.1|8|A|Archmage Theocritus' Research Journal|in the Tower of Azora, on a table upstairs
203754|79091|1455|76.2,10.7|1|A|Archmage Antonidas: The Unabridged Autobiography|on the table in the Hall of Explorers
208860|79093|1436|52.7,53.8|10|A|Rumi of Gnomeregan: The Collected Works|in the inn, behind the innkeeper
209845|78142|1436|45.4,70.5|16||Bewitchments and Glamours|in the first house on the left in Moonbrook
209849|78147|1431|16.7,28.5|28||Crimes Against Anatomy|in the crypt below Raven Hill, among elite undead
209850|78148|1432|77.5,14.1|18||Runes of the Sorcerer-Kings|in the ogre cave, down the left path
209848|78146|1437|33.6,47.9|25||Goaz Scrolls|at the bottom of the excavation, in an urn
208185|79095|1420|59.5,52.3|1|H|The Apothecary's Metaphysical Primer|in the alchemist's house in Brill
210177|79096|1421|43.4,41.2|10|H|Ataeric: On Arcane Curiosities|in the crypt of The Sepulcher
209844|78127|1421|63.5,63.1|18||The Dalaran Digest|on a bookshelf in the town hall of Ambermill, among mages
209847|78145|1413|56.3,8.8|17||Arcanic Systems Manual|in the control room up on the oil rig
208800|79097|1413|62.7,36.3|10||Baxtan: On Destructive Magics|in Gazlowe's house in Ratchet
209846|78143|1413|46.0,36.5|18||Secrets of the Dreamers|scrolls at the far end of the cave, not in the dungeon
209843|78124|1439|59.6,22.2|17||Nar'thalas Almanac|on the stairs down into the Ruins of Mathystra
209851|78149|1442|74.4,85.7|18||Fury of the Land|in a tent at Grimtotem Post
207972|79094|1454|38.6,78.4|1|H|The Lessons of Ta'zo|on the tablet in the Valley of Spirits
213165|79535|1434|41.5,50.9|33||Basilisks: Should Petrification be Feared?|on a table by the Crystalvein Mine
215683|79947|1441|34.2,40.0|30||Geomancy: The Stone-Cold Truth|in the largest hut up on Darkcloud Pinnacle
215815|79948|1416|48.4,57.6|34||Defensive Magics 101|in the ogre tower, behind the crates
215816|79949|1417|73.3,65.1|34||A Web of Lies: Debunking Myths and Legends|by a tent in Witherbark Village
215820|79951|1418|56.8,39.5|37||Mummies: A Guide to the Unsavory Undead|in the crypt on the hill, the way up is at 56, 45
215822|79952|1445|57.1,20.9|35||RwlRwlRwlRwl!|at the east end of the murloc camp
215817|79950|1443|55.1,26.2|35||Demons and You|on a bench in the main hall of Thunder Axe Fortress
220345|81947|1435|70.1,51.8|42||Sanguine Sorcery|high up at the back of the temple
228133|84396|1428|0,0|0|X|Magma or Lava?|
220353|81956|1419|55.4,32.2|45||Conjurer's Codex|on the way between Dreadmaul Hold and Nethergarde
220352|81955|1427|37.8,49.5|43||A Mind of Metal|on a table in the dwarves' tent in the pit
220350|81954|1425|36.0,72.8|46||Venomous Journeys|at the first pyramid of Shadra'Alor, near elite trolls
228141|84402|1422|69.4,72.8|52||Necromancy 101|in the house on Caer Darrow, at the top
228132|84395|1422|38.3,54.6|50||Undead Potatoes|in Janice Felstone's farmhouse, up the stairs
228135|84398|1423|71.9,48.1|50||A Study of the Light|in Light's Hope Chapel, back left
228138|84400|1423|47.3,42.3|52||The Knight and the Lady|in the burnt house by the lake
220348|81952|1447|20.8,62.0|45||Everyday Etiquette|on a crate by a hut in the Haldarr camp
220346|81949|1446|72.6,47.8|44||Legends of the Tidesages|on a bookshelf in the middle house of Lost Rigger Cove
228134|84397|1448|65.2,3.2|50||Northern Kalimdor - A Comprehensive Guide|by the bridge in Timbermaw Hold
228136|84399|1452|60.7,37.7|50||Ka-Boom!|on the shelf behind the alchemist in Everlook'''
rows=[r.split('|') for r in B.split('\n')]; rows=[r for r in rows if r[5]!='X']
assert all(len(r)==8 for r in rows) and len({r[0] for r in rows})==len(rows)
IN={'209846':'63,-620,-2375'} # in a cave: its mouth, and the place itself in the world (52.83, 54.70 on the map of Kalimdor)
rows=[r+([IN[r[0]]] if r[0] in IN else []) for r in rows]
import re
P='/home/claude/build/Pathlight/Travel.lua'; t=open(P,encoding='utf8').read()
block='-- BOOKS: item, quest, map, place, from which level it is wise, side, title, where, and in a cave its mouth and the place itself. Made by source/books.py.\nns.BookText = [==[\n'+'\n'.join('\t'.join(r) for r in rows)+'\n]==]\n'
if '-- BOOKS:' in t: t=re.sub(r'-- BOOKS:.*?\n\]==\]\n',lambda m: block,t,flags=re.S)
else:
    a='-- A library book beside the way that'; assert t.count(a)==1; t=t.replace(a,block+a)
open(P,'w',encoding='utf8').write(t); print(len(rows))

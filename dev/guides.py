"""Talentlight/Guides.lua: how each class and talent plan fights, for the class journal. The order of the abilities is our own short
summary of what players' guides for Forever say (the class pages of warcrafttavern.com and icy-veins.com, January 2027), in our own
words. Numbers of spells: the trainers' list, the talents, and the list below. Needs /tmp/spellnames.json (spell names of classic-db)."""
import re,json,sys
# What to do with an ability, in few phrases, so that all of them have their Swedish. ab: 'x:key' in the lists below.
SAY={
'up':"Keep it on yourself",'upall':"Keep it on the whole group",'party':"Keep it up in every fight",'start':"To start the fight",'far':"From far away, to start the fight",
'hid':"From stealth, to start the fight",'ready':"Whenever it is ready",'lights':"Whenever it lights up",'fill':"In between, to fill the time",'build':"To build combo points",
'five':"At four or five combo points",'dot':"Keep it running on the enemy",'dotlong':"Keep it running, if the enemy lives long enough",'ragefull':"Only with rage to spare",
'armor':"Keep it on a strong enemy",'weaker':"Keep it on them: they hit less hard",'stack5':"Until it is there five times, then keep it there",'behind':"Instead of Claw, when you are behind the enemy",
'low':"When the enemy is almost dead",'big':"For strong enemies and bosses",'energy':"When you are low on energy",'mana':"When you are low on mana",'stop':"To stop a spell",
'away':"When an enemy gets too close",'self':"When you are in trouble",'many':"With three or more enemies close together",'many2':"With two or more enemies",'two':"With two enemies",
'pet':"When enemies leave your pet and come to you",'hurt':"When somebody is a little hurt",'hurtbig':"When somebody is badly hurt",'hurtfast':"When it has to be fast",'hurtmany':"When several are hurt",
'tankhot':"On the tank, before the damage comes",'extra':"Takes one enemy out of the fight",'taunt':"When an enemy runs to somebody else",'frozen':"On frozen enemies",'weapon':"Keep it on your weapon",
'wand':"To save mana, or to finish the enemy",'stacks3':"After three or four Arcane Blasts",'proc':"When it is free or faster",'sneak':"Before the fight, to get close",'boss':"For a boss: keep it on him",
'maelstrom':"With five stacks of Maelstrom Weapon",'run':"While you run to the enemy",'seal':"Before the fight, and again when it is gone",'consume':"Just before Immolate ends",
'dodge':"Right after the enemy dodges",'block':"Right after you block, dodge or parry",'charge':"To get to the enemy",'health':"When you have more health than mana",'heat':"With three stacks of Heating Up",
'brand':"On your demon's target, and again when it ends",'snare':"So that he can't run away",'hold':"Takes the hits for you",'imp':"In a dungeon: more health for the group",'cure':"When somebody is poisoned or ill",'rebirth':"Brings a dead player back during a fight",'funnel':"Heals your demon",'mend':"Heals your pet",'stance':"Needs Berserker Stance",'rest':"Between two fights",
}
# class -> [(build key, name, [(section, [(ability, phrase)...] or text)])]
G={}
G['DRUID']=[
('feral','Feral: cat',[('Before the fight',[('Mark of the Wild','upall'),('Thorns','up'),('Prowl','sneak')]),
 ('One enemy',[('Ravage','hid'),('Faerie Fire','armor'),('Shifting Power','energy'),('Rake','dot'),('Rip','five'),('Ferocious Bite','low'),('Shred','behind'),('Claw','build')]),
 ('Several enemies',[('Bear Form','many2'),('Swipe','fill')]),
 ('Good to know',"Rip needs about 12 seconds. If the enemy dies sooner, use Ferocious Bite, or just Claw on.")]),
('bear','Feral: bear tank',[('Before the fight',[('Mark of the Wild','upall'),('Thorns','up'),('Enrage','start')]),
 ('One enemy',[('Faerie Fire','far'),('Primal Bite','ready'),('Lacerate','stack5'),('Demoralizing Roar','weaker'),('Maul','ragefull')]),
 ('Several enemies',[('Demoralizing Roar','weaker'),('Swipe','fill'),('Primal Bite','ready'),('Maul','ragefull')]),
 ('In trouble',[('Growl','taunt'),('Bash','stop'),('Barkskin','self'),('Frenzied Regeneration','self')]),
 ('Good to know',"Hit every enemy once at the start, so that none runs to the healer. Before you learn Lacerate, use Swipe in its place.")]),
('both','Feral: bear and cat',[('Which form?',"Cat for one enemy. Bear for two or more, for an elite, and when your health is low."),
 ('As a cat',[('Ravage','hid'),('Rake','dot'),('Rip','five'),('Ferocious Bite','low'),('Shred','behind'),('Claw','build')]),
 ('As a bear, one enemy',[('Faerie Fire','far'),('Primal Bite','ready'),('Lacerate','stack5'),('Maul','ragefull')]),
 ('As a bear, several',[('Demoralizing Roar','weaker'),('Swipe','fill'),('Maul','ragefull')]),
 ('In trouble',[('Bash','stop'),('Barkskin','self'),('Regrowth','self')]),
 ('Good to know',"Bash the enemy, leave the form, heal, and change back. Keep enough mana to change back first.")]),
('balance','Balance',[('Before the fight',[('Mark of the Wild','upall'),('Thorns','up'),('Moonkin Form','up')]),
 ('One enemy',[('Starfire','far'),('Insect Swarm','dot'),('Moonfire','dot'),('Starfire','proc'),('Wrath','fill')]),
 ('Several enemies',[('Entangling Roots','extra'),('Moonfire','dot'),('Hurricane','many')]),
 ('In trouble',[('Barkskin','self'),('Regrowth','self')])]),
('restoration','Restoration',[('Healing',[('Rejuvenation','tankhot'),('Swiftmend','hurtfast'),('Regrowth','hurtfast'),('Healing Touch','hurtbig'),('Wild Growth','hurtmany'),('Tranquility','hurtmany')]),
 ('Help for the group',[('Innervate','mana'),('Abolish Poison','cure'),('Rebirth','rebirth')]),
 ('Alone',[('Wrath','far'),('Moonfire','dot'),('Wrath','fill')])]),
]
G['HUNTER']=[
('beastmastery','Beast Mastery',[('Before the fight',[('Aspect of the Hawk','up'),('Mend Pet','mend')]),
 ('One enemy',[("Hunter's Mark",'armor'),('Serpent Sting','dot'),('Bestial Wrath','ready'),('Arcane Shot','ready'),('Aimed Shot','ready'),('Rapid Fire','big')]),
 ('Several enemies',[('Multi-Shot','many2'),('Freezing Trap','extra')]),
 ('In trouble',[('Concussive Shot','pet'),('Wing Clip','away'),('Mend Pet','mend'),('Feign Death','self')]),
 ('Good to know',"Send your pet first and count to two before you shoot. Keep your pet fed and happy: it hits harder.")]),
('marksmanship','Marksmanship',[('Before the fight',[('Aspect of the Hawk','up'),('Trueshot Aura','up')]),
 ('One enemy',[("Hunter's Mark",'armor'),('Sniper Shot','ready'),('Serpent Sting','dot'),('Aimed Shot','ready'),('Arcane Shot','ready'),('Rapid Fire','big')]),
 ('Several enemies',[('Multi-Shot','many2'),('Freezing Trap','extra'),('Volley','many')]),
 ('In trouble',[('Scatter Shot','away'),('Concussive Shot','pet'),('Wing Clip','away'),('Feign Death','self')])]),
('survival','Survival',[('Before the fight',[('Aspect of the Beast','up'),('Immolation Trap','start')]),
 ('One enemy',[('Serpent Sting','far'),('Arcane Shot','far'),('Raptor Strike','ready'),('Mongoose Bite','lights'),('Strider Kick','ready'),('Wing Clip','snare')]),
 ('Several enemies',[('Explosive Trap','many2'),('Freezing Trap','extra'),('Multi-Shot','many2')]),
 ('In trouble',[('Deterrence','self'),('Disengage','away'),('Feign Death','self')])]),
]
G['MAGE']=[
('frost','Frost',[('Before the fight',[('Arcane Intellect','upall'),('Ice Armor','up'),('Ice Barrier','up')]),
 ('One enemy',[('Frostbolt','fill'),('Ice Lance','frozen'),('Arcane Missiles','lights'),('Frost Nova','away'),('Cone of Cold','away'),('Fire Blast','low')]),
 ('Several enemies',[('Polymorph','extra'),('Frost Nova','many'),('Blizzard','many'),('Arcane Explosion','many')]),
 ('In trouble',[('Counterspell','stop'),('Blink','away'),('Ice Block','self'),('Evocation','mana')]),
 ('Good to know',"Freeze the enemy, step back, and shoot again: most enemies never reach you.")]),
('fire','Fire',[('Before the fight',[('Arcane Intellect','upall'),('Ice Armor','up')]),
 ('One enemy',[('Pyroblast','far'),('Pyroblast','heat'),('Scorch','boss'),('Fire Blast','ready'),('Fireball','fill'),('Arcane Missiles','lights')]),
 ('Several enemies',[('Polymorph','extra'),('Flamestrike','many'),('Blast Wave','many'),('Arcane Explosion','many')]),
 ('In trouble',[('Counterspell','stop'),('Frost Nova','away'),('Blink','away'),('Evocation','mana')])]),
('arcane','Arcane',[('Before the fight',[('Arcane Intellect','upall'),('Mage Armor','up')]),
 ('One enemy',[('Arcane Blast','fill'),('Arcane Missiles','lights'),('Arcane Wrath','stacks3'),('Arcane Power','big'),('Fire Blast','low')]),
 ('Several enemies',[('Polymorph','extra'),('Arcane Explosion','many')]),
 ('In trouble',[('Counterspell','stop'),('Frost Nova','away'),('Blink','away'),('Evocation','mana')]),
 ('Good to know',"Each Arcane Blast costs more mana than the one before. After four of them use something else.")]),
]
G['PALADIN']=[
('retribution','Retribution',[('Before the fight',[('Blessing of Might','up'),('Retribution Aura','upall'),('Seal of Command','seal')]),
 ('One enemy',[('Judgement','run'),('Holy Strike','ready'),('Judgement','ready'),('Hammer of Wrath','low')]),
 ('Several enemies',[('Consecration','many2')]),
 ('In trouble',[('Hammer of Justice','stop'),('Divine Protection','self'),('Lay on Hands','self')]),
 ('Good to know',"Judgement uses up your seal: put it on again at once.")]),
('protection','Protection',[('Before the fight',[('Righteous Fury','up'),('Seal of Fury','seal')]),
 ('One enemy',[('Judgement','run'),('Holy Strike','ready'),('Consecration','ready'),('Holy Shield','ready'),('Judgement','ready')]),
 ('Several enemies',[('Consecration','many2'),('Holy Shield','ready')]),
 ('In trouble',[('Hammer of Justice','stop'),('Divine Protection','self'),('Lay on Hands','self')])]),
('holy','Holy',[('Healing',[('Flash of Light','hurt'),('Holy Light','hurtbig'),('Holy Shock','hurtfast'),('Lay on Hands','self'),('Cleanse','cure')]),
 ('Alone',[('Seal of Righteousness','seal'),('Holy Shock','far'),('Judgement','ready'),('Consecration','many2'),('Holy Strike','ready')])]),
]
G['PRIEST']=[
('shadow','Shadow',[('Before the fight',[('Power Word: Fortitude','upall'),('Inner Fire','up'),('Shadowform','up'),('Power Word: Shield','start')]),
 ('One enemy',[('Mind Blast','far'),('Shadow Word: Pain','dot'),('Devouring Plague','ready'),('Mind Blast','ready'),('Mind Flay','fill'),('Shadow Word: Death','low'),('Shoot','wand')]),
 ('Several enemies',[('Shadow Word: Pain','dot'),('Psychic Scream','self')]),
 ('In trouble',[('Power Word: Shield','self'),('Psychic Scream','away'),('Silence','stop')]),
 ('Good to know',"Spirit Tap gives mana back after a kill. Finish with the wand while your spells still burn on the enemy.")]),
('discipline','Discipline',[('Healing',[('Power Word: Shield','tankhot'),('Penance','hurtfast'),('Renew','hurt'),('Flash Heal','hurtfast'),('Greater Heal','hurtbig'),('Prayer of Healing','hurtmany')]),
 ('Alone',[('Smite','far'),('Shadow Word: Pain','dot'),('Penance','ready'),('Shoot','wand')])]),
('holy','Holy',[('Healing',[('Renew','hurt'),('Prayer of Mending','tankhot'),('Flash Heal','hurtfast'),('Greater Heal','hurtbig'),('Prayer of Healing','hurtmany'),('Power Word: Shield','hurtfast')]),
 ('Alone',[('Smite','far'),('Shadow Word: Pain','dot'),('Shoot','wand')]),
 ('Good to know',"Let your mana come back: after five seconds without a spell it grows much faster.")]),
]
G['ROGUE']=[
('combat','Combat',[('Before the fight',[('Stealth','sneak'),('Instant Poison','weapon')]),
 ('One enemy',[('Cheap Shot','hid'),('Sinister Strike','build'),('Slice and Dice','party'),('Shank','energy'),('Riposte','lights'),('Eviscerate','five'),('Adrenaline Rush','big')]),
 ('Several enemies',[('Blade Flurry','many2'),('Sap','extra')]),
 ('In trouble',[('Kick','stop'),('Gouge','stop'),('Evasion','self'),('Vanish','self')])]),
('assassination','Assassination',[('Before the fight',[('Stealth','sneak'),('Instant Poison','weapon')]),
 ('One enemy',[('Ambush','hid'),('Mutilate','build'),('Slice and Dice','party'),('Shank','energy'),('Expose Armor','boss'),('Eviscerate','five')]),
 ('Several enemies',[('Sap','extra'),('Blind','extra')]),
 ('In trouble',[('Kick','stop'),('Kidney Shot','stop'),('Evasion','self'),('Vanish','self')]),
 ('Good to know',"Ambush, Backstab and Mutilate need daggers.")]),
('subtlety','Subtlety',[('Before the fight',[('Stealth','sneak'),('Instant Poison','weapon')]),
 ('One enemy',[('Ambush','hid'),('Hemorrhage','build'),('Ghostly Strike','ready'),('Shank','energy'),('Slice and Dice','big'),('Rupture','big'),('Death Mark','big'),('Eviscerate','five')]),
 ('Several enemies',[('Sap','extra'),('Blind','extra')]),
 ('In trouble',[('Kick','stop'),('Evasion','self'),('Vanish','self')])]),
]
G['SHAMAN']=[
('enhancement','Enhancement',[('Before the fight',[('Lightning Shield','up'),('Windfury Weapon','weapon')]),
 ('Totems',[('Strength of Earth Totem','party'),('Searing Totem','party'),('Windfury Totem','party')]),
 ('One enemy',[('Lightning Bolt','far'),('Flame Shock','dot'),('Stormstrike','ready'),('Earth Shock','ready'),('Lightning Bolt','maelstrom')]),
 ('Several enemies',[('Magma Totem','many'),('Stoneclaw Totem','self')]),
 ('In trouble',[('Earth Shock','stop'),('Earthbind Totem','away'),('Healing Wave','self')]),
 ('Good to know',"All shocks share one wait. Keep Earth Shock ready when the enemy casts spells.")]),
('elemental','Elemental',[('Before the fight',[('Water Shield','up'),('Mana Spring Totem','party'),('Searing Totem','party')]),
 ('One enemy',[('Lightning Bolt','far'),('Flame Shock','dot'),('Lava Burst','ready'),('Lightning Mastery','big'),('Lightning Bolt','fill')]),
 ('Several enemies',[('Chain Lightning','many2'),('Magma Totem','many')]),
 ('In trouble',[('Earth Shock','stop'),('Earthbind Totem','away'),('Frost Shock','away'),('Healing Wave','self')])]),
('restoration','Restoration',[('Healing',[('Water Shield','up'),('Riptide','tankhot'),('Healing Wave','hurt'),('Lesser Healing Wave','hurtfast'),('Chain Heal','hurtmany'),('Healing Stream Totem','party')]),
 ('Alone',[('Searing Totem','party'),('Lightning Bolt','far'),('Flame Shock','dot'),('Lightning Bolt','fill')])]),
]
G['WARLOCK']=[
('affliction','Affliction',[('Your demon',[('Summon Voidwalker','hold'),('Health Funnel','funnel')]),
 ('One enemy',[('Curse of Agony','far'),('Corruption','dot'),('Immolate','dotlong'),('Siphon Life','dotlong'),('Wrack','fill'),('Drain Life','fill'),('Shoot','wand')]),
 ('Several enemies',[('Fear','extra'),('Corruption','dot'),('Curse of Agony','dot')]),
 ('Mana and trouble',[('Life Tap','health'),('Drain Life','self'),('Fear','self'),('Death Coil','self')]),
 ('Good to know',"Let your demon hit first. Put your curses on, and heal yourself with Drain Life while they work. Use Drain Soul at the end when you need shards.")]),
('demonology','Demonology',[('Your demon',[('Soul Link','up'),('Health Funnel','funnel')]),
 ('One enemy',[('Searing Pain','brand'),('Curse of Agony','dotlong'),('Corruption','dotlong'),('Immolate','dotlong'),('Drain Life','fill')]),
 ('Several enemies',[('Fear','extra'),('Corruption','dot')]),
 ('Mana and trouble',[('Life Tap','health'),('Fear','self'),('Death Coil','self')]),
 ('Good to know',"Before you have Demonic Brand leave Searing Pain alone: it pulls the enemy to you.")]),
('destruction','Destruction',[('Your demon',[('Summon Imp','imp'),('Summon Voidwalker','hold')]),
 ('One enemy',[('Immolate','far'),('Curse of Agony','dotlong'),('Conflagrate','consume'),('Incinerate','fill'),('Shadow Bolt','fill'),('Shadowburn','low')]),
 ('Several enemies',[('Fear','extra'),('Rain of Fire','many')]),
 ('Mana and trouble',[('Life Tap','health'),('Fear','self'),('Death Coil','self')]),
 ('Good to know',"In a dungeon give the tank a few seconds first: you hit hard, and the enemies notice.")]),
]
G['WARRIOR']=[
('arms','Arms',[('Before the fight',[('Battle Shout','party'),('Charge','charge')]),
 ('One enemy',[('Overpower','dodge'),('Mortal Strike','ready'),('Rend','dotlong'),('Execute','low'),('Hamstring','snare'),('Heroic Strike','ragefull')]),
 ('Several enemies',[('Sweeping Strikes','two'),('Thunder Clap','many2'),('Cleave','two')]),
 ('In trouble',[('Shield Bash','stop'),('Retaliation','self'),('Intimidating Shout','self')]),
 ('Good to know',"Hamstring keeps enemies from running for help.")]),
('fury','Fury',[('Before the fight',[('Battle Shout','party'),('Charge','charge')]),
 ('One enemy',[('Bloodthirst','ready'),('Whirlwind','stance'),('Overpower','dodge'),('Death Wish','big'),('Execute','low'),('Heroic Strike','ragefull')]),
 ('Several enemies',[('Whirlwind','stance'),('Cleave','two')]),
 ('In trouble',[('Pummel','stop'),('Berserker Rage','mana'),('Intimidating Shout','self')])]),
('protection','Protection',[('Before the fight',[('Battle Shout','party'),('Charge','charge'),('Bloodrage','start')]),
 ('One enemy',[('Shield Slam','ready'),('Revenge','block'),('Sunder Armor','stack5'),('Rend','dotlong'),('Heroic Strike','ragefull')]),
 ('Several enemies',[('Thunder Clap','ready'),('Demoralizing Shout','weaker'),('Cleave','two'),('Revenge','block')]),
 ('In trouble',[('Taunt','taunt'),('Shield Block','self'),('Shield Bash','stop'),('Shield Wall','self'),('Last Stand','self')])]),
]
G['WARRIOR'][1][2][3]=('In trouble',[('Pummel','stop'),('Intimidating Shout','self')]) # Berserker Rage gives no mana
if __name__=='__main__':
    N={int(k):v for k,v in json.load(open('/tmp/spellnames.json')).items()}
    S=dict(re.findall(r'\t(\w+) = "([^"]+)"',open('Talentlight/Spells.lua').read())); B=open('Talentlight/Builds.lua').read()
    BASE={'Claw':1082,'Prowl':5215,'Rip':1079,'Mark of the Wild':1126,'Bear Form':5487,'Maul':6807,'Growl':6795,'Wrath':5176,'Healing Touch':5185,'Bestial Wrath':19574,'Raptor Strike':2973,'Mend Pet':136,'Fireball':133,
     'Judgement':20271,'Blessing of Might':19740,'Hammer of Justice':853,'Holy Light':635,'Seal of Righteousness':20154,'Smite':585,'Shoot':5019,'Sinister Strike':1752,'Eviscerate':2098,'Instant Poison':8681,'Healing Wave':331,
     'Lightning Bolt':403,'Searing Totem':3599,'Healing Stream Totem':5394,'Summon Voidwalker':697,'Summon Imp':688,'Shadow Bolt':686,'Heroic Strike':78,'Taunt':355,'Sunder Armor':7386,'Demoralizing Shout':1160,'Flash Heal':2061}
    for k,v in BASE.items():
        if k!='Instant Poison': assert N[v].startswith(k),(k,N[v])
    un={}; out=[]
    for c,L in G.items():
        own={}
        for lv,x in re.findall(r'(\d+)=([^;]*)',S[c]):
            for e in x.split(','):
                f=e.split(':'); n=N.get(int(f[0]))
                if n and f[2] in('0','1') and n not in own: own[n]=(int(f[0]),int(lv))
        t=B[B.index('B.%s = '%c):]; t=t[:t.index(']==]')]; tal={m[2]:int(m[1]) for m in re.finditer(r'^P\t(\d+)\t\d+\t\d+\t([^\t\n]+)',t,re.M)}; names=set(';'.join(re.findall(r'^T\t\d\t(.*)',t,re.M)).split(';'))
        keys=re.findall(r'^B\t(\w+)',t,re.M); assert sorted(keys)==sorted(k for k,_,_ in L),(c,keys)
        for key,name,parts in L:
            out.append('B\t%s\t%s\t%s'%(c,key,name))
            for head,body in parts:
                out.append('H\t'+head)
                if isinstance(body,str): out.append('S\t'+body); continue
                for a,w in body:
                    if a in own: i,lv=own[a]
                    elif a in names: i,lv=tal.get(a,0),'t'
                    elif a in BASE: i,lv=BASE[a],''
                    else: i,lv=next((k for k,v in sorted(N.items()) if v==a and a in('Arcane Power',)),0),''; un.setdefault(c,set()).add(a)
                    out.append('A\t%d\t%s\t%s\t%s'%(i,lv,a,SAY[w]))
    print('no number:',un)
    print('talent without number:',sorted({l.split('\t')[3] for l in out if l.startswith('A\t0\tt')}))
    open('Talentlight/Guides.lua','w').write('-- How each class and talent plan fights. Made by guides.py. GPL-3.0-only.\n-- B: class, plan, name. H: a heading. A: spell, level (t: a talent), name, when to use it. S: a sentence.\nlocal _, ns = ...\nns.Guides = [==[\n'+'\n'.join(out)+'\n]==]\n')
    print(len(out),'lines',len(SAY),'phrases, unused:',set(SAY)-{w for L in G.values() for _,_,p in L for _,b in p if not isinstance(b,str) for _,w in b})

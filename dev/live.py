"""The live talent trees (build 1.60.1.71309): the beta trees that Polestar has, with every change published since
(Blizzard's notes of 2 and 25 November 2026 and the list on wowclassicforever.info/updates), and the builds redone for them."""
import re,json
R='/home/claude/src/polestar/'
SRC=open(R+'addon/Polestar/Talents/Builds.lua',encoding='utf8').read()
def beta(c):
    s=SRC[SRC.index('T.Register("%s"'%c):]; s=s[:s.index(']=]')]
    ids={}; T={}
    for m in re.finditer(r'^N(\d+)\|\d+\|(\d+)\|(\d+)\|(\d+)\|(\d+)\|(\d+)\|(.*)$',s,re.M):
        ids[int(m[1])]=m[7]; T[m[7]]=dict(node=int(m[1]),max=int(m[2]),spell=int(m[3]),tree=int(m[4]),row=int(m[5]),pre=[])
    for l in s.split('\n'):
        if l[:1]=='E':
            for a,b in re.findall(r'(\d+),(\d+)',l): T[ids[int(b)]]['pre'].append(ids[int(a)])
    return int(re.search(r'\n(\d+)\|',s)[1]),T
# remove; rename; new (tree,row,max,needs); change (tree,row,max) with None for as it was; needs
CH={
'DRUID':dict(rm=['Berserk','Improved Shifting Power','Gift of the Earthmother','Moonfury'],rn={'Improved Wrath':'Starlight Wrath','Improved Moonfire':'Moon and Stars'},
  new={'Bloom':(3,3,1,[]),'Lacerate':(2,4,1,['Savage Fury']),'Predatory Discipline':(2,4,1,[]),'Dreamstate':(1,6,5,[])},
  ch={'Heart of the Wild':(3,1,0),'Furor':(2,1,0),'Primal Bite':(2,7,0),'Shifting Power':(2,7,0),'Reflection':(3,2,0),'Subtlety':(3,3,0),'Improved Starfire':(1,4,2)},
  pre={'Primal Bite':['Leader of the Pack'],'Shifting Power':['Predatory Discipline'],'Vengeance':['Moon and Stars']}),
'MAGE':dict(rm=['Arcane Focus','Piercing Ice'],rn={'Improved Fireball':'Accelerant','Elemental Precision':'Precision'},new={},
  ch={'Precision':(3,1,3),'Arcane Resilience':(1,1,3),'Missile Barrage':(1,2,0),'Improved Fire Blast':(2,3,0),'Incineration':(2,1,5),'Critical Mass':(2,5,3)},pre={}),
'PALADIN':dict(rm=['Voice of Truth','Improved Seal of Fury','One-Handed Weapon Specialization','Instrument of Law'],rn={'Twist of Light':'Unsealed Wrath'},
  new={'Boundless Light':(1,5,1,[]),'Oath of Light':(1,4,1,[]),'Shieldsworn':(2,7,1,[]),'Stoicism':(2,5,1,[]),'Turn Evil':(3,5,1,[])},
  ch={'Divine Intellect':(2,1,0),'Unyielding Faith':(3,3,0),'Holy Conduit':(1,3,0),'Divine Favor':(1,3,0),'Divine Precision':(1,4,2),'Illumination':(1,3,0),'Purifying Power':(1,2,0),'Reverence':(1,2,2),'Spiritual Focus':(1,1,5),'Improved Seals':(1,2,5),
   'Anticipation':(2,4,0),'Holy Shield':(2,5,0),'Improved Hammer of Justice':(2,3,0),'Improved Righteous Fury':(2,4,0),'Sacred Duty':(2,2,0),"Templar's Bulwark":(2,3,0),'Toughness':(2,3,0),'Iron Creed':(2,6,3),'Shield Specialization':(2,3,2),
   'Champion of the Light':(3,6,5),'Conviction':(3,2,3),'Sanctified Judgement':(3,2,0),'Two-Handed Weapon Specialization':(3,4,0)},
  pre={'Divine Precision':[],'Holy Shield':[],'Swift Judgement':["Templar's Bulwark"],'Unsealed Wrath':['Repentance'],'Vengeance':['Seal of Command']}),
'ROGUE':dict(rm=['Murder','Improved Distract','Quietus','Cutthroat','Thousand Cuts'],rn={'Improved Eviscerate':'Coup de Grace','Improved Sinister Strike':'Efficient Strikes'},
  new={'Blood Splatter':(1,3,1,[]),'Composure':(2,3,2,[]),'Flash of Steel':(2,6,5,[]),'Quick Getaway':(3,4,2,[]),'Boot Knife':(3,6,5,[]),'Death Mark':(3,7,1,['Preparation'])},
  ch={'Improved Expose Armor':(1,2,0),'Mutilate':(1,7,0),'Relentless Strikes':(1,5,5),'Venom':(1,5,0),'Vigor':(1,3,0),'Lethality':(1,3,2),'Seal Fate':(1,6,3),
   'Aggression':(2,4,0),'Dual Wield Specialization':(2,5,2),'Improved Sprint':(2,2,0),'Weapon Expertise':(2,4,0),
   'Camouflage':(3,2,3),'Dirty Deeds':(3,2,0),'Elusiveness':(3,4,0),'Ghostly Strike':(3,4,0),'Heightened Senses':(3,5,0),'Opportunity':(3,1,5),'Premeditation':(3,3,0),'Serrated Blades':(3,3,0),'Setup':(3,1,0)},
  pre={'Adrenaline Rush':['Blade Flurry'],'Mutilate':['Venom'],'Venom':[],'Dual Wield Specialization':[],'Weapon Expertise':['Precision']}),
'SHAMAN':dict(rm=[],rn={'Lava Burst':'Call of Thunder','Elemental Mastery':'Lightning Mastery'},new={},ch={'Improved Ghost Wolf':(2,4,0)},pre={}),
'HUNTER':dict(rm=[],rn={},new={},ch={'Pathfinding':(1,3,0)},pre={}),
'PRIEST':dict(rm=[],rn={'Binding Heal':'Holy Binding'},new={},ch={},pre={}),
'WARLOCK':dict(rm=[],rn={},new={},ch={},pre={}),'WARRIOR':dict(rm=[],rn={},new={},ch={},pre={}),
}
def live(c):
    t,T=beta(c); h=CH[c]
    for n in h['rm']: del T[n]
    for a,b in h['rn'].items(): T[b]=T.pop(a)
    for v in T.values(): v['pre']=[h['rn'].get(p,p) for p in v['pre'] if h['rn'].get(p,p) in T]
    for n,(tr,r,m,p) in h['new'].items(): T[n]=dict(node=0,max=m,spell=0,tree=tr,row=r,pre=p)
    for n,(tr,r,m) in h['ch'].items(): T[n].update(tree=tr,row=r,max=m or T[n]['max'])
    for n,p in h['pre'].items(): T[n]['pre']=p
    return t,T
RESTO20="Heart of the Wild 5, Naturalist 5, Natural Shapeshifter 3, Furor 5, Shredding Attacks 3, Reflection 3, Feral Instinct 1"
ARC20="Wand Specialization 2, Arcane Resilience 3, Arcane Concentration 5, Arcane Subtlety 2, Magic Absorption 2, Improved Channeling 1, Arcane Meditation 3, Improved Channeling 2, Arcane Shielding 1"
COM20="Efficient Strikes 2, Coup de Grace 3, Precision 3, Deflection 3, Riposte 1, Puncturing Wounds 3, Weapon Expertise 2, Aggression 3"
# "Talent n": up to rank n
NEW={
('DRUID','feral'):"Ferocity 5, Furor 3, Feral Swiftness 2, Savage Fury 2, Sharpened Claws 2, Shredding Attacks 1, Predatory Discipline 1, Predatory Strikes 3, Blood Frenzy 1, Leader of the Pack 1, Blood Frenzy 2, Natural Instinct 2, Shredding Attacks 2, Rend and Tear 5, Shifting Power 1, "+RESTO20,
('DRUID','balance'):"Starlight Wrath 5, Moonglow 3, Nature's Majesty 2, Nature's Splendor 1, Moon and Stars 2, Nature's Reach 2, Insect Swarm 1, Improved Starfire 2, Vengeance 2, Nature's Grace 1, Eclipse 3, Vengeance 5, Improved Entangling Roots 3, Moonkin Form 1, Nature's Focus 5, Naturalist 5, Reflection 3, Gift of Nature 5, Bloom 1, Natural Shapeshifter 1",
('DRUID','restoration'):"Nature's Focus 5, Naturalist 5, Reflection 3, Bloom 1, Subtlety 1, Improved Rejuvenation 3, Swiftmend 1, Subtlety 2, Nature's Swiftness 1, Living Spirit 3, Tranquil Spirit 1, Improved Regrowth 5, Wild Growth 1, Starlight Wrath 5, Moonglow 3, Nature's Majesty 2, Nature's Splendor 1, Improved Entangling Roots 3, Genesis 5, Insect Swarm 1",
('MAGE','arcane'):"Improved Channeling 5, Arcane Concentration 5, Arcane Blast 1, Arcane Impact 3, Missile Barrage 1, Arcane Meditation 3, Arcane Wrath 1, Arcane Subtlety 1, Missile Barrage 2, Presence of Mind 1, Arcane Mind 5, Arcane Instability 3, Arcane Subtlety 2, Arcane Power 1, Improved Frostbolt 5, Improved Frost Nova 2, Permafrost 3, Frost Channeling 3, Precision 3, Ice Block 1, Arctic Reach 1, Ice Lance 1",
('MAGE','fire'):"Accelerant 5, Ignite 5, Pyroblast 1, Incineration 3, Impact 1, Master of Elements 3, Heating Up 1, Impact 2, Critical Mass 3, Blast Wave 1, Impact 3, Incineration 5, Fire Power 3, Combustion 1, "+ARC20,
('MAGE','frost'):"Improved Frostbolt 5, Ice Shards 5, Precision 3, Improved Frost Nova 2, Ice Block 1, Shatter 3, Permafrost 1, Cold Snap 1, Frost Channeling 3, Ice Lance 1, Winter's Chill 5, Ice Barrier 1, "+ARC20,
('PALADIN','holy'):"Spiritual Focus 5, Improved Seals 5, Reverence 2, Illumination 5, Divine Favor 1, Infusion of Light 2, Holy Shock 1, Healing Light 3, Holy Conduit 1, Holy Power 5, Light's Vigil 1, Benediction 5, Improved Judgement 2, Conviction 3, Seal of Command 1, Sanctified Judgement 3, Pursuit of Justice 2, Vindication 3, Unyielding Faith 1",
('PALADIN','protection'):"Redoubt 5, Precision 3, Sacred Duty 2, Shield Specialization 2, Templar's Bulwark 1, Toughness 2, Improved Righteous Fury 3, Swift Judgement 1, Anticipation 1, Holy Shield 1, Anticipation 5, Iron Creed 3, Toughness 4, Shieldsworn 1, Toughness 5, Improved Hammer of Justice 3, Reckoning 5, Guardian's Favor 1, Divine Strength 5, Improved Seals 5",
('PALADIN','retribution'):"Benediction 5, Improved Judgement 2, Conviction 3, Seal of Command 1, Sanctified Judgement 3, Vindication 1, Sacred Arbiter 1, Two-Handed Weapon Specialization 3, Vindication 2, Vengeance 3, Repentance 1, Vindication 3, Champion of the Light 5, Unsealed Wrath 1, Pursuit of Justice 2, Divine Strength 5, Improved Seals 5, Deflection 5, Eye for an Eye 2, Unyielding Faith 1",
('ROGUE','assassination'):"Malice 5, Ruthlessness 3, Remorseless Attacks 2, Lethality 2, Vigor 2, Blood Splatter 1, Cold Blood 1, Improved Poisons 4, Venom 1, Relentless Strikes 4, Seal Fate 3, Relentless Strikes 5, Improved Poisons 5, Mutilate 1, "+COM20,
('ROGUE','combat'):COM20+", Blade Flurry 1, Dual Wield Specialization 2, Hack and Slash 5, Flash of Steel 2, Adrenaline Rush 1, Malice 5, Ruthlessness 3, Remorseless Attacks 2, Lethality 2, Vigor 2, Blood Splatter 1, Improved Poisons 3, Improved Slice and Dice 2",
('ROGUE','subtlety'):"Opportunity 5, Camouflage 3, Dirty Deeds 2, Serrated Blades 3, Initiative 2, Ghostly Strike 1, Initiative 3, Improved Ambush 3, Hemorrhage 1, Preparation 1, Premeditation 1, Setup 2, Boot Knife 5, Death Mark 1, "+COM20,
('SHAMAN','enhancement'):"Thundering Strikes 5, Mental Dexterity 3, Improved Lightning Shield 3, Elemental Weapons 3, Shamanistic Focus 1, Flurry 5, Stormstrike 1, Mental Quickness 2, Improved Stormstrike 2, Maelstrom Weapon 5, Rage of the Farseer 1, Concussion 5, Reverberation 5, Elemental Focus 1, Call of Flame 3, Elemental Devastation 3, Elemental Alacrity 3",
}
# Ours: a druid who tanks while levelling. key, name, tree, order, why
NAME={('DRUID','feral'):'Feral: cat'}
EXTRA={'DRUID':[('bear','Feral: bear tank','Feral Combat',"Ferocity 5, Feral Swiftness 2, Feral Instinct 3, Savage Fury 2, Thick Hide 3, Lacerate 1, Predatory Strikes 3, Feral Charge 1, Leader of the Pack 1, Sharpened Claws 2, Blood Frenzy 2, Natural Reaction 5, Primal Bite 1, Heart of the Wild 5, Rend and Tear 5, Natural Instinct 2, Naturalist 5, Furor 3",
 {'Ferocity':'Ferocity first: Maul and Swipe cost less Rage.','Feral Instinct':'Feral Instinct makes Swipe hit harder: that holds a group.','Feral Swiftness':'Feral Swiftness: more dodge in every form, and a faster cat between quests.','Savage Fury':'Savage Fury: stronger Maul and Swipe, and it opens Lacerate.','Thick Hide':'Thick Hide: more armor as a bear.','Lacerate':'Lacerate: a bleed that holds one enemy on you.','Natural Reaction':'Natural Reaction: more dodge.','Primal Bite':'Primal Bite: your strongest hit for holding a boss.','Heart of the Wild':'Heart of the Wild: more Stamina as a bear.'}),
 # the published hybrid (Method and others); the order is ours, see hybrid.py
 ('both','Feral: bear and cat','Feral Combat',"Ferocity 5, Feral Swiftness 2, Feral Instinct 3, Savage Fury 2, Sharpened Claws 2, Feral Charge 1, Lacerate 1, Blood Frenzy 1, Predatory Strikes 3, Leader of the Pack 1, Natural Instinct 2, Thick Hide 2, Rend and Tear 5, Primal Bite 1, Heart of the Wild 5, Naturalist 5, Genesis 5, Nature's Reach 2, Nature's Majesty 2, Thick Hide 3",
 {'Ferocity':'Ferocity first: your attacks cost less in both forms.','Feral Swiftness':'Feral Swiftness: more dodge in every form, and a faster cat.','Feral Instinct':'Feral Instinct makes Swipe hit harder: that holds a group.','Thick Hide':'Thick Hide: more armor in both forms.','Savage Fury':'Savage Fury: stronger attacks in both forms, and it opens Lacerate.','Sharpened Claws':'Sharpened Claws: more critical hits in both forms.','Feral Charge':'Feral Charge: to the enemy at once, in both forms.','Lacerate':'Lacerate: a bleed that holds one enemy on you as a bear.','Rend and Tear':'Rend and Tear: you hit bleeding enemies harder in both forms.','Primal Bite':'Primal Bite: a strong hit as a bear.','Heart of the Wild':'Heart of the Wild: more Stamina as a bear, more Strength as a cat.'})]}
def builds(c):
    """key, tree name, number, [(talent, up to rank, why)], checked against the live tree's rules."""
    d=json.load(open(R+'talents/forever/%s.json'%c.lower(),encoding='utf8')); _,T=live(c); rn=CH[c]['rn']; out=[]
    gone=[x for x in CH[c]['rm']]+list(rn)+[n for n,(tr,r,m) in CH[c]['ch'].items()]
    for b in d['builds']+[dict(key=k,spec=s,name=n,order=o,why=w) for k,n,s,o,w in EXTRA.get(c,[])]:
        own='order' in b
        P=[] if own else next(v for v in b.values() if isinstance(v,list)); L=[]; why={}
        for p in P:
            n=rn.get(p['talent'],p['talent'])
            # a reason that speaks of something that changed is left out
            if p.get('note') and not any(g in p['note'] for g in gone) and not re.search(r'\b(last|next) \d+ points|capstone|completes the|remaining \d+|Leftover',p['note']): why.setdefault(n,p['note'])
            if L and L[-1][0]==n: L[-1][1]=p['rank']
            else: L.append([n,p['rank']])
        if own: why=dict(b['why']); L=[[x.rsplit(' ',1)[0],int(x.rsplit(' ',1)[1])] for x in b['order'].split(', ')]
        if (c,b['key']) in NEW: L=[[x.rsplit(' ',1)[0],int(x.rsplit(' ',1)[1])] for x in NEW[c,b['key']].split(', ')]
        have={}; col={1:0,2:0,3:0}
        for n,to in L:
            t=T[n]; assert have.get(n,0)<to<=t['max'],(c,b['key'],n,to,t['max'])
            assert col[t['tree']]>=5*(t['row']-1),(c,b['key'],n,'row',t['row'],'points',col[t['tree']])
            assert not t['pre'] or any(have.get(p,0)>=T[p]['max'] for p in t['pre']),(c,b['key'],n,'needs',t['pre'])
            col[t['tree']]+=to-have.get(n,0); have[n]=to
        assert sum(have.values())==51,(c,b['key'],sum(have.values()))
        out.append((b['key'],b.get('name') if own else NAME.get((c,b['key']),b['spec']),d['order'].index(b['spec'])+1,[(n,to,why.pop(n,'')) for n,to in L],col))
    return out
if __name__=='__main__':
    for c in CH:
        for b in builds(c): print(c,b[0],'/'.join(str(b[4][i]) for i in(1,2,3)),[ (n,w) for n,to,w in b[3] if w][:3] if (c,b[0]) in NEW else 'as before')

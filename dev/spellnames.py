"""/tmp/spellnames.json, the names of the old spells by number, from classic-db (see drops.py for the file). For guides.py."""
import re,json
sql=open('/home/claude/cm/d/c.sql',encoding='utf8',errors='replace').read(); sql=sql[sql.index('CREATE TABLE `spell_template`'):]
name={}; tok=re.compile(r"'((?:[^'\\]|\\.)*)'|([^,()']+)|([(),])")
for m in re.finditer(r'INSERT INTO `spell_template` [^\n]*?VALUES\s*',sql):
    row=None
    for t in tok.finditer(sql,m.end(),sql.index(';\n',m.end())):
        if t[3]=='(': row=[]
        elif t[3]==')':
            if row and len(row)>119 and row[0].strip().isdigit(): name[int(row[0])]=row[119].replace("\\'","'")
            row=[]
        elif t[3] is None and row is not None: row.append(t[1] if t[1] is not None else t[2])
json.dump(name,open('/tmp/spellnames.json','w')); print(len(name))

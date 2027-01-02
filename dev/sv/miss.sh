#!/usr/bin/env bash
# Runs every test in a copy and lists the texts on screen that have no Swedish.
rm -rf /tmp/svb /tmp/miss.txt; cp -r /home/claude/build /tmp/svb; cd /tmp/svb; rm -f *.zip
sed -i 's#/home/claude/build#/tmp/svb#g' *.py sv/*.py
cat >> /tmp/miss.lua <<'L'
L
for a in Pathlight Lootlight Professionlight Talentlight Encounterlight Combolight AnsheUI Friendlight Threatlight Baglight; do cat >> $a/Menu.lua <<'L'
do
	local T, on = ns.T, {}
	M.miss = function(s) if not on[s] then on[s] = true; local f = io.open("/tmp/miss.txt", "a"); f:write(ADDONNAME .. "\t" .. s .. "\n"); f:close() end end
	do local f = io.open("/tmp/svb/ADDON0/Svenska.lua"); ns.SvText = f:read("*a"):match("%[==%[\n(.-)%]==%]"); f:close() end
	function ns.T(s) local was = M.sv; M.sv = true; local ok, e = pcall(T, s); M.sv = was; if not ok then local f = io.open("/tmp/miss.txt", "a"); f:write("ERROR\t" .. tostring(e) .. "\n"); f:close() end return s end
end
L
sed -i "s/ADDONNAME/\"$a\"/; s/ADDON0/$a/" $a/Menu.lua; done
ls *_test.py | xargs -P 5 -I{} sh -c 'timeout 280 python3 {} >/tmp/{}.svlog 2>&1 && echo ok || echo FAIL {}' | sort | uniq -c
sort /tmp/miss.txt | uniq -c | sort -rn > /tmp/miss.sorted; wc -l /tmp/miss.sorted
python3 sv/show.py

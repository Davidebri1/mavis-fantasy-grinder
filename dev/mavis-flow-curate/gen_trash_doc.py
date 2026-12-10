import json, os, re, sys
W = sys.argv[1]
dupe = json.load(open(os.path.join(W,'dupe-names.json'), encoding='utf-8'))
groups = dupe['groups']

def penalty(n):
    p = 0
    base = os.path.splitext(n)[0]
    p += 12 * len(re.findall(r'- Copy', base))
    p += 6 * len(re.findall(r'\(\d+\)', base))
    p += 3 * base.count(' - ')
    return p

L = []
A = L.append
A('# mavis - Trash proposal: Flow project d2402eb2')
A('')
A('Nothing below has been deleted. Every item is a PROPOSAL and stays recoverable in Trash.')
A('Permanent deletion is not used anywhere in this run.')
A('')
A('## A. Mis-typed order artefact')
A('')
A('| Asset | Why | Action |')
A('|---|---|---|')
A('| Organizing media assets in project | Created by accident when the work order was typed into the create-mode box instead of the Flow Agent field. It is a stray generation, not library content. | Trash |')
A('| Organizing media assets in project (second copy) | Same stray generation, duplicate tile. | Trash |')
A('')
A('## B. Filename duplicate groups across the upload library')
A('')
A('Keeper rule: within each group keep the file whose name carries no Copy / (1) / (2) marker. Every other member of the group goes to Trash.')
A('')
A('| # | Keep | Move to Trash |')
A('|---|---|---|')
total_trash = 0
for i, g in enumerate(groups, 1):
    scored = sorted(g, key=lambda n: (penalty(n), len(n), n.lower()))
    keep = scored[0]
    drop = scored[1:]
    total_trash += len(drop)
    A('| ' + str(i) + ' | ' + keep + ' | ' + '<br>'.join(drop) + ' |')
A('')
A('**Total: ' + str(len(groups)) + ' groups, ' + str(total_trash) + ' files proposed for Trash, ' + str(len(groups)) + ' keepers.**')
A('')
A('### Note on verification')
A('')
A('These groups come from filename normalisation. That is reliable for the Copy / (1) / (2) pattern but it is a')
A('NAME match, not a CONTENT match - (1) and (2) of the same photo can be different crops rather than')
A('byte-identical files. The content-level check (exact hash plus perceptual hash over the downloaded')
A('renditions) is the next pass and will confirm or correct each keeper before anything is moved.')
A('')
A('Nothing will be moved until this list is approved.')
open(os.path.join(W,'docs','TRASH_PROPOSAL.md'),'w',encoding='utf-8').write(chr(10).join(L) + chr(10))
json.dump({'groups': groups, 'total_trash': total_trash}, open(os.path.join(W,'docs','trash-proposal.json'),'w',encoding='utf-8'), indent=1)
print('groups', len(groups), 'trash', total_trash)
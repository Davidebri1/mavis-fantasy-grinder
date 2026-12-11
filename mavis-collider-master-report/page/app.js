/* mavis-collider-master-report - rendering (v2: design review, repository-level answer) */
var D = window.DATA, BR = window.BRANCHES, CF = window.CONFLICTS;

/* the thirteen captured builds, judged on the capture only */
var JUDGED = [
 {b:'collider-build-unified-7423', s:'unified-7423-405.jpg', u:'https://collider-build-unified-7423.pages.dev/',
  repo:'collider_unified_7423', br:'feature/mavis-memex-dropin', cm:'c9c7cc7', tree:'C:\\Users\\D\\Documents\\collider_unified_7423',
  d:16, a:23, i:20, c:21,
  shows:'The only capture with a mode switch (3/5 - 3D Map | Side-by-Side) and a Split rail: a comparison workspace over a photograph, not a single model list.',
  bad:'The top banner truncates to "Marketing Kick...", and the row of +model chips between the model list and the composer reads as clutter.'},
 {b:'collider-build-home-consensus-vote', s:'home-consensus-vote-405.jpg', u:'https://collider-build-home-consensus-vote.pages.dev/',
  repo:'Davidebri1/collider-flutter-claude', br:'feat/home-consensus-voting-20261210', cm:'beef011', tree:'C:\\Users\\D\\Documents\\collider_flutter_ARGON_8474',
  d:13, a:20, i:19, c:16,
  shows:'The only screen where the consensus verdict (3/5), the model chips and the reasoning level (Thinking-High) all reach the composer.',
  bad:'The same paragraph is rendered twice on the consensus card, and the speaker button floats with no container.'},
 {b:'collider-build-glm533', s:'glm533-405.jpg', u:'https://collider-build-glm533.pages.dev/',
  repo:'Davidebri1/glm533flash-collider', br:'feature/mavis-memex-dropin', cm:'cdb8a92', tree:'C:\\Users\\D\\Documents\\glm533flash-collider',
  d:23, a:22, i:8, c:12,
  shows:'The only build with a standard labelled tab bar (Home / Apps / Settings) and a handled empty state ("Ask a question to see the responses").',
  bad:'Nothing else is on screen - no consensus, no market, no settings sheet behind the bar.'},
 {b:'collider-build-crouton-alpha', s:'crouton-alpha-405.jpg', u:'https://collider-build-crouton-alpha.pages.dev/',
  repo:'Davidebri1/collider-flutter-claude', br:'feature/mavis-memex-dropin', cm:'77795de', tree:'C:\\Users\\D\\Documents\\collider_crouton_alpha',
  d:14, a:21, i:12, c:15,
  shows:'The only full-bleed wallpaper with a media transport bar over it, and a "Select models to begin" empty state that says what to do next.',
  bad:'The bright band of the nebula washes out the disabled "Nemotron 3 Ultra" row, the rail is clipped by the left edge, and the model panel floats with no dismiss.'},
 {b:'collider-8474', s:'8474-405.jpg', u:'https://collider-8474.pages.dev/',
  repo:'Davidebri1/collider-flutter-claude', br:'session-8492-hydrogen-high', cm:'1d63180', tree:'C:\\Users\\D\\Documents\\collider_flutter_ARGON_8474',
  d:16, a:19, i:10, c:16,
  shows:'Model rows with a green selected state and a per-row chevron - the clearest selection design in the set.',
  bad:'The wallpaper is letterboxed: it fills a band in the middle with a hard seam at the top.'},
 {b:'collider-convene-8474', s:'convene-8474-405.jpg', u:'https://collider-convene-8474.pages.dev/',
  repo:'Davidebri1/collider-flutter-claude', br:'branch not recorded (deploy commit ee7d291)', cm:'ee7d291', tree:'C:\\Users\\D\\Documents\\collider_flutter_ARGON_8474',
  d:17, a:17, i:10, c:16,
  shows:'The same model list on a clean ground: the letterbox seam is gone, so the glass card reads cleanly.',
  bad:'The wallpaper is gone with it, and that wallpaper is the product itself.'},
 {b:'collider-build-source-main', s:'source-main-405.jpg', u:'https://collider-build-source-main.pages.dev/',
  repo:'Davidebri1/collider-source', br:'main', cm:'1ad6a2c (build from 902ed44)', tree:'C:\\Users\\D\\Documents\\collider-source-Mimo',
  d:13, a:18, i:10, c:12,
  shows:'The market model picker over a blurred wallscape, with Attach / Web / Research / Private chips and a New / Local / Global / Roundup rail.',
  bad:'No header, no visible selected state on any model row, the rail is clipped by the left edge, and two round buttons sit alone in dead space.'},
 {b:'collider-build-mavis-cloud', s:'mavis-cloud-405.jpg', u:'https://collider-build-mavis-cloud.pages.dev/',
  repo:'Davidebri1/collider-source (clone)', br:'main', cm:'b0301e6', tree:'C:\\Users\\D\\Documents\\mavis-flutter-app-cloud-workspace-2026-12-07\\mavis',
  d:13, a:18, i:10, c:12,
  shows:'The same picker screen as source-main - a 26,541 byte capture against 26,587 bytes. The cloud workspace is a clone of the same upstream, so it shows the same screen.',
  bad:'Same defects as source-main, and the clone has no memex on disk.'},
 {b:'collider-build-claude-20261020', s:'claude-20261020-405.jpg', u:'https://collider-build-claude-20261020.pages.dev/',
  repo:'Davidebri1/collider-flutter-claude', br:'feature/mavis-memex-dropin', cm:'173d624', tree:'C:\\Users\\D\\Documents\\collider_flutter_CLAUDE_20261020',
  d:14, a:13, i:8, c:8,
  shows:'One instruction card with a 3/3 badge - the app showing a QA note as its own content.',
  bad:'Two thirds of the screen is empty, there is no wallpaper, and the content is a review instruction rather than product content.'},
 {b:'collider-build-argon-6420', s:'argon-6420-405.jpg', u:'https://collider-build-argon-6420.pages.dev/',
  repo:'Davidebri1/collider_flutter_ARGON_6420', br:'feature/mavis-memex-dropin', cm:'62d2a35', tree:'C:\\Users\\D\\Documents\\collider_flutter_ARGON_6420',
  d:13, a:15, i:6, c:7,
  shows:'A device mockup rather than a live screen: rail, composer and three coloured buttons over a wallpaper.',
  bad:'Almost nothing is on screen, and the three bottom buttons are unrelated clip-art icons.'},
 {b:'collider-build-mavis-6420', s:'mavis-6420-405.jpg', u:'https://collider-build-mavis-6420.pages.dev/',
  repo:'mavis-collider-6420 (artifacts tree)', br:'hydrogen-6426', cm:'fbbfd57', tree:'C:\\Users\\D\\Documents\\collider_flutter_ARGON_8474\\artifacts\\mavis-collider-6420',
  d:12, a:15, i:6, c:6,
  shows:'A device mockup: rail, composer and three icons over a photograph.',
  bad:'Nothing beyond the composer is built, and the mockup frame is part of the picture, not the app.'},
 {b:'collider-build-highlight-4193', s:'highlight-4193-405.jpg', u:'https://collider-build-highlight-4193.pages.dev/',
  repo:'Davidebri1/collider-flutter-claude', br:'session-41924-argon-high', cm:'f6a8162', tree:'C:\\Users\\D\\Documents\\collider_flutter_OCT25_HIGHLIGHT_41923',
  d:13, a:12, i:9, c:5,
  shows:'An image placeholder sitting in the middle of the screen: a wallpaper that did not load.',
  bad:'A broken asset is visible in the live screen, and the card floats detached from it.'},
 {b:'collider-6420', s:'6420-8437-405.jpg', u:'https://collider-6420.pages.dev/',
  repo:'Davidebri1/collider-flutter-claude', br:'session-8437', cm:'fdf50e6', tree:'C:\\Users\\D\\Documents\\collider_flutter_ARGON_8474',
  d:12, a:14, i:6, c:6,
  shows:'A device mockup: rail, composer and three icons over a space photograph.',
  bad:'Nothing beyond the composer is built; the preview also points at a different repository.'}
];

/* project level roll-up: repository @ branch, the folder to work in, and why */
var ROLLUP = [
 {p:'Davidebri1/collider-flutter-claude @ feat/home-consensus-voting-20261210', s:68, b:'collider-build-home-consensus-vote',
  f:'C:\\Users\\D\\Documents\\collider_flutter_ARGON_8474',
  why:'Holds the branch locally, working copy clean (0 uncommitted), 143 lib files - the most complete copy of the repository - and its checked-out commit is 7 commits from the voting branch. The other two trees that carry the branch are dirtier (30 uncommitted files) or older (03-12 review snapshot).'},
 {p:'collider_unified_7423 @ feature/mavis-memex-dropin', s:80, b:'collider-build-unified-7423',
  f:'C:\\Users\\D\\Documents\\collider_unified_7423',
  why:'The best screen in the set and a complete tree (125 lib files), but it has no remote at all, so it cannot be the shared master. Treat it as the design reference: carry its consensus sheet, its mode switch and its Split rail into the master.'},
 {p:'Davidebri1/glm533flash-collider @ feature/mavis-memex-dropin', s:65, b:'collider-build-glm533',
  f:'C:\\Users\\D\\Documents\\glm533flash-collider',
  why:'The only build with a standard labelled tab bar and a handled empty state. Both are worth carrying into the master; the tree itself has no market, consensus or settings surface.'},
 {p:'Davidebri1/collider-flutter-claude @ session-8492-hydrogen-high', s:61, b:'collider-8474',
  f:'C:\\Users\\D\\Documents\\collider_flutter_ARGON_8474',
  why:'The clearest model-selection design (green selected states, per-row chevrons), but the wallpaper is letterboxed into a band and there is no consensus on screen.'},
 {p:'Davidebri1/collider-source @ main', s:53, b:'collider-build-source-main',
  f:'C:\\Users\\D\\Documents\\mavis-flutter-app-cloud-workspace-2026-12-07\\mavis',
  why:'The most complete local copy of this repository (159 lib files, clean) and the one whose own origin/main matches its checkout. It still needs a fetch - its origin/main is 11 hours behind the upstream - and it carries no memex. The collider-source-Mimo folder is 175 commits behind origin/main, and .mavis-review/source-main is a review clone.'},
 {p:'Davidebri1/collider_flutter_ARGON_6420 @ feature/mavis-memex-dropin', s:41, b:'collider-build-argon-6420',
  f:'C:\\Users\\D\\Documents\\collider_flutter_ARGON_6420',
  why:'The tree has the market and memex in place, but the screen is a device mockup with almost nothing built, and the working copy has 6 uncommitted files.'}
];

function el(tag, cls, txt){ var e = document.createElement(tag); if (cls) e.className = cls; if (txt !== undefined && txt !== null) e.textContent = txt; return e; }
function td(cls, txt){ return el('td', cls, txt); }
function th(txt, cls){ return el('th', cls, txt); }
function link(url, label){ var a = el('a', null, label || url); a.href = url; a.target = '_blank'; a.rel = 'noopener'; return a; }
function total(j){ return j.d + j.a + j.i + j.c; }
function bar(v){ var b = el('div','bar'); var i = document.createElement('i'); i.style.width = Math.max(2, v) + '%'; b.appendChild(i); return b; }

document.getElementById('stamp').textContent = D.generated;
var gitTrees = D.candidates.filter(function(c){ return c.git; }).length;
var chips = [
  '65 folders inventoried',
  '13 builds judged on the captures',
  '4 projects with no build - not judged',
  '292 commits on 2026-12-10',
  '259 branch records',
  '126 merge conflicts',
  'nothing changed, merged or deployed'
];
var ul = document.getElementById('chips');
for (var i = 0; i < chips.length; i++) ul.appendChild(el('li', null, chips[i]));

/* ---------- Table 1a: the design review ---------- */
var jt = document.getElementById('judged');
var jh = document.createElement('thead');
var jhr = document.createElement('tr');
['Capture','Build','Project (repository @ branch)','Design','Aesthetics','Integration','Completeness','Total','What this capture shows that the others do not','What is wrong with it'].forEach(function(h, ix){ jhr.appendChild(th(h, ix === 0 ? 'sticky' : null)); });
jh.appendChild(jhr); jt.appendChild(jh);
var jtb = document.createElement('tbody');
JUDGED.forEach(function(j){
  var tr = document.createElement('tr');
  var c0 = td('sticky');
  var im = document.createElement('img');
  im.className = 'shot'; im.src = 'shots/' + j.s; im.alt = 'phone capture of ' + j.b; im.loading = 'lazy';
  c0.appendChild(im);
  c0.appendChild(el('span','tname', j.b.replace('collider-build-','')));
  tr.appendChild(c0);
  var c1 = td(null);
  c1.appendChild(link(j.u, 'open'));
  c1.appendChild(el('div','faint mono', j.cm));
  tr.appendChild(c1);
  var c2 = td(null);
  c2.appendChild(el('span','tname', j.repo));
  c2.appendChild(el('div','mono gold', j.br));
  c2.appendChild(el('div','faint mono', j.tree));
  tr.appendChild(c2);
  tr.appendChild(td('mono', j.d));
  tr.appendChild(td('mono', j.a));
  tr.appendChild(td('mono', j.i));
  tr.appendChild(td('mono', j.c));
  var c7 = td(null);
  c7.appendChild(el('div','mono', String(total(j))));
  c7.appendChild(bar(total(j)));
  tr.appendChild(c7);
  tr.appendChild(td(null, j.shows));
  tr.appendChild(td('dim', j.bad));
  jtb.appendChild(tr);
});
jt.appendChild(jtb);

/* ---------- Table 1b: the tree inventory ---------- */
function flag(on, label){ return el('span', 'flag ' + (on ? 'on' : 'off'), label); }
function featureChips(c){
  var box = document.createElement('div');
  box.appendChild(flag(c.prem, 'market'));
  box.appendChild(flag(c.memex, 'memex'));
  box.appendChild(flag(c.wall > 0, 'wallpaper'));
  box.appendChild(flag(c.home > 0, 'voting'));
  box.appendChild(flag(c.cons > 0, 'consensus'));
  box.appendChild(flag(c.popup, 'popup'));
  return box;
}
var inv = document.getElementById('inv');
var ih = document.createElement('thead');
var ihr = document.createElement('tr');
['Tree','Remote and default branch','Last commit','Features in the tree','Test files / cases (state only)','Uncommitted','Build','12-10 on default','Judged?'].forEach(function(h, ix){ ihr.appendChild(th(h, ix === 0 ? 'sticky' : null)); });
ih.appendChild(ihr); inv.appendChild(ih);
var itb = document.createElement('tbody');
var invRows = D.candidates.slice().sort(function(a,b){ if (a.git !== b.git) return a.git ? -1 : 1; return a.tree < b.tree ? -1 : 1; });
invRows.forEach(function(c){
  var tr = document.createElement('tr');
  var c0 = td('sticky');
  c0.appendChild(el('span','tname', c.tree));
  c0.appendChild(el('span','tpath', c.path || ''));
  tr.appendChild(c0);
  var c1 = td(null);
  c1.appendChild(el('div','mono', c.remote || 'no remote'));
  c1.appendChild(el('div', 'dim', (c.def || 'no default branch') + (c.defRemoteHead ? ' @ ' + c.defRemoteHead : (c.defHead ? ' @ ' + c.defHead : ''))));
  c1.appendChild(el('div','faint', c.defRemoteWhen || c.defWhen || ''));
  tr.appendChild(c1);
  var c2 = td(null);
  c2.appendChild(el('div','mono', c.when || 'no commits'));
  c2.appendChild(el('div','faint', c.who || ''));
  tr.appendChild(c2);
  var c3 = td(null); c3.appendChild(featureChips(c)); tr.appendChild(c3);
  tr.appendChild(td('mono', c.testFiles + ' / ' + c.testCases));
  tr.appendChild(td('mono', c.dirty === '' || c.dirty === null ? '-' : String(c.dirty)));
  var c6 = td(null);
  if (c.build) { c6.appendChild(link(c.url, c.build.replace('collider-build-',''))); } else { c6.appendChild(el('span','faint','no hosted build')); }
  tr.appendChild(c6);
  tr.appendChild(td('mono', c.c1210 ? (c.onDefault + ' of ' + c.c1210) : '-'));
  var c8 = td(null);
  if (c.shot) { c8.appendChild(el('span','flag on','judged')); } else { c8.appendChild(el('span','flag off','not judged')); }
  tr.appendChild(c8);
  itb.appendChild(tr);
});
inv.appendChild(itb);

/* ---------- the other folders ---------- */
var others = D.candidates.filter(function(c){ return !c.git; });
var a = [], b = [];
others.forEach(function(c){
  var hasContent = c.prem || c.memex || c.wall > 0 || c.cons > 0 || c.testFiles > 0;
  (hasContent ? a : b).push(c.tree);
});
function fillList(id, arr){ var u2 = document.getElementById(id); arr.sort(); arr.forEach(function(n){ u2.appendChild(el('li', null, n)); }); }
fillList('otherA', a);
fillList('otherB', b);

/* ---------- Table 2: the ledger (unchanged) ---------- */
var byUp = {};
D.ledger.forEach(function(r){ if (!byUp[r.up]) byUp[r.up] = []; byUp[r.up].push(r); });
var upNames = Object.keys(byUp).sort(function(x, y){ return byUp[y].length - byUp[x].length; });
var ledgerBox = document.getElementById('ledger');
function depCell(dep){
  var box = document.createElement('div');
  var urls = String(dep).split(' | ').filter(function(x){ return x && x.indexOf('http') === 0; });
  if (!urls.length){ box.appendChild(el('span','faint','no hosted build')); return box; }
  box.appendChild(link(urls[0], urls[0].replace('https://','').replace('.pages.dev/','')));
  if (urls.length > 1) box.appendChild(el('div','faint', '+' + (urls.length - 1) + ' more build' + (urls.length > 2 ? 's' : '')));
  return box;
}
upNames.forEach(function(up, ix){
  var rows = byUp[up];
  var onDef = rows.filter(function(r){ return r.onDef === 'yes'; }).length;
  var det = document.createElement('details');
  if (ix < 2) det.setAttribute('open','open');
  var sum = document.createElement('summary');
  sum.appendChild(el('span', null, up));
  sum.appendChild(el('span','mono dim', rows.length + ' commits · ' + onDef + ' on the default branch'));
  det.appendChild(sum);
  var body = el('div','dbody');
  var sc = el('div','scroll');
  var tb = document.createElement('table'); tb.className = 'tb';
  var thd = document.createElement('thead'); var hr = document.createElement('tr');
  ['Commit','Time','Author','What it changed','Branches','On default?','Trees','Shows at'].forEach(function(h){ hr.appendChild(th(h)); });
  thd.appendChild(hr); tb.appendChild(thd);
  var tbody2 = document.createElement('tbody');
  rows.sort(function(a2,b2){ return a2.when < b2.when ? 1 : -1; }).forEach(function(r){
    var tr = document.createElement('tr');
    tr.appendChild(td('mono gold', r.sha.slice(0,7)));
    tr.appendChild(td('mono', r.when));
    tr.appendChild(td(null, r.who));
    tr.appendChild(td(null, r.subj));
    tr.appendChild(td('mono', r.brs + (r.brList ? ' · ' + r.brList : '')));
    var od = td(null);
    od.appendChild(el('span','flag ' + (r.onDef === 'yes' ? 'on' : 'off'), r.onDef === 'yes' ? 'yes' : 'no'));
    tr.appendChild(od);
    tr.appendChild(td('mono', r.trs));
    tr.appendChild(td(null, depCell(r.dep)));
    tbody2.appendChild(tr);
  });
  tb.appendChild(tbody2); sc.appendChild(tb); body.appendChild(sc); det.appendChild(body);
  ledgerBox.appendChild(det);
});

/* ---------- hosted builds (unchanged) ---------- */
var BUILDS = [
  {n:'collider-build-source-main', u:'https://collider-build-source-main.pages.dev/', b:'main', s:'902ed44', w:'57 min before this report', t:'collider-source-Mimo', note:'deployed from the collider-source repository itself - the newest commit of the day'},
  {n:'collider-build-home-consensus-vote', u:'https://collider-build-home-consensus-vote.pages.dev/', b:'home-consensus-vote', s:'beef011', w:'13 h', t:'collider_flutter_ARGON_8474', note:'the Home + Consensus voting redesign + settings popup'},
  {n:'collider-build-argon-6420', u:'https://collider-build-argon-6420.pages.dev/', b:'main', s:'6b732cb', w:'1 h', t:'collider_flutter_ARGON_6420', note:'premium theme market verified working'},
  {n:'collider-build-claude-20261020', u:'https://collider-build-claude-20261020.pages.dev/', b:'main', s:'6b732cb', w:'1 h', t:'collider_flutter_CLAUDE_20261020', note:''},
  {n:'collider-build-crouton-alpha', u:'https://collider-build-crouton-alpha.pages.dev/', b:'main', s:'6b732cb', w:'1 h', t:'collider_crouton_alpha', note:''},
  {n:'collider-build-highlight-4193', u:'https://collider-build-highlight-4193.pages.dev/', b:'main', s:'6b732cb', w:'1 h', t:'collider_flutter_OCT25_HIGHLIGHT_41923', note:'ships a baked /api/themes catalogue'},
  {n:'collider-build-unified-7423', u:'https://collider-build-unified-7423.pages.dev/', b:'main', s:'6b732cb', w:'1 h', t:'collider_unified_7423', note:''},
  {n:'collider-build-mavis-6420', u:'https://collider-build-mavis-6420.pages.dev/', b:'main', s:'6b732cb', w:'1 h', t:'mavis-collider-6420', note:''},
  {n:'collider-build-mavis-cloud', u:'https://collider-build-mavis-cloud.pages.dev/', b:'main', s:'6b732cb', w:'1 h', t:'mavis (cloud workspace)', note:''},
  {n:'collider-build-glm533', u:'https://collider-build-glm533.pages.dev/', b:'main', s:'6b732cb', w:'1 h', t:'glm533flash-collider', note:''},
  {n:'collider-build-compare', u:'https://collider-build-compare.pages.dev/', b:'main', s:'84c7d49', w:'6 h', t:'the comparison page', note:'the previous deliverable, this report replaces it'},
  {n:'collider-8474', u:'https://collider-8474.pages.dev/', b:'session-8492-hydrogen-high', s:'1d63180', w:'1 week', t:'collider_flutter_ARGON_8474', note:'preview deployment'},
  {n:'collider-6420', u:'https://collider-6420.pages.dev/', b:'session-8437', s:'fdf50e6', w:'1 h', t:'collider_flutter_ARGON_8474', note:'preview deployment'},
  {n:'collider-convene-8474', u:'https://collider-convene-8474.pages.dev/', b:'main', s:'ee7d291', w:'1 week', t:'collider_flutter_ARGON_8474', note:''}
];
var bt = document.getElementById('builds');
var bh = document.createElement('thead'); var bhr = document.createElement('tr');
['Build','Pages branch','Deploy source','Deployed','Built from','Note'].forEach(function(h){ bhr.appendChild(th(h)); });
bh.appendChild(bhr); bt.appendChild(bh);
var btb = document.createElement('tbody');
BUILDS.forEach(function(x){
  var tr = document.createElement('tr');
  var c = td(null); c.appendChild(link(x.u, x.n)); tr.appendChild(c);
  tr.appendChild(td('mono', x.b));
  tr.appendChild(td('mono', x.s));
  tr.appendChild(td(null, x.w));
  tr.appendChild(td(null, x.t));
  tr.appendChild(td('dim', x.note));
  btb.appendChild(tr);
});
bt.appendChild(btb);

/* ---------- branch records (unchanged) ---------- */
var byRepo = {};
BR.forEach(function(r){ if (!byRepo[r.repo]) byRepo[r.repo] = []; byRepo[r.repo].push(r); });
var repoNames = Object.keys(byRepo).sort(function(x, y){ return byRepo[y].length - byRepo[x].length; });
var brBox = document.getElementById('branches');
repoNames.forEach(function(repo){
  var rows = byRepo[repo];
  var merged = rows.filter(function(r){ return String(r.merged).indexOf('yes') === 0; }).length;
  var conflicts = rows.filter(function(r){ return String(r.merged).indexOf('merge conflict') >= 0; }).length;
  var det = document.createElement('details');
  var sum = document.createElement('summary');
  sum.appendChild(el('span', null, repo));
  sum.appendChild(el('span','mono dim', rows.length + ' branches · ' + merged + ' merged · ' + conflicts + ' conflicting'));
  det.appendChild(sum);
  var body = el('div','dbody'); var sc = el('div','scroll');
  var tb = document.createElement('table'); tb.className = 'tb';
  var h2 = document.createElement('thead'); var hr2 = document.createElement('tr');
  ['Branch','What was committed','Pushed where','Merged','What is left','State'].forEach(function(h){ hr2.appendChild(th(h)); });
  h2.appendChild(hr2); tb.appendChild(h2);
  var body2 = document.createElement('tbody');
  rows.forEach(function(r){
    var tr = document.createElement('tr');
    tr.appendChild(td('mono', r.branch));
    tr.appendChild(td(null, r.what));
    tr.appendChild(td('mono', r.pushed));
    var mc = td(null);
    var isMerged = String(r.merged).indexOf('yes') === 0;
    mc.appendChild(el('span','flag ' + (isMerged ? 'on' : 'off'), isMerged ? 'merged' : (String(r.merged).indexOf('merge conflict') >= 0 ? 'conflict' : 'not merged')));
    tr.appendChild(mc);
    tr.appendChild(td('dim', r.left));
    tr.appendChild(td('dim', r.state));
    body2.appendChild(tr);
  });
  tb.appendChild(body2); sc.appendChild(tb); body.appendChild(sc); det.appendChild(body);
  brBox.appendChild(det);
});

/* ---------- Table 3: the numbers (unchanged) ---------- */
var NUMBERS = [
  {n:'90', w:'commits on 2026-12-10', how:'70 distinct commit ids in the sweep results and the final-commit logs, plus 18 named only in the closeout table, plus 2 commits that stayed local', check:'88 distinct ids in the table and the logs together, plus the 2 local-only ones. 60 ids appear in both sets, 10 only in the logs.'},
  {n:'70', w:'branches pushed and in sync', how:'the 70 rows of the closeout table whose state reads "pushed, in sync with remote"', check:'the other 189 rows read: 147 branch name exists on remote, 25 remote ahead of local tip, 15 not on any remote, 1 local ahead of remote tip, 1 published under a distinct branch name.'},
  {n:'10', w:'merges', how:'the union of the 9 "merged" results in the merge log and the 9 "merged = yes" rows in the table', check:'10 distinct repository::branch pairs: collider_commandcode::feature/mavis-memex-dropin, collider_flutter_ARGON_6420::feature/mavis-memex-dropin-mavis-collider-6420, collider_flutter_CLAUDE_20261020::feature/mavis-memex-dropin, collider_flutter_CLAUDE_20261020::feature/mavis-memex-dropin-collider-flutter-claude-20261020, collider-source-Mimo::closeout/20261210-collider-source-main-preserved, collider-source-Mimo::fix/premium-market-phone-layout, glm533flash-collider::feature/mavis-memex-dropin, gtoons::session-6612-m20-560-cards-polish-cert, mavis-outlier::feature/flow-collider-themes-batch1, mavis-outlier::feature/mavis-collider-pages-deploy.'},
  {n:'126', w:'pushed but not merged', how:'109 branch-versus-default conflicts plus 17 branches whose remote default was never merged in', check:'by repository: ARGON_8474 27, collider-source-Mimo 16, CLAUDE ARGON 13, ARGON_8474_CROUTON_ALPHA 9, crouton_alpha 9, DFS Github 7, ARGON_6420 5, live-models-consensus 3, DEEPSEEK 3, The_Seer 3, and 8 repositories with 1 or 2 each.'}
];
var nt = document.getElementById('numbers');
var nh = document.createElement('thead'); var nhr = document.createElement('tr');
['Number','What it counts','Where it comes from','Cross-check'].forEach(function(h){ nhr.appendChild(th(h)); });
nh.appendChild(nhr); nt.appendChild(nh);
var ntb = document.createElement('tbody');
NUMBERS.forEach(function(x){
  var tr = document.createElement('tr');
  var c = td('mono gold');
  var big = el('div', null, x.n); big.style.fontSize = '19px'; c.appendChild(big);
  tr.appendChild(c);
  tr.appendChild(td(null, x.w));
  tr.appendChild(td(null, x.how));
  tr.appendChild(td('dim', x.check));
  ntb.appendChild(tr);
});
nt.appendChild(ntb);

var HOT = [
  ['lib/main.dart', 73], ['lib/features/smartgen/memex_pane.dart', 33],
  ['lib/features/market/screens/market_screen.dart', 19],
  ['lib/features/files/screens/files_screen.dart', 18],
  ['lib/features/smartgen/screens/smartgen_screen.dart', 16],
  ['lib/features/theme/premium_theme_market_view.dart', 16],
  ['lib/features/browser/screens/in_app_browser_sheet.dart', 14],
  ['lib/features/theme/theme_living_media.dart', 13],
  ['lib/core/vision/vision_kit.dart', 11], ['lib/core/media/live_frames_web.dart', 11]
];
var hf = document.getElementById('hotfiles');
HOT.forEach(function(x){
  var li = el('li', null);
  li.appendChild(el('span','mono', x[0]));
  li.appendChild(el('span','faint', '  edited in ' + x[1] + ' of the 12-10 commits'));
  hf.appendChild(li);
});

var byRepoC = {};
CF.forEach(function(r){ if (!byRepoC[r.repo]) byRepoC[r.repo] = []; byRepoC[r.repo].push(r); });
var cNames = Object.keys(byRepoC).sort(function(x, y){ return byRepoC[y].length - byRepoC[x].length; });
var cBox = document.getElementById('conflicts');
cNames.forEach(function(repo){
  var rows = byRepoC[repo];
  var det = document.createElement('details');
  var sum = document.createElement('summary');
  sum.appendChild(el('span', null, repo));
  sum.appendChild(el('span','mono dim', rows.length + ' conflicting branch' + (rows.length > 1 ? 'es' : '')));
  det.appendChild(sum);
  var body = el('div','dbody'); var sc = el('div','scroll');
  var tb = document.createElement('table'); tb.className = 'tb';
  var h3 = document.createElement('thead'); var hr3 = document.createElement('tr');
  ['Branch','Kind'].forEach(function(h){ hr3.appendChild(th(h)); });
  h3.appendChild(hr3); tb.appendChild(h3);
  var body3 = document.createElement('tbody');
  rows.forEach(function(r){
    var tr = document.createElement('tr');
    tr.appendChild(td('mono', r.branch));
    tr.appendChild(td('dim', r.kind));
    body3.appendChild(tr);
  });
  tb.appendChild(body3); sc.appendChild(tb); body.appendChild(sc); det.appendChild(body);
  cBox.appendChild(det);
});

/* ---------- score sheet ---------- */
var st = document.getElementById('scores');
var sh = document.createElement('thead'); var shr = document.createElement('tr');
['Build','Project (repository @ branch)','Design','Aesthetics','Integration','Completeness','Total'].forEach(function(h, ix){ shr.appendChild(th(h, ix === 0 ? 'sticky' : null)); });
sh.appendChild(shr); st.appendChild(sh);
var stb = document.createElement('tbody');
JUDGED.slice().sort(function(x,y){ return total(y) - total(x); }).forEach(function(j){
  var tr = document.createElement('tr');
  if (j.b === 'collider-build-home-consensus-vote') tr.className = 'win';
  var c0 = td('sticky');
  var im = document.createElement('img');
  im.className = 'shot'; im.src = 'shots/' + j.s; im.alt = 'phone capture of ' + j.b; im.loading = 'lazy';
  c0.appendChild(im);
  c0.appendChild(el('span','tname', j.b.replace('collider-build-','')));
  tr.appendChild(c0);
  var c1 = td(null);
  c1.appendChild(el('span','tname', j.repo));
  c1.appendChild(el('div','mono gold', j.br));
  tr.appendChild(c1);
  tr.appendChild(td('mono', j.d));
  tr.appendChild(td('mono', j.a));
  tr.appendChild(td('mono', j.i));
  tr.appendChild(td('mono', j.c));
  var last = td(null);
  last.appendChild(el('div','mono', String(total(j))));
  last.appendChild(bar(total(j)));
  tr.appendChild(last);
  stb.appendChild(tr);
});
st.appendChild(stb);

/* ---------- roll-up by project ---------- */
var rt = document.getElementById('rollup');
var rh = document.createElement('thead'); var rhr = document.createElement('tr');
['Project (repository @ branch)','Best screen','Score','Working copy folder','Why this folder'].forEach(function(h){ rhr.appendChild(th(h)); });
rh.appendChild(rhr); rt.appendChild(rh);
var rtb = document.createElement('tbody');
ROLLUP.forEach(function(x){
  var tr = document.createElement('tr');
  if (x.p.indexOf('feat/home-consensus-voting') >= 0) tr.className = 'win';
  var c = td(null);
  c.appendChild(el('span','tname', x.p));
  tr.appendChild(c);
  tr.appendChild(td(null, x.b));
  tr.appendChild(td('mono gold', String(x.s)));
  tr.appendChild(td('mono', x.f));
  tr.appendChild(td('dim', x.why));
  rtb.appendChild(tr);
});
rt.appendChild(rtb);
document.getElementById('winscore').textContent = '68';

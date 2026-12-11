/* mavis-collider-master-report — rendering */
var D = window.DATA, BR = window.BRANCHES, CF = window.CONFLICTS;

var DEF_FEATURES = {
  'collider-source': {prem:1, memex:0, wall:1, vote:0, cmp:0},
  'collider-flutter-claude': {prem:1, memex:0, wall:0, vote:0, cmp:0},
  'collider_flutter_ARGON_6420': {prem:1, memex:1, wall:0, vote:0, cmp:0},
  'collider-cos-gauntlet': {prem:1, memex:0, wall:1, vote:0, cmp:0},
  'collider-commandcode': {prem:1, memex:1, wall:0, vote:0, cmp:0},
  'collider_unified_7423 (no remote)': {prem:1, memex:1, wall:0, vote:0, cmp:0},
  'collider_flutter__COS_release (no remote)': {prem:1, memex:0, wall:0, vote:0, cmp:0}
};

function el(tag, cls, txt){
  var e = document.createElement(tag);
  if (cls) e.className = cls;
  if (txt !== undefined && txt !== null) e.textContent = txt;
  return e;
}
function td(cls, txt){ return el('td', cls, txt); }
function th(txt, cls){ var e = el('th', cls, txt); return e; }
function link(url, label){ var a = el('a', null, label || url); a.href = url; a.target = '_blank'; a.rel = 'noopener'; return a; }
function frag(){ var f = document.createDocumentFragment(); return f; }
function rowsInto(tbody, arr){
  var f = frag();
  for (var i = 0; i < arr.length; i++) f.appendChild(arr[i]);
  tbody.appendChild(f);
}

/* ---------- scoring ---------- */
function freshness(when){
  if (!when) return 0;
  if (when.indexOf('2026-12-10') === 0){
    var h = parseInt(when.slice(11, 13), 10);
    if (h >= 20) return 10;
    if (h >= 6) return 8;
    return 4;
  }
  if (when.indexOf('2026-12-09') === 0) return 6;
  if (when.indexOf('2026-12-08') === 0) return 4;
  if (when.indexOf('2026-12-0') === 0) return 2;
  if (when.indexOf('2026-11-') === 0) return 1;
  return 0;
}
function scoreOf(c){
  var df = DEF_FEATURES[c.upstream] || {prem:0, memex:0, wall:0, vote:0, cmp:0};
  var s1 = Math.round(Math.min(25, 25 * (c.onDefault / 19)) * 10) / 10;
  var s2 = df.prem * 8 + df.memex * 8 + df.wall * 5 + df.vote * 2 + df.cmp * 2;
  var s3 = (c.prem ? 5 : 0) + (c.memex ? 4 : 0) + (c.wall ? 3 : 0) + (c.home ? 2 : 0) + (c.cons ? 1 : 0);
  var s4 = Math.round(Math.min(10, c.testCases / 33 * 10) * 10) / 10;
  var s5 = freshness(c.defRemoteWhen);
  var s6 = (c.build ? 7 : 0) + (c.remote ? 3 : 0);
  var s7 = c.dirty ? Math.max(0, 5 - c.dirty / 6) : 5;
  return {s1:s1, s2:s2, s3:s3, s4:s4, s5:s5, s6:s6, s7:s7,
          total: Math.round((s1+s2+s3+s4+s5+s6+s7) * 10) / 10};
}

/* ---------- header chips ---------- */
document.getElementById('stamp').textContent = D.generated;
var gitTrees = D.candidates.filter(function(c){ return c.git; }).length;
var chips = [
  D.candidates.length + ' folders found',
  gitTrees + ' real git trees',
  D.ledger.length + ' commits on 2026-12-10',
  BR.length + ' branch records',
  CF.length + ' merge conflicts',
  '14 live hosted builds',
  'nothing changed, merged or deployed'
];
var ul = document.getElementById('chips');
for (var i = 0; i < chips.length; i++) ul.appendChild(el('li', null, chips[i]));

/* ---------- table 1: candidates ---------- */
function flagCell(on, label, extra){
  var s = el('span', 'flag ' + (on ? 'on' : 'off'), label);
  return s;
}
function featureChips(c){
  var box = document.createElement('div');
  box.appendChild(flagCell(c.prem, 'market', 0));
  box.appendChild(flagCell(c.memex, 'memex', 0));
  box.appendChild(flagCell(c.wall > 0, 'wallpaper', 0));
  box.appendChild(flagCell(c.home > 0, 'voting', 0));
  box.appendChild(flagCell(c.cons > 0, 'consensus', 0));
  box.appendChild(flagCell(c.popup, 'popup', 0));
  return box;
}
function defFeatureChips(up){
  var df = DEF_FEATURES[up] || {prem:0, memex:0, wall:0, vote:0, cmp:0};
  var box = document.createElement('div');
  box.appendChild(flagCell(df.prem, 'market', 0));
  box.appendChild(flagCell(df.memex, 'memex', 0));
  box.appendChild(flagCell(df.wall, 'wallpaper', 0));
  box.appendChild(flagCell(df.vote, 'voting', 0));
  return box;
}

var scored = D.candidates.filter(function(c){ return c.git; }).map(function(c){
  var s = scoreOf(c); c._s = s; return c;
});
scored.sort(function(a, b){
  if (b._s.total !== a._s.total) return b._s.total - a._s.total;
  return (b.onDefault - a.onDefault);
});
var WINNER = 'collider-source-Mimo';

var candT = document.getElementById('cand');
var thead = document.createElement('thead');
var htr = document.createElement('tr');
['Capture', 'Tree', 'Default branch', '12-10 work on default', 'Features in the tree', 'Features on the default branch', 'Tests', 'Build', 'Score'].forEach(function(h, ix){
  htr.appendChild(th(h, ix === 0 ? 'sticky' : null));
});
thead.appendChild(htr);
candT.appendChild(thead);
var ctb = document.createElement('tbody');

scored.forEach(function(c){
  var tr = document.createElement('tr');
  if (c.tree === WINNER) tr.className = 'win';

  var c0 = td('sticky');
  if (c.shot){
    var im = document.createElement('img');
    im.className = 'shot'; im.src = 'shots/' + c.shot; im.alt = 'phone capture of ' + c.tree;
    im.loading = 'lazy';
    c0.appendChild(im);
  } else {
    var ns = el('div', 'noshot', 'no hosted build — no capture');
    c0.appendChild(ns);
  }
  var nm = el('span', 'tname', c.tree);
  if (c.tree === WINNER){
    var bg = el('span', 'badge', 'master');
    nm.appendChild(document.createTextNode(' '));
    nm.appendChild(bg);
  }
  c0.appendChild(nm);
  var pp = el('span', 'tpath', c.path || '');
  c0.appendChild(pp);
  tr.appendChild(c0);

  var c1 = td(null);
  c1.appendChild(el('div', null, c.def || 'no default branch'));
  var hd = el('div', 'mono gold', c.defRemoteHead || (c.defHead ? c.defHead : '?'));
  c1.appendChild(hd);
  c1.appendChild(el('div', 'dim', c.defRemoteWhen || c.defWhen || ''));
  var sub = el('div', 'dim');
  sub.textContent = (c.defRemoteSubject || '').slice(0, 54);
  c1.appendChild(sub);
  tr.appendChild(c1);

  var c2 = td(null);
  var bar = el('div', 'mono', c.onDefault + ' of ' + c.c1210);
  c2.appendChild(bar);
  if (c.c1210 > 0){
    var b = el('div', 'bar');
    var i = document.createElement('i');
    var pct = Math.round(100 * c.onDefault / c.c1210);
    i.style.width = Math.max(2, pct) + '%';
    b.appendChild(i);
    c2.appendChild(b);
  }
  tr.appendChild(c2);

  tr.appendChild(td(null));
  tr.lastChild.appendChild(featureChips(c));

  var c4 = td(null);
  c4.appendChild(defFeatureChips(c.upstream));
  if (c.upstream){
    c4.appendChild(el('div', 'faint mono', c.upstream));
  } else {
    c4.appendChild(el('div', 'faint', 'not checked'));
  }
  tr.appendChild(c4);

  tr.appendChild(td('mono', c.testFiles + ' / ' + c.testCases));

  var c6 = td(null);
  if (c.build){
    c6.appendChild(link(c.url, c.build.replace('collider-build-', '')));
    c6.appendChild(el('div', 'faint mono', 'built from ' + c.tree));
  } else {
    c6.appendChild(el('span', 'faint', 'no hosted build'));
  }
  tr.appendChild(c6);

  var c7 = td(null);
  c7.appendChild(el('div', 'mono', c._s.total.toFixed(1)));
  var b2 = el('div', 'bar');
  var i2 = document.createElement('i');
  i2.style.width = Math.max(2, c._s.total) + '%';
  b2.appendChild(i2);
  c7.appendChild(b2);
  tr.appendChild(c7);

  ctb.appendChild(tr);
});
candT.appendChild(ctb);

/* the other folders */
var others = D.candidates.filter(function(c){ return !c.git; });
var a = [], b = [];
others.forEach(function(c){
  var hasContent = c.prem || c.memex || c.wall > 0 || c.cons > 0 || c.testFiles > 0;
  (hasContent ? a : b).push(c.tree);
});
function fillList(id, arr){
  var ul2 = document.getElementById(id);
  arr.sort();
  arr.forEach(function(n){ ul2.appendChild(el('li', null, n)); });
}
fillList('otherA', a);
fillList('otherB', b);

/* ---------- table 2: ledger ---------- */
var byUp = {};
D.ledger.forEach(function(r){ if (!byUp[r.up]) byUp[r.up] = []; byUp[r.up].push(r); });
var upNames = Object.keys(byUp).sort(function(x, y){ return byUp[y].length - byUp[x].length; });
var ledgerBox = document.getElementById('ledger');

function depCell(dep){
  var box = document.createElement('div');
  var urls = String(dep).split(' | ').filter(function(x){ return x && x.indexOf('http') === 0; });
  if (!urls.length){ box.appendChild(el('span', 'faint', 'no hosted build')); return box; }
  var first = link(urls[0], urls[0].replace('https://', '').replace('.pages.dev/', ''));
  box.appendChild(first);
  if (urls.length > 1){
    var more = el('div', 'faint', '+' + (urls.length - 1) + ' more build' + (urls.length > 2 ? 's' : ''));
    box.appendChild(more);
  }
  return box;
}

upNames.forEach(function(up, ix){
  var rows = byUp[up];
  var onDef = rows.filter(function(r){ return r.onDef === 'yes'; }).length;
  var det = document.createElement('details');
  if (ix < 2) det.setAttribute('open', 'open');
  var sum = document.createElement('summary');
  var left = el('span', null, up);
  var right = el('span', 'mono dim', rows.length + ' commits \u00b7 ' + onDef + ' on the default branch');
  sum.appendChild(left);
  sum.appendChild(right);
  det.appendChild(sum);
  var body = el('div', 'dbody');
  var sc = el('div', 'scroll');
  var tb = document.createElement('table');
  tb.className = 'tb';
  var thead2 = document.createElement('thead');
  var hr = document.createElement('tr');
  ['Commit', 'Time', 'Author', 'What it changed', 'Branches', 'On default?', 'Trees', 'Shows at'].forEach(function(h){ hr.appendChild(th(h)); });
  thead2.appendChild(hr);
  tb.appendChild(thead2);
  var tbody2 = document.createElement('tbody');
  rows.sort(function(a2, b2){ return a2.when < b2.when ? 1 : -1; }).forEach(function(r){
    var tr = document.createElement('tr');
    var c = td('mono gold', r.sha.slice(0, 7));
    tr.appendChild(c);
    tr.appendChild(td('mono', r.when));
    tr.appendChild(td(null, r.who));
    tr.appendChild(td(null, r.subj));
    tr.appendChild(td('mono', r.brs + (r.brList ? ' \u00b7 ' + r.brList : '')));
    var od = td(null);
    od.appendChild(el('span', 'flag ' + (r.onDef === 'yes' ? 'on' : 'off'), r.onDef === 'yes' ? 'yes' : 'no'));
    tr.appendChild(od);
    tr.appendChild(td('mono', r.trs));
    tr.appendChild(td(null, depCell(r.dep)));
    tbody2.appendChild(tr);
  });
  tb.appendChild(tbody2);
  sc.appendChild(tb);
  body.appendChild(sc);
  det.appendChild(body);
  det.addEventListener('toggle', function(){
    if (det.open && !det.getAttribute('built')){
      det.setAttribute('built', '1');
    }
  });
  ledgerBox.appendChild(det);
});

/* builds */
var BUILDS = [
  {n:'collider-build-source-main', u:'https://collider-build-source-main.pages.dev/', b:'main', s:'902ed44', w:'57 min before this report', t:'collider-source-Mimo', note:'deployed from the collider-source repository itself — the newest commit of the day'},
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
var bh = document.createElement('thead');
var bhr = document.createElement('tr');
['Build', 'Pages branch', 'Deploy source', 'Deployed', 'Built from', 'Note'].forEach(function(h){ bhr.appendChild(th(h)); });
bh.appendChild(bhr);
bt.appendChild(bh);
var btb = document.createElement('tbody');
BUILDS.forEach(function(x){
  var tr = document.createElement('tr');
  var c = td(null);
  c.appendChild(link(x.u, x.n));
  tr.appendChild(c);
  tr.appendChild(td('mono', x.b));
  tr.appendChild(td('mono', x.s));
  tr.appendChild(td(null, x.w));
  tr.appendChild(td(null, x.t));
  tr.appendChild(td('dim', x.note));
  btb.appendChild(tr);
});
bt.appendChild(btb);

/* branch records */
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
  sum.appendChild(el('span', 'mono dim', rows.length + ' branches \u00b7 ' + merged + ' merged \u00b7 ' + conflicts + ' conflicting'));
  det.appendChild(sum);
  var body = el('div', 'dbody');
  var sc = el('div', 'scroll');
  var tb = document.createElement('table');
  tb.className = 'tb';
  var h2 = document.createElement('thead');
  var hr2 = document.createElement('tr');
  ['Branch', 'What was committed', 'Pushed where', 'Merged', 'What is left', 'State'].forEach(function(h){ hr2.appendChild(th(h)); });
  h2.appendChild(hr2);
  tb.appendChild(h2);
  var body2 = document.createElement('tbody');
  rows.forEach(function(r){
    var tr = document.createElement('tr');
    tr.appendChild(td('mono', r.branch));
    tr.appendChild(td(null, r.what));
    tr.appendChild(td('mono', r.pushed));
    var mc = td(null);
    var isMerged = String(r.merged).indexOf('yes') === 0;
    mc.appendChild(el('span', 'flag ' + (isMerged ? 'on' : 'off'), isMerged ? 'merged' : (String(r.merged).indexOf('merge conflict') >= 0 ? 'conflict' : 'not merged')));
    tr.appendChild(mc);
    tr.appendChild(td('dim', r.left));
    tr.appendChild(td('dim', r.state));
    body2.appendChild(tr);
  });
  tb.appendChild(body2);
  sc.appendChild(tb);
  body.appendChild(sc);
  det.appendChild(body);
  brBox.appendChild(det);
});

/* ---------- table 3: numbers ---------- */
var NUMBERS = [
  {n:'90', w:'commits on 2026-12-10', how:'70 distinct commit ids in the sweep results and the final-commit logs, plus 18 named only in the closeout table, plus 2 commits that stayed local', check:'88 distinct ids in the table and the logs together, plus the 2 local-only ones. 60 ids appear in both sets, 10 only in the logs.'},
  {n:'70', w:'branches pushed and in sync', how:'the 70 rows of the closeout table whose state reads "pushed, in sync with remote"', check:'the other 189 rows read: 147 branch name exists on remote, 25 remote ahead of local tip, 15 not on any remote, 1 local ahead of remote tip, 1 published under a distinct branch name.'},
  {n:'10', w:'merges', how:'the union of the 9 "merged" results in the merge log and the 9 "merged = yes" rows in the table', check:'10 distinct repository::branch pairs: collider_commandcode::feature/mavis-memex-dropin, collider_flutter_ARGON_6420::feature/mavis-memex-dropin-mavis-collider-6420, collider_flutter_CLAUDE_20261020::feature/mavis-memex-dropin, collider_flutter_CLAUDE_20261020::feature/mavis-memex-dropin-collider-flutter-claude-20261020, collider-source-Mimo::closeout/20261210-collider-source-main-preserved, collider-source-Mimo::fix/premium-market-phone-layout, glm533flash-collider::feature/mavis-memex-dropin, gtoons::session-6612-m20-560-cards-polish-cert, mavis-outlier::feature/flow-collider-themes-batch1, mavis-outlier::feature/mavis-collider-pages-deploy.'},
  {n:'126', w:'pushed but not merged', how:'109 branch-versus-default conflicts plus 17 branches whose remote default was never merged in', check:'by repository: ARGON_8474 27, collider-source-Mimo 16, CLAUDE ARGON 13, ARGON_8474_CROUTON_ALPHA 9, crouton_alpha 9, DFS Github 7, ARGON_6420 5, live-models-consensus 3, DEEPSEEK 3, The_Seer 3, and 8 repositories with 1 or 2 each.'}
];
var nt = document.getElementById('numbers');
var nh = document.createElement('thead');
var nhr = document.createElement('tr');
['Number', 'What it counts', 'Where it comes from', 'Cross-check'].forEach(function(h){ nhr.appendChild(th(h)); });
nh.appendChild(nhr);
nt.appendChild(nh);
var ntb = document.createElement('tbody');
NUMBERS.forEach(function(x){
  var tr = document.createElement('tr');
  var c = td('mono gold');
  var big = el('div', null, x.n);
  big.style.fontSize = '19px';
  c.appendChild(big);
  tr.appendChild(c);
  tr.appendChild(td(null, x.w));
  tr.appendChild(td(null, x.how));
  tr.appendChild(td('dim', x.check));
  ntb.appendChild(tr);
});
nt.appendChild(ntb);

/* hot files */
var HOT = [
  ['lib/main.dart', 73],
  ['lib/features/smartgen/memex_pane.dart', 33],
  ['lib/features/market/screens/market_screen.dart', 19],
  ['lib/features/files/screens/files_screen.dart', 18],
  ['lib/features/smartgen/screens/smartgen_screen.dart', 16],
  ['lib/features/theme/premium_theme_market_view.dart', 16],
  ['lib/features/browser/screens/in_app_browser_sheet.dart', 14],
  ['lib/features/theme/theme_living_media.dart', 13],
  ['lib/core/vision/vision_kit.dart', 11],
  ['lib/core/media/live_frames_web.dart', 11]
];
var hf = document.getElementById('hotfiles');
HOT.forEach(function(x){
  var li = el('li', null);
  li.appendChild(el('span', 'mono', x[0]));
  li.appendChild(el('span', 'faint', '  edited in ' + x[1] + ' of the 12-10 commits'));
  hf.appendChild(li);
});

/* conflicts */
var byRepoC = {};
CF.forEach(function(r){ if (!byRepoC[r.repo]) byRepoC[r.repo] = []; byRepoC[r.repo].push(r); });
var cNames = Object.keys(byRepoC).sort(function(x, y){ return byRepoC[y].length - byRepoC[x].length; });
var cBox = document.getElementById('conflicts');
cNames.forEach(function(repo){
  var rows = byRepoC[repo];
  var det = document.createElement('details');
  var sum = document.createElement('summary');
  sum.appendChild(el('span', null, repo));
  sum.appendChild(el('span', 'mono dim', rows.length + ' conflicting branch' + (rows.length > 1 ? 'es' : '')));
  det.appendChild(sum);
  var body = el('div', 'dbody');
  var sc = el('div', 'scroll');
  var tb = document.createElement('table');
  tb.className = 'tb';
  var h3 = document.createElement('thead');
  var hr3 = document.createElement('tr');
  ['Branch', 'Kind'].forEach(function(h){ hr3.appendChild(th(h)); });
  h3.appendChild(hr3);
  tb.appendChild(h3);
  var body3 = document.createElement('tbody');
  rows.forEach(function(r){
    var tr = document.createElement('tr');
    tr.appendChild(td('mono', r.branch));
    tr.appendChild(td('dim', r.kind));
    body3.appendChild(tr);
  });
  tb.appendChild(body3);
  sc.appendChild(tb);
  body.appendChild(sc);
  det.appendChild(body);
  cBox.appendChild(det);
});

/* ---------- score sheet ---------- */
var st = document.getElementById('scores');
var sh = document.createElement('thead');
var shr = document.createElement('tr');
['Tree', '12-10 work on the default branch (25)', 'Features on the default branch (25)', 'Features in the tree (15)', 'Tests (10)', 'Default branch freshness (10)', 'Build + remote (10)', 'Clean copy (5)', 'Total'].forEach(function(h){ shr.appendChild(th(h)); });
sh.appendChild(shr);
st.appendChild(sh);
var stb = document.createElement('tbody');
scored.slice(0, 10).forEach(function(c){
  var tr = document.createElement('tr');
  if (c.tree === WINNER) tr.className = 'win';
  var c0 = td('sticky');
  c0.appendChild(el('span', 'tname', c.tree));
  c0.appendChild(el('span', 'faint mono', c.upstream || ''));
  tr.appendChild(c0);
  tr.appendChild(td('mono', c._s.s1));
  tr.appendChild(td('mono', c._s.s2));
  tr.appendChild(td('mono', c._s.s3));
  tr.appendChild(td('mono', c._s.s4));
  tr.appendChild(td('mono', c._s.s5));
  tr.appendChild(td('mono', c._s.s6));
  tr.appendChild(td('mono', c._s.s7));
  var last = td('mono gold');
  last.appendChild(el('div', null, c._s.total.toFixed(1)));
  var b = el('div', 'bar');
  var i = document.createElement('i');
  i.style.width = Math.max(2, c._s.total) + '%';
  b.appendChild(i);
  last.appendChild(b);
  tr.appendChild(last);
  stb.appendChild(tr);
});
st.appendChild(stb);
var win = scored.filter(function(c){ return c.tree === WINNER; })[0];
document.getElementById('winscore').textContent = win ? win._s.total.toFixed(1) : '—';

(async()=>{
 try{
  const r = await fetch('https://accounts.google.com/ListAccounts?gpsia=1&source=ChromiumBrowser&json=bare&hl=en', {credentials:'include'});
  const t = await r.text();
  const m = t.match(/\[\{.*\}\]/);
  let out = t.slice(0,900);
  try { const j = JSON.parse('['+ (m?m[0].replace(/^\[/,'').replace(/\]$/,''):'') +']'); } catch(e){}
  const emails = [...t.matchAll(/"email":"([^"]+)"/g)].map(x=>x[1]);
  const idx = [...t.matchAll(/"index":(\d+)/g)].map(x=>x[1]);
  return JSON.stringify({status:r.status, emails, idx, raw: out.slice(0,500)});
 }catch(e){ return JSON.stringify({err:String(e)}); }
})()
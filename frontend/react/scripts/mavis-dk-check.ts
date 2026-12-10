import { fetchLiveDkRoster, projectionAttributeId, choosePrimaryEntryPerPlayer } from "../src/lib/dk-live";

const UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36";
globalThis.fetch = ((orig) => (input, init) => {
  const url = typeof input === "string" ? input : input.url;
  const headers = { accept: "application/json", "user-agent": UA, referer: "https://www.draftkings.com/", ...(init?.headers ?? {}) };
  return orig(input, { ...init, headers });
})(globalThis.fetch);

for (const sport of ["nfl", "nba", "mma", "golf"]) {
  try {
    const live = await fetchLiveDkRoster(sport);
    const pending = live.players.filter((p) => p.projection_source === "dk-pending");
    console.log(
      sport.padEnd(6) + " players=" + String(live.players.length).padStart(4) +
      " pending=" + String(pending.length).padStart(4) +
      " board=" + (live.slate.board ?? "?") +
      " draftGroup=" + live.slate.draftGroupId +
      " games=" + (live.slate.gameCount ?? "?"),
    );
    if (pending.length > 0) {
      const p0 = pending[0];
      console.log("   sample pending: " + JSON.stringify({
        name: p0.name, salary: p0.salary, proj: p0.projection, src: p0.projection_source,
        pos: (p0.positions ?? []).join("/"), roster: (p0.roster_positions ?? []).join("/"),
      }));
      const byPos = {};
      for (const p of pending) byPos[(p.positions ?? []).join("/")] = (byPos[(p.positions ?? []).join("/")] ?? 0) + 1;
      console.log("   pending by position: " + JSON.stringify(byPos));
    }
  } catch (e) {
    console.log(sport.padEnd(6) + " ERROR " + String(e).slice(0, 160));
  }
}

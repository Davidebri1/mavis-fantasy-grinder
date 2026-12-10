/**
 * The no-fallback rule, enforced by the test suite.
 *
 * A DFS product that cannot reach DraftKings has to say so. The moment a
 * made-up roster comes back instead, the customer is building lineups on
 * fiction and the product is lying to them. These tests read the source of
 * the edge API and the frontend and fail if a substitute roster ever comes
 * back, or if a substitute roster is shipped in the bundle.
 */
import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";

const root = resolve(process.cwd(), "../..");

function read(rel: string): string {
  return readFileSync(resolve(root, rel), "utf8");
}

describe("no substitute rosters", () => {
  it("the edge API ships no sample dataset", () => {
    const src = read("backend/django/worker/mavis-edge-api.mjs");
    expect(src).not.toContain("SAMPLE_DATA");
    expect(src).not.toContain("buildSampleDataset");
    expect(src).not.toMatch(/data_source:\s*"sample"/);
  });

  it("the edge API answers an unreachable slate with the reason", () => {
    const src = read("backend/django/worker/mavis-edge-api.mjs");
    expect(src).toContain("live_slate_unavailable");
  });

  it("the frontend ships no sample roster builder and no bundled slate", () => {
    expect(
      existsSync(resolve(root, "frontend/react/src/lib/mavis-sample.ts")),
    ).toBe(false);
    expect(
      existsSync(
        resolve(root, "frontend/react/src/assets/dk-showdown-jax-bal.json"),
      ),
    ).toBe(false);
    const store = read("frontend/react/src/store.ts");
    expect(store).not.toContain("loadSample");
    expect(store).not.toContain("mavis-sample");
    expect(store).not.toContain("bundled-dk");
  });

  it("the roster source vocabulary has no sample in it", () => {
    const store = read("frontend/react/src/store.ts");
    expect(store).toContain('export type RosterSource = "live" | "imported" | "dk";');
  });
});

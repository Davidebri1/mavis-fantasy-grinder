/**
 * Centralized Zustand store for UI state shared across pages.
 *
 * Holds the player's working slate (the list of players currently
 * displayed), the optimizer settings, and the most recent optimize
 * result. Persisted to localStorage so the customer doesn't lose
 * work on a tab refresh.
 */
import { create } from "zustand";
import { persist } from "zustand/middleware";

import {
  type Lineup,
  type NbaSettings,
  DEFAULT_NBA_SETTINGS,
  type Player,
  type Sport,
} from "@/types";
import { fetchLivePool, type LiveGame } from "@/lib/espn-live";
import { fetchApiPlayers, fetchApiSlates } from "@/lib/mavis-api";
import {
  dkLiveSupported,
  fetchLiveDkRoster,
  type LiveDkSlateInfo,
} from "@/lib/dk-live";
import { prefetchHeadshots } from "@/components/PlayerAvatar";

function gamesFromPlayers(players: Player[]): LiveGame[] {
  const seen = new Map<string, LiveGame>();
  for (const p of players) {
    const key = p.correlation_group || p.game_info;
    if (!key) continue;
    const label = key.includes("@") ? key.split(" ")[0].replace("@", " @ ") : key;
    if (!seen.has(label)) {
      seen.set(label, {
        id: label,
        label,
        startTime: p.game_time ?? null,
        state: "pre",
        detail: p.game_info ?? "",
      });
    }
  }
  return [...seen.values()];
}

export type LiveStatus = "idle" | "loading" | "live" | "empty" | "offline";
export type ApiStatus = "idle" | "loading" | "ready" | "error";

/**
 * Where the roster currently on screen came from.
 *
 * "dk" is the live DraftKings slate — DraftKings' own published prices
 * and projections. "live" is the ESPN feed: real players and real games,
 * but no published price, so no lineup can be built from them.
 * "imported" is a DraftKings file the customer uploaded.
 */
export type RosterSource = "live" | "imported" | "dk";

interface AppState {
  // Working set
  players: Record<string /* sport */, Player[]>;
  setPlayers: (sport: string, players: Player[]) => void;
  updatePlayer: (sport: string, playerId: string, patch: Partial<Player>) => void;
  bulkResetPlayers: (sport: string) => void;
  /** Resolve ESPN headshots for the current roster in the background. */
  prefetchRosterPhotos: (sport: string) => void;

  // Live feed state
  /** "idle" | "loading" | "live" | "empty" | "offline" per sport. */
  liveStatus: Record<string, LiveStatus>;
  /** Where the roster on screen came from — drives the sample-data banner. */
  rosterSource: Record<string, RosterSource>;
  liveGames: Record<string, LiveGame[]>;
  liveWarnings: Record<string, string[]>;
  /** Which DraftKings board is on screen, and when it was pulled. */
  liveSlate: Record<string, LiveDkSlateInfo | undefined>;
  lastSyncedAt: Record<string, string | null>;
  /** Pull the live ESPN feed: games, injuries, headshots. */
  loadLive: (sport: Sport) => Promise<void>;

  // Django backend API state
  apiStatus: Record<string, ApiStatus>;
  apiError: Record<string, string | null>;
  loadFromApi: (sport: Sport) => Promise<boolean>;

  // Settings per sport
  nbaSettings: NbaSettings;
  updateNbaSettings: (patch: Partial<NbaSettings>) => void;

  // Last optimization result
  lastResult: Lineup[] | null;
  setLastResult: (lineups: Lineup[] | null) => void;
  clearLineups: () => void;

  // Slate ID per sport — what the customer is currently looking at
  activeSlateIdBySport: Record<string, string | undefined>;
  setActiveSlateId: (sport: string, slateId: string | undefined) => void;
}

export const useAppStore = create<AppState>()(
  persist(
    (set, get) => ({
      players: { nba: [], nfl: [], mma: [], golf: [] },
      setPlayers: (sport, players) =>
        set((s) => ({
          players: { ...s.players, [sport]: players },
          rosterSource: { ...s.rosterSource, [sport]: "imported" },
        })),
      updatePlayer: (sport, playerId, patch) =>
        set((s) => ({
          players: {
            ...s.players,
            [sport]: (s.players[sport] ?? []).map((p) =>
              p.id === playerId ? { ...p, ...patch } : p,
            ),
          },
        })),
      bulkResetPlayers: (sport) =>
        set((s) => ({ players: { ...s.players, [sport]: [] } })),


      /** Enrich any roster (e.g. imported CSV) with ESPN headshots. */
      prefetchRosterPhotos: (sport) => {
        const roster = get().players[sport] ?? [];
        void prefetchHeadshots(roster.map((p) => p.name));
      },

      liveStatus: {},
      rosterSource: {},
      liveGames: {},
      liveWarnings: {},
      liveSlate: {},
      lastSyncedAt: {},
      apiStatus: {},
      apiError: {},

      loadFromApi: async (sport) => {
        set((s) => ({
          apiStatus: { ...s.apiStatus, [sport]: "loading" },
          apiError: { ...s.apiError, [sport]: null },
        }));

        // The live DraftKings slate, pulled by this browser.
        //
        // DraftKings answers a browser request and refuses our datacenter
        // edge, so the page asks DraftKings for the slate itself and hands
        // the pool to the optimizer API. Every number in that pool is
        // DraftKings' own.
        if (dkLiveSupported(sport)) {
          try {
            const live = await fetchLiveDkRoster(sport);
            if (live.players.length > 0) {
              set((s) => ({
                players: { ...s.players, [sport]: live.players },
                rosterSource: { ...s.rosterSource, [sport]: "dk" as RosterSource },
                liveWarnings: { ...s.liveWarnings, [sport]: live.warnings },
                liveGames: { ...s.liveGames, [sport]: gamesFromPlayers(live.players) },
                liveSlate: { ...s.liveSlate, [sport]: live.slate },
                lastSyncedAt: { ...s.lastSyncedAt, [sport]: live.slate.fetchedAt },
                apiStatus: { ...s.apiStatus, [sport]: "ready" },
                apiError: { ...s.apiError, [sport]: null },
              }));
              get().setActiveSlateId(
                sport,
                `dk-${sport}-${live.slate.draftGroupId}`,
              );
              void prefetchHeadshots(live.players.map((p) => p.name));
              return true;
            }
            set((s) => ({
              apiStatus: { ...s.apiStatus, [sport]: "error" },
              apiError: {
                ...s.apiError,
                [sport]: `DraftKings published no players for the ${sport.toUpperCase()} board.`,
              },
            }));
            return false;
          } catch (err) {
            const detail =
              "The live DraftKings slate could not be loaded in this browser: " +
              (err instanceof Error ? err.message : String(err));
            // The optimizer API holds the same DraftKings data and can answer
            // when this browser cannot reach DraftKings. It is asked next.
            try {
              const slates = await fetchApiSlates(sport);
              const preferred = slates.find((sl) => sl.is_active) ?? slates[0];
              const {
                players: apiPlayers,
                warnings: apiWarnings,
                dataSource,
              } = await fetchApiPlayers(sport, preferred?.id);
              const isLiveDk =
                (dataSource ?? preferred?.data_source) === "draftkings-live";
              if (!isLiveDk || apiPlayers.length === 0) {
                throw new Error(
                  "The optimizer API did not return a live DraftKings roster, so it was not used.",
                );
              }
              const withSport = apiPlayers.map((p) => ({
                ...p,
                sport,
                salary_source: (p.salary_source ??
                  (p.salary > 0 ? "dk" : "none")) as Player["salary_source"],
              }));
              set((s) => ({
                players: { ...s.players, [sport]: withSport },
                rosterSource: { ...s.rosterSource, [sport]: "dk" as RosterSource },
                liveWarnings: {
                  ...s.liveWarnings,
                  [sport]: [detail, ...apiWarnings],
                },
                liveGames: {
                  ...s.liveGames,
                  [sport]: gamesFromPlayers(withSport),
                },
                apiStatus: { ...s.apiStatus, [sport]: "ready" },
                apiError: { ...s.apiError, [sport]: null },
              }));
              if (preferred?.id !== undefined) {
                get().setActiveSlateId(sport, String(preferred.id));
              }
              void prefetchHeadshots(withSport.map((p) => p.name));
              return true;
            } catch (apiErr) {
              const apiMsg =
                apiErr instanceof Error
                  ? apiErr.message
                  : "Optimizer backend API is unreachable.";
              set((s) => ({
                apiStatus: { ...s.apiStatus, [sport]: "error" },
                apiError: { ...s.apiError, [sport]: apiMsg },
                liveWarnings: {
                  ...s.liveWarnings,
                  [sport]: [detail, apiMsg],
                },
              }));
              return false;
            }
          }
        }

        // DraftKings publishes no Classic board for this sport, so there
        // is no published price to read. There is nothing to fetch and
        // nothing to guess.
        set((s) => ({
          apiStatus: { ...s.apiStatus, [sport]: "ready" },
          apiError: { ...s.apiError, [sport]: null },
        }));
        return false;
      },

      /**
       * Pull the live ESPN feed: the games, the injuries, the headshots.
       *
       * ESPN is a publisher, not a model. Its pool is real players with
       * real stat lines, but it publishes no DraftKings price, so it
       * never replaces a roster that already carries DraftKings' own
       * prices and projections. It only adds context to one — and it is
       * the roster of record for the sports DraftKings does not price.
       */
      loadLive: async (sport) => {
        set((s) => ({ liveStatus: { ...s.liveStatus, [sport]: "loading" } }));
        try {
          const pool = await fetchLivePool(sport);
          const current = get().players[sport] ?? [];
          const currentSource = get().rosterSource[sport];
          const keepDraftKings =
            current.length > 0 &&
            (currentSource === "dk" || currentSource === "imported");

          if (keepDraftKings) {
            // The DraftKings roster stays exactly as it is. ESPN only fills
            // in what DraftKings did not publish: a headshot, an injury
            // note, a jersey number.
            const espnByName = new Map(
              pool.players.map((p) => [p.name.toLowerCase(), p]),
            );
            const enriched = current.map((p) => {
              const espn = espnByName.get(p.name.toLowerCase());
              if (!espn) return p;
              return {
                ...p,
                photo_url: p.photo_url ?? espn.photo_url ?? null,
                injury_status: p.injury_status ?? espn.injury_status ?? null,
                injury_severity: p.injury_severity ?? espn.injury_severity ?? null,
                jersey: p.jersey ?? espn.jersey ?? null,
              };
            });
            set((s) => ({
              players: { ...s.players, [sport]: enriched },
              liveStatus: { ...s.liveStatus, [sport]: "live" },
              liveGames: {
                ...s.liveGames,
                [sport]: pool.games.length
                  ? pool.games
                  : gamesFromPlayers(enriched),
              },
              liveWarnings: { ...s.liveWarnings, [sport]: pool.warnings },
              lastSyncedAt: { ...s.lastSyncedAt, [sport]: pool.fetchedAt },
            }));
            return;
          }

          const priorById = new Map(current.map((p) => [p.id, p]));
          const merged = pool.players.map((p) => {
            const prior = priorById.get(p.id);
            if (!prior) return p;
            return {
              ...p,
              is_locked: prior.is_locked,
              is_excluded: prior.is_excluded,
              is_liked: prior.is_liked,
              user_projection: prior.user_projection ?? p.user_projection ?? null,
            };
          });
          set((s) => ({
            players: { ...s.players, [sport]: merged },
            rosterSource: { ...s.rosterSource, [sport]: "live" as RosterSource },
            liveStatus: {
              ...s.liveStatus,
              [sport]: merged.length > 0 ? "live" : "empty",
            },
            liveGames: { ...s.liveGames, [sport]: pool.games },
            liveWarnings: { ...s.liveWarnings, [sport]: pool.warnings },
            lastSyncedAt: { ...s.lastSyncedAt, [sport]: pool.fetchedAt },
          }));
        } catch (err) {
          // The feed is unreachable. Whatever is on screen stays, and the
          // reason is on the screen too. Nothing is invented to fill the
          // gap — an empty pool with a reason beats a pool of fiction.
          const message =
            err instanceof Error ? err.message : "The live feed could not be reached.";
          set((s) => ({
            liveStatus: { ...s.liveStatus, [sport]: "offline" },
            liveWarnings: { ...s.liveWarnings, [sport]: [message] },
          }));
        }
      },

      nbaSettings: DEFAULT_NBA_SETTINGS,
      updateNbaSettings: (patch) =>
        set((s) => ({ nbaSettings: { ...s.nbaSettings, ...patch } })),

      lastResult: null,
      setLastResult: (lineups) => set({ lastResult: lineups }),
      clearLineups: () => set({ lastResult: null }),

      activeSlateIdBySport: {},
      setActiveSlateId: (sport, slateId) =>
        set((s) => ({
          activeSlateIdBySport: { ...s.activeSlateIdBySport, [sport]: slateId },
        })),
    }),
    {
      name: "fantasy-grinder-app",
      version: 7,
      partialize: (s) => ({
        players: s.players,
        nbaSettings: s.nbaSettings,
        activeSlateIdBySport: s.activeSlateIdBySport,
      }),
      // v2 → v3: MCC/Golf fields expanded (32 fighters, 32 golfers); drop
      // persisted rosters so every visitor regenerates the new pools.
      // v3 → v4: NFL added; drop persisted rosters again so the live slate
      // is always the source of truth.
      // v4 → v5: the NFL pool starts from the bundled DraftKings slate.
      // v5 → v6: the salary field now holds only published DraftKings
      // prices. A roster persisted under v5 may still carry a modelled
      // price in that field, so persisted rosters are dropped and
      // regenerated rather than silently reinterpreted.
      // v6 → v7: the bundled slate and the sample roster builders are
      // gone for good. A roster persisted under v6 may carry invented
      // prices or projections, so persisted rosters are dropped rather
      // than reinterpreted. Nothing is on screen until a publisher puts
      // it there.
      migrate: (persisted: unknown, version: number) => {
        if (version < 7) {
          return {
            players: { nba: [], nfl: [], mma: [], golf: [] },
            nbaSettings: {
              ...DEFAULT_NBA_SETTINGS,
            },
            activeSlateIdBySport: {},
          } as never;
        }
        return persisted as never;
      },
    },
  ),
);

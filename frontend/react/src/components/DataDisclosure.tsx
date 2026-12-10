/**
 * Disclosure surfaces for data honesty.
 *
 * Two banners, both of them unconditional when they appear:
 *
 *  - `EstimateNotice` — projections are modelled estimates. Quiet,
 *    persistent, attached to every surface that shows them.
 *  - `PricesMissingBanner` — the slate has no published DraftKings
 *    prices, so nothing here can be built into an enterable lineup.
 */
import { AlertTriangle, Info } from "lucide-react";

import {
  ESTIMATE_NOTICE,
  PRICES_MISSING_NOTICE,
} from "@/lib/data-provenance";

export function PricesMissingBanner({ className = "" }: { className?: string }) {
  return (
    <div
      role="alert"
      className={`flex items-start gap-2.5 rounded-2 border px-3.5 py-2.5 text-xs ${className}`}
      style={{
        borderColor: "var(--warn)",
        background: "var(--warn-wash)",
        color: "var(--warn)",
      }}
    >
      <AlertTriangle size={14} className="mt-0.5 shrink-0" aria-hidden />
      <span className="leading-relaxed">
        <strong className="font-semibold">No DraftKings prices on this slate.</strong>{" "}
        {PRICES_MISSING_NOTICE}
      </span>
    </div>
  );
}

export function EstimateNotice({
  className = "",
  mode = "estimate",
}: {
  className?: string;
  /**
   * "estimate" = an ESPN pool. Its projections are modelled from real
   * season averages and it carries no published price.
   * "dk" = a real DraftKings slate.
   */
  mode?: "estimate" | "dk";
}) {
  const text =
    mode === "dk"
      ? "Salaries and projections on this slate are DraftKings' own published numbers."
      : ESTIMATE_NOTICE;
  return (
    <p
      className={`flex items-start gap-2 text-[11px] leading-relaxed text-ink-subtle ${className}`}
    >
      <Info size={12} className="mt-0.5 shrink-0" aria-hidden />
      <span>{text}</span>
    </p>
  );
}

# dreamtop — domain, mailbox and teaser site

Owner handover. Every account below is owned by **Ebri David Ebri** (ebridavid@gmail.com).
**Total cost: $0.** No card was entered anywhere, no paid tier, no trial, no paid add-on.

## 1. Domain — DONE

| Item | Value |
|---|---|
| Domain | `dreamtop.dpdns.org` |
| Registrar | DigitalPlat FreeDomain (free community namespace, .dpdns.org) |
| Registration | Free. Registered Dec 6 2026, "Permanent" — no expiry fee, free renewal inside 120 days of expiry |
| Dashboard | https://dashboard.digitalplat.org/domains/dreamtop.dpdns.org |
| Sign-in | https://dashboard.digitalplat.org — "Continue with Google" using ebridavid@gmail.com |
| Change password | No local password (Google SSO). Change the Google one: https://myaccount.google.com/security |
| Nameservers | `meiling.ns.cloudflare.com`, `newt.ns.cloudflare.com` (Cloudflare) |
| Zone ID | `1ffec36f30bfb60f2f121a013df49b0f` |
| Zone status | **active** (activated 2026-12-06 20:26 UTC) |

Note: .dpdns.org is a free subdomain namespace, not an ICANN second-level domain. It has full
nameserver delegation, so MX records and a custom hostname work normally, but it is revocable by
DigitalPlat and carries no ICANN dispute protection. It is the only genuinely free option that
supports MX — eu.org is free but its approval queue runs weeks to months.

## 2. Cloudflare (DNS + hosting) — DONE

| Item | Value |
|---|---|
| Account | Ebridavid@gmail.com's Account (id `2699adb1984283a8486bc169c8376a21`) |
| Dashboard | https://dash.cloudflare.com — sign in with Google (ebridavid@gmail.com) |
| Zone | https://dash.cloudflare.com/2699adb1984283a8486bc169c8376a21/dreamtop.dpdns.org/dns/records |
| Pages project | `dreamtop` → https://dreamtop.pages.dev (production branch `main`) |
| API token | env `CLOUDFLARE_API_TOKEN` — Pages/Workers read+write. It does **not** carry Zone:DNS:Edit, so DNS edits are done in the dashboard |
| Change password | Google SSO — https://myaccount.google.com/security |

### DNS records (all "DNS only", i.e. not proxied)

| Type | Name | Content | Priority |
|---|---|---|---|
| CNAME | dreamtop.dpdns.org | dreamtop.pages.dev | — |
| MX | dreamtop.dpdns.org | mx.zoho.com | 10 |
| MX | dreamtop.dpdns.org | mx2.zoho.com | 10 |
| MX | dreamtop.dpdns.org | mx3.zoho.com | 20 |
| MX | dreamtop.dpdns.org | mx4.zoho.com | 50 |
| TXT | dreamtop.dpdns.org | `v=spf1 include:zoho.com ~all` | — |
| TXT | _dmarc.dreamtop.dpdns.org | `v=DMARC1; p=none; rua=mailto:davidebri@dreamtop.dpdns.org; adkim=s; aspf=s` | — |

A DKIM TXT record still has to be added — Zoho generates a unique key once the organisation and
domain exist (Zoho Mail admin → Domains → dreamtop.dpdns.org → Verify → DKIM).

## 3. Mailbox — IN PROGRESS

| Item | Value |
|---|---|
| Primary mailbox | `davidebri@dreamtop.dpdns.org` |
| Alias | `ebridavid@dreamtop.dpdns.org` (delivers into the primary mailbox) |
| Provider | Zoho Mail "Forever Free" — 1 domain, up to 5 users, 5 GB each, web-only (no IMAP/POP), $0, no card |
| Webmail | https://mail.zoho.com — sign in as davidebri@dreamtop.dpdns.org |
| Admin console | https://mail.zoho.com/zm/ — domains, users, aliases, DNS verification |
| Sign-up | https://mail.zoho.com/signup?type=org&plan=free → "Business Email" |
| Change password | Admin console → Users → user → More → Reset password. Webmail: https://mail.zoho.com → avatar → Account details → Reset password |

Outstanding: the Zoho organisation account still has to be created. A Google consent screen
("Zoho Mail" requesting access to your Google name and email) is open in the user's Chrome.

## 4. Teaser site — LIVE

| Item | Value |
|---|---|
| Live URL | **https://dreamtop.dpdns.org** (HTTPS, certificate issued and active) |
| Preview | https://dreamtop.pages.dev |
| Source | `.worktrees/feature/mavis-dreamtop-teaser-site/site/` (branch `feature/mavis-dreamtop-teaser-site`) |
| Built output | `.worktrees/feature/mavis-dreamtop-teaser-site/site/dist/` |
| Deploy | `npx wrangler pages deploy site\\dist --project-name dreamtop --branch main --commit-dirty=true` |
| Domain/email constant | `site/build.mjs` → `CONFIG.DOMAIN` / `CONFIG.EMAIL_LOCAL` (one edit + `node site/build.mjs`) |
| Screenshots | `site/shots/mobile-405.png`, `site/shots/desktop-1440.png` |

Content rules enforced on the live page: no project name, no product name, no plain description,
no feature list. Only visual and short-line teasing; contact is the domain email, present as a
plain `mailto:davidebri@dreamtop.dpdns.org` in the served HTML.

Note: the CNAME is deliberately **DNS only**. Proxied, Cloudflare rewrites the mailto into its
obfuscated `[email protected]` form, which breaks the contact link for anything without
JavaScript. The Pages certificate is issued for the hostname either way.

## 5. What was removed

The old `dreamtop-site` Worker had a custom domain on `dreamtop.dpdns.org`. Its content named a
project and described it plainly, which breaks the teaser content rules, so the custom domain was
removed from the Worker and the name now points at the Pages deployment. The Worker code itself was
left in place (reversible: Workers & Pages → dreamtop-site → Domains → Add Domain).

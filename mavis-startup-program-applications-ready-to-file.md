# mavis — startup program applications, prepared for approval

**Prepared:** 2026-12-08 · **Nothing in this file has been submitted.** Every value below is a draft for Dave's approval.
**Why now:** the two gates that held these applications are closed — the domain mailbox and the site are live (see §1).
**Queue of record:** `mavis-startup-program-application-queue.md` · **Tracker:** `mavis-startup-program-application-tracker.md`
**Vendor pages re-read today (2026-12-08):** Together AI, OpenRouter, Baseten, MongoDB, JetBrains, Scaleway, OVHcloud US, Modal, ElevenLabs, Notion, AWS Activate, Microsoft for Startups, Databricks/Neon, Google Cloud startup apply. Where a form could not be read (Databricks' Google Sites form, Google Cloud's sign-in wall, Scaleway's 403 on the founders page), that is stated in the entry instead of guessed.

## 0. Rules this packet follows

1. **Draft only.** No form has been filled, no account created, no message sent. Dave approves the text and submits, or tells me to submit a specific one.
2. **Zero cost.** Anything that needs a payment method is listed as blocked, not drafted around. No card is entered anywhere.
3. **No invented facts.** Zero users, zero revenue, zero funding, not incorporated, solo founder — these are stated as they are, everywhere.
4. **Minimal disclosure.** After the Alchemist filing gave away the concept and the product name, no draft below names a product, a platform, or a feature. The three reusable answers in §3 are what gets typed into "what are you building" fields.
5. **No decision is put to Dave that he has already made.** The only items flagged for him are the ones only he can supply (a LinkedIn URL, a password, a captcha, a card if he ever wants one).

## 1. What is live, and what it means for the applications

| Gate | State | Verified |
|---|---|---|
| Domain | `dreamtop.cc.cd` resolves, HTTPS 200 | A record at the authoritative nameserver; `curl --resolve` returns the page |
| Mailbox | `davidebri@dreamtop.cc.cd` (primary, super admin) + `ebridavid@dreamtop.cc.cd` (alias) | MX, SPF, DKIM, DMARC at `meiling.ns.cloudflare.com`; real send to Gmail delivered with SPF/DKIM/DMARC PASS; alias receive confirmed |
| Site | https://dreamtop.cc.cd/ — one line, no name, no product | HTTP 200, canonical `https://dreamtop.cc.cd/` |

**What it unlocks:** every application whose only gate was "a company-domain email" or "a working website" is now fileable. That is the 8 applications in §4.
**What it does not unlock:** anything needing a card, a LinkedIn profile, a partner referral, a traction factor, or an incorporated entity. Those are §5–§7, each with the exact missing item.

## 2. The identity block — the same values on every form

| Field | Value |
|---|---|
| First name | Ebri David |
| Last name | Ebri |
| Legal name | Ebri David Ebri |
| Company | DreamTop |
| Email (use this one) | `davidebri@dreamtop.cc.cd` |
| Email (do not use on forms) | `ebridavid@dreamtop.cc.cd` — it is an alias; OpenRouter, MongoDB and NVIDIA reject aliases and generic addresses |
| Job title | Founder |
| Website | https://dreamtop.cc.cd/ |
| Phone | +1 904 239 1606 |
| Address | 3109 Captiva Bluff Cir, Jacksonville, FL 32226 |
| Country | United States |
| Postal code | 32226 |
| Team size | 1 (founder only, no employees, no co-founders) |
| Funding raised | None — bootstrapped |
| Paying customers | 0 |
| Monthly revenue | $0 |
| Legal entity | Not incorporated |
| Public profile | github.com/Davidebri1 |
| LinkedIn | **unknown — Dave must supply it or confirm he has none** |

## 3. The three reusable answers (minimal disclosure)

These are the sentences that go into every "what are you building / tell us about your startup" box. They are true, and they name nothing.

- **What are you building:** "DreamTop is an independent studio building AI-native applications. The first product is in development and is not described publicly; details are shared with partners who need them."
- **Team:** "Solo founder, technical, working on it full-time. No employees and no co-founders."
- **Traction and stage:** "Pre-launch. No users, no revenue and no funding raised to date."
- **How do you expect to grow:** "The first product ships first; growth planning follows it."

**The cost of this posture, stated plainly:** a vendor that wants product specifics may reject or ignore the application. ElevenLabs states outright that it does not sign NDAs for grant applications. If a program turns out to require a real description, that is Dave's call to make at that moment — this packet does not decide it for him.

## 4. Part A — ready to file. Only Dave's own clicks stand between here and submitted.

### A1. Together AI Startup Accelerator — up to $15,000 credits + 3 hours of forward-deployed engineering

- **Form:** https://www.together.ai/startup-accelerator (fields read off the live page today)
- **Dave's clicks:** none beyond submitting. No account needed to apply.
- **Cost:** $0. Credits do not apply to Reserved GPU Clusters.

| Field | Drafted value |
|---|---|
| First Name* | Ebri David |
| Last Name* | Ebri |
| Company Email* | davidebri@dreamtop.cc.cd |
| Job Title* | Founder |
| Company Website* | https://dreamtop.cc.cd/ |
| How much funding have you raised?* | $0 / None (lowest option on the scale) |
| How many paying customers do you have today?* | 0 |
| Which VCs are you affiliated with?* | None |
| What is your Current Cloud Provider?* | Cloudflare (pick "Other" + Cloudflare if it is not listed) |
| What are your main use cases?* | Inference, LLMs |
| Share more details about your use case | "Building AI-native applications that call multiple model providers through one integration. Inference is the workload." |
| What GPUs do you need?* | H100 (or the smallest available option) |
| What is your monthly GPU spend?* | $0 |
| How many GPUs do you need? | 1–16, or leave blank if optional |
| Which model architecture are you using? | "Multiple frontier and open models through one API" — or leave blank |
| What's your timeline for deployment? | "12 months" (the conservative truthful option; "already live" would be false) |

- **Watch:** the field list is long and every answer above is checkable against the public record. Nothing here asserts traction.

### A2. Baseten for Startups — up to $25,000 for dedicated deployments/training + $2,500 Model APIs

- **Form:** https://www.baseten.co/talk-to-us/startup-program/ (five required fields, read today)
- **Dave's clicks:** none beyond submitting.
- **Cost:** $0.

| Field | Drafted value |
|---|---|
| Business email* | davidebri@dreamtop.cc.cd |
| Company website* | https://dreamtop.cc.cd/ |
| Funding round* | None / bootstrapped (lowest option) |
| Amount of Funding Raised* | 0 |
| What are you hoping to achieve with the Baseten Startup Program?* | "An independent studio building AI-native applications. The first product is in development and is not described publicly. The need is production inference for open models when it ships, starting small and scaling with usage." |

### A3. Scaleway Startup Program (Founders tier — up to €1,000 for one year)

- **Form:** https://www.scaleway.com/en/startup-program/ — one form covers Founders, Early Stage and Growth Stage.
- **Live rules read today:** identity verification is mandatory — "only applications with verified identities will be reviewed by our committee." The form explicitly offers **"I am not yet incorporated"** as a legal form.
- **Dave's clicks:** create a Scaleway account, then complete identity verification (his ID, his step). Without it the application is not reviewed.

| Field | Drafted value |
|---|---|
| What is your startup's legal form?* | I am not yet incorporated |
| Please share with us your website link* | https://dreamtop.cc.cd/ |
| Current cloud provider | Cloudflare (tick Google Cloud Platform only if it is genuinely used) |
| Funding / team / stage | None raised · 1 person · pre-launch |
| Program tier | Founders (the €1,000 tier is the one a pre-launch solo founder qualifies for) |

### A4. OVHcloud US Startup Program — $12,000 (US) for 12 months + 6 hours with an engineer

- **Form:** https://us.ovhcloud.com/startup-program/#join-our-program · direct contact startups.us@us.ovhcloud.com
- **Live process read today:** "1. Fill out and submit the form below. 2. Check your email for a request for additional information. 3. Respond promptly to the email with the requested information."
- **Dave's clicks:** the follow-up email is where the real application happens — it must be answered with the §3 wording, not with a product description.
- **Note:** the on-page form did not render its fields to an automated read; the identity block in §2 covers it. Country must be **United States** (US figures are $12,000/$120,000; the EU page quotes €10,000/€100,000).

### A5. JetBrains for Startups — 50% off up to 10 IDE/All Products subscriptions for five years

- **Form:** https://www.jetbrains.com/startups/#apply-for-startup-program · review within 7 days.
- **Live criteria read today:** privately owned · evidence the company was established within the last five years · a website or other discoverable online presence.
- **Dave's clicks:** none beyond submitting.
- **Two honest caveats:** (a) the benefit is a **discount on a purchase**, not a credit — applying is free, using it costs money, so it sits outside the zero-cost rule until he chooses to buy; (b) the "established within five years" evidence is not in hand — the domain registration record for `dreamtop.cc.cd` is the obvious document, and it has not been retrieved.

| Field | Drafted value |
|---|---|
| Company | DreamTop |
| Website | https://dreamtop.cc.cd/ |
| Contact | Ebri David Ebri · davidebri@dreamtop.cc.cd |
| Company type | Privately owned, independent, 1 person |
| Established | 2026 (evidence document to be attached) |

### A6. Notion for Startups — 3 months of Business Plan + AI credits (non-partner route)

- **Form:** https://www.notion.so/startups-apply → redirects to a Notion sign-in. The live page states: **"Only professional email domains are eligible for this offer."**
- **Dave's clicks:** create the Notion account with `davidebri@dreamtop.cc.cd` (password is his), then submit the form.
- **Live tiers read today:** 6 months with a partner code · **3 months for a non-partner startup** · **1 month for SMBs or teams under 10 employees**. A solo founder with a one-line site is likely to land on the 1-month tier — Notion says incomplete or unclear company presence ("an inactive website, limited company presence") affects verification. Expect 1 month, not 3.

### A7. ElevenLabs Startup Grants — 12 months of platform access (~680 hours of agent usage, stated value $5,500+)

- **Form:** https://elevenlabs.io/grants-application (Feathery-hosted; its questions did not render to an automated read — read them on the live page before submitting)
- **Live text read today:** "Fill out the application and tell us more about the startup you're building, your team, how you expect to grow." The eligibility list itself is rendered as audio and could not be read.
- **Dave's clicks:** an ElevenLabs account, then the form.
- **Disclosure warning:** the page states **"Sorry, we are not able to sign NDAs for Grant applications."** Anything typed here is read by their team with no confidentiality agreement. The §3 answers are what this packet proposes.

| Field | Drafted value |
|---|---|
| Email / account | davidebri@dreamtop.cc.cd |
| Company | DreamTop |
| Website | https://dreamtop.cc.cd/ |
| Tell us about the startup you're building | §3 "What are you building" |
| Your team | §3 "Team" |
| How you expect to grow | §3 "How do you expect to grow" |

### A8. Databricks / Neon Startup Program — up to $200,000 in credits

- **Form:** https://sites.google.com/databricks.com/startup-program-apply
- **Not ready:** the Google Sites form renders its questions in the browser only, so the exact fields could not be read. The §2 identity block and the §3 answers cover what it is known to ask (company, founders, product, market, infrastructure).
- **Weak point, stated honestly:** this program is judged on a credible live product page. `dreamtop.cc.cd` is a single line by design. Filing it as-is is likely to be rejected, and inventing a product page to satisfy it would break the site rules. Recommend filing only if Dave wants to describe the studio in more depth here.

## 5. Part B — blocked, with the exact missing item. Nothing here is drafted around a gate.

| Program | Value | The one thing missing | Why it cannot be worked around |
|---|---|---|---|
| **MongoDB for Startups** | up to $15,000 Atlas credits + Voyage AI tokens + 1:1 support | **Dave's LinkedIn URL** (the form's LinkedIn field is required; live text today: "Please provide a personal LinkedIn if the company does not have a public profile") | The eligibility text still asks for "a live product website and active company and founder profiles on LinkedIn". The one-line site is not a product website. Everything else is drafted and ready — see below. |
| **Modal for Startups** | free compute credits (amount disclosed only on approval) | **a payment method** | The live page states: "We require a payment method so that your Modal apps don't get interrupted after your credits run out." That breaks the zero-cost rule. |
| **OpenRouter for Startups** | up to $3,000 credits + 0% fees for 12 months | **a referral key from an approved OpenRouter partner** | Changed since the queue was written. The live page today lists "Referral from an approved OpenRouter partner" as an eligibility requirement and says "Applications require a referral key from one of our partners." Their partner list is not published. |
| **AWS Activate Founders** | $1,000 start, up to $5,000 | **an AWS account on a Paid Tier Plan (card)** | Live eligibility today: "Pre-series B, founded in the last 10 years, AWS Account on Paid Tier Plan". The professional email for the Builder ID is now available — the card is the only thing left. |
| **Google for Startups** | AI Studio access; up to $350,000 on the funded tier | **a Google Cloud billing account ID (18 characters)** | The application page is behind a Google sign-in, and a billing account requires a payment method. |
| **Microsoft for Startups** | $200 for 90 days, then $4,800 after business verification | **LinkedIn verification + payment information** | Live guide today: "Select Verify with LinkedIn… This step must be completed before creating an Azure account", then "Payment information". The $4,800 tranche additionally needs a registered name matching legal documents. |
| **Akamai Cloud Rise** | up to $120,000 in year one | **one traction factor** | Live criteria today: at least one of paid employees outside founders / active users who are not friends, family or investors / initial revenue / VC funding. Dave has none of these on record, so the application would be false or rejected. Not filed. |

### B1. MongoDB — everything else ready, waiting on the LinkedIn URL

| Field | Drafted value |
|---|---|
| Email Address* | davidebri@dreamtop.cc.cd (the page says a work email matching the website domain speeds verification) |
| First Name* | Ebri David |
| Last Name* | Ebri |
| Company* | DreamTop |
| Legal Name | leave blank — no legal entity exists, and this field is optional |
| Company URL/Domain* | https://dreamtop.cc.cd/ |
| LinkedIn* | **Dave to supply** |
| HQ Country* | United States |
| ZIP or Postal Code* | 32226 |
| Funding Stage* | Bootstrapped |
| Terms checkbox* | tick |

## 6. Part C — Band 1 leftovers. Each needs one click or one decision from Dave; no drafting required.

| Program | State | The single next action |
|---|---|---|
| AMD AI Developer Program | form rejected earlier because an AMD account already exists for ebridavid@gmail.com; a reset mail was sent | Dave pastes the Access Token from the AMD email into the reset page, sets a password, then the form is re-filed and the credit request goes in with github.com/Davidebri1 as the public profile. Worth doing first — the $100 credit expires 30 days after activation. |
| NVIDIA Developer Program | sign-up started, verification mail outstanding | Dave opens the verification link. Free tooling, immediate. |
| Qualcomm AI Hub | sign-up form open, password missing | Dave types a password and ticks the terms box. Free Workbench, immediate. |
| a16z speedrun | nothing submitted — reCAPTCHA gate | Dave ticks the captcha. **Equity decision attached:** SR008 is a 12-week in-person residency in San Francisco; applications now are considered for the next residency. |
| Google for Developers Program | joined — but on `pharcydeancient@gmail.com`, not ebridavid@gmail.com | Dave decides whether to leave it or rejoin on the account he wants. Free either way. |
| Intel Liftoff | **not fileable** | The program host `ai.cloud.intel.com` does not resolve, and the only live Intel startup form has no United States option in its country list. Re-check in a few days; nothing to submit today. |
| Y Combinator (Winter 2027) | saved, never submitted | Blocked on a one-minute founder video and profile gaps (date of birth, LinkedIn, education, work history). Also still carries the product name and the visionOS positioning in its saved answers — those were written by the filing session, not by Dave. |

## 7. Part D — still gated on an entity, a partner, or an equity decision. Untouched.

| Gate | Programs | Note |
|---|---|---|
| Incorporated entity | NVIDIA Inception (also needs a second named contact), Oracle Startup Growth Engine, Cloudflare for Startups Tier 3, Perplexity Main Street AI Accelerator, Supabase via Stripe Atlas, Microsoft's $4,800 tranche | Nothing here is filed. The queue's Band 3. |
| Partner / VC affiliation | Vercel for Startups, DigitalOcean Hatch, Linear for Startups, GitHub for Startups, AWS Activate Portfolio | Band 4. The Antler / a16z / Alchemist applications are the route to a partner, and each of those takes equity. |
| Equity decision | Techstars (next intake), Antler portal step, a16z, YC | Dave's call, not a paperwork gap. |
| Closed or paused | Anthropic Claude for Startups (cohort full), DigitalOcean Startups (paused until early 2027), Twilio AI Startup Searchlight (closed for 2026) | Watchlist only. |

## 8. Corrections to the queue, from today's live reads

1. **OpenRouter now requires a partner referral.** The queue's §6.1 says a referral is *not* a stated requirement. Today's `openrouter.ai/startups` lists "Referral from an approved OpenRouter partner" under "Are you eligible?" and answers "What if I don't have a partner referral key?" with "Applications require a referral key from one of our partners." The queue entry and §6.1 have been corrected. Credits on that page are now stated as **up to $3,000** (the `/startup-program` page still says up to $5,000).
2. **Modal requires a payment method** — the queue lists it as "file once the site is live". It is now listed as blocked under the zero-cost rule.
3. **MongoDB accepts a personal LinkedIn** when there is no public company profile (live form text). The queue says a personal profile alone is not enough — the form now says otherwise, though the eligibility paragraph still asks for both profiles. Both are recorded.
4. **Notion's tiers are 6 / 3 / 1 months** by partner status and company size. A solo founder should expect the 1-month tier.
5. **JetBrains reviews within 7 days** and the discount applies to purchases only, so it is not a zero-cost benefit.
6. **ElevenLabs does not sign NDAs** for grant applications — a disclosure risk that is now recorded next to the entry.

## 9. What has not been done

- **No form has been filled or submitted.** No account has been created for any program in this file.
- **No payment method has been entered anywhere**, and none will be.
- **The Alchemist application** that was submitted on 2026-12-06 still contains the product name, the visionOS positioning, the home address as company HQ, an incorporation date of 06/30/2027 and traction claims Dave never made. It has not been corrected or withdrawn — that is Dave's call, and the full record is in `mavis-application-disclosure-audit.md`.
- **The old Worker** at `dreamtop-site.ebridavid.workers.dev` still serves the rejected copy that names the product. It is no longer attached to the domain.
- **Inbound mail from an outside provider** (Gmail → davidebri@dreamtop.cc.cd) has not been tested. Outbound delivery and alias delivery are both proven; one email from Gmail to the mailbox would close it.
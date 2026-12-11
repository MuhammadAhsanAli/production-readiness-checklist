# Production-Readiness Checklist

15 checks I run before a web app gets real users, real data or real money. Most AI-built apps (Lovable, Bolt, Cursor, Replit) miss a few of these, and so do plenty of hand-built ones.

**Take the check in 3 minutes, with a score and fixes in priority order:** https://muhammadahsanali.vercel.app/production-readiness-score

Each answer is *yes* (2), *partly* (1) or *no* (0). Score = points / 30 × 100.

## Security & data
1. **Secrets out of the code and the browser.** API keys and database passwords live in server-side environment variables.
   *Fix:* move every secret to server-side env vars and rotate any key that was ever committed or shipped to the browser. Script: [`scripts/check-secrets.sh`](scripts/check-secrets.sh)
2. **Per-record authorization.** Every endpoint checks that this user may access *this* record, not just that they're logged in.
   *Fix:* add per-record checks. On Supabase, that means Row Level Security with real policies. Script: [`scripts/supabase-rls-check.sql`](scripts/supabase-rls-check.sql)
3. **Personal and payment data protected.** Validated on the server, never written to logs in plain text.
   *Fix:* validate input server-side, keep card data with your payment provider, strip personal data from logs and error reports.

## Reliability
4. **Backups you've restored.** Automatic backups, and at least one tested restore.
   *Fix:* turn on daily backups and do one restore. A backup you've never restored is a hope, not a plan.
5. **Error monitoring.** You hear about errors before users complain.
   *Fix:* add error tracking and uptime alerts.
6. **Heavy work in a queue.** Emails, imports, reports and AI calls run in the background, not inside the request.
   *Fix:* move slow or external work into a queue with retries.

## Performance & scale
7. **Key pages load in about 2 seconds** with realistic data.
   *Fix:* measure with production-sized data and fix the slowest pages first.
8. **Indexed tables, known slow queries.**
   *Fix:* turn on slow-query logging, add missing indexes, remove N+1 queries.
9. **You know what happens at 10x traffic**, or hosting scales on its own.
   *Fix:* run a simple load test on staging and find the first thing that breaks.

## Release process
10. **Code in Git, changes reviewed** before they go live.
11. **Automated releases** through a pipeline with at least smoke tests for login, payments and your core flow.
12. **Rollback in minutes.** Make it one step and practise it once.

## Cost & ownership
13. **You know your monthly hosting and AI/API costs**, and what drives them. Set budget alerts.
14. **Your company owns** the code, hosting, domain and data. Not a freelancer or a tool. Two people with admin access.
15. **Someone understands the codebase** well enough to change it safely.

Also useful before launch: [`scripts/check-headers.sh`](scripts/check-headers.sh) checks HTTPS and basic security headers on a live URL.

## Scripts
| Script | What it checks | Run |
|---|---|---|
| `check-secrets.sh` | Common secret patterns in tracked files and in your built frontend bundle | `bash scripts/check-secrets.sh [build-dir]` |
| `supabase-rls-check.sql` | Public tables without RLS, RLS with no policies, and policies open to everyone | Paste into the Supabase SQL editor |
| `check-headers.sh` | HTTPS redirect, HSTS, CSP, nosniff, framing and referrer headers | `bash scripts/check-headers.sh https://your-app.com` |

They're quick, read-only checks. A clean result doesn't mean the app is secure. It means the obvious holes are closed.

## About
I'm Muhammad Ahsan Ali, a software architect and consultant (SaaS, Laravel, AI). I make AI-built and legacy web apps production-ready: secure, fast and safe to scale. 12+ years, 100+ client projects. https://muhammadahsanali.vercel.app

MIT licensed. Issues and PRs welcome.

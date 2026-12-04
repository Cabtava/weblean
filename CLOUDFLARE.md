# Cloudflare deployment

## Inspected project — 2026-12-04

- Local project: `C:\Users\user\Desktop\weblean`
- Repository: `https://github.com/Cabtava/weblean`
- Production source branch: `main`; `gh-pages` is only the existing GitHub Pages publishing branch.
- Framework: none; static HTML, CSS, JavaScript and PNG assets.
- Package manager / application dependencies: none.
- Build command: none. The tracked `dist/` directory is already the production output.
- TypeScript and lint: not configured. JavaScript syntax can be checked with `node --check dist/app.js`.
- Server, Functions, database and environment variables: none required.
- Vercel configuration or dependencies: none found; nothing removed.
- Existing `.openai/hosting.json` is retained for the earlier Sites deployment. Cloudflare serves only `dist/` and does not need it.

## Preferred deployment: Pages Free with Git integration

Create the project through Git integration first so pushes to `main` can deploy automatically. A Pages Direct Upload project cannot later be converted to Git integration.

1. Sign in to Cloudflare and open **Workers & Pages > Create application > Continue to Pages > Import an existing Git repository** (labels may vary).
2. Authorize the Cloudflare GitHub integration for `Cabtava/weblean` only, then select that repository.
3. Use project name `weblean` if available, production branch `main`, framework **None**, repository root, no build command (or `exit 0`), and output directory `dist`.
4. Add no secrets or environment variables. Keep the Free plan; this website needs no paid Workers services.
5. Deploy and record the actual Cloudflare-assigned production URL. Do not assume `weblean.pages.dev` is available.

`wrangler.jsonc` declares the static output directory for CLI use. If the account requires a different project name, update `name` to the actual project name before using the CLI.

For CLI authorization, run `npx wrangler login` locally and approve the Cloudflare authorization page. Do not paste tokens into chat or the repository. After the Git-integrated Pages project exists, a manual production upload is also possible:

```powershell
npx wrangler pages deploy dist --project-name weblean --branch main
```

## Domain and DNS — pending authenticated access

Target canonical origin: `https://weblean.ge`. `www.weblean.ge` must redirect permanently to the apex, preserving paths and query strings.

Public DNS queries on 2026-12-04 returned NXDOMAIN for the apex NS/A/AAAA/MX/TXT records, `_dmarc` TXT and `www` CNAME. This does not prove that no records are stored at the registrar or establish domain registration status. DKIM selectors and other custom record names cannot be discovered reliably from these queries.

Before changing nameservers, inspect/export the full existing registrar/DNS zone. Copy every required MX, TXT, SPF, DKIM, DMARC, mail and verification record into Cloudflare. Preserve record content and mail-related DNS-only/proxy settings as appropriate. Do not replace unrelated records.

For an apex Pages custom domain, Cloudflare must host the DNS zone. Add `weblean.ge` on the Free zone plan, review the imported DNS records against the source export, and obtain the exact assigned nameserver pair from that zone's **Overview** page. Replace nameservers at the domain registrar only after the DNS inventory is reconciled. Nameservers have not yet been assigned or observed in this task; none are guessed here. Check existing DNSSEC/DS configuration before a nameserver migration to avoid validation failures.

After the zone becomes Active, use **Workers & Pages > the Pages project > Custom domains** to associate `weblean.ge`. Set up `www` with Cloudflare's documented www-to-apex Bulk Redirect configuration, preserving query strings and path suffixes; inspect existing `www` records first. Enable normal automatic HTTPS/Always Use HTTPS. Verify the actual certificate and redirects before claiming completion.

Do not redirect the working pages.dev URL to the custom domain until the custom domain is live. Add canonical page metadata once the domain has been verified.

## Required live verification

- Actual pages.dev URL, homepage, CSS, JavaScript and images return successfully over HTTPS.
- Desktop/mobile navigation and dialogs work; no layout overflow or runtime errors.
- `weblean.ge` resolves, serves the website with a valid certificate and redirects HTTP to HTTPS.
- `www.weblean.ge` redirects to the apex with paths and queries preserved.
- Cloudflare project/zone plan is Free; no paid services enabled.
- Existing mail and verification records match the pre-migration inventory.

## Company identity review

The site contains substantive company services and project content, but currently uses **Weblean**, not the full **Weblean LLC** legal name. Its contact dialog states that contact details will be added later; the brief download does not send an inquiry. A confirmed company contact method and legal identity should be added before using it for organization verification. Do not invent an email address, legal address or other company facts. The custom domain is not verified yet. Apple makes the final enrollment decision.

## Change record

- Added `.gitignore` to exclude local Wrangler state, environment files and logs.
- Added `wrangler.jsonc` with the existing `dist` output directory; no runtime services or secrets.
- Added this deployment runbook and inspection record.
- No changes to the website's visual design, content or functionality.
- No Cloudflare deployment or DNS modifications completed yet: Wrangler reported that authentication is required.

## References

- https://developers.cloudflare.com/pages/configuration/build-configuration/
- https://developers.cloudflare.com/pages/get-started/git-integration/
- https://developers.cloudflare.com/pages/get-started/direct-upload/
- https://developers.cloudflare.com/pages/configuration/custom-domains/
- https://developers.cloudflare.com/pages/how-to/www-redirect/
- https://developer.apple.com/help/account/membership/program-enrollment/

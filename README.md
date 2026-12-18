# Shaheen Group of Travels: public website

The public site for **shaheengroupoftravels.com**. Plain HTML and CSS, no build step and no backend.

The group-ticketing portal is a separate app at **portal.shaheengroupoftravels.com**. This site only links to it ("Agent login" → `/login`, "Register as agent" → `/register`).

## Files

| Path | What it is |
|---|---|
| `index.html` | The whole home page: services, for agents, about, contact |
| `404.html` | "Page not found" page |
| `assets/css/site.css` | All styles (brand colours at the top) |
| `assets/js/site.js` | Mobile menu and footer year (the page works without it) |
| `assets/img/` | Logo, social preview image (`og-image.png`) and the four service photos |
| `favicon.ico`, `favicon-32x32.png`, `apple-touch-icon.png` | Browser and phone icons |
| `robots.txt`, `sitemap.xml` | For search engines |
| `.htaccess` | Forces `https://` without `www`, sets caching, uses `404.html` |
| `deploy/deploy.sh`, `.github/workflows/deploy.yml` | Optional automatic upload |

## Before going live: fill in the placeholders

Placeholders show on the page as **striped yellow boxes** so they can't be missed. Find them all with:

```bash
grep -n -i "placeholder" index.html
```

- **WhatsApp:** replace `PLACEHOLDER_WHATSAPP` (3 links) with the number in international format, digits only, no `+` or spaces. Example format: `https://wa.me/<countrycode><number>`.
- **Contact list:** office address, phone, WhatsApp, email, office hours. Remove `class="ph"` from each line once it holds real text.
- **About us** text, and the short extra line under each service.
- **Social links** in the footer (`href="#"`).
- **Pictures** are free stock photos (see "Photo credits" below). To use your own, replace `assets/img/umrah.jpg`, `air.jpg`, `visa.jpg` or `tours.jpg` with a photo of about 1200×900 under the same name. Use only photos you own or have a licence for.

Don't add licence numbers, prices or reviews unless they are real and current.

## See it locally

```bash
cd /Users/mac/shaheen-website && python3 -m http.server 8090 --bind 127.0.0.1
```

Then open http://127.0.0.1:8090. (`.htaccess` is not used by this test server, so `/any-missing-page` shows a plain error here; on Hostinger it shows `404.html`.)

## Upload by hand (hPanel)

1. In hPanel open **Websites → shaheengroupoftravels.com → File Manager**. Go to the main domain's `public_html` (on most plans it is `domains/shaheengroupoftravels.com/public_html`; on older single-site plans just `public_html`).
2. **Check what is already there first.**
   - If there is a `portal` folder (hPanel sometimes puts a subdomain's files inside the main `public_html`), **leave it alone**.
   - Hostinger's placeholder `default.php` can be deleted.
   - If an `.htaccess` is already there, download a copy first: this site's `.htaccess` replaces it.
3. Upload these into `public_html`: `index.html`, `404.html`, `robots.txt`, `sitemap.xml`, `.htaccess`, `favicon.ico`, `favicon-32x32.png`, `apple-touch-icon.png` and the whole `assets` folder. (Easiest: zip them, upload the zip, then **Extract** it in File Manager.) File Manager hides dot files unless "Show hidden files" is on.
4. Do not upload `README.md`, `deploy/` or `.github/`.
5. In hPanel → **Security → SSL**, make sure the certificate covers both `shaheengroupoftravels.com` and `www.shaheengroupoftravels.com`.
6. Open https://shaheengroupoftravels.com and check the "Agent login" button opens the portal.

## Automatic deploys (GitHub Actions, optional)

`.github/workflows/deploy.yml` uploads the site over SSH on every push to `main` (or by hand with **Run workflow**). Hostinger SSH is available on the Premium/Business plans and above: hPanel → **Advanced → SSH Access**.

**What it will and won't touch.** `deploy/deploy.sh` uploads only the site's own files into `WEBSITE_PATH` and never deletes anything else. It removes only files that an earlier deploy of this site uploaded (it keeps a list in `public_html/.website-manifest`). It refuses to run if `WEBSITE_PATH` doesn't end in `/public_html`, contains `portal`, or holds a Laravel app. That last check stops it from overwriting the portal by mistake.

Setup, once:

1. Make an SSH key just for deploys (no passphrase):
   ```bash
   ssh-keygen -t ed25519 -f ~/.ssh/shaheen_website_deploy -N "" -C "website deploy"
   ```
   In hPanel → SSH Access, add the **public** key (`~/.ssh/shaheen_website_deploy.pub`). If the portal's deploy already has a key there, you may reuse it instead.
2. Get the server's host key: `ssh-keyscan -p <port> <host>` with the host and port shown in hPanel → SSH Access.
3. In GitHub, open this repo's **Settings → Secrets and variables → Actions** and add:

   | Kind | Name | Value |
   |---|---|---|
   | Secret | `SSH_HOST` | Server IP/host from hPanel |
   | Secret | `SSH_PORT` | Port from hPanel (Hostinger often uses `65002`) |
   | Secret | `SSH_USER` | e.g. `u123456789` |
   | Secret | `SSH_PRIVATE_KEY` | Contents of `~/.ssh/shaheen_website_deploy` (the private key) |
   | Secret | `SSH_KNOWN_HOSTS` | Output of step 2 |
   | Variable | `WEBSITE_PATH` | Full path of the **main domain's** public_html, e.g. `/home/u123456789/domains/shaheengroupoftravels.com/public_html` |

   Find the exact path with `pwd` in File Manager's terminal or over SSH. **It must not be the portal's folder.**
4. Optional: in **Settings → Environments**, add an environment named `production` with yourself as a required reviewer, to approve each deploy.
5. Push to `main`, or use **Actions → Deploy website → Run workflow**.

To test the script without a server, point it at an empty local folder whose name ends in `public_html`:

```bash
mkdir -p /tmp/test/public_html && WEBSITE_PATH=/tmp/test/public_html deploy/deploy.sh
```

## Photo credits

The service photos come from [Unsplash](https://unsplash.com) and are free to use under the [Unsplash License](https://unsplash.com/license) (commercial use allowed, credit not required). Downloaded 2026-12-18 at 1200×900.

| File | Photo | Photographer |
|---|---|---|
| `assets/img/umrah.jpg` | [Kaaba and clock tower in Mecca](https://unsplash.com/photos/6Aa4EeZTdqw) | Untung Bekti Nugroho |
| `assets/img/air.jpg` | [Airplane wing over clouds](https://unsplash.com/photos/KB9r_hTzyeQ) | Johny Goerend |
| `assets/img/visa.jpg` | [Passport with ink stamps](https://unsplash.com/photos/htQznS-Rx7w) | Kit (formerly ConvertKit) |
| `assets/img/tours.jpg` | [Family on a sandy beach](https://unsplash.com/photos/SIOdjcYotms) | Natalya Zaritskaya |

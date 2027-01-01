# _build — material for phase 2 (not published)

GitHub Pages builds the site from the repo root with Jekyll, and Jekyll skips folders that start with an underscore, so nothing in `_build/` is served at https://matbakh-dodo.github.io/menu/ . Keep it that way. Check with a direct request to `https://matbakh-dodo.github.io/menu/_build/setup.sql` after any change here: it must stay 404.

## What is in here

| File | What it is |
|---|---|
| `setup.sql` | The database half of phase 2. Run it once in the Supabase SQL editor. Adds a `stock` column, turns on RLS, gives the public menu read-only access, locks orders to a signed-in admin, and creates `place_order()`, which prices the order from `menu_items` (never from the browser), inserts it, and decrements stock in the same step. |
| `admin/index.html` | The admin site, static, no build step. Sign-in with Supabase Auth (email + password), then four tabs: orders with status buttons, sales for today and the last 7 days, stock per item with a «غير متوفر» switch, and manual order entry that calls `place_order`. Arabic, RTL, mobile-first. |
| `README.md` | This file. |

Nothing in here contains a secret: `admin/index.html` carries two placeholders, `__SUPABASE_URL__` and `__SUPABASE_ANON_KEY__`, that must be filled at install time. The anon key is public by design and is not a credential to protect; a `service_role` key must never be put in any file in this repo.

## What remains, in order

1. **Confirm who owns the Supabase project.** Project ref `qjtggzwqtrrsovzmjksr` (its URL and anon key sit in the old site's page source). Nobody recorded the login. If it is Medo's, sign in to supabase.com in the cloud browser once and work in it; if it is not, start a fresh free project under his account and migrate `menu_items` (63 rows) and `settings` (one row).
2. **Run `setup.sql`** in that project's SQL editor.
3. **Create his admin user** in Authentication (email pre-confirmed, so no inbox is needed) and save the password in the vault. He signs in once on the admin page.
4. **Fill the two placeholders** in `admin/index.html` and publish it. It must not be served from `/menu/` next to the public menu in a way that confuses visitors; either put it in its own repo (e.g. `matbakh-dodo/admin`) or at a path like `/menu/admin/` after checking that path is not linked from the public page.
5. **Point the public menu at the database.** Today `/menu/index.html` is fully static: 63 items inline, no Supabase anywhere. Phase 2 changes it to read `menu_items` and `settings` on load (and the realtime subscription if wanted) so his edits and the «غير متوفر» flag reach customers, and to submit orders through `place_order` instead of only opening WhatsApp.
6. **Check the consequences of step 2 before running it:** once RLS is on, the old `admin.html` in his repo can no longer read orders or write the menu with the anon key. That is intended, but he must know that from then on edits happen in the new admin site.

## Things a fresh agent would otherwise have to rediscover

- **Two GitHub accounts, do not mix them up.** Medo's own: `wwwmedo1052-alt`, repo `Dodo`, live at https://wwwmedo1052-alt.github.io/Dodo/ — that page is a working order app (cart, orders to Supabase, staff tools) and his credentials do not work for us (the saved password was rejected; GitHub has no Google sign-in on the login page). Ours: `matbakh-dodo`, created 31 Dec 2026 through Google SSO on `lmydw5069@gmail.com` (the Gmail Instinct made for him in November). Repo `matbakh-dodo/menu`, public, Pages from `main` root, live at https://matbakh-dodo.github.io/menu/ . His repo and data were never touched.
- **His old site's data is the live source of truth for prices**, not the PDF he sent: `menu_items` in Supabase. It matches the 63 items in the new menu except one row, below.
- **The open question on prices:** two rows are both named «بطاطس» with the same description, one at 70 in «الكريبات» and one at 20 in «الإضافات». In the database the crepe one is also stored under «الإضافات» at 20, which looks like an import error. The new menu uses 70 / «الكريبات» to match his page code and the printed menu. Ask him whether they are two products (one needs renaming) or one duplicated row (delete one) before changing his data.
- **Privacy hole in his old site, not in the new one:** the anon key in his old page can `SELECT` the `orders` table, so anyone reading his page source can list customer names, phones and addresses. That is what RLS in `setup.sql` closes. The new `/menu/` page has no backend at all.
- **Images:** the nine section photos are generated artwork, one per section, named `assets/cat-sandwiches.webp`, `cat-bechamel.webp`, and then `crepe, desserts, grill, meals, salads, sides, tagine` `.webp`, 900px wide, WebP, 64-120KB each. They are not his food. If he sends photos of his dishes, swap the files and keep the names.
- **GitHub's upload page renames files on collision** (`sandwiches (2).webp`). That is how two images were briefly missing on the live site. When uploading, check the filename the page shows before committing, and verify the URL afterwards.
- **The public menu was never verified at phone width on the live URL** (the cloud browser could not be resized); the 390px layout was verified on the local copy. Worth confirming on a real phone.
- **Order number on the menu:** 01128453664, his published orders line (it is Dalia's number; she handles orders). The WhatsApp button opens `https://wa.me/201128453664` with the full order pre-typed.
- **Hours and address** used: 14:00-23:00 daily, سوهاج، الشرق، بحري مستشفى الجامعة عند مشتل زهور الوادي, plus the 16 delivery zones and fees from his `settings` row.
- **The source files for the published site** (before the two renames) were built from `index.html` in this repo plus the local copies; the PDF print he sent never arrived, so nothing was transcribed from it.

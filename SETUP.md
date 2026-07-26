# WorshipSync — Supabase + Gemini + Vercel/Netlify setup

## 1. Supabase (data + image storage)
1. Create a project at supabase.com.
2. Go to **SQL Editor → New query**, paste the contents of `supabase-schema.sql`, and run it.
   This creates the `songs`, `setlists`, `members`, `admin_meta`, `live_session` tables, opens
   RLS policies (read the warning comment in that file), and creates a public `song-images`
   storage bucket.
3. Go to **Project Settings → API** and copy your **Project URL** and **anon public key**.
4. Open `index.html`, find:
   ```js
   const SUPABASE_URL = 'YOUR_SUPABASE_URL';
   const SUPABASE_ANON_KEY = 'YOUR_SUPABASE_ANON_KEY';
   ```
   and paste in your real values.

## 2. Google AI Studio (Gemini, for the AI chat + key-detection features)
1. Go to aistudio.google.com and sign in.
2. Click **Get API key → Create API key**. Copy it.
3. **Do not paste this key into index.html.** It must stay server-side — anyone who
   opened your site's source could steal a client-side key and run up your bill.
   Instead it goes into an environment variable on your host (step 3 below).

The app calls its own `/api/gemini` endpoint, which forwards to Gemini using the key
from the server environment. That endpoint is `api/gemini.js` (Vercel) or
`netlify/functions/gemini.js` + `netlify.toml` (Netlify) — already included here.

## 3. Deploy

### Option A — Vercel
1. Push this folder to a GitHub repo, then **Import Project** in Vercel (or run `vercel` from this folder with the Vercel CLI).
2. In **Project Settings → Environment Variables**, add:
   - `GEMINI_API_KEY` = the key from step 2.
3. Deploy. `api/gemini.js` is picked up automatically — no config needed.
4. To test locally first: `npm i -g vercel`, then `vercel dev` from this folder (plain
   double-clicking `index.html` won't run the `/api` function).

### Option B — Netlify
1. Push this folder to a GitHub repo, then **Add new site → Import an existing project** in Netlify.
2. In **Site settings → Environment variables**, add `GEMINI_API_KEY`.
3. Netlify auto-detects `netlify/functions/gemini.js`; `netlify.toml` routes
   `/api/gemini` to it, so no code changes are needed.
4. To test locally: `npm i -g netlify-cli`, then `netlify dev` from this folder.

## 4. First run
- Open your deployed URL, enter your name to join the team.
- Long-press (or right-click on desktop) the "WorshipSync" wordmark to claim admin access
  and set an admin password — same secret gesture as before.
- Add a song: the photo now uploads to Supabase Storage instead of being stored as a
  giant base64 blob, so the database stays small and images load fast.

## What changed from the original Claude-artifact version
| Piece | Before | Now |
|---|---|---|
| Shared data (songs, setlists, members, live session) | `window.storage` (Claude-only) | Supabase Postgres |
| Song images | base64 data URL in storage | uploaded to Supabase Storage, public URL saved |
| Per-device data (profile, theme, admin unlock) | `window.storage` (personal) | `localStorage` |
| AI chat + key detection | Anthropic API called directly from the browser | `/api/gemini` serverless proxy → Gemini API (key stays server-side) |

Everything else — rendering, admin gesture, key-clash detection, live broadcast polling,
reader/performance mode — is unchanged.

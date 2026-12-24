# excalidraw-nextjs

A Next.js app that hosts the [Excalidraw](https://github.com/excalidraw/excalidraw) whiteboard (`@excalidraw/excalidraw`) at the root route. Opening the app shows the full-screen Excalidraw editor.

- Excalidraw is rendered client-side only (dynamic import with `ssr: false`, see `app/page.tsx` and `app/excalidraw-wrapper.tsx`), and Next.js builds a static export (`output: "export"` into `out/`).
- Excalidraw's fonts are self-hosted, external embeds/AI features are disabled, and Nginx enforces a strict Content Security Policy so the app makes no external requests. `scripts/copy-excalidraw-fonts.mjs` copies the fonts from `node_modules` to `public/excalidraw-assets/fonts` on `npm install`, `npm run dev` and `npm run build`. This folder is generated and git-ignored.
- Drawings are not persisted on the server.

## Local development

```bash
npm install
npm run dev
```

Open [http://localhost:3000](http://localhost:3000).

Other scripts: `npm run build` (static export into `out/`), `npm run lint` (Biome checks), and `npm run format` (format with Biome).

## Docker

The `Dockerfile` is a multi-stage build that exports the static site with Next.js and serves it from an unprivileged, digest-pinned `nginxinc/nginx-unprivileged` image running as UID `101` on port `3000` with read-only static assets and HTTP security headers (`nginx.conf`).

### Build the image

```bash
docker build -t excalidraw-nextjs .
# or
npm run docker:build
```

### Run the image locally

```bash
docker run --rm --init \
  --read-only \
  --tmpfs /tmp:noexec,nosuid,size=64m \
  --cap-drop=ALL \
  --security-opt=no-new-privileges:true \
  --pids-limit=100 \
  --memory=128m \
  --cpus=1 \
  -p 127.0.0.1:3000:3000 \
  excalidraw-nextjs
# or
npm run docker:run
```

Open [http://localhost:3000](http://localhost:3000). To use a different host port, e.g. 8080: `-p 127.0.0.1:8080:3000`.

### Test the image

1. Check the health endpoint and page response (expected: `200`):

   ```bash
   curl -s -o /dev/null -w "%{http_code}\n" http://127.0.0.1:3000/healthz
   curl -s -I http://127.0.0.1:3000/
   ```

2. Open the app in a browser with the developer tools Network tab open, draw something, and use the text tool with different fonts. All requests should go to `localhost`, with none to a CDN and no CSP errors in the console.

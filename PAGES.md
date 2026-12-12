# The Forgotten Oath — GitHub Pages

## Local release preview

Use the standard Godot **4.8.stable** editor and matching export templates
(`4.8.stable/web_nothreads_release.zip`), plus Python 3.9+. From the repo root:

```sh
mkdir -p projects/oath/build/web
godot --headless --path projects/oath --import
godot --headless --path projects/oath --export-release Web build/web/index.html
python3 scripts/oath_pages.py --stage --serve
```

Visit **http://127.0.0.1:8060/Game/** in a WebGL 2 browser. Use `--port 8080`
to change the port; Ctrl+C stops the preview. Check loading, first input,
audio, landscape touch controls and the browser console. Confirm that requests
stay under `/Game/` and `index.wasm` returns `application/wasm`. Compatibility
and single-threaded Web avoid cross-origin isolation headers on Pages.

With no flags the script validates `build/web` only. It checks the loader,
worklets, PCK/WASM headers, sizes and relative shell references. `--stage`
replaces the generated `projects/oath/.godot/oath-pages/` directory with just
the Web files, byte-for-byte, plus `licenses.txt` assembled from the game's
attribution and license files. Godot fills `shell.html` during export. `--serve`
alone previews the validated export directly.

**Editor:** Enable **Oath Pages** in Project Settings → Plugins. After exporting
Web, choose **Project → Tools → Oath Pages: Validate and Stage Web**. The report
offers to open the staging folder. This uses the same local script (`python3`,
or `python` on Windows). Keep the repo layout intact.

## Authorized publishing

1. A maintainer sets **Settings → Pages → Source → GitHub Actions** and
   restricts the `github-pages` environment to the default branch. Configure
   required reviewers there if approvals are needed. Publishing replaces
   the repository's entire Pages site.
2. With the workflow on the default branch, a user with repository write access
   opens **Actions → The Forgotten Oath · Pages → Run workflow**. Leave
   **Publish** unchecked for a build-only run. Inspect the `github-pages`
   artifact (`artifact.tar` inside the download; one-day retention).
3. To publish, select the default branch, explicitly check **Publish** and run.
   The deploy job requires a successful build, this confirmation and a default
   branch dispatch. Use the deployment URL shown by Actions. For a repository
   named `Game`, the usual URL is `https://OWNER.github.io/Game/`; the artifact
   has `index.html` at its root.

Only manual dispatch triggers the workflow. The build has read-only contents
access and checks SHA-512 hashes from the official Godot 4.8 release. Only
deployment gets Pages write and OIDC permissions. No repository secrets needed.

## Reproduce the smoke check

With the `astra-smoke` Web export available locally, run:

```sh
python3 scripts/oath_pages.py --project projects/astra-smoke --stage --serve
```

In another terminal:

```sh
curl -I http://127.0.0.1:8060/Game/index.wasm  # 200, application/wasm
curl -I http://127.0.0.1:8060/index.js          # 404 outside /Game/
actionlint .github/workflows/oath-pages.yml
```

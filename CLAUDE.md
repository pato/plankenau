# plankenau.com

Static site plus a Jekyll blog (`blog_jekyll/`, published as `/blog`). Served by Caddy on **plankenau2**;
its rules (redirects, folder listings, 404 page) are in `caddy/sites/plankenau.com.caddy` in the server
repo, `~/workspace/private/plankenau-server`.

## Deploying
- `just diff` shows what a deploy would change; `just deploy` publishes (asks first). Only deploy when
  the user asks. It publishes **committed** files only; push to GitHub separately.
- `just preview` serves the blog locally, including uncommitted posts.
- The server also has files that aren't in this repo (`i/`, `img/`, `docs/`, `digdown/`, …). Never sync this
  folder with `rsync --delete` or the server repo's `just sync-site`: that would delete them.
- A single file that doesn't belong in git, like a screenshot for `/i/`:
  `rsync --chmod=F644 pic.png plankenau2:/srv/plankenau/data/sites/plankenau.com/i/`
- The old way (`git push web`, a hook on the old server) is retired.
- This repo is public, and `README.md` is also served on the site: no secrets in either.

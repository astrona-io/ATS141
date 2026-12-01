---
title: Why Each Step Works
order: 1
summary: How each key of the Compose file maps to what the checks look for.
---

# Why Each Step Works

**`name: web-141-0201`.** The project name prefixes every container, network and volume. Without it, Compose would take the folder name, which is the same here, but the explicit name keeps the project stable if the folder moves.

**`"8081:80"`.** The host port comes first. nginx listens on port `80` in the container, and the check fetches the page on host port `8081`.

**`./html:/usr/share/nginx/html:ro`.** The leading `./` makes it a bind mount of the folder next to `compose.yaml`. nginx serves files from `/usr/share/nginx/html`, so the page from `index.html` appears. `:ro` stops the container from changing the files.

**`cache-data:/data` and the top-level `volumes` key.** A plain name is a named volume, and Compose needs it declared at the top level. Compose creates it as `web-141-0201_cache-data`, which the check `cache-volume` looks for on `/data`.

**`depends_on`.** Compose starts `cache` before `web`. The check reads it from the model that `docker compose config` prints.

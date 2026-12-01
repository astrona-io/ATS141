---
title: Common Mistakes
order: 2
summary: What the checks reject and how to fix it.
---

# Common Mistakes

**`html:/usr/share/nginx/html`.** Without `./`, Compose reads `html` as a named volume, and nginx serves an empty folder. Write `./html`.

**Missing `:ro`.** The page still works, but the check `compose-file` asks for a read-only mount and fails.

**The volume only under the service.** Without the top-level `volumes: cache-data:` entry, `docker compose config` fails with `refers to undefined volume cache-data`.

**`"80:8081"`.** This publishes host port `80`. Swap the numbers: host port first, container port second.

**A file in another folder.** The check reads `/home/student/web-141-0201/compose.yaml`. A file elsewhere, or with another name, is not found.

**Containers started with `docker run`.** The checks look for the containers that Compose names `web-141-0201-web-1` and `web-141-0201-cache-1`, with the Compose project label.

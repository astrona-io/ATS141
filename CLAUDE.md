# Writing style for this repo

All study text here (course pages, lab docs, READMEs, comments in YAML and
scripts) is for people learning a technical subject. This course is for
complete beginners: many readers have never used a container, are not native
English speakers and have no university degree.

## Technical documentation in plain English

This is technical documentation. Say exactly what the system does, with the
real technical terms, in clear and simple English. Never hide a concept
behind a metaphor, a made-up name or a vague word: the reader must learn the
words they will meet in the product, the logs and the documentation.

Strict guidelines:

1. Use the correct technical term every time (image, container, layer,
   registry, tag, digest, volume, bind mount, network, Compose project). The
   first time a term appears in a file, define it in one plain sentence that
   says what it is and what it does. Spell out every acronym on first use.
2. No metaphors or analogies in explanations. Not "a shipping container" or
   "a recipe", but "an image is a read-only set of file system layers plus
   settings"; not "a box", but "a container".
3. Simple sentences. Target a Flesch-Kincaid Grade Level of 8 or 9 for the
   prose around the terms. Keep sentences direct; split long sentences into
   two. No corporate buzzwords.
4. Use short paragraphs (max 3-4 sentences per paragraph).
5. Use the active voice ("the Docker daemon pulls the image", not "the image
   is pulled").

## How this applies to course material

- **Know which file you are in.** A module has a short landing page, a few
  deep-dive parts and a summary page. The landing page is a map: goals, what
  to know first, the order of the parts. The real teaching goes in the parts.
  The summary closes the module. A lab
  has a task, a step-by-step solution and a short intro. Keep each file to its
  job. Do not add "Prerequisite: ... Next: ..." navigation lines to pages;
  the landing page and the course outline already give the order.
- **Name files in steps of ten.** The folder view shows the reading order.
  A section starts with `00-introduction.md`. Modules are `module-10`,
  `module-20`, `module-30`. In a module, the landing page is `course-000.md`,
  the parts are `course-010-<slug>.md`, `course-020-<slug>.md`, and the
  summary is always `course-100-summary.md`. Lab folders and lab names keep
  their own numbers, and question `id`s never change.
- **Keep each part short.** One idea per part, about 5 to 8 minutes of
  reading and at most about 8 command blocks, so a learner can finish it with
  the playground in one sitting of about 15 minutes. Split at a natural seam
  where each half ends with something the learner has seen work. Never split
  only to hit a number. When you split, give the new part a free step-ten
  number (or renumber the parts), fix every "Part N" reference in the module
  and `astrona.yaml`.
- **Read like a book, not like a web page.** Each part reads as a chapter of
  a technical book. Open with a short paragraph on the problem it solves and
  why it matters. Link each paragraph to the next with a transition sentence.
  Close with a paragraph that sums up what the reader now knows and the
  question still open, before `## Common pitfalls`. Write
  explanations as prose; keep bullets for real lists (fields, ordered steps,
  options). Use `##` only when the topic changes and `###` only inside a long
  section, never for a single command. Weave hands-on steps into the text:
  one or two sentences on what to run and why, the command, the real output,
  then a sentence or two on what it shows.
- **The module ends with a summary.** The last page of every module is
  `course-100-summary.md` with the title `# Summary`: a few short prose
  paragraphs on what the reader learned, organised by idea, optionally with
  one short list of key facts. It names no parts, modules, sections or
  chapters, and has no links, lab table, quiz or commands. Its last line is
  `<!-- astrona:playground:destroy -->` on its own line; the platform turns it
  into the step that removes the playground.
- **Every heading gets an intro.** A `##` section that has `###`
  subsections starts with one to three sentences that say what the section
  is about and why it matters, before the first `###`. Never put a `###`
  directly under a `##`.
- **Every module stands on its own.** Never refer to other sections or
  modules: no "see section 040", "as module 3 showed", "you met this in
  section 000", and no links to pages in another module. If the reader needs
  a fact from elsewhere, state the fact directly in one or two sentences.
  This also goes for parts of the same module: never write "Part 2 shows",
  "from Part 1" or "as in Part 3". Say the fact itself ("the commands below
  need the `scout` `DestinationRule` applied"). This includes the summary.
  The landing page does not have a "Where this fits" section.
- **Write words out in full.** Do not use informal short forms in prose:
  write "communications", "configuration", "repository", "administrator",
  "for example" and "that is", never "comms", "config", "repo", "admin",
  "e.g." or "i.e.". Names in code, commands and file paths stay as they are.
- **Exam terms stay.** The product's own names are what the reader must learn
  (for example a resource kind, a field, a command). Use them as they are and
  define each one in plain technical words the first time it appears in a
  file. Spell out acronyms on first use, with a short plain meaning.
- **The space theme is only for example names.** Example containers, images
  and volumes may have short space names (`beacon`, `probe`, `relay`,
  `orbit-net`, `cargo`), and a lab task may open with one sentence of
  scenario. The explanation around an example is plain technical text, and
  titles of pages and labs name the technical task ("Publish A Container
  Port"), not a space story.
- **Show one real example before the rule.** Start with a concrete case the
  reader can run, then give the general rule.
- **Say which part does the work.** Beginners mix up the Docker CLI, the
  Docker daemon (`dockerd`), containerd, the registry and the container.
  Whenever something happens, say which component did it.
- **Explain why before how.** Every new command or option starts with the
  problem it solves. Then show one command at a time, with its real output,
  then a sentence on what the output shows. Every page that creates
  containers, images, volumes or networks also shows how to remove them.
- **Never change code to fit the style.** Commands, configuration files, field
  names, resource names, log lines and command output stay exactly as they
  are. They were run and checked on a real system. Never make up command
  output. If you shorten it, say that you did.
- **Prose only.** The grade-level and sentence rules apply to explanations.
  They do not apply to code blocks, tables of field names or reference lists
  (those may stay short and dense).
- **Keep the page furniture the same.** Hands-on steps are part of the prose
  (see "Read like a book"), not boxes or headings of their own. A `> [!TIP]` box is
  only for a real tip: advice the reader can reuse beyond this one step (a
  habit, a shortcut, how to spot a problem). Everything else
  is a normal sentence: notes about the current step ("if the log line is
  old, run it again"), background facts, optional extra steps, and plain
  information. Never a command snippet, never two in a row, and most pages
  need zero or one tip. Each part ends with a
  `## Common pitfalls` `> [!WARNING]` block for that part only. Draw a
  picture wherever it explains a flow, an order, a state change or who does
  what better than text. Prefer a hand-drawn SVG in the module's `images/`
  folder (shown with `![Diagram: what it shows](images/<name>.svg)`): light
  box fills with dark text so it reads on light and dark pages, green for
  allowed, red dashed for dropped, real names in monospace, a `<title>` and
  `<desc>`. When an image has a version for each theme, name the pair
  `<name>.light.svg` and `<name>.dark.svg` (or `.png`) and show it with a
  `<picture>` element, the dark file as the `prefers-color-scheme: dark`
  source and the light file as the `<img>`:

  ```html
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="images/image-layers.dark.png">
    <img src="images/image-layers.light.png" alt="An image made of read-only layers">
  </picture>
  ```

  A dark image without `.dark.` in its name is shown on the light theme, so
  never give a dark drawing a plain name. One image that reads on both
  themes keeps a plain name and the Markdown image link above.
  Mermaid is still fine for a quick flow. Keep either under about
  12 boxes, and follow it with one sentence that says what it shows.
- **Labs come right after the part they practise.** Do not collect all
  graded labs at the end of a module. In `astrona.yaml`, put each lab (its
  `question.md` reading and the `lab` entry) right after the reading part it
  tests. If a part teaches a gradeable skill and no lab covers it, create a
  new lab. The part itself ends with `## Common pitfalls`; it has no
  `## Your mission` section or lab commands, because the platform shows the
  lab right after it.
- **Mermaid without HTML.** The platform renders Mermaid with HTML labels
  switched off, so `<br/>` and any other HTML tag break the drawing. Rules:
  - One line per box, no `<br/>`, no HTML. Keep the box to the thing's name
    (`"scout-v2"`, `"istiod"`, `"Service: scout"`).
  - Put the logic on the arrows: `E -->|"version: v2"| P2`,
    `I -->|"CDS"| C`, `A -->|"end-user: jason"| B`. Keep edge labels short.
  - Quote every label. Prefer `flowchart TB`; use `LR` only for a short chain.
  - Sequence diagrams: short participant aliases (`participant S as shuttle`)
    and short message text.
  - Anything longer (cluster names, full hostnames) goes in the sentence under
    the diagram.
- **Every course starts with an Introduction.** It lives in `sections/intro/`
  and is the first entry in `astrona.yaml` (`id: module-intro`, title
  "Introduction"). It has exactly these four pages, in this order:
  - `00-introduction.md`, `# Introduction`: what the introduction covers and its three
    pages, named in prose (no links), ending with the topic the course starts
    with.
  - `10-welcome.md`, `# Welcome To The Course`: who the course is for,
    the domain and what the reader can do at the end, the words the
    course uses, the example app, how the course is laid out and how to read
    a page.
  - `20-get-your-machine-ready.md`, `# Get Your Machine Ready`: the
    tools to install, the `astrona` commands used every day, and what to do
    when a start goes wrong.
  - `30-how-this-course-is-made.md`, `# How This Course Is Made`: how
    content is written and checked, "About the authors" (one HTML
    `<table>` per author or maintainer, no header row: 320 × 320 PNG photo, shown at 120 × 120, from
    `images/author/<handle>.png` beside one cell with three lines split by `<br>`:
    the bold name, a short bio, then the GitHub link and optional LinkedIn link; roles live only in `AUTHORS.md`; the format is in CONTRIBUTING.md;
    it must match `AUTHORS.md`, and `scripts/ci/check-authors.py` checks it),
    how to report a mistake, and the license.
  The Introduction teaches no product content and has no playground, labs or
  summary. Its only links are the repository's contributors page, issues
  page and license, and the GitHub and LinkedIn profiles of the authors.
- **No links to other course files.** A course page (every reading listed in
  `astrona.yaml`, the playground guide `docs/overview.md`, and a lab's
  `question.md` and `solution.md`) never links to or points the reader at
  another page or file of the repository: no links to parts, summaries,
  labs, `question.md`, other modules, sections or the Introduction, and no
  "see `practice.md`" or "open `config.yaml`". The platform shows the pages in
  the order of `astrona.yaml`, so a link only adds a second, often wrong,
  path. Name a thing in plain words when the reader needs it ("the task is on
  the next page"), and state a fact on the page itself instead of sending the
  reader somewhere else. Repository files for authors (the root `README.md`,
  a playground's `README.md`) may link.
- **No links to outside sources.** Course pages, labs and playground docs do
  not link to or point at outside websites (the one exception is the
  `resources` field of a lab entry in `astrona.yaml`) (official docs, GitHub, blogs,
  RFCs), and they have no "Reference" or "Official docs" lists. Everything the
  reader needs is explained on the page itself. Not affected: addresses the
  reader actually uses in a command or browser (`http://127.0.0.1:9080`,
  `curl https://httpbin.org`), and the Introduction's contributors and
  "report a mistake" links.
- **Files go to a file first.** Whenever the reader writes a Dockerfile, a
  `compose.yaml`, a `.dockerignore` or an application file, use separate
  steps:
  1. "Save this as `Dockerfile`:" followed by a plain ` ```dockerfile `
     (or ` ```yaml `, ` ```python `) block with only the file. No
     `cat > file <<'EOF'` and no shell around it.
  2. "Build it:" or "Start it:" followed by a ` ```sh ` block with the
     command, such as `docker build -t probe:1.0 .` or `docker compose up -d`.
  3. "Then check the result:" followed by the check commands and their real
     output.
  Use a file the first time it appears; do not show it once "to read" and
  paste it again later. Never tell the reader to use a file from the
  playground's folder on the host: the playground runs in a VM.
- **Helpers have readable names.** Shell helper functions and variables use
  names that say what they do (`check_route`, `count_versions`,
  `$SERVICE_URL`), never single letters.

## Docker labs (ATS136–ATS141)

The Docker Fundamentals course has no certification exam. Its labs still
follow the exam-style mechanics of ATS031: a short task, graders that check
the live result, and a reference solution that `astrona test` runs in CI.

- **One VM per lab.** Every lab and playground is one QEMU virtual machine
  (`runtime.type: qemu`) from an Ubuntu 24.04 base image. The image reference
  lives in exactly one place per environment: `runtime.qemu[0].image.source`
  in its `config.yaml`. When the image changes, change only that line in
  every `config.yaml`.
- **Pinned Docker Engine.** `bootstrap/helpers.sh` (a byte-for-byte copy of
  `scripts/ci/lab-files/docker-helpers.sh`) installs Docker Engine from
  Docker's own apt repository with pinned package versions, as on
  docs.docker.com/engine/install/ubuntu, and adds `student` to the `docker`
  group. The install lab skips `install_docker`, so its VM starts without
  Docker Engine. Change the versions only in the shared file, then copy it
  into every lab and run `scripts/ci/vm-lab.py` on every lab and playground.
- **Preload and pin every image.** Every image a lab or playground uses is
  pulled in `bootstrap/setup.sh` with `preload`, by a pinned tag that was
  checked upstream (tag and index digest), never by `latest` unless the page
  teaches `latest`. The daemon uses the `mirror.gcr.io` registry mirror, so
  the labs do not hit the Docker Hub pull limit. A lab that builds an image
  uses only preloaded base images.
- **The lab registry.** Modules that teach push and pull run the `registry`
  image on `localhost:5000` with `start_registry`. With a user and a bcrypt
  hash it asks for a login.
- **Own names.** Every container, image, volume, network and Compose project
  of a lab ends with the lab suffix `<course>-<module><lab>`, for example
  `web-138-0101` for `ats-138-lab-010-01-01`. `testing/requirements.json`
  names the lab, the runtime and the prefix.
- **The lab VM guard.** `vm/install.sh` writes the lab name to
  `/etc/astrona-lab-name`. `validate.sh`, `solution/apply.sh` and
  `testing/check.py` refuse to run when the file holds another name.
- **One grader per outcome.** `config.yaml` lists `validation.scripts`, one
  per outcome, each with `description` and `points`, sourced from
  `vm/validate-<outcome>.sh`. `validation/validate-<outcome>.sh`, `check.py`,
  `verify-start.sh` and `wait-solved.sh` are identical in every lab; do not
  edit them per lab. Put each outcome's checks in `testing/live.py` under
  `if wants('<outcome>'):`, with the guard that needs the learner's object at
  the top of the block.
- **All or nothing.** An untouched lab fails every outcome, and the reference
  solution passes every outcome. `testing.init` proves both:
  `vm/verify-start.sh`, then `vm/apply-solution.sh`, then `vm/wait-solved.sh`.
- **Generated vm/ files.** astrona pipes each script alone into the VM, so
  `scripts/ci/vm-lab.py <lab>` writes `vm/install.sh` (all lab files in one
  script) and the `vm/` wrappers. Run it after every change to a lab file;
  CI fails on a stale `vm/` folder. A playground's `bootstrap/setup.sh`
  carries a generated copy of the helpers between two marker lines.
- **Difficulty.** Level 1 labs are `difficulty: beginner`, level 2 labs are
  `difficulty: intermediate`. Never `advanced`. `estimated_duration` is at
  most `20m`.
- **Hands off** `task_kind` and `topic`: other tooling owns them. The labs
  have no `tags` and no exam fields.

### Lab docs: question and solution

`question.md` and `solution.md` have no front matter and no login lines: the
learner is already inside the lab VM.

`question.md` is short and has no hints. In plain words it says:

- `# <Title>`, then one or two sentences on what the VM already has;
- the task as numbered points, one per grader outcome;
- one line on how the learner knows the work is done (for example "the page
  answers on port 8080"), and one line of constraints.

`solution.md` solves the task step by step for a beginner:

- `# <Title> — Solution`, then one paragraph: keep `astrona submit --watch`
  running in a second terminal; each check passes as its task is done.
- `## Step 1: look at the starting state` with read-only commands.
- One `## Step N: <what> (check `<outcome>`)` per task, with the command, its
  real output and a sentence on what it shows.
- The last step runs `astrona submit --watch` until every check is green,
  then `astrona submit`, which grades for real and ends the attempt.

Where it helps, a lab also has `solution.explained.md` (why each step works)
and `solution.common-mistakes.md` (what the graders reject and why). Both
have front matter with `title`, `order` and `summary`. astrona finds them by
their file name; they are not listed in `config.yaml` or `astrona.yaml`.

## About this repo (ATS141 only)

The course covers **Multi-Container Apps**, weighted **20%** of **Docker
Fundamentals** (Astrona's own domain plan; there is no official exam). It is
part of the **ATP026** track. `README.md` lists the modules.

Each module with a lab has one private, ungraded playground
(`module-N0/playground/`) and graded labs (`module-N0/labs/lab-NN/`). Modules
without a lab have no playground: their landing page has no
`<!-- astrona:playground -->` and their summary no destroy marker.

The labs and playgrounds have not been run end to end yet. Command output on
the pages comes from Docker Engine 29.10.1, and the sentence in
`sections/intro/30-how-this-course-is-made.md` that says the authors are still
running every lab stays until they all pass.

### Reusable question data

Each module has one `sections/section-010/module-N0/quiz.yaml` with 5–8
questions, and the course ends with `sections/final-domain-quiz.yaml`. The
contract is `scripts/ci/question-bank.schema.json` (`exam_code: DOCKER` is a
fixed course code, not an exam). Questions carry no level or topic tags.
Register every bank in `astrona.yaml` as a `type: quiz` entry after the
summary it checks.

### Checks before a pull request

Check facts against docs.docker.com and the documentation of each image.
Run the same checks as CI (`.github/workflows/labs.yml`):

```sh
python3 -m pip install -r scripts/ci/requirements.txt
python3 scripts/ci/test-course-structure.py
python3 scripts/ci/check-course-structure.py   # registration, module order, lab layout
python3 scripts/ci/test-assessments.py
python3 scripts/ci/check-assessments.py        # quiz banks against the schema
python3 scripts/ci/check-authors.py            # intro page 30 against AUTHORS.md
```

CI boots only the labs and playgrounds a pull request changes
(`scripts/ci/list-environments.sh`). Publishing a GitHub release runs
`.github/workflows/release.yml`, which pushes a locked OCI copy of the course
to `ghcr.io/<owner>/courses/<repo>:<version>`.

The repository holds only what the platform and CI read: no planning,
coverage, sources or authoring files.

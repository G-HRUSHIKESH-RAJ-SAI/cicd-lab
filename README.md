# GitHub Actions lab: build, test, release

You will write one file, `.github/workflows/cicd.yml`. With it, every push to `main` builds the program,
tests it, and publishes it as a GitHub release, with no human step (**continuous deployment**):

```
 build ──► test ──► release
```

The repository already has two files. Read them, but do not change them:

- `arithmetic.c`: a small calculator. `arithmetic add 2 3` prints `5`.
- `test.sh`: 8 tests. It prints `PASS: …` per test and `All 8 tests passed.` at the end, or stops at the
  first `FAIL: …` with exit code 1, which fails the job.

## Before you start (5 minutes)

1. Sign in to GitHub (create a free account if you have none).
2. On this template's page, click **Use this template → Create a new repository**.
   - Owner: **your own account**. Repository name: **`cicd-lab`** (exactly).
   - Visibility: **Public** (Actions are free and unlimited on public repositories).
3. Submit your GitHub **username** on the course form. That is your submission; the grader finds
   `github.com/<username>/cicd-lab` by itself.

## Two things that differ from GitLab

- **Jobs run in parallel unless you say otherwise.** A job waits for another only if it has
  `needs: <job>`. There are no stages. (Without `needs`, a run can even turn green by luck, when
  build happens to finish first. It is still wrong, and the grader checks for it.)
- **Every job starts on a fresh virtual machine with an empty folder.** To get your repository's files,
  the job must run the `actions/checkout` action. A file made by one job reaches another job only through
  `actions/upload-artifact` and `actions/download-artifact`.

## Requirements

1. The file is `.github/workflows/cicd.yml` and runs on every push to `main`.
2. Three jobs, named exactly `build`, `test` and `release`, each with `runs-on: ubuntu-latest`.
3. **build:** compile `arithmetic.c` into `build/arithmetic` and upload it as an artifact named `arithmetic`.
4. **test:** runs after `build`. It downloads that artifact and runs `test.sh` on it (do not compile again).
5. **release:** runs after `test`, with `environment: production`. It downloads the same artifact and
   creates the release `v$VERSION` with the program attached.
6. A failing test must stop the release. That is what `needs:` does by default, so do not use
   `continue-on-error` or `if: always()`.

## Start your file with this (copy it as it is)

```yaml
name: CI/CD

on:
  push:
    branches: [main]

env:
  VERSION: 1.0.${{ github.run_number }}

jobs:
```

`github.run_number` counts this workflow's runs (1, 2, 3…), so every run gets its own version.

## Building blocks

Steps that use a ready-made action:

```yaml
      - uses: actions/checkout@v7          # copy the repository into the job's folder

      - uses: actions/upload-artifact@v7   # keep a file after the job ends
        with:
          name: arithmetic
          path: build/arithmetic

      - uses: actions/download-artifact@v8 # get it back in a later job, into the folder build/
        with:
          name: arithmetic
          path: build
```

Commands for `run:` steps. Deciding which job runs which command is up to you. Copy each one exactly.

| Command | What it does |
|---|---|
| `mkdir -p build` | Creates the folder `build` |
| `gcc arithmetic.c -o build/arithmetic` | Compiles the program into `build/arithmetic` |
| `chmod +x build/arithmetic` | Makes it executable again: artifacts do not keep that permission |
| `bash test.sh build/arithmetic` | Runs the 8 tests; fails if any test fails |
| `gh release create "v$VERSION" build/arithmetic --repo "$GITHUB_REPOSITORY" --target "$GITHUB_SHA" --notes "Built and tested by workflow run $GITHUB_RUN_ID"` | Creates release `v$VERSION` with the program attached |

The `gh` command needs two more things in the **release** job, or it fails with "permission denied" such as
`HTTP 403: Resource not accessible by integration`, or "set the GH_TOKEN environment variable":

```yaml
    permissions:
      contents: write              # this job may create releases (the default is read-only)
```

and, on the `gh` step:

```yaml
        env:
          GH_TOKEN: ${{ github.token }}   # a temporary password GitHub creates for this run only
```

## How to work

1. **Add file → Create new file**, name it `.github/workflows/cicd.yml`, write it, **Commit changes** to `main`.
2. **Actions** tab: open the run, click a job, expand a step to read its log.
3. Results: **Releases** (right side of the repository's front page) and **Deployments → production**.
4. Red run? Read the failed step's log from the bottom up, fix the file (pencil icon), commit again.

## Check yourself

- [ ] The latest run on `main` is green, and the three jobs appear as `build → test → release`.
- [ ] **Releases** shows `v1.0.N` (N = that run's number) with the file `arithmetic` attached.
- [ ] **Deployments → production** shows that run.
- [ ] Try it: change `a - b` to `a + b` in `arithmetic.c` and commit. `test` must fail and `release` must be
      skipped. Then **change it back** and commit, so your latest run is green again.

Only your latest finished run on `main` before the deadline is graded.

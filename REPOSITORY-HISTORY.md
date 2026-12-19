# JNR 2026 monorepo reorganization

Due to the difficulty of releasing multiple JNR repositories, with wildly varying versions across them, in late 2026 the decision was made to convert most JNR repositories into a common monorepository. Of the movied repositories, the following was performed:

1. Inserting the former repository name as a prefix in all branch and historical tag names, ie: `0.33.4` => `jnr-unixsocket-0.33.4`
2. Tagging the `main` or `master` branch, which was renamed in step 1 too, ex: `pre-monorepo-jffi`
3. Making a commit to move the entire repository to a subfolder, ex: `mkdir jnr-posix; git mv -k .* * jnr-posix/`
4. Merging all of the repositories together into one folder, on a new branch `legacy-versions`.
5. Added this reorganization document, and tagged `first-monorepo`
6. Edited the pom files and github actions to be functional in a monorepo. `legacy-versions` branches off from here.
7. Created a new branch `main` and bumped all versions of all projects to 4.0.
8. Breaking changes were put into 4.0 (see later release notes outside this document).

However, some repositories had bad commits (https://github.com/jnr/jnr-posix/issues/193) and (https://github.com/jnr/jnr-constants/issues/114). For those repositories, the entire history was re-written with entirely new git commit hashes.

## Repository History Status


| Repository                 | New Path              | History    |
| -------------------------- | --------------------- | ---------- |
| `jnr-a64asm`               | `jnr-core/a64asm`     | kept       |
| `jnr-constants`            | `jnr-core/constants`  | re-written |
| `jnr-enxio`                | `jnr-core/enxio`      | kept       |
| `jnr-enxio-protocolfamily` | Not merged            | -          |
| `jnr-ffi`                  | `jnr-core/ffi`        | re-written |
| `jnr-ffi-examples`         | Not merged            | -          |
| `jnr-invoke`               | Not merged            | -          |
| `jffi`                     | `jnr-core/jffi`       | re-written |
| `jnr.github.io`            | Not merged            | -          |
| `jnr-netdb`                | `jnr-core/netdb`      | kept       |
| `parent`                   | `jnr-core/parent`     | kept       |
| `jnr-posix`                | `jnr-core/posix`      | re-written |
| `jnr-process`              | `jnr-core/process`    | kept       |
| `release`                  | `jnr-core/release`    | kept       |
| `jnr-signal`               | `jnr-core/signal`     | kept       |
| `jnr-udis86`               | Not merged            | -          |
| `jnr-unixsocket`           | `jnr-core/unixsocket` | kept       |
| `jnr-x86asm`               | `jnr-core/x86asm`     | kept       |


## For re-written histories

For the 4 repositories that were rewritten due to bad commits from old SVN & Mercurial imports, this is a break in the git history. Old clones should NOT pull the new repository, but clone it fresh. We used ($LINK TO SCRIPT) to re-write history with the folllowing rules:

1. Bad authors were fixed, ex: `Charles Oliver Nutter <headius@headius.com> <"Charles Oliver Nutter <headius@headius.com>">` => `Charles Oliver Nutter <headius@headius.com>`
2. All commmits that had their commit hash change had their message modified to include a link to the original commit, ex: `Original-Git: https://github.com/jnr/jffi/commit/9d665fe28fa571fb7ef58d55d662a407c1ecfeaa`
3. All cryptographic git sigatures were stripped from commits.

The orignal history and signatures are kept at the original repository location, now archived.

## For kept histories

For the other repositories, their git commits stayed the same. Old clones should pull with `git pull --prune --prune-tags` in order to delete old branches that were cleaned up, and tags that were renamed. Merges between the old repository and the new repository are not recommended, but should work. All signatures and history is intact with the same git hash.

The same history are also kept at the original repository location, and are archived.


## Versions

All versions up to and including the ones below were developed on the orignal repositories (ie: https://github.com/jnr/$REPONAME). Versions after, both in any original, pre-4.0 lines released from the `legacy-versions` branch, as well as 4.0 and later on the `main` branch.

| Repository                 | Last version before monorepo created |
| -------------------------- | ------------------------------------ |
| `jnr-a64asm`               | 1.0.0                                |
| `jnr-constants`            | 0.11.4                               |
| `jnr-enxio`                | 0.33.6                               |
| `jnr-enxio-protocolfamily` | Not merged                           |
| `jnr-ffi`                  | 2.3.7                                |
| `jnr-ffi-examples`         | Not merged                           |
| `jnr-invoke`               | Not merged                           |
| `jffi`                     | 1.4.7                                |
| `jnr.github.io`            | Not merged                           |
| `jnr-netdb`                | 1.2.0                                |
| `parent`                   | 0.0.4                                |
| `jnr-posix`                | 3.2.9                                |
| `jnr-process`              | 0.4.16                               |
| `release`                  | 1.3                                  |
| `jnr-signal`               | 1.0                                  |
| `jnr-udis86`               | Not merged                           |
| `jnr-unixsocket`           | 0.39.10                              |
| `jnr-x86asm`               | 1.0.2                                |


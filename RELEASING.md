# Releasing the SDK

Publish a GitHub release in `spectranext/spectranext-sdk`. The
[release workflow](.github/workflows/release.yml) starts three independent jobs:

1. **Homebrew:** build `spectranext-sdk-VERSION-macos-arm64.tar.gz` on an ARM64
   macOS runner, include the offline Python wheels, attach the archive and its
   SHA-256 file to the release, then commit the SDK version, URL and checksum in
   `spectranext/homebrew-spectranext/Formula/spectranext-sdk.rb`. The z88dk resource
   and the rest of the formula are preserved.
2. **sdk-alpine:** build and push AMD64/ARM64 images to
   `docker.io/spectranext/sdk-alpine`.
3. **sdk-ubuntu:** build and push AMD64/ARM64 images to
   `docker.io/spectranext/sdk-ubuntu`.

Use the matching Spectranext firmware version for the SDK tag and the Makefile
default. The release workflow takes its version from the tag.
Supported tag examples include `2.1`, `v2.1`, and prerelease forms such as `2.1-rc.1`.
Three-part versions such as `0.1.4` are also supported for release retries.
The optional `v` is stripped from archive names and Docker tags, but kept in the
GitHub download URL. Build metadata (`+...`) is unsupported because Docker tags
do not accept it.

Every published release gets its versioned Docker tags and archive. Only the
**latest stable release** also moves Docker `latest` and updates Homebrew.
Prereleases and replays of older releases do not replace the stable installation.

## One-time credentials

Configure these in the **SDK repository**, under Settings → Secrets and variables
→ Actions. Do not add token or key contents to the repository.

| Kind | Name | Value |
|---|---|---|
| Secret | `DOCKERHUB_USERNAME` | Docker Hub account allowed to push to both `spectranext/sdk-alpine` and `spectranext/sdk-ubuntu` |
| Secret | `DOCKERHUB_TOKEN` | Docker Hub access token with write permission to those repositories |
| Variable | `HOMEBREW_APP_CLIENT_ID` | Client ID shown in the GitHub App settings |
| Secret | `HOMEBREW_APP_PRIVATE_KEY` | Complete generated PEM private key for that App |

### Homebrew GitHub App

1. Create a GitHub App owned by `spectranext`. It needs no webhook subscription;
   disable webhooks unless you use the App for something else.
2. Give it **Repository permissions → Contents: Read and write**. Metadata read
   access is implicit. No Actions, administration or pull-request permissions are
   needed for this workflow.
3. Install the App on the `spectranext` organization and select only
   **homebrew-spectranext**.
4. Generate a private key and save the PEM as `HOMEBREW_APP_PRIVATE_KEY` in the SDK
   repository. Save its **Client ID** as the `HOMEBREW_APP_CLIENT_ID` variable.
5. The tap's default branch must allow the App to make the direct formula commit.
   If that branch requires pull requests, grant the App the appropriate bypass
   or change the workflow to open a pull request instead.

Each run requests a short-lived installation token scoped to that one repository
and Contents write access. The action revokes it at the end of the job.
A fine-grained PAT could replace the App step, but the supplied workflow uses an App.

The SDK's built-in `GITHUB_TOKEN` attaches assets to its own release and reads
SDK release metadata. It does **not** need an additional stored secret, and is
kept separate from the App token used for the tap. Docker jobs have only
Contents read access; the Homebrew job requests Contents write access.

## Publish and retry

Before enabling the example checks, land the examples repository's build fixes
and `requirements.txt`. The PR workflow checks out its `master` branch with
recursive submodules. It builds the SDK from the PR in three environments and
uploads logs and TAP/boot artifacts; it does not use release or Docker Hub secrets.

Merge the workflow and helper scripts into the default branch before the next
release, and include them in future release tags. Publish the release in GitHub;
no local Docker build or Makefile version edit is required.

The workflow attaches its archive **after** publication, so releases must allow
asset uploads at that point. With GitHub immutable releases enabled, a missing
asset cannot be attached after publication; this workflow reports that explicitly.

For an existing release such as `0.1.4`, open Actions → **Publish SDK release** →
**Run workflow**, select the default branch, and enter the existing tag. Automation
is checked out from the workflow commit; the package/image source is separately
checked out from the requested release tag. This also supports tags created before
the workflow existed.

On retry, an existing archive is downloaded and reused rather than replaced.
Its actual SHA-256 is used for the formula. An already-correct formula creates no
extra commit; an older version cannot downgrade a newer formula. Concurrent tap
edits fail the expected-blob-SHA check rather than being overwritten.

The three jobs can be rerun independently with GitHub's **Re-run failed jobs**.
Docker jobs use separate BuildKit caches, and both architectures are published
as one manifest under each tag. A stable release produces, for example:

```sh
docker pull spectranext/sdk-alpine:2.1
docker pull spectranext/sdk-alpine:latest
docker pull spectranext/sdk-ubuntu:2.1
docker pull spectranext/sdk-ubuntu:latest
```

## Local validation

```sh
python3 -m unittest discover -s .github/scripts/tests -v
actionlint .github/workflows/release.yml
```

`make homebrew-tarball SDK_VERSION=2.1 HOMEBREW_ARCH=arm64` exercises the existing
archive target. It needs Python with pip; the Homebrew runner uses Python 3.14,
matching the formula. The archive intentionally excludes the Python virtualenv
and z88dk: Homebrew creates its virtualenv offline from the vendored wheels and
installs its pinned z88dk resource separately.

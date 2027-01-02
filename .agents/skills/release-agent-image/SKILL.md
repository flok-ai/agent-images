---
name: release-agent-image
description: Prepare or publish a versioned agent-base image release for flok-ai/agent-images, including the changelog, signed Git tag, GitHub Release, and registry publish checks.
---

# Release agent-base

## Prepare the release

1. Read [AGENTS.md](../../../AGENTS.md) and the [Git workflow](../../shared/github-workflow.md). Run the `devcontainer-agent-setup` skill before GitHub or signing work in a dev container. Use the configured agent identity.
2. Releases use [Semantic Versioning](https://semver.org/) (`MAJOR.MINOR.PATCH`). Use the requested version if supplied. Otherwise choose the bump from the changes since the previous release tag. Update [CHANGELOG.md](../../../CHANGELOG.md) with a dated release entry, a comparison link from the previous tag, and the new base for the Unreleased link.
3. If the human developer explicitly authorizes working directly on `main`, create the release commit there locally. Otherwise follow the repo's branch rules. Use a Conventional Commit message such as `chore(release): prepare 0.6.0` and sign the commit with `git commit -S`.
4. Once the release commit is final, create a signed annotated tag with `git tag -s vX.Y.Z <release-commit> -m 'vX.Y.Z: release summary'`. Verify the commit and tag signatures and confirm the tag points to the exact commit intended for publication. Check whether the version already exists remotely before creating a tag. Preserve an existing published tag.
5. Prepare GitHub Release notes from the version's changelog entry and include the full changelog comparison link. Check for an existing release or draft for that version. When asked to prepare the GitHub page before pushing, create a draft titled `vX.Y.Z`. GitHub only accepts a target it can resolve, so use `main` for the draft if the release commit exists only locally. Publish against the existing signed tag after verifying its remote target.

## Hand off the push

The agent's credentials cannot push directly to `main` in this repository. The [publish workflow](../../../.github/workflows/publish.yaml) runs CI before requesting production approval to push the checked image. The `main` run publishes `sha-<commit>` and `latest`. The tag run builds and checks the tagged commit independently and publishes the version tag. Push the signed tag as soon as the release commit lands on `main`.

Independent builds keep publishing simple and can produce different digests for the same commit. Downstream services are responsible for recording the digest of the published versioned image they consume and pinning deployments to that digest when they need reproducibility.

## Finish the release on GitHub

1. When the developer asks you to finish after pushing, verify that the remote tag points to the signed release commit and that the tag-triggered workflow successfully added the `X.Y.Z` image tag. Follow the run through completion. If production approval is pending, share the run link and identify the approval needed.
2. Publish the existing GitHub Release draft with `gh release edit vX.Y.Z --draft=false`. If there is no draft, create the release with `gh release create vX.Y.Z --verify-tag --title vX.Y.Z --notes-file <notes>`. The agent publishes the release page through GitHub CLI.
3. Verify that the GitHub Release is published for the signed tag. Share links to the release page and the successful image publish run.

## Release preparation handoff

When handing off a prepared release, report the signed commit SHA and tag and give the developer these steps. Substitute the actual release tag in step 2.

> 1. Land the release commit on `main`.
> 2. Push the signed tag with `git push origin vX.Y.Z`.
> 3. In GitHub Actions, approve the tag run's production deployment. Approve the `main` run separately to publish `latest`. Then tell me to finish the release. I'll verify the versioned image and publish the GitHub Release.

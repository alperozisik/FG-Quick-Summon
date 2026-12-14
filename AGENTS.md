# Quick Summon release workflow

- This checkout is the source of truth for Quick Summon. Release instructions apply to the maintainer. External contributions go through pull requests.
- Every release must update GitHub and the local Fantasy Grounds extension. Keep the manifest version, load announcement, both READMEs, and changelog in sync.
- Use **5E (2014)** and **5.5E (2024)** wherever public documentation, release notes, or Forge and forum copy distinguish the D&D editions. Preserve the Fantasy Grounds ruleset ID `5E`, the **Game Version** values `2014` and `2024`, and official source titles.
- Link each named third-party extension to its Fantasy Grounds Forge listing at least once per documentation file where it appears.
- Research D&D book and rules references in the [Fantasy Grounds Online Library](https://www.fantasygrounds.com/library/). Link to the Library book or the relevant rules section when it has a direct link. Preserve the Library URL if an unauthenticated check redirects to the Store. Use Store links only when the user asks for purchase information.
- Keep the individual spell, class feature, and NPC artwork previews in both READMEs current. Package map tokens in the accompanying `QuickSummonTokens.mod` and include it with the extension in the single-install ZIP. Use the same extension and module assets for the Forge build.
- Run `python build_release.py --tag vX.Y.Z` and the relevant behavior checks before release.
- Install `release/QuickSummon.ext` in the Fantasy Grounds `extensions` directory and `release/QuickSummonTokens.mod` in `modules`. Verify both checksums. The user controls `/reload`.
- Commit the source and documentation and publish the commit and matching tag to the repository. The tag workflow publishes the GitHub Release and its assets. Check that the release exists and its artifacts match the local build.
- Release archives contain project files only. Keep campaign databases, logs, local configuration, and credentials out of this repository.

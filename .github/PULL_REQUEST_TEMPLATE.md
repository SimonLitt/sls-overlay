## Summary of Changes
<!-- Describe the update, category move, or -bin/source variant (e.g., app-misc/foo: bump to 1.2.0) -->

## Gentoo Ebuild Checklist
- [ ] Ebuild passes `pkgcheck scan` with no errors or warnings
- [ ] `pkgdev manifest` has been run and `Manifest` is up to date
- [ ] Package builds and installs cleanly locally (`emerge -av =category/package-version`)
- [ ] Commit messages follow Gentoo conventions (`category/package: description`)
- [ ] Existing `LICENSE`, `SLOT`, and dependency metadata have been verified
- [ ] *(If moving category)* `profiles/updates/` entry added (`move old-cat/pkg new-cat/pkg`)
- [ ] *(If `-bin` variant)* Prebuilt binary restrictions (`QA_PREBUILT`, `RESTRICT="strip"`, `RDEPEND`) are properly configured

# alma-releases

This is just a repository for archiving, no discussions will be held here. If you need to discuss, please go to https://feedback.alma.now

For specific information, please visit the Alma official website: https://alma.now

## Update channels

Every release publishes two auto-update channels to `https://updates.alma.now`:

- **`latest`** — chases every tagged build; the `latest*.yml` feeds move on each
  release.
- **`stable`** — the same build under a second channel name, so a user who opts
  into *stable* in the app can check on a slower, weekly schedule instead of
  being pulled along by every release (issue #663).

Both channels are served from the same build: the `stable*.yml` files are
mirrors of the `latest*.yml` feeds (identical artifacts, blockmaps and release
notes), and both are held back so an older release can never roll them
backwards. `.github/workflows/rollback-updates.yml` repoints either channel.

# Homebrew tap for Micropolis

[Micropolis](https://github.com/dheid/micropolis) is an open-source city-building simulation based on the GPL release
of the original game source. This tap builds it from the source of each release, on macOS (Apple Silicon) and Linux:

```bash
brew install dheid/micropolis/micropolis-java
micropolis-java
```

`brew upgrade` brings each new release. The formula is called `micropolis-java`, as the Linux packages of the project
are, because the C version of the game is already packaged as `micropolis`.

The tap is an interim solution until Micropolis is accepted into `homebrew/core`
([dheid/micropolis#688](https://github.com/dheid/micropolis/issues/688)).

## How it works

- `Formula/micropolis-java.rb` builds the player JAR with the Gradle wrapper of the project and Java 25 and installs a `micropolis-java` launcher.
  Its test plays a city headless, because the window needs a display.
- `.github/workflows/tests.yml` checks style, audits, builds and tests the formula on Linux and macOS on Apple Silicon for every push and
  pull request. Intel Macs are left out, because Homebrew has no bottles for them any more, so Java would be built from
  source for hours.
- `.github/workflows/autobump.yml` looks for a new release every day, updates `url` and `sha256` on the branch
  `autobump`, runs the tests on it and then fast-forwards `main`. A failed test stops the update and leaves the branch
  for a look.

Issues with the game belong in [dheid/micropolis](https://github.com/dheid/micropolis/issues).

class MicropolisJava < Formula
  desc "City-building simulation based on the GPL release of the classic game"
  homepage "https://micropolis.daniel-heid.de"
  url "https://github.com/dheid/micropolis/archive/refs/tags/v3.12.0.tar.gz"
  sha256 "db6ede26dac604659cd859abd45875725af276883bdf04e8ad7c9fe0ce5e0256"
  license "GPL-3.0-only"
  head "https://github.com/dheid/micropolis.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  # The build needs Java 25 or later (settings.gradle.kts) and is only checked with 25.
  depends_on "openjdk@25"

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home("25")
    ENV["GRADLE_USER_HOME"] = buildpath/"gradle-home"
    # The Gradle wrapper of the project, because its build is only checked with that version.
    # The player JAR only: tests, formatting and static analysis already ran in the project's CI.
    args = %w[--no-daemon --no-build-cache]
    # The source archive has no .git to read the build number of the About dialog from.
    args << "-PscmRevision=v#{version}" if build.stable?
    system "./gradlew", *args, ":micropolis-distribution:shadowJar", "-x", "spotlessApply"
    libexec.install Dir["build/libs/micropolis-*.jar"].first => "micropolis.jar"
    bin.write_jar_script libexec/"micropolis.jar", "micropolis-java", java_version: "25"
  end

  test do
    # The window needs a display, so the test plays a city headless (docs/PLAYTESTING.md).
    commands = <<~JSONL
      {"command":"new","seed":42}
      {"command":"step","steps":48}
    JSONL
    classpath = libexec/"micropolis.jar"
    playtest = "#{formula_opt_bin("openjdk@25")}/java -cp #{classpath} micropolisj.presentation.playtest.Playtest"
    output = pipe_output(playtest, commands, 0)
    assert_match '"end":"END_OF_INPUT"', output
  end
end

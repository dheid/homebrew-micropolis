class MicropolisJava < Formula
  desc "City-building simulation based on the GPL release of the classic game"
  homepage "https://micropolis.daniel-heid.de"
  url "https://github.com/dheid/micropolis/archive/refs/tags/v3.11.0.tar.gz"
  sha256 "7c5dd179bfbb5f88b3c4ba0c26f425dc3e0d076e1edb10febc18f7cfdbaf84aa"
  license "GPL-3.0-only"
  head "https://github.com/dheid/micropolis.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "maven" => :build
  # The build needs Java 25 or later (Maven Enforcer) and is only checked with 25.
  depends_on "openjdk@25"

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home("25")
    # The player JAR only: tests, formatting and static analysis already ran in the project's CI.
    system "mvn", "-B", "--no-transfer-progress", "package",
           "-pl", "micropolis-distribution", "-am",
           "-DskipTests", "-Dspotless.skip=true", "-Danalysis.phase=none",
           "-Dmaven.build.cache.enabled=false"
    libexec.install Dir["target/micropolis-*.jar"].first => "micropolis.jar"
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

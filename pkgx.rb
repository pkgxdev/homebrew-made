class Pkgx < Formula
  desc "Run Anything"
  homepage "https://pkgx.sh"
  url "https://github.com/pkgxdev/pkgx/releases/download/v2.11.2/pkgx-2.11.2.tar.xz"
  sha256 "739e09885e840ff9c8389001a499f104f0ec8dfbed60164de7cbfcb8b96e7be1"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    sha256 cellar: :any_skip_relocation, arm64_big_sur: "10780bfb15483576983951aec1ebe3f566ab54471c700d2c9c9a72633d02cf6e"
    sha256 cellar: :any_skip_relocation, big_sur: "a4f96fe17766bc8bc43c4310ba9f39800b8271405c3b6bbe1f936198e3c6b775"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "c15ce520f9e03e4366c102c45125e4eee09b90e6c2e0aa525a212e4f0947dacb"
    root_url "https://github.com/pkgxdev/homebrew-made/releases/download/v2.11.2"
  end

  depends_on "deno" => :build
  depends_on "unzip" => :build # deno >=1.39.1 uses unzip when remote-fetching their compilable runtime
  depends_on "rust" => :build
  depends_on "openssl" => :build

  def install
    if File.file? "Cargo.toml"
      system "cargo", "build", "--release"
      bin.install "target/release/pkgx"
    else
      system "deno", "task", "compile"
      bin.install "pkgx"
    end
  end

  test do
    (testpath/"hello.js").write <<~EOS
      const middle="llo, w"
      console.log(`he${middle}orld`);
    EOS

    with_env("PKGX_DIR" => testpath/".pkgx") do
      assert_equal "hello, world", shell_output("#{bin}/pkgx deno run '#{testpath}/hello.js'").chomp
    end
  end
end

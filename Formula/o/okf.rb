class Okf < Formula
  desc "Open Knowledge Format CLI and graph engine"
  homepage "https://github.com/aRustyDev/okf"
  # BEGIN OKF RELEASE
  url "https://github.com/aRustyDev/okf/releases/download/v0.1.2/okf-0.1.2.tar.gz"
  sha256 "bdfe99e4b77cd9704728fb4385f8a63bad98224a92d2414623ac1149f1a49926"
  license all_of: ["MIT", "Apache-2.0"]

  livecheck do
    skip "OKF releases update this formula through the release workflow"
  end

  bottle do
    root_url "https://github.com/aRustyDev/homebrew-tap/releases/download/okf-0.1.2"
    sha256 cellar: :any, arm64_tahoe:  "98d7d5bc1e3552c0bcdfe02a717d41183d2807d06b2cc1384c266622744df40d"
    sha256 cellar: :any, sequoia:      "2aaaf6c3289b77c35111c1244e046aaa99fb3fab8fd91adbb5dd7fc953f92819"
    sha256 cellar: :any, x86_64_linux: "f86d267df52bf587522794795d57ce3b7903012ae9de9862982b0d4493146734"
  end

  on_macos do
    on_intel do
      resource "intel-binary" do
        url "https://github.com/aRustyDev/okf/releases/download/v0.1.2/okf-0.1.2-macos-x86_64.tar.gz"
        sha256 "b30117dc55f60ae22aef429d785d9fca908c9029a8e247b203ea4d360f868639"
      end
    end
    on_arm do
      depends_on "cmake" => :build
      depends_on "rust" => :build
      depends_on "openssl@3"
    end
  end

  on_linux do
    depends_on "cmake" => :build
    depends_on "rust" => :build
    depends_on "openssl@3"
  end
  # END OKF RELEASE

  deny_network_access!

  def fetch
    return if OS.mac? && Hardware::CPU.intel?

    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    if OS.mac? && Hardware::CPU.intel?
      resource("intel-binary").stage do
        libexec.install "bin", "lib"
        bin.install_symlink libexec/"bin/okf"
        pkgshare.install "licenses"
      end
    else
      ENV["LBUG_BUILD_FROM_SOURCE"] = "1"
      ENV["OPENSSL_ROOT_DIR"] = formula_opt_prefix("openssl@3")
      system "cargo", "install", *std_cargo_args(path: "crates/rust-okf")
    end
  end

  test do
    system bin/"okf", "version"
    system bin/"okf", "init", testpath/"bundle"
    assert_path_exists testpath/"bundle/index.md"
  end
end

class Okf < Formula
  desc "Open Knowledge Format CLI and graph engine"
  homepage "https://github.com/aRustyDev/okf"
  # BEGIN OKF RELEASE
  url "https://github.com/aRustyDev/okf/releases/download/v0.1.1/okf-0.1.1.tar.gz"
  sha256 "e0d9656b1eab75ab15766c649654ebcc87cbbfe638d39b7cd52b25cf4c050c8d"
  license all_of: ["MIT", "Apache-2.0"]

  livecheck do
    skip "OKF releases update this formula through the release workflow"
  end

  bottle do
    root_url "https://github.com/aRustyDev/homebrew-tap/releases/download/okf-0.1.1"
    sha256 cellar: :any, arm64_tahoe:  "a5911f2e0e77b36755e62cdabf059fac87b2294615afbdb584bfaf633ffb111e"
    sha256 cellar: :any, sequoia:      "66572731251513e0879465021a262a00cbace3cd9971c73cbd98c8fe57e48c75"
    sha256 cellar: :any, x86_64_linux: "de71a2516b08f994a7474b6dff98a7b1f488ab5037c33e869bc4220ffa3e62df"
  end

  on_macos do
    on_intel do
      resource "intel-binary" do
        url "https://github.com/aRustyDev/okf/releases/download/v0.1.1/okf-0.1.1-macos-x86_64.tar.gz"
        sha256 "c900b7ad877b534aa5a2566710fb61a64d564d102d16d24003729ef4b4e2b226"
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

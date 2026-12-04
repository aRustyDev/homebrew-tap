class Okf < Formula
  desc "Open Knowledge Format CLI and graph engine"
  homepage "https://github.com/aRustyDev/okf"
  # BEGIN OKF RELEASE
  url "https://github.com/aRustyDev/okf/releases/download/v0.1.0/okf-0.1.0.tar.gz"
  sha256 "43569a6714672edf02cd758c040b00dc2d450158b6168894898872d680cbee32"
  license all_of: ["MIT", "Apache-2.0"]

  livecheck do
    skip "OKF releases update this formula through the release workflow"
  end

  bottle do
    root_url "https://github.com/aRustyDev/homebrew-tap/releases/download/okf-0.1.0"
    sha256 cellar: :any, arm64_tahoe:  "f40878e91ba26613be630fdd926e2f49bc5261f61ec801840799164709fb34ad"
    sha256 cellar: :any, sequoia:      "c0900e9fa960adfe2d2644fbee03f51ad0380f801b7249a84a9c06efdf406fce"
    sha256 cellar: :any, x86_64_linux: "8a4334103114fb83464dfe794158a9866ad26e9ef6acdbf49eded6e2eb470e3f"
  end

  on_macos do
    on_intel do
      resource "intel-binary" do
        url "https://github.com/aRustyDev/okf/releases/download/v0.1.0/okf-0.1.0-macos-x86_64.tar.gz"
        sha256 "008cbeef84d631c2b1241ddc5d09a1e4722846d5288e13921c5d047a764715a7"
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
        bin.install "bin/okf"
        lib.install Dir["lib/*.dylib"]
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

class Everestctl < Formula
  desc "CLI tool for provisioning and managing OpenEverest on Kubernetes"
  homepage "https://github.com/openeverest/openeverest"
  # Set explicitly: older Homebrew releases scan "64" from the asset URLs.
  version "1.18.0"
  license "Apache-2.0"

  # The repository's releases include OpenEverest 2, whose CLI is the
  # openeverest formula, so only 1.x tags count.
  livecheck do
    url :stable
    regex(/^v?(1(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  on_macos do
    on_intel do
      url "https://github.com/openeverest/openeverest/releases/download/v1.18.0/everestctl-darwin-amd64"
      sha256 "7fe07b296ae415d75b8e028170553fc6485bf860c4d5b726d73cc9a6569e1d10"
    end
    on_arm do
      url "https://github.com/openeverest/openeverest/releases/download/v1.18.0/everestctl-darwin-arm64"
      sha256 "8e3100030865b81a38c8727c054fdf3e9a97b8210400898ced71f0dbb9d740fa"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/openeverest/openeverest/releases/download/v1.18.0/everestctl-linux-amd64"
      sha256 "44810ead2066c4fbd06a10582d79caf65719538c8c3fe0861764e1d632c35521"
    end
    on_arm do
      url "https://github.com/openeverest/openeverest/releases/download/v1.18.0/everestctl-linux-arm64"
      sha256 "ac89cbb99522260d5b65f1dfcc29a44a3f342c5df4ea50873e4dc5dfd37899d1"
    end
  end

  def install
    os = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.arm? ? "arm64" : "amd64"
    bin.install "everestctl-#{os}-#{arch}" => "everestctl"
  end

  def caveats
    <<~EOS
      To get started with OpenEverest:
        everestctl install

      For headless installation:
        everestctl install --namespaces <namespace> \\
          --operator.mongodb=true \\
          --operator.postgresql=true \\
          --operator.mysql=true \\
          --skip-wizard

      Documentation: https://openeverest.io/docs/1.18/
    EOS
  end

  test do
    assert_match "Version: v#{version}", shell_output("#{bin}/everestctl version --client-only")
  end
end

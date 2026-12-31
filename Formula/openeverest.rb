class Openeverest < Formula
  desc "CLI for managing OpenEverest 2 and its databases on Kubernetes"
  homepage "https://openeverest.io"
  # Set explicitly: older Homebrew releases scan "64" from the asset URLs.
  version "2.0.0"
  license "Apache-2.0"

  # The repository's releases include OpenEverest 1.x, whose CLI is the
  # everestctl formula, so only tags from 2.0.0 on count.
  livecheck do
    url :stable
    regex(/^v?((?:[2-9]|[1-9]\d+)(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  on_macos do
    on_intel do
      url "https://github.com/openeverest/openeverest/releases/download/v2.0.0/openeverest-darwin-amd64"
      sha256 "9160a2a5e4edddf0c59a37e7a28f71c4d928fa1a15ed9ec4b8b0ac3c0ef6a80d"
    end
    on_arm do
      url "https://github.com/openeverest/openeverest/releases/download/v2.0.0/openeverest-darwin-arm64"
      sha256 "9ad428bffdc7e35d479214124e65556713abd9bfea8c3da3678d12062f1ab8af"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/openeverest/openeverest/releases/download/v2.0.0/openeverest-linux-amd64"
      sha256 "2a35526a365c174971d16bc5561a91b188a09020c04876984c7f15821f78f00f"
    end
    on_arm do
      url "https://github.com/openeverest/openeverest/releases/download/v2.0.0/openeverest-linux-arm64"
      sha256 "ac09da8c0d4c885d7da76b3abaeeb1e2af6903842122c1ea47c3ca9e7f11b248"
    end
  end

  def install
    os = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.arm? ? "arm64" : "amd64"
    bin.install "openeverest-#{os}-#{arch}" => "openeverest"
  end

  def caveats
    <<~EOS
      openeverest manages an OpenEverest 2 installation but doesn't install
      one: OpenEverest 2 is installed with Helm. See
        https://openeverest.io/docs/current/install/install_everest_helm_charts/

      To manage OpenEverest 1.x, use the everestctl formula. Both can be
      installed side by side.
    EOS
  end

  test do
    assert_match "Version: v#{version}", shell_output("#{bin}/openeverest version --client-only")
  end
end

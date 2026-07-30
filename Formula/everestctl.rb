class Everestctl < Formula
  desc "CLI tool for provisioning and managing OpenEverest on Kubernetes"
  homepage "https://github.com/openeverest/openeverest"
  version "1.16.2"
  license "Apache-2.0"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  on_macos do
    on_intel do
      url "https://github.com/openeverest/openeverest/releases/download/v1.16.2/everestctl-darwin-amd64"
      sha256 "aa106cc0c1a575668d49eab569aa907d6af8950f6992a663da47b9689824fc10"
    end
    on_arm do
      url "https://github.com/openeverest/openeverest/releases/download/v1.16.2/everestctl-darwin-arm64"
      sha256 "fd4c42b713fbd6a472226c992076154255fec4dcea15bdede895bdc283dcbe61"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/openeverest/openeverest/releases/download/v1.16.2/everestctl-linux-amd64"
      sha256 "06f7e2655825be7d926a49ee6107568bed5835dfae5023476c356077e0f49753"
    end
    on_arm do
      url "https://github.com/openeverest/openeverest/releases/download/v1.16.2/everestctl-linux-arm64"
      sha256 "5270843ceae88b75d17399b6e4e4fe616541ccd6deecd2a11a5a91ba1d21620a"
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

      Documentation: https://openeverest.io/documentation/current/
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/everestctl version 2>&1")
  end
end

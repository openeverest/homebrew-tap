class Everestctl < Formula
  desc "CLI tool for provisioning and managing OpenEverest on Kubernetes"
  homepage "https://github.com/openeverest/openeverest"
  version "1.16.1"
  license "Apache-2.0"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  on_macos do
    on_intel do
      url "https://github.com/openeverest/openeverest/releases/download/v1.16.1/everestctl-darwin-amd64"
      sha256 "8b1b7f9b2ed1dde2cd0502cc1e34d0fa05f089fb665558c169fa201e7d3a4339"
    end
    on_arm do
      url "https://github.com/openeverest/openeverest/releases/download/v1.16.1/everestctl-darwin-arm64"
      sha256 "877c9d8c724d0db8cfd66bf71559fbf9a37a56d5e2146919fb49633839084b0a"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/openeverest/openeverest/releases/download/v1.16.1/everestctl-linux-amd64"
      sha256 "0e09df432f52fd91886f681285a575a7fa56f1ee57242c60d3ddd6c72f854755"
    end
    on_arm do
      url "https://github.com/openeverest/openeverest/releases/download/v1.16.1/everestctl-linux-arm64"
      sha256 "317ac3683d3c6ca9f36db8bae827abd0192b88483a1c0caa69d2de84c1660214"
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

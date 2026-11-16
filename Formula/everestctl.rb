class Everestctl < Formula
  desc "CLI tool for provisioning and managing OpenEverest on Kubernetes"
  homepage "https://github.com/openeverest/openeverest"
  version "1.17.1"
  license "Apache-2.0"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  on_macos do
    on_intel do
      url "https://github.com/openeverest/openeverest/releases/download/v1.17.1/everestctl-darwin-amd64"
      sha256 "8c32765dd81cdbcc8a029b7449a6787e43c92be502546a65959214330ff65a28"
    end
    on_arm do
      url "https://github.com/openeverest/openeverest/releases/download/v1.17.1/everestctl-darwin-arm64"
      sha256 "9cd13a29d80d6c5525271ce4f821292a3c66e727ba969583069f678afe65b6a7"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/openeverest/openeverest/releases/download/v1.17.1/everestctl-linux-amd64"
      sha256 "d7abce0d982e0ec2171c6513b32ab5b4ae1ff6a8b62efc07970fe3a21d66cd71"
    end
    on_arm do
      url "https://github.com/openeverest/openeverest/releases/download/v1.17.1/everestctl-linux-arm64"
      sha256 "8762ff6e2cbac95b71621db5aec80a80e27484e187248a1b2daa77cd25ad2ee2"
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

class Rmapi < Formula
  desc "Command-line client for the reMarkable Cloud"
  homepage "https://github.com/ddvk/rmapi"
  url "https://github.com/ddvk/rmapi/archive/refs/tags/v0.0.35.tar.gz"
  sha256 "9e2c0898a7fcaa716879e86165911af7f2caa951c8db56e9ab0ae07554536e7d"
  head "https://github.com/ddvk/rmapi.git", branch: "master"

  depends_on "go" => :build

  def install
    # The fork keeps the module path of the archived original.
    ldflags = "-X github.com/juruen/rmapi/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)
  end

  def caveats
    <<~EOS
      To pair this Mac with your reMarkable account, run:
        rmapi

      and enter a one-time code from
        https://my.remarkable.com/device/desktop/connect
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rmapi version")
  end
end

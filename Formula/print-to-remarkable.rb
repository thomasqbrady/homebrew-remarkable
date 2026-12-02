class PrintToRemarkable < Formula
  desc "Print to a reMarkable tablet from the macOS print dialog's PDF menu"
  homepage "https://github.com/thomasqbrady/print-to-remarkable"
  url "https://github.com/thomasqbrady/print-to-remarkable/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "893983a2c79fce2267b135570d1092f07dfbf7d6235482b629b0c87c7b09326c"
  head "https://github.com/thomasqbrady/print-to-remarkable.git", branch: "main"

  depends_on :macos
  depends_on "python@3.12"
  depends_on "thomasqbrady/remarkable/rmapi"

  resource "pypdf" do
    url "https://files.pythonhosted.org/packages/9d/b5/36b52010264f40f35fcd469f62586c0d88753c16682f2e156c42347f884b/pypdf-7.2.0-py3-none-any.whl", using: :nounzip
    sha256 "5edb9b033dd55cecead9303370e6854c1a3b979669bde1c46024cde0228405b1"
  end

  def install
    venv = libexec/"venv"
    system "python3.12", "-m", "venv", venv
    resource("pypdf").stage do
      system venv/"bin/pip", "install", "--no-deps", "--no-index", Dir["*.whl"].first
    end

    pkgshare.install "app", "pdf-service", "install.sh", "uninstall.sh"

    # The print-menu entry and its helper app live in the user's home, which a
    # formula cannot write to, so setup is a separate command. The opt paths
    # stay valid across upgrades.
    (bin/"print-to-remarkable").write <<~SH
      #!/bin/bash
      export PRINT_TO_REMARKABLE_PYTHON="#{opt_libexec}/venv/bin/python3"
      export PRINT_TO_REMARKABLE_RMAPI="#{HOMEBREW_PREFIX}/bin/rmapi"
      case "${1:-}" in
        install) exec "#{opt_pkgshare}/install.sh" ;;
        uninstall) exec "#{opt_pkgshare}/uninstall.sh" ;;
        *) echo "Usage: print-to-remarkable install|uninstall" >&2; exit 2 ;;
      esac
    SH
  end

  def caveats
    <<~EOS
      To add "Print to reMarkable" to the print dialog's PDF menu, run:
        print-to-remarkable install

      Run it again after upgrading this formula.

      To remove the menu entry before uninstalling:
        print-to-remarkable uninstall
    EOS
  end

  test do
    assert_match "Usage", shell_output("#{bin}/print-to-remarkable 2>&1", 2)
    system libexec/"venv/bin/python3", "-c", "import pypdf"
  end
end

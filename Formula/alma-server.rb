# Written by scripts/brew-formula.sh on every release; edit that instead.
class AlmaServer < Formula
  desc "Alma without a desktop, on your own Linux server"
  homepage "https://alma.now/docs/guide/server"
  version "0.4.3060"
  license "MIT"

  if Hardware::CPU.arm?
    url "https://github.com/yetone/alma-releases/releases/download/v0.4.3060/alma-server-0.4.3060-linux-arm64.tar.gz"
    sha256 "9b9e72e10ae7a22643293633c84c578b824d0c0e68d2d7ed974ddbd21a93216a"
  else
    url "https://github.com/yetone/alma-releases/releases/download/v0.4.3060/alma-server-0.4.3060-linux-x64.tar.gz"
    sha256 "07ba001057a70619aa0f71dc0e3e48e887e2a456a6cfbb17b348dcd0b0f1417b"
  end

  # It brings its own Node.js and native modules: leave them as they are.
  skip_clean "libexec"

  depends_on :linux

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/alma-server"
  end

  def caveats
    <<~EOS
      Alma Server listens on http://127.0.0.1:23001 and keeps its data in
      ~/.local/share/alma. Pair a phone with:
        alma-server pair --token <token>
      To keep it running after you log out:
        sudo loginctl enable-linger "$USER"
    EOS
  end

  service do
    run opt_bin/"alma-server"
    keep_alive true
    environment_variables PATH: std_service_path_env
    log_path var/"log/alma-server.log"
    error_log_path var/"log/alma-server.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/alma-server --version")
  end
end

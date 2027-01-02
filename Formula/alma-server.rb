# Written by scripts/brew-formula.sh on every release; edit that instead.
class AlmaServer < Formula
  desc "Alma without a desktop, on your own Linux server"
  homepage "https://alma.now/docs/guide/server"
  version "0.4.3279"
  license "MIT"

  if Hardware::CPU.arm?
    url "https://github.com/yetone/alma-releases/releases/download/v0.4.3279/alma-server-0.4.3279-linux-arm64.tar.gz"
    sha256 "6c7222e2ec76f5d856a6ce15fa4311a96d33239fe68d56b6ce9bd9ab81e22029"
  else
    url "https://github.com/yetone/alma-releases/releases/download/v0.4.3279/alma-server-0.4.3279-linux-x64.tar.gz"
    sha256 "ad80cf551e3dd471957111dcb2d7650203ea178b3523712cd9a8f8f62832b968"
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

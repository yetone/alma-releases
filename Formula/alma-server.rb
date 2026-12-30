# Written by scripts/brew-formula.sh on every release; edit that instead.
class AlmaServer < Formula
  desc "Alma without a desktop, on your own Linux server"
  homepage "https://alma.now/docs/guide/server"
  version "0.4.3206"
  license "MIT"

  if Hardware::CPU.arm?
    url "https://github.com/yetone/alma-releases/releases/download/v0.4.3206/alma-server-0.4.3206-linux-arm64.tar.gz"
    sha256 "253b2812e93337574d91930293b4e029aebf3a8dd43c84a7f6218fddd9c01dda"
  else
    url "https://github.com/yetone/alma-releases/releases/download/v0.4.3206/alma-server-0.4.3206-linux-x64.tar.gz"
    sha256 "a69800c53c782af325819c6c59bc674471fb9a9a77fe10d49b101492c71e02d6"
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

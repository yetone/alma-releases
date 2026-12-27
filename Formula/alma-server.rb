# Written by scripts/brew-formula.sh on every release; edit that instead.
class AlmaServer < Formula
  desc "Alma without a desktop, on your own Linux server"
  homepage "https://alma.now/docs/guide/server"
  version "0.4.3148"
  license "MIT"

  if Hardware::CPU.arm?
    url "https://github.com/yetone/alma-releases/releases/download/v0.4.3148/alma-server-0.4.3148-linux-arm64.tar.gz"
    sha256 "e025536b21b2623434aaef45c765670507eccac5afea1e414d641d143e0348f1"
  else
    url "https://github.com/yetone/alma-releases/releases/download/v0.4.3148/alma-server-0.4.3148-linux-x64.tar.gz"
    sha256 "c2ce43e2d5383f466a4d3db23db7fe654c375c74dffc24414f7526836db29ea4"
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

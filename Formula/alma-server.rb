# Written by scripts/brew-formula.sh on every release; edit that instead.
class AlmaServer < Formula
  desc "Alma without a desktop, on your own Linux server"
  homepage "https://alma.now/docs/guide/server"
  version "0.4.3059"
  license "MIT"

  on_arm do
    url "https://github.com/yetone/alma-releases/releases/download/v0.4.3059/alma-server-0.4.3059-linux-arm64.tar.gz"
    sha256 "99cd48de7a95f96de5519c7510b1a5e957940955bbb5ce5501de49850ae96702"
  end
  on_intel do
    url "https://github.com/yetone/alma-releases/releases/download/v0.4.3059/alma-server-0.4.3059-linux-x64.tar.gz"
    sha256 "267e35a1bb30a980d3774dc14b84b3ace02dde8affdac257a4208576d9aa7b0c"
  end

  depends_on :linux

  # It brings its own Node.js and native modules: leave them as they are.
  skip_clean "libexec"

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

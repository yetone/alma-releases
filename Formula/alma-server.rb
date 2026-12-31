# Written by scripts/brew-formula.sh on every release; edit that instead.
class AlmaServer < Formula
  desc "Alma without a desktop, on your own Linux server"
  homepage "https://alma.now/docs/guide/server"
  version "0.4.3246"
  license "MIT"

  if Hardware::CPU.arm?
    url "https://github.com/yetone/alma-releases/releases/download/v0.4.3246/alma-server-0.4.3246-linux-arm64.tar.gz"
    sha256 "c1a2f70e92dcc0cafa9ebeefdfd38a5ceb19e605b7c51f91d9b1a9c881a9089f"
  else
    url "https://github.com/yetone/alma-releases/releases/download/v0.4.3246/alma-server-0.4.3246-linux-x64.tar.gz"
    sha256 "67cf0c7f0be0a7b4daf9aad62ded88a8751963858b03cbd87b6b23e8db36b95e"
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

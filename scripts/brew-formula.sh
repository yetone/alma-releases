#!/bin/sh
# brew-formula.sh VERSION X64_SHA256 ARM64_SHA256: Formula/alma-server.rb for a
# published release, on stdout. brew-server.yml runs it on every release.
set -eu
v=$1 x64=$2 arm64=$3
case $v in *[!0-9.]* | '') echo "not a version: $v" >&2; exit 1 ;; esac
for s in "$x64" "$arm64"; do
    case $s in *[!0-9a-f]*) echo "not a sha256: $s" >&2; exit 1 ;; esac
    [ ${#s} -eq 64 ] || { echo "not a sha256: $s" >&2; exit 1; }
done
base=https://github.com/yetone/alma-releases/releases/download/v$v/alma-server-$v-linux
cat <<EOF
# Written by scripts/brew-formula.sh on every release; edit that instead.
class AlmaServer < Formula
  desc "Alma without a desktop, on your own Linux server"
  homepage "https://alma.now/docs/guide/server"
  version "$v"
  license "MIT"

  on_arm do
    url "$base-arm64.tar.gz"
    sha256 "$arm64"
  end
  on_intel do
    url "$base-x64.tar.gz"
    sha256 "$x64"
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
        sudo loginctl enable-linger "\$USER"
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
EOF

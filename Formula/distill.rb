class Distill < Formula
  desc "Train a small local model to copy the work a big one does for you"
  homepage "https://github.com/modelpath-dev/Distill"
  url "https://github.com/modelpath-dev/Distill/archive/refs/tags/v0.1.2.tar.gz"
  sha256 "b4d76f4af2e0aeb911aa059e6d7bfb69db6af46b81c091a60548de780cefbe6f"
  license "Apache-2.0"

  depends_on "uv" => :build
  depends_on arch: :arm64 # training uses MLX: Apple Silicon only for now
  depends_on :macos
  depends_on "python@3.14"

  def install
    python = formula_opt_bin("python@3.14")/"python3.14"
    system python, "-m", "venv", libexec
    # dependency versions come from uv.lock, the same ones CI tests
    system "uv", "export", "--frozen", "--no-dev", "--no-emit-project", "--extra", "mlx", "-o", "requirements.txt"
    pip = ["uv", "pip", "install", "--python", libexec/"bin/python"]
    system(*pip, "-r", "requirements.txt")
    system(*pip, "--no-deps", ".")
    bin.install_symlink libexec/"bin/distill"
  end

  def caveats
    <<~EOS
      Get started:
        distill init
        distill start
    EOS
  end

  test do
    assert_match "Distill a big model", shell_output("#{bin}/distill --help")
    ENV["DISTILL_HOME"] = testpath
    assert_match "no task named", shell_output("#{bin}/distill run nothing x 2>&1", 2)
  end
end

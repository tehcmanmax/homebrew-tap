class TodoToday < Formula
  desc "Daily task manager in Bash with SQLite"
  homepage "https://github.com/tehcmanmax/todo-today"
  url "https://github.com/tehcmanmax/todo-today/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "1cc3401f4e5113bd799062c8e83f7a6ec348563b55ce14eac711d3d5cc4723d9"
  license "MIT"
  head "https://github.com/tehcmanmax/todo-today.git", branch: "main"

  depends_on :macos
  depends_on "sqlite"

  def install
    libexec.install "todo-today.sh" => "todo-today"
    # Homebrew's sqlite is not on PATH by default, so the wrapper adds it.
    (bin/"todo-today").write_env_script libexec/"todo-today",
                                        PATH: "#{Formula["sqlite"].opt_bin}:$PATH"
    bin.install_symlink "todo-today" => "tdd"
    zsh_completion.install "completions/_todo-today"
  end

  test do
    ENV["TODO_TODAY_DB"] = testpath/"tasks.db"
    system bin/"todo-today", "add", "Buy milk"
    assert_match "Buy milk", shell_output("#{bin}/tdd list")
  end
end

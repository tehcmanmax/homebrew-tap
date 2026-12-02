class TodoToday < Formula
  desc "Daily task manager in Bash with SQLite"
  homepage "https://github.com/tehcmanmax/todo-today"
  url "https://github.com/tehcmanmax/todo-today/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "d417cdc10eea1d68a91fea1117f279a9bde71f3ff70b6c0d896ee08c27d56774"
  license "MIT"
  head "https://github.com/tehcmanmax/todo-today.git", branch: "main"

  depends_on :macos
  depends_on "sqlite"

  def install
    libexec.install "todo-today.sh" => "todo-today"
    # Homebrew's sqlite is not on PATH by default, so the wrapper adds it.
    (bin/"todo-today").write_env_script libexec/"todo-today",
                                        PATH: "#{Formula["sqlite"].opt_bin}:$PATH"
    # tdd is a shortcut for todo-today.
    bin.install_symlink "todo-today" => "tdd"
    zsh_completion.install "completions/_todo-today"
  end

  test do
    ENV["TODO_TODAY_DB"] = testpath/"tasks.db"
    system bin/"todo-today", "add", "Buy milk"
    assert_match "Buy milk", shell_output("#{bin}/tdd list")
  end
end

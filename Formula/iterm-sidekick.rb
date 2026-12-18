class ItermSidekick < Formula
  desc "Always-visible right split pane for iTerm2 showing context-aware commands and cheatsheets"
  homepage "https://github.com/tehcmanmax/iterm-sidekick"
  url "https://github.com/tehcmanmax/iterm-sidekick/archive/refs/tags/v0.1.1.tar.gz"
  sha256 "eb17135241e4270a04e5f294cb5f184631b3aa4d08c7140774b2dfcad902bb55"
  license "MIT"

  depends_on :macos
  depends_on "python@3.13"
  depends_on "tealdeer"

  def install
    libexec.install "src/iterm_sidekick"
    (bin/"iterm-sidekick").write <<~SH
      #!/bin/bash
      export PYTHONPATH="#{libexec}${PYTHONPATH:+:$PYTHONPATH}"
      exec "#{Formula["python@3.13"].opt_bin}/python3.13" -m iterm_sidekick.cli "$@"
    SH
    chmod 0755, bin/"iterm-sidekick"
  end

  def caveats
    <<~MSG
      To complete setup for iTerm2 and ZSH, run:
        iterm-sidekick install

      Restart iTerm2 once. From then on iterm-sidekick launches automatically with the right pane open.
      Use Cmd+Opt+H to close or reopen the right pane.
    MSG
  end

  test do
    assert_match "0.1.1", shell_output("#{bin}/iterm-sidekick --version")
    output = shell_output("#{bin}/iterm-sidekick render --cwd #{testpath} --sheets-dir #{testpath}")
    assert_match "General Shell", output
  end
end

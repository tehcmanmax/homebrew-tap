class ItermSidekick < Formula
  desc "Always-visible right split pane for iTerm2 showing context-aware commands and cheatsheets"
  homepage "https://github.com/tehcmanmax/iterm-sidekick"
  url "https://github.com/tehcmanmax/iterm-sidekick/archive/refs/tags/v0.1.2.tar.gz"
  sha256 "f55c8928dd58f6bfdd224658585fd3263b29075e54ff1d71d711842ba0362c09"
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
      To start iterm-sidekick automatically in the background, run:
        iterm-sidekick install

      Every iTerm2 window and tab opens with the right pane visible by default.
      Press Cmd+Opt+H to close or reopen it.
    MSG
  end

  test do
    assert_match "0.1.2", shell_output("#{bin}/iterm-sidekick --version")
    output = shell_output("#{bin}/iterm-sidekick render --cwd #{testpath} --sheets-dir #{testpath}")
    assert_match "General Shell", output
  end
end

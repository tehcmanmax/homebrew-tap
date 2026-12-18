class ItermSidekick < Formula
  desc "Always-visible right split pane for iTerm2 showing context-aware commands and cheatsheets"
  homepage "https://github.com/tehcmanmax/iterm-sidekick"
  url "https://github.com/tehcmanmax/iterm-sidekick/archive/refs/tags/v0.1.5.tar.gz"
  sha256 "065e43afa2c701d1d3e595a2486d2a776ba95ee737865603599ebde1a92ec611"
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
      Press Ctrl+Opt+H to close or reopen it.
    MSG
  end

  test do
    assert_match "0.1.5", shell_output("#{bin}/iterm-sidekick --version")
    output = shell_output("#{bin}/iterm-sidekick render --cwd #{testpath} --sheets-dir #{testpath}")
    assert_match "General Shell", output
  end
end

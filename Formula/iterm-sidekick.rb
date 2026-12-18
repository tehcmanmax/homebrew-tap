class ItermSidekick < Formula
  desc "Always-visible right split pane for iTerm2 showing context-aware commands and cheatsheets"
  homepage "https://github.com/tehcmanmax/iterm-sidekick"
  url "https://github.com/tehcmanmax/iterm-sidekick/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "1c8ab9ec3e743ccffe5c5c1db32e26d2ec85ce6d9f7e0abfa69187ce6e9af87e"
  license "MIT"

  depends_on :macos
  depends_on "python@3.13"
  depends_on "tealdeer"

  def install
    libexec.install "src/iterm_sidekick"
    (bin/"iterm-sidekick").write <<~EOS
      #!/bin/bash
      export PYTHONPATH="#{libexec}${PYTHONPATH:+:$PYTHONPATH}"
      exec "#{Formula["python@3.13"].opt_bin}/python3.13" -m iterm_sidekick.cli "$@"
    EOS
    chmod 0755, bin/"iterm-sidekick"
  end

  def caveats
    <<~EOS
      To complete setup for iTerm2 and ZSH, run:
        iterm-sidekick install

      Then restart iTerm2 (or run Scripts > AutoLaunch > iterm_sidekick.py) and open a new tab.
      Toggle the right helper pane anytime with Cmd+Opt+H.
    EOS
  end

  test do
    assert_match "0.1.0", shell_output("#{bin}/iterm-sidekick --version")
    output = shell_output("#{bin}/iterm-sidekick render --cwd #{testpath} --sheets-dir #{testpath}")
    assert_match "General Shell", output
  end
end

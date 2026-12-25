class Omnivox < Formula
  desc "Cross-platform Emacsvox and Emacspeak speech server"
  homepage "https://github.com/bartbunting/omnivox"
  license all_of: ["GPL-3.0-or-later", "GPL-2.0-or-later"]

  depends_on :macos

  on_macos do
    on_arm do
      url "https://github.com/bartbunting/omnivox/releases/download/v1.20.0/omnivox-1.20.0-macos-arm64.tar.gz"
      sha256 "ed7dba696ec15fc841d719cc01b4b22b0c92d32dcd76f1a33960920c21e66582"
    end
    on_intel do
      url "https://github.com/bartbunting/omnivox/releases/download/v1.20.0/omnivox-1.20.0-macos-x64.tar.gz"
      sha256 "8b85783167c1922a9927ee0a2ea22f6a8af7e8ccceec8e39320f2fa4bc354240"
    end
  end

  def install
    libexec.install Dir["*"]
    bin.write_exec_script libexec/"omnivox"
  end

  def caveats
    <<~EOS
      The upstream Emacspeak adapter is installed at:
        #{opt_libexec}/omnivox-voices.el

      Emacsvox uses its own bundled adapter. Configure it to use:
        #{opt_bin}/omnivox

      TGSpeechBox, Clarus, Keynote Gold, Klatter and Glottis TTS are included.
      Install Piper, Flite, RuTTS and additional voice models separately.
      Keep user-managed files outside Homebrew's Cellar so upgrades preserve them.
      Restart your speech server after upgrading to use the new version.

      The release binaries are not code-signed with an Apple Developer ID or
      notarized, so macOS Gatekeeper may warn.
    EOS
  end

  test do
    assert_equal "omnivox #{version}", shell_output("#{bin}/omnivox --version").strip
    assert_match "[espeak:", shell_output("#{bin}/omnivox --engine espeak --list-voices")

    helpers = %w[tgspeechbox clarus keynote klatter glottis]
    helpers.each do |engine|
      assert_path_exists libexec/"#{engine}/omnivox-#{engine}-helper"
    end

    (%w[espeak native] + helpers).each do |engine|
      output = testpath/"#{engine}.wav"
      system bin/"omnivox", "--engine", engine, "--dump-wav", "", output,
             "Homebrew speech synthesis verification."
      assert_path_exists output
      assert_equal "RIFF", output.binread(4)
      assert_operator output.size, :>, 44
    end
  end
end

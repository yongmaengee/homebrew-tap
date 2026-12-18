class TelescopeCli < Formula
  desc "Terminal assistant that answers finance questions from telescope filings"
  homepage "https://github.com/vamos-team/telescope-cli"
  url "https://github.com/vamos-team/telescope-cli/archive/refs/tags/v1.2.12.tar.gz"
  sha256 "9a5df07f39b00fd0112e8e90e898773b92f747729638c90d26ee4988e00e3ecb"
  license :cannot_represent

  depends_on "go" => :build

  def install
    cd "stella" do
      system "go", "build", *std_go_args(ldflags: "-s -w", output: bin/"stella"), "./cmd/stella"
    end
  end

  def caveats
    <<~EOS
      stella 를 치면 대화 화면이 뜹니다.
        - 처음이면 화면 안에서 /login 으로 로그인하고 /folder 로 사내 자료 폴더를 정합니다.
        - Claude Code 로 답하려면 Claude Code 가 설치되어 있어야 합니다. 없으면 화면 안에서 /api 로 OpenAI 호환 API 를 골라도 됩니다.
        - / 를 치면 명령 목록이 뜨고, exit 로 끝냅니다.
      0.3.0 까지의 tele 명령은 없어졌습니다. 이 판부터는 stella 를 씁니다.
      설정 파일: ~/.config/stella/config.json (STELLA_CONFIG 로 바꿀 수 있습니다)
    EOS
  end

  test do
    # 모델과 네트워크를 쓰지 않습니다. 도움말과 도구 목록만 확인합니다.
    ENV["STELLA_CONFIG"] = (testpath/"config.json").to_s
    assert_match "stella #{version}", shell_output("#{bin}/stella help")
    assert_match "search_documents", shell_output("#{bin}/stella tools")
  end
end

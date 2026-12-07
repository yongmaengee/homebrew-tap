class TelescopeCli < Formula
  include Language::Python::Virtualenv

  desc "Research agent harness for finance, accounting and management decisions"
  homepage "https://github.com/yongmaengee/telescope-cli"
  url "https://github.com/yongmaengee/telescope-cli/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "7cd37918faee6fb989496fe63d9bbb0d9d40bc4557e99166dee18cf6ddf07f99"
  license :cannot_represent

  depends_on "python@3.12"
  depends_on "ripgrep"

  def install
    # 미정: U32 Python 의존 패키지는 resource 블록으로 고정하지 않고, 설치할 때 pip이 받는다.
    virtualenv_create(libexec, "python3.12")
    system libexec/"bin/python", "-m", "pip", "install", "--no-cache-dir", buildpath
    bin.install_symlink libexec/"bin/tele"
  end

  def caveats
    <<~EOS
      tele 을 치면 대화 화면이 바로 뜬다.
        - 처음이면 화면 안에서 모델 주소, 모델 이름, 키가 든 환경 변수의 이름을 묻는다(키 값은 묻지 않는다).
        - 키는 export TELE_LLM_KEY=<키> 처럼 환경 변수로 넣는다.
        - 워크스페이스 밖에서 열면 기본 워크스페이스(~/.local/share/telescope-cli/default)를 연다.
        - / 를 치면 명령 목록, exit 로 끝낸다.
      사용자 설정 파일: ~/.config/telescope-cli/config.toml (TELE_CONFIG 로 바꿀 수 있다)
    EOS
  end

  test do
    output = shell_output("#{bin}/tele --help")
    assert_match "ask", output
    # 모델과 네트워크를 쓰지 않는다. 별칭 등록은 설정 파일에 적기만 한다.
    ENV["TELE_CONFIG"] = (testpath/"config.toml").to_s
    system bin/"tele", "init", "--alias", "test-a", "--adapter", "command", "--command", "true"
    system bin/"tele", "new", testpath/"ws", "--model", "test-a", "--mode", "external", "--as-of", "2026-01-01"
    assert_predicate testpath/"ws/tele.toml", :exist?
  end
end

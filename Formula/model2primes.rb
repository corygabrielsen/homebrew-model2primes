class Model2primes < Formula
  include Language::Python::Virtualenv

  desc "Encode open-weight models as prime numbers, and back"
  homepage "https://github.com/corygabrielsen/model2primes"
  url "https://github.com/corygabrielsen/model2primes/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "d268b68a633f6331a3a78a60cb26dcb720946bf32ae2fe5b52c74d8431033d0b"
  license "0BSD"

  depends_on "gmp"
  depends_on "libmpc"
  depends_on "mpfr"
  depends_on "python@3.15"

  resource "gmpy2" do
    url "https://files.pythonhosted.org/packages/0b/3d/1c648af871024438207d5a017fb3f0ebc6da6b59bb9ff6f5047464a3192d/gmpy2-2.3.2.tar.gz"
    sha256 "f20b7e2f8fd16f8d6846bb5b73359c3cc5aa41ec5cf266321d362f547c8fd097"
  end

  def install
    virtualenv_install_with_resources
  end

  test do
    (testpath/"in.bin").write "hello, primes\n" * 20
    system bin/"model2primes", "encode", "in.bin", "out"
    system bin/"model2primes", "decode", "out", "back.bin"
    assert_equal (testpath/"in.bin").read, (testpath/"back.bin").read
    assert_match version.to_s, shell_output("#{bin}/model2primes --version")
  end
end

class Spe < Formula
  desc "Compare the performance of trusted application revisions"
  homepage "https://github.com/SsjRaz/systems-performance-engine"
  url "https://github.com/SsjRaz/systems-performance-engine/archive/f49cda0f75f326469a940d29dc647fcbfb8533d8.tar.gz"
  version "0.6.0-preview.1"
  sha256 "d495c61e40c1318e1f8c7206a0070807771106a9a36ba3061c41e55e6e047abd"
  license "Apache-2.0"

  depends_on "cmake" => :build
  depends_on arch: :arm64
  depends_on :macos
  depends_on "python@3.13"
  uses_from_macos "curl"
  uses_from_macos "git"

  on_macos do
    depends_on macos: :sequoia
  end

  resource "PyYAML" do
    url "https://files.pythonhosted.org/packages/05/8e/961c0007c59b8dd7729d542c61a4d537767a59645b82a0b521206e1e25c2/pyyaml-6.0.3.tar.gz"
    sha256 "d76623373421df22fb4cf8817020cbb7ef15c725b9d5e45f17e189bfc384190f"
  end

  def install
    # The source archive has no .git directory. Preserve the revision in study reports.
    revision = File.basename(stable.url, ".tar.gz")
    inreplace "src/build_info.hpp.in", "@SPE_REVISION@", revision

    # Use one interpreter for isolated Python (-I) and its pure-Python YAML parser.
    python = formula_opt_bin("python@3.13")/"python3.13"
    system python, "-m", "venv", "--without-pip", libexec/"venv"
    resource("PyYAML").stage do
      (libexec/"venv/lib/python3.13/site-packages").install "lib/yaml"
      (doc/"PyYAML").install "LICENSE"
    end
    inreplace "src/main.cpp", 'command{"python3",', "command{\"#{libexec}/venv/bin/python3.13\","

    system "cmake", "-S", ".", "-B", "build", *std_cmake_args, "-DCURL_NO_CURL_CMAKE=ON"
    system "cmake", "--build", "build", "--target", "spe"
    bin.install "build/spe"
    pkgshare.install "examples/git-study", "benchmarks/evidence/automated-diagnosis-linux.tar.gz"
    (pkgshare/"BUILD-INFO").write <<~EOS
      version=#{version.to_s.split("-").first}
      source_commit=#{revision}
      source_tree=7d6caece6d4d0f6bf182b99f225c725f13ea8b93
    EOS
    doc.install "third_party/nlohmann/LICENSE.MIT"
  end

  test do
    assert_match "Systems Performance Engine 0.6.0", shell_output("#{bin}/spe --version")
    cp_r (pkgshare/"git-study").children, testpath
    system "git", "init", "-q"
    system bin/"spe", "doctor"
  end
end

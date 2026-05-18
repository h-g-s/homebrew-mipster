# MIPster Homebrew Formula
#
# Install from tap:
#   brew tap h-g-s/mipster
#   brew install mipster          # latest release (pre-built bottle)
#   brew install --HEAD mipster   # build from master branch
#
# When GitHub Releases are published, the url/sha256 blocks below will be
# updated automatically by CI.  Until then, use --HEAD to build from source.

class Mipster < Formula
  desc "Open-source Mixed Integer Programming (MIP) solver"
  homepage "https://github.com/h-g-s/mipster"
  license "EPL-2.0"
  head "https://github.com/h-g-s/mipster.git", branch: "master"

  # ── Pre-built bottles (updated by CI on each release) ──────────────────────
  # When a release is published the CI job updates these blocks with real URLs
  # and SHA256 checksums.  Until the first release, install with --HEAD.
  #
  # on_arm do
  #   url "https://github.com/h-g-s/mipster/releases/download/vX.Y.Z/mipster-macos-arm64.tar.gz"
  #   sha256 "PLACEHOLDER"
  #   version "X.Y.Z"
  # end
  #
  # on_intel do
  #   url "https://github.com/h-g-s/mipster/releases/download/vX.Y.Z/mipster-macos-x86_64.tar.gz"
  #   sha256 "PLACEHOLDER"
  #   version "X.Y.Z"
  # end

  # ── Build dependencies (only needed for --HEAD / source builds) ─────────────
  head do
    depends_on "autoconf"  => :build
    depends_on "automake"  => :build
    depends_on "libtool"   => :build
    depends_on "pkg-config" => :build
  end

  # ── Install from pre-built tarball ─────────────────────────────────────────
  # The tarball layout mirrors the dist/ directory produced by the CI scripts:
  #   bin/mipster             (launcher)
  #   bin/mipster-generic     (baseline binary, x86_64 only)
  #   bin/mipster-haswell     (AVX2 binary, x86_64 only)
  #   lib/                    (shared libraries)
  #   include/mipster/        (C API headers)
  #   share/doc/mipster/      (PDF + Markdown reference)
  #   share/man/man1/         (man page)
  def install
    if build.head?
      # Build from source via autotools
      system "./configure", *std_configure_args,
        "--enable-shared",
        "--disable-static",
        "--without-amd",
        "--with-lapack-lflags=-framework Accelerate",
        "CXXFLAGS=-O3 -ffp-contract=off",
        "LDFLAGS=-framework Accelerate"
      system "make", "-j#{ENV.make_jobs}"
      system "make", "install"
    else
      # Install pre-built tarball contents
      bin.install Dir["bin/*"]

      # Libraries: flat (arm64) or in variant subdirs (x86_64)
      if (buildpath/"lib/generic").directory?
        (lib/"mipster").mkpath
        (lib/"mipster").install Dir["lib/generic/*", "lib/haswell/*"]
      else
        lib.install Dir["lib/*"]
      end

      (include/"mipster").mkpath
      (include/"mipster").install Dir["include/mipster/*"] if (buildpath/"include/mipster").directory?

      doc_dir = share/"doc/mipster"
      doc_dir.mkpath
      doc_dir.install Dir["share/doc/mipster/*"] if (buildpath/"share/doc/mipster").directory?

      if (buildpath/"share/man/man1/mipster.1.gz").exist?
        man1.install "share/man/man1/mipster.1.gz"
      end
    end
  end

  test do
    # --version should exit 0 and print something
    system "#{bin}/mipster", "--version"
    # Solve a trivial LP: min x; x >= 1  → optimal at x=1
    (testpath/"trivial.lp").write <<~LP
      \Problem name: trivial
      Minimize
       obj: x
      Subject To
       c1: x >= 1
      Bounds
       0 <= x
      End
    LP
    output = shell_output("#{bin}/mipster trivial.lp -solve 2>&1", 0)
    assert_match(/Optimal|optimal/, output)
  end
end

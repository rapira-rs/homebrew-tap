class Rapira < Formula
  desc "Post-modern PHP application server with embedded ZTS PHP 8.6"
  homepage "https://rapira.rs/"
  if OS.linux? && Hardware::CPU.arm?
    url "https://github.com/rapira-rs/rapira/releases/download/v0.11.0/rapira-v0.11.0-php8.6-linux-aarch64-static.tar.gz"
    sha256 "2e5aa3f3119868177463d59e1ea561d2ad9dce6710aa6cb33153043a0cb36f69"
  elsif OS.linux?
    url "https://github.com/rapira-rs/rapira/releases/download/v0.11.0/rapira-v0.11.0-php8.6-linux-x86_64-static.tar.gz"
    sha256 "847b2d21f3347323442943cd7bf16caa2adf34c46150cdb5be84ebe623542e02"
  else
    url "https://github.com/rapira-rs/rapira/releases/download/v0.11.0/rapira-v0.11.0-php8.6-macos-aarch64.tar.gz"
    sha256 "a8beee2e102ba4747e634a08778f77a38d3f25b199ad6cd133b9a5094639e85a"
  end
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    depends_on arch: :arm64
  end

  conflicts_with "rapira-php85", because: "both install a `rapira` binary"

  preserve_rpath

  allow_network_access! :test

  def install
    libexec.install "bin", "share"
    libexec.install "lib" if File.directory?("lib")
    prefix.install "THIRD_PARTY_LICENSES.txt" if File.exist?("THIRD_PARTY_LICENSES.txt")

    if OS.mac?
      require "macho"

      (libexec/"lib/rapira").glob("*.dylib").each do |dylib|
        macho = MachO.open(dylib.to_s)
        changed = false

        macho.rpaths.uniq.each do |rpath|
          next if rpath == "@loader_path"

          macho.delete_rpath(rpath, uniq: true)
          changed = true
        end

        if macho.linked_dylibs.any? { |dep| dep.start_with?("@rpath/") } && macho.rpaths.exclude?("@loader_path")
          macho.add_rpath("@loader_path")
          changed = true
        end

        next unless changed

        chmod "u+w", dylib
        macho.codesign! if Hardware::CPU.arm?
        macho.write!
      end
    end

    bin.install_symlink libexec/"bin/rapira"
  end

  test do
    assert_match "rapira #{version}", shell_output("#{bin}/rapira --version")

    port = free_port
    (testpath/"rapira.toml").write <<~TOML
      [http]
      listen = "127.0.0.1:#{port}"

      [http.pool]
      entrypoint = "worker.php"
      mode = "worker"
      workers = 1
    TOML

    (testpath/"worker.php").write <<~'PHP'
      <?php
      $handler = static function (): void {
          $ok = PHP_ZTS && (opcache_get_status(false)['opcache_enabled'] ?? false);
          echo $ok ? 'zts-' . PHP_MAJOR_VERSION . '.' . PHP_MINOR_VERSION . '-opcache' : 'unsupported';
      };
      while (\Rapira\handle_request($handler)) {}
    PHP

    (testpath/"php.ini").write "opcache.enable=1\n"
    (testpath/"scan").mkpath

    ENV["OTEL_SDK_DISABLED"] = "true"
    ENV["PHPRC"] = (testpath/"php.ini").to_s
    ENV["PHP_INI_SCAN_DIR"] = (testpath/"scan").to_s

    pid = spawn bin/"rapira", "serve", testpath/"rapira.toml"
    begin
      body = shell_output(
        "curl -fsS --retry 10 --retry-all-errors --retry-delay 1 --max-time 5 http://127.0.0.1:#{port}/",
      )
      assert_equal "zts-8.6-opcache", body
    ensure
      begin
        Process.kill("TERM", pid)
      rescue Errno::ESRCH
        nil
      end
      Process.wait(pid)
    end
  end
end

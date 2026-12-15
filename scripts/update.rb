#!/usr/bin/env ruby
# frozen_string_literal: true

require "net/http"
require "uri"

FORMULAS = {
  "Formula/rapira.rb"       => "8.6",
  "Formula/rapira-php85.rb" => "8.5",
}.freeze

def fetch_text(url, limit = 5)
  raise "Too many HTTP redirects" if limit <= 0

  uri = URI(url)
  response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") do |http|
    http.get(uri.request_uri)
  end

  case response
  when Net::HTTPSuccess
    response.body
  when Net::HTTPRedirection
    fetch_text(URI.join(url, response["location"]).to_s, limit - 1)
  else
    raise "Failed to fetch #{url}: HTTP #{response.code}"
  end
end

raw_version = ARGV[0].to_s
abort "Usage: ruby scripts/update.rb <version>" if raw_version.empty?

version = raw_version.delete_prefix("v")
abort "Invalid version '#{raw_version}': expected X.Y.Z" unless /\A\d+\.\d+\.\d+\z/.match?(version)

sums_url = "https://github.com/rapira-rs/rapira/releases/download/v#{version}/rapira-v#{version}-SHA256SUMS.txt"
checksums = {}
fetch_text(sums_url).each_line do |line|
  next unless line =~ /\A([0-9a-f]{64})\s+(\S+)\s*\z/

  checksums[Regexp.last_match(2)] = Regexp.last_match(1)
end

FORMULAS.each do |path, php_minor|
  content = File.read(path)
  targets = [
    "php#{php_minor}-linux-aarch64-static.tar.gz",
    "php#{php_minor}-linux-x86_64-static.tar.gz",
    "php#{php_minor}-macos-aarch64.tar.gz",
  ]

  targets.each do |suffix|
    asset = "rapira-v#{version}-#{suffix}"
    sha = checksums[asset]
    abort "Missing checksum for #{asset} in #{sums_url}" if sha.nil?

    pattern = %r{
      url\ "https://github\.com/rapira-rs/rapira/releases/download/v[^/]+/rapira-v[^/"]+?-#{Regexp.escape(suffix)}"\n
      (\s+)sha256\ "[0-9a-f]{64}"
    }x
    replacement = <<~RUBY.chomp
      url "https://github.com/rapira-rs/rapira/releases/download/v#{version}/#{asset}"
      \\1sha256 "#{sha}"
    RUBY

    abort "Failed to match #{suffix} in #{path}" unless content.match?(pattern)

    content = content.sub(pattern, replacement)
  end

  File.write(path, content)
  puts "Updated #{path} to v#{version}"
end

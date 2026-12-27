# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "yaml"

# The gemspec says which Ruby is the oldest that the gem works on, and each
# check that goes by a version of Ruby goes by that one.
class OldestRubyTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def test_rubocop_reads_the_code_as_the_oldest_ruby_does = assert_equal oldest, YAML.safe_load_file(File.join(ROOT, ".rubocop.yml")).dig("AllCops", "TargetRubyVersion")

  def test_the_gems_tests_run_on_the_oldest_ruby = assert_equal oldest, File.read(File.join(ROOT, "mise.toml"))[/^tools\.ruby = "(\d+\.\d+)\./, 1]

  private def oldest
    gemspec = Dir.glob(File.join(ROOT, "*.gemspec")).first
    Gem::Specification.load(gemspec).required_ruby_version.requirements.first.last.segments.first(2).join(".")
  end
end

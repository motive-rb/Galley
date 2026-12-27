# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "tmpdir"
require "gate/package"

class PackageTest < Minitest::Test
  def test_the_packages_are_the_tooling_and_then_the_gem_at_the_root = assert_equal %w[tasks .], Gate::Package.all(".").map(&:path)

  def test_the_gem_is_named_for_its_gemspec = in_folder do |root|
    write(root, "invoice.gemspec")

    assert_equal "invoice", gem(root).name
  end

  def test_the_tooling_is_named_for_its_folder = assert_equal "tasks", Gate::Package.new(root: ".", path: "tasks").name

  def test_the_gem_keeps_code_and_signatures_in_folders_at_the_root
    package = gem(".")

    assert_equal %w[lib sig], [package.lib, package.sig]
  end

  def test_the_tooling_keeps_code_and_signatures_in_folders_of_its_own
    package = Gate::Package.new(root: ".", path: "tasks")

    assert_equal ["tasks/lib", "tasks/sig"], [package.lib, package.sig]
  end

  def test_the_code_is_every_ruby_file_under_lib_in_order = in_folder do |root|
    write(root, "lib/invoice/line.rb", "lib/invoice.rb", "lib/invoice.rbs", "tasks/lib/gate.rb")

    assert_equal ["lib/invoice.rb", "lib/invoice/line.rb"], gem(root).lib_files
  end

  def test_rdoc_reads_the_folders_of_code_and_signatures_that_exist = in_folder do |root|
    write(root, "sig/invoice.rbs")

    assert_equal ["sig"], gem(root).documented
  end

  def test_a_package_without_code_or_signatures_has_nothing_to_document = in_folder { |root| assert_empty gem(root).documented }

  private def gem(root) = Gate::Package.new(root:, path: ".")

  private def write(root, *paths)
    paths.each do |path|
      FileUtils.mkdir_p(File.dirname(File.join(root, path)))
      File.write(File.join(root, path), "")
    end
  end

  private def in_folder(&) = Dir.mktmpdir("gate-package-", &)
end

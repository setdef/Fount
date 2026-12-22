# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "tmpdir"
require "gate/package"

class PackageTest < Minitest::Test
  def test_the_packages_are_the_tooling_and_then_the_gem_at_the_root = assert_equal %w[tasks .], Gate::Package.all(".").map(&:path)

  def test_the_gem_is_named_for_its_gemspec = in_folder do |root|
    write(root, "fount.gemspec")

    assert_equal "fount", gem(root).name
  end

  def test_the_tooling_is_named_for_its_folder = assert_equal "tasks", Gate::Package.new(root: ".", path: "tasks").name

  def test_the_gem_keeps_code_signatures_and_tests_in_folders_at_the_root
    package = gem(".")

    assert_equal %w[lib sig test], [package.lib, package.sig, package.test]
  end

  def test_the_tooling_keeps_code_signatures_and_tests_in_folders_of_its_own
    package = Gate::Package.new(root: ".", path: "tasks")

    assert_equal ["tasks/lib", "tasks/sig", "tasks/test"], [package.lib, package.sig, package.test]
  end

  def test_the_code_is_every_ruby_file_under_lib_in_order = in_folder do |root|
    write(root, "lib/fount/bytes.rb", "lib/fount.rb", "lib/fount.rbs", "tasks/lib/gate.rb")

    assert_equal ["lib/fount.rb", "lib/fount/bytes.rb"], gem(root).lib_files
  end

  def test_the_tests_are_the_files_under_test_whose_names_end_in_test = in_folder do |root|
    write(root, "test/font_test.rb", "test/test_helper.rb", "test/a/b_test.rb", "tasks/test/gate_test.rb")

    assert_equal ["test/a/b_test.rb", "test/font_test.rb"], gem(root).test_files
  end

  def test_rdoc_reads_the_folders_of_code_and_signatures_that_exist = in_folder do |root|
    write(root, "sig/fount.rbs")

    assert_equal ["sig"], gem(root).documented
  end

  def test_a_package_without_code_or_signatures_has_nothing_to_document = in_folder { |root| assert_empty gem(root).documented }

  def test_the_tests_run_in_one_ruby_with_warnings_on_and_the_package_on_the_load_path = in_folder do |root|
    write(root, "test/font_test.rb")

    expected = [Gem.ruby, "-w", "-I", "lib", "-I", "test", "run.rb", ".", "test/font_test.rb"]
    assert_equal expected, gem(root).test_command("run.rb")
  end

  private def gem(root) = Gate::Package.new(root:, path: ".")

  private def write(root, *paths)
    paths.each do |path|
      FileUtils.mkdir_p(File.dirname(File.join(root, path)))
      File.write(File.join(root, path), "")
    end
  end

  private def in_folder(&) = Dir.mktmpdir("fount-package-", &)
end

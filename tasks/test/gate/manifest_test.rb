# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "tmpdir"
require "gate/manifest"

class ManifestTest < Minitest::Test
  def test_lists_the_libraries_that_the_dependencies_name_in_order = Dir.mktmpdir("fount-manifest-") do |folder|
    path = File.join(folder, "manifest.yaml")
    File.write(path, "dependencies:\n  - name: open3\n  - name: json\n")

    assert_equal %w[open3 json], Gate::Manifest.new(path).libraries
  end

  def test_the_manifest_of_a_folder_of_signatures_is_its_manifest_yaml = Dir.mktmpdir("fount-manifest-") do |folder|
    File.write(File.join(folder, "manifest.yaml"), "dependencies:\n  - name: json\n")

    assert_equal %w[json], Gate::Manifest.in(folder).libraries
  end

  def test_lists_none_without_a_manifest = Dir.mktmpdir("fount-manifest-") do |folder|
    assert_empty Gate::Manifest.new(File.join(folder, "manifest.yaml")).libraries
  end
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Gate
  class Package < Data.define(:root, :path)
    def self.all(root) = [new(root:, path: "tasks"), new(root:, path: ".")]

    def name = File.basename(gemspec || path, ".gemspec")

    def lib = folder("lib")

    def sig = folder("sig")

    def test = folder("test")

    def lib_files = glob(lib, "**/*.rb")

    def test_files = glob(test, "**/*_test.rb")

    def documented = [lib, sig].select { File.directory?(File.join(root, it)) }

    def test_command(runner) = [Gem.ruby, "-w", "-I", lib, "-I", test, runner, path, *test_files]

    private def gemspec = Dir.glob("*.gemspec", base: File.join(root, path)).first

    # Pathname drops the "." of the gem at the root, so that every check prints
    # its folders as "lib" and "sig", not as "./lib" and "./sig".
    private def folder(name) = (Pathname(path) + name).to_s

    private def glob(folder, pattern) = Dir.glob(File.join(folder, pattern), base: root).sort
  end
end

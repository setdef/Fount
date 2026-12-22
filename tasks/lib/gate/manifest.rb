# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "yaml"

module Gate
  class Manifest
    def self.in(folder) = new(File.join(folder, "manifest.yaml"))

    def initialize(path) = @path = path

    def libraries = dependencies.map { it.fetch("name") }

    private def dependencies = File.exist?(@path) ? YAML.safe_load_file(@path).fetch("dependencies") : []
  end
end

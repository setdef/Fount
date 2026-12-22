# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Listing < Data.define(:path, :index, :families, :weight, :italic)
    def self.all(path)
      FontFile.new(path).faces.each_with_index.map { |face, index| of(face, path, index) }
    rescue Malformed, SystemCallError
      # A file that can't be read as a font has no listings.
      []
    end

    def self.of(face, path, index) = new(path, index, face.families, face.weight, face.italic?)

    def family?(name) = families.any? { it.casecmp?(name) }

    def face = FontFile.new(path).faces.fetch(index)
  end
  private_constant :Listing
end

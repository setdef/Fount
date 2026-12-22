# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Listing < Data.define(:path, :index, :families, :weight, :width, :italic)
    def self.all(path)
      Collection.of(Source.new(path)).identities.each_with_index.map { |identity, index| of(identity, path, index) }
    rescue Malformed, SystemCallError
      # A file that can't be read as a font has no listings.
      []
    end

    def self.of(identity, path, index) = new(path, index, identity.names.families, identity.weight, identity.width, identity.italic?)

    def family?(name) = families.any? { it.casecmp?(name) }

    def face = FontFile.new(path).faces.fetch(index)
  end
  private_constant :Listing
end

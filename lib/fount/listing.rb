# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Listing < Data.define(:path, :index, :names, :weight, :width, :italic)
    def self.all(path)
      Source.new(path).open { listed(Collection.of(it).identities, path) }
    rescue Malformed, SystemCallError
      # A file that can't be read as a font has no listings.
      []
    end

    def self.listed(identities, path) = identities.each_with_index.map { |identity, index| of(identity, path, index) }
    private_class_method :listed

    def self.of(identity, path, index) = new(path, index, ListedNames.of(identity.names), identity.weight, identity.width, identity.italic?)

    def family?(name) = names.family?(name)

    def name_rank(family) = names.rank(family)

    def face = FontFile.new(path).faces.fetch(index)
  end
  private_constant :Listing
end

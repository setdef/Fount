# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class ListedFile
    def initialize(path)
      @path = path
      @families = nil
      @listings = nil
    end

    def family?(name) = families.any? { it.casecmp?(name) }

    def listings = @listings ||= identified { listed(it) }

    private def families = @families ||= identified { |identities| identities.flat_map { it.names.families }.uniq }

    private def listed(identities) = identities.each_with_index.map { |identity, index| Listing.of(identity, @path, index) }

    private def identified
      Source.new(@path).open { yield Collection.of(it).identities }
    rescue Malformed, SystemCallError
      # A file that can't be read as a font has no faces.
      []
    end
  end
  private_constant :ListedFile
end

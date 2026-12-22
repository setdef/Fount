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

    def listings = @listings ||= read { listed(it.identities) }

    private def families = @families ||= read(&:families)

    private def listed(identities) = identities.each_with_index.map { |identity, index| Listing.of(identity, @path, index) }

    private def read
      Source.new(@path).open { yield FaceSet.of(it) }
    rescue Malformed, SystemCallError
      # A file that can't be read as a font has no faces.
      []
    end
  end
  private_constant :ListedFile
end

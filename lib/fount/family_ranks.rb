# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FamilyRanks < Data.define(:ranks)
    def self.of(family, listings) =
      # Faces can share their names, which can be many, so each set of names is
      # looked through once.
      new(ranked(family, listings.map(&:names).uniq))

    def self.ranked(family, names) = names.select { it.family?(family) }.to_h { [it, it.rank(family)] }

    private_class_method :ranked

    def named(listings) = listings.select { ranks.key?(it.names) }

    def rank(listing) = ranks.fetch(listing.names)
  end
  private_constant :FamilyRanks
end

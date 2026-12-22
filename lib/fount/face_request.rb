# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FaceRequest < Data.define(:family, :traits)
    def among(names, &listings) = first_choice(names, &listings) || raise(KeyError, "no face of the family #{family.inspect}")

    private def first_choice(names) = names.lazy.filter_map { in_family(it, yield(it)) }.first

    private def in_family(name, listings) = choice(listings, FamilyRanks.of(name, listings))

    private def choice(listings, ranks) = traits.closest(ranks.named(listings)).min_by { ranks.rank(it) }
  end
  private_constant :FaceRequest
end

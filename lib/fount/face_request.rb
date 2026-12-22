# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FaceRequest < Data.define(:family, :traits)
    def among(listings) = choice(listings, FamilyRanks.of(family, listings)) || raise(KeyError, "no face of the family #{family}")

    private def choice(listings, ranks) = traits.closest(ranks.named(listings)).min_by { ranks.rank(it) }
  end
  private_constant :FaceRequest
end

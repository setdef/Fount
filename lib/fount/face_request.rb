# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FaceRequest < Data.define(:family, :traits)
    def among(listings) = choice(named(listings)) || raise(KeyError, "no face of the family #{family}")

    private def choice(named) = traits.closest(named).min_by { it.name_rank(family) }

    private def named(listings) = listings.select { it.family?(family) }
  end
  private_constant :FaceRequest
end

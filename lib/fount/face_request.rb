# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FaceRequest < Data.define(:family, :weight, :style)
    # The gem doesn't tell italic faces from oblique ones.
    STYLES = { normal: false, italic: true, oblique: true }.freeze

    def among(listings) = choice(named(listings)) || raise(KeyError, "no face of the family #{family}")

    private def choice(named) = narrowed(named).min_by { order(it) }

    private def order(listing) = [WeightOrder.new(weight).rank(listing.weight), listing.name_rank(family)]

    private def narrowed(named) =
      # CSS Fonts 4 narrows a family by width, then to the faces of the style
      # asked for, when it has any, and only then chooses a weight.
      styled(NormalWidth.closest(named))

    private def styled(named) = of_style(named).then { it.empty? ? named : it }

    private def of_style(named) = named.select { it.italic == italic? }

    private def named(listings) = listings.select { it.family?(family) }

    private def italic? = STYLES.fetch(style)
  end
  private_constant :FaceRequest
end

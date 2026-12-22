# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FaceTraits < Data.define(:weight, :style)
    # The gem doesn't tell italic faces from oblique ones.
    STYLES = { normal: false, italic: true, oblique: true }.freeze

    def initialize(weight: 400, style: :normal) = super

    def closest(listings) =
      # CSS Fonts 4 narrows a family by width, then to the faces of the style
      # asked for, when it has any, and only then by weight.
      WeightOrder.new(weight).closest(styled(NormalWidth.closest(listings)))

    private def styled(listings) = of_style(listings).then { it.empty? ? listings : it }

    private def of_style(listings) = listings.select { it.italic == italic? }

    private def italic? = STYLES.fetch(style)
  end
  private_constant :FaceTraits
end

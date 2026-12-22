# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class StyleOrder < Data.define(:italic)
    include Narrowing

    # The gem doesn't tell italic faces from oblique ones.
    STYLES = { normal: false, italic: true, oblique: true }.freeze

    def self.of(style) = new(STYLES.fetch(style))

    # A family without a face of the slant asked for gives its others.
    private def rank(listing) = (listing.italic == italic) ? 0 : 1
  end
  private_constant :StyleOrder
end

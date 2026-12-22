# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class SimpleGlyph < Data.define(:bytes, :bearing)
    def contours(_assembly) = Transform.scale(1.0).moved([shift, 0]).contours(recorded)

    private def shift = bearing - left

    private def recorded = RecordedContours.new(bytes.from(10), count).contours

    private def count = bytes.int16_at(0)

    private def left = bytes.int16_at(2)
  end
  private_constant :SimpleGlyph
end

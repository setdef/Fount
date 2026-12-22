# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class RecordedContours < Data.define(:bytes, :count)
    def contours = count.zero? ? [] : ends.contours(recorded.points)

    private def recorded = RecordedPoints.read(flags, ends.count)

    private def flags = instructions.from(2 + instructions.uint16_at(0))

    private def instructions = bytes.from(2 * count)

    private def ends = ContourEnds.read(bytes, count)
  end
  private_constant :RecordedContours
end

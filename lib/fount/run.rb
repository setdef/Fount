# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Run < Data.define(:advances, :kerning)
    def width(scale) =
      # Array#sum would compensate for rounding as it adds, which Core Text
      # doesn't.
      sorts.reduce(0.0) { |pen, sort| sort.set(pen, scale) }

    private def sorts = advances.each_with_index.map { |advance, index| Sort.new(advance, kerning.fetch(index)) }
  end
  private_constant :Run
end

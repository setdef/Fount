# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  # A pair adjustment subtable in format 1 adjusts pairs of glyphs it
  # lists, and one in format 2 pairs of classes of glyphs.
  PAIR_ADJUSTMENT = Formats.new("pair adjustment", { 1 => PairGlyphs, 2 => PairClasses }.freeze)
  private_constant :PAIR_ADJUSTMENT
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class UnreadOutlines < Data.define
    def top(_glyph) = 0

    def outline(_glyph, _scale) = raise(Unsupported, "the face has no TrueType, CFF, or CFF2 outlines, the only outlines Fount reads")
  end
  private_constant :UnreadOutlines
end

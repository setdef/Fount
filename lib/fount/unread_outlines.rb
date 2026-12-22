# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class UnreadOutlines < Data.define
    def top(_glyph) = 0
  end
  private_constant :UnreadOutlines
end

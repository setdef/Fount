# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class EmptyGlyph < Data.define
    def contours(_assembly) = []
  end
  private_constant :EmptyGlyph
end

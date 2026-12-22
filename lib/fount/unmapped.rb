# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Unmapped < Data.define(:missing)
    def glyph(_code) = missing
  end
  private_constant :Unmapped
end

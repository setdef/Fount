# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Adjustment < Data.define(:first, :second, :whole)
    def add(adjustments, index)
      adjustments[index] += first
      adjustments[index + 1] += second
      whole
    end

    NONE = new(0, 0, false)
  end
  private_constant :Adjustment
end

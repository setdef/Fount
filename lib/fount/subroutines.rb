# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Subroutines < Data.define(:index)
    def [](number) = index[number + bias]

    private def bias =
      # Subroutines are numbered from below 0, since a number near 0 takes up
      # fewer bytes.
      case index.count
      when ...1240 then 107
      when ...33_900 then 1131
      else 32_768
      end
  end
  private_constant :Subroutines
end

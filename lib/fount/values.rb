# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Values < Data.define(:bytes, :at, :formats)
    def adjustment = Adjustment.new(first, second, formats.whole?)

    private def first = formats.first_advance(bytes, at)

    private def second = formats.second_advance(bytes, at)
  end
  private_constant :Values
end

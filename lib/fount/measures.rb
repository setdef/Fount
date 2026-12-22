# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Measures < Data.define(:metrics, :size)
    # Core Text rounds each measure of a line to a 65536th of an em, as a
    # 16.16 fixed-point number, before it scales it to a size.
    FIXED = 65536.0

    def em = size.to_f

    def ascent = line(metrics.ascender)

    def descent = line(-metrics.descender)

    def line_gap = line(metrics.line_gap)

    def cap_height = metrics.cap_height * scale

    def x_height = metrics.x_height * scale

    def scale = ems(size)

    private def line(units) = fixed(units) * size

    private def fixed(units) = (ems(units) * FIXED).round / FIXED

    private def ems(units) = units.fdiv(metrics.units_per_em)
  end
  private_constant :Measures
end

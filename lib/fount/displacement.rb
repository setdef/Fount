# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Displacement < Data.define(:across, :up)
    def self.across(length, off = 0) = new(length, off)

    def self.up(length, off = 0) = new(off, length)

    def self.pairs(operands) = operands.each_slice(2).map { |across, up| new(across.to_i, up.to_i) }

    def +(other) = Displacement.new(across + other.across, up + other.up)

    def on_curve = Point.new(across, up, true)

    def off_curve = Point.new(across, up, false)

    def undone_but(length) = steep? ? with(across: -across, up: length) : with(across: length, up: -up)

    private def steep? = up.abs >= across.abs
  end
  private_constant :Displacement
end

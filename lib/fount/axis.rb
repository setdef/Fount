# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Axis < Data.define(:short, :same)
    # A step in 1 byte is its size alone, and the flag gives its sign.
    FORWARD = PackedStep.new(1, "C", 1)

    BACK = PackedStep.new(1, "C", -1)

    LONG = PackedStep.new(2, "s>", 1)

    def size(flags) = flags.sum { step(it).size }

    def step(flag) = flag.anybits?(short) ? short_step(flag) : long_step(flag)

    private def short_step(flag) = same?(flag) ? FORWARD : BACK

    private def long_step(flag) = same?(flag) ? NoStep.new : LONG

    private def same?(flag) = flag.anybits?(same)
  end
  private_constant :Axis
end

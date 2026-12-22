# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class TurningLines < Data.define(:operands, :axes)
    def strokes = operands.each_with_index.map { |length, index| [Displacement.public_send(axis(index), length)] }

    private def axis(index) = axes.fetch(index % 2)
  end
  private_constant :TurningLines
end

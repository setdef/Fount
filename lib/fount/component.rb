# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Component < Data.define(:bytes)
    def self.all(bytes) = Enumerator.produce(new(bytes)) { it.last? ? raise(StopIteration) : it.following }

    def last? = !flags.more?

    def following = with(bytes: matrix.following)

    def glyph = bytes.uint16_at(2)

    def contours(contours, composition) = placement.place(matrix.transform, contours, composition).contours(contours)

    private def placement = flags.placement(arguments)

    private def matrix = flags.matrix(arguments.following)

    private def arguments = flags.arguments(bytes.from(4))

    private def flags = ComponentFlags.new(bytes.uint16_at(0))
  end
  private_constant :Component
end

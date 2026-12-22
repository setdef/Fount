# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class PairClasses < Data.define(:bytes)
    def adjustment(pair) = covered(pair.first) ? values(pair).adjustment : nil

    private def covered(glyph) = COVERAGE.of(bytes.table(2)).index(glyph)

    private def values(pair) = Values.new(bytes, record(pair), formats)

    private def record(pair) =
      # The records are in rows by the first glyph's class, each a record
      # for each of the second glyph's classes.
      16 + (cell(pair) * formats.size)

    private def cell(pair) = (first_class(pair) * second_classes) + second_class(pair)

    private def second_classes = bytes.uint16_at(14)

    private def first_class(pair) = class_of(8, pair.first)

    private def second_class(pair) = class_of(10, pair.last)

    private def class_of(definition, glyph) = CLASS_DEFINITION.of(bytes.table(definition)).class_of(glyph)

    private def formats = ValueFormats.at(bytes, 4)
  end
  private_constant :PairClasses
end

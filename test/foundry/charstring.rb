# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# The bytes of a charstring, the program that draws a glyph in compact
# outlines, whose +tokens+ are each a number, an operator by its name, or a
# string of bytes to cast as they are.
class Charstring < Data.define(:tokens)
  OPERATORS = {
    hstem: 1,
    vstem: 3,
    vmoveto: 4,
    rlineto: 5,
    hlineto: 6,
    vlineto: 7,
    rrcurveto: 8,
    callsubr: 10,
    return: 11,
    endchar: 14,
    vsindex: 15,
    blend: 16,
    hstemhm: 18,
    hintmask: 19,
    cntrmask: 20,
    rmoveto: 21,
    hmoveto: 22,
    vstemhm: 23,
    rcurveline: 24,
    rlinecurve: 25,
    vvcurveto: 26,
    hhcurveto: 27,
    callgsubr: 29,
    vhcurveto: 30,
    hvcurveto: 31,
  }.freeze

  # The operators whose first byte is 12, by their second.
  ESCAPED = {
    and: 3,
    or: 4,
    not: 5,
    abs: 9,
    add: 10,
    sub: 11,
    div: 12,
    neg: 14,
    eq: 15,
    drop: 18,
    put: 20,
    get: 21,
    ifelse: 22,
    random: 23,
    mul: 24,
    sqrt: 26,
    dup: 27,
    exch: 28,
    index: 29,
    roll: 30,
    hflex: 34,
    flex: 35,
    hflex1: 36,
    flex1: 37,
  }.freeze

  def cast = tokens.map { __send__(:"cast_#{it.class.name.downcase}", it) }.join

  private def cast_string(bytes) = bytes.b

  private def cast_symbol(name) = (ESCAPED.key?(name) ? [12, ESCAPED.fetch(name)] : [OPERATORS.fetch(name)]).pack("C*")

  private def cast_float(number) = [255, (number * 65536).round].pack("Cl>")

  private def cast_integer(number) = case number.abs
    when 0..107 then [number + 139].pack("C")
    when 108..1131 then ((number.abs - 108).divmod(256)).then { |high, low| [(number.positive? ? 247 : 251) + high, low].pack("CC") }
    else [28, number].pack("Cs>")
  end
end

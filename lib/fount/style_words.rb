# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class StyleWords < Data.define(:styles)
    # The OpenType specification's words for a weight class, without
    # regular's, which leaves a face's weight as it is.
    WEIGHTS = { "thin" => 100, "extralight" => 200, "ultralight" => 200, "light" => 300, "medium" => 500, "semibold" => 600, "demibold" => 600, "bold" => 700, "extrabold" => 800, "ultrabold" => 800, "black" => 900, "heavy" => 900 }.freeze

    # A compound comes whole, so that Extra Bold is never Bold.
    WEIGHT = /(?<!\p{L})(?:(?:extra|ultra)[ -]?(?:light|bold)|(?:semi|demi)[ -]?bold|thin|light|medium|bold|black|heavy)(?!\p{L})/

    SLANT = /(?<!\p{L})(?:italic|oblique|inclined|slanted)(?!\p{L})/

    def weight = weight_word&.then { WEIGHTS.fetch(it.delete(" -")) }

    def italic? = words.any? { it.match?(SLANT) }

    private def weight_word = words.filter_map { it[WEIGHT] }.first

    # A word also ends where a capital follows a lowercase letter, as in
    # BoldOblique, which macOS's Mshtakan has for a style name.
    private def words = styles.lazy.map { it.gsub(/(?<=\p{Ll})(?=\p{Lu})/, " ").downcase }
  end
  private_constant :StyleWords
end

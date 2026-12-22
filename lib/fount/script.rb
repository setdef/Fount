# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  module Script
    # The OpenType tags of the scripts whose characters the gem sets one
    # glyph each, by the Unicode scripts they cover.
    TAGS = {
      "latn" => /\p{Latin}/,
      "grek" => /\p{Greek}/,
      "cyrl" => /\p{Cyrillic}/,
      "armn" => /\p{Armenian}/,
      "geor" => /\p{Georgian}/,
      "kana" => /[\p{Hiragana}\p{Katakana}]/,
      "hani" => /\p{Han}/,
      "hang" => /\p{Hangul}/,
    }.freeze

    # Characters of no script of their own, such as spaces, digits, and
    # punctuation, and combining marks, which take the script of the
    # characters around them.
    COMMON = /[\p{Common}\p{Inherited}]/

    # The tag of the default script, which OpenType gives text of a script
    # it has no tag for, or of no script at all.
    DEFAULT = "DFLT"

    def self.each(text) = filled(forward(text.encode(Encoding::UTF_8).each_char.map { of(it) }))

    def self.filled(scripts) =
      # A character of no script takes the script of the one before it, or
      # at the start of the text, of the first that has one.
      (scripts.compact.first || DEFAULT).then { |first| scripts.map { it || first } }

    def self.forward(scripts) = scripts.each_with_object([]) { |script, filled| filled << (script || filled.last) }

    def self.of(char) = COMMON.match?(char) ? nil : tag(char)

    def self.tag(char) = TAGS.find { |_, pattern| pattern.match?(char) }&.first || DEFAULT
  end
  private_constant :Script
end

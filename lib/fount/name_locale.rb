# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class NameLocale < Data.define(:bytes)
    # The encodings the gem reads, by platform and encoding: every
    # encoding of Unicode's platform, 0, and Windows' Unicode encodings,
    # in UTF-16BE, and the Macintosh's Roman, in Mac Roman.
    CHARSETS = { 0 => Hash.new("UTF-16BE"), 3 => { 0 => "UTF-16BE", 1 => "UTF-16BE", 10 => "UTF-16BE" }, 1 => { 0 => "macRoman" } }.freeze

    # Windows' American English, and the Macintosh's English.
    ENGLISH = [[3, 0x409], [1, 0]].freeze

    # Where each platform's strings come, in English and in another
    # language. A string of Unicode's platform, 0, doesn't say what language
    # it is in, so it comes after Windows' English and before any other
    # platform or language.
    RANKS = { [3, true] => 0, [0, false] => 1, [3, false] => 2, [1, true] => 3, [1, false] => 4 }.freeze

    UNREAD = Hash.new.freeze

    def readable? =
      # Looked up with [], because Unicode's platform answers for every
      # encoding by its hash's default.
      !!CHARSETS.fetch(platform, UNREAD)[encoding]

    def rank = RANKS.fetch([platform, english?])

    def decode(raw) = raw.force_encoding(charset).encode(Encoding::UTF_8, invalid: :replace, undef: :replace)

    private def charset = CHARSETS.fetch(platform)[encoding]

    private def english? = ENGLISH.include?([platform, language])

    private def platform = bytes.uint16_at(0)

    private def encoding = bytes.uint16_at(2)

    private def language = bytes.uint16_at(4)
  end
  private_constant :NameLocale
end

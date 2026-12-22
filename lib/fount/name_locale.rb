# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class NameLocale < Data.define(:bytes, :tags)
    # The encodings the gem reads, by platform and encoding: every
    # encoding of Unicode's platform, 0, and Windows' Unicode encodings,
    # in UTF-16BE, and the Macintosh's Roman, in Mac Roman.
    CHARSETS = { 0 => Hash.new("UTF-16BE"), 3 => { 0 => "UTF-16BE", 1 => "UTF-16BE", 10 => "UTF-16BE" }, 1 => { 0 => "macRoman" } }.freeze

    # Windows' American English, and the Macintosh's English.
    ENGLISH = [[3, 0x409], [1, 0]].freeze

    # Language IDs from this one on stand for the table's language tags, in
    # their order.
    TAGGED = 0x8000

    # Where each platform's strings come, in English and in another
    # language. A string of Unicode's platform, 0, without a tag doesn't say
    # what language it is in, so it comes after Windows' English and before
    # any other platform or language. One tagged as English comes there too,
    # and one tagged as another language comes with Windows' others.
    RANKS = { [3, :english] => 0, [0, :unsaid] => 1, [0, :english] => 1, [1, :english] => 2, [3, :other] => 3, [0, :other] => 3, [1, :other] => 4 }.freeze

    UNREAD = Hash.new.freeze

    def readable? =
      # Looked up with [], because Unicode's platform answers for every
      # encoding by its hash's default.
      !!CHARSETS.fetch(platform, UNREAD)[encoding]

    def rank = RANKS.fetch([platform, spoken])

    def decode(raw) = raw.force_encoding(charset).encode(Encoding::UTF_8, invalid: :replace, undef: :replace)

    def charset = CHARSETS.fetch(platform)[encoding]

    private def spoken = (language >= TAGGED) ? tagged : numbered

    private def numbered
      return :unsaid if platform.zero?

      ENGLISH.include?([platform, language]) ? :english : :other
    end

    # The OpenType specification says not to use a name whose tag the table
    # doesn't have. Ranking it as another language instead keeps a face that
    # has no other family name from being without one.
    private def tagged = tags.english?(language - TAGGED) ? :english : :other

    private def platform = bytes.uint16_at(0)

    private def encoding = bytes.uint16_at(2)

    private def language = bytes.uint16_at(4)
  end
  private_constant :NameLocale
end

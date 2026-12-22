# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class LanguageSystem < Data.define(:bytes)
    # What a language system without a required feature has in its place.
    NO_FEATURE = 0xFFFF

    def self.default(script) = script.uint16_at(0).zero? ? nil : new(script.table(0))

    def features =
      # A language system's required feature comes before the others.
      [required, *others] - [NO_FEATURE]

    private def required = bytes.uint16_at(2)

    private def others = bytes.uint16s_at(6, bytes.uint16_at(4))
  end
  private_constant :LanguageSystem
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class GlyphPositioning < Data.define(:bytes)
    # The scripts whose features stand in, in turn, for those of a script
    # the table lacks: the default script, its tag in lowercase, which
    # some fonts use, and Latin, as HarfBuzz tries them.
    FALLBACKS = %w[DFLT dflt latn].freeze

    KERNING = "kern"

    def kerning(script) = kerning_features(script)&.then { |features| PairKerning.new(lookups(features)) }

    private def lookups(features) = feature_list.lookups(features).map { lookup_list.pairs(it) }

    private def kerning_features(script) = language_system(script)&.then { kerning_in(it) }

    private def kerning_in(system) = feature_list.tagged(system.features, KERNING).then { it.empty? ? nil : it }

    private def language_system(script) = script_table(script)&.then { LanguageSystem.default(it) }

    private def script_table(script) = [script, *FALLBACKS].lazy.filter_map { scripts.find(it) }.first

    private def scripts = TaggedList.new(bytes.table(4))

    private def feature_list = FeatureList.new(bytes.table(6))

    private def lookup_list = LookupList.new(bytes.table(8))
  end
  private_constant :GlyphPositioning
end

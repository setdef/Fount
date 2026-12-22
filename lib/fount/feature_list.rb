# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FeatureList < Data.define(:bytes)
    def lookups(features) = features.flat_map { lookups_of(it) }.uniq.sort

    def tagged(features, tag) = features.select { list.tag_at(it) == tag }

    private def lookups_of(feature) = list.table_at(feature).then { it.uint16s_at(4, it.uint16_at(2)) }

    private def list = TaggedList.new(bytes)
  end
  private_constant :FeatureList
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FeatureList < Data.define(:bytes)
    def lookups(features) = lists(features).flat_map(&:numbers).uniq.sort

    def tagged(features, tag) = features.select { list.tag_at(it) == tag }

    private def lists(features) = NumberList.distinct(features.map { lookups_of(it) }, bytes)

    private def lookups_of(feature) = NumberList.new(list.table_at(feature), 2)

    private def list = TaggedList.new(bytes)
  end
  private_constant :FeatureList
end

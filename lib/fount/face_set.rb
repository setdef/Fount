# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FaceSet < Data.define(:tables)
    def self.of(source) = new(Collection.of(source).offsets.map { Tables.read(source, it) })

    def faces = tables.map(&:face)

    def identities = tables.map { Identity.new(it) }

    def families = identities.flat_map { it.names.families }.uniq
  end
  private_constant :FaceSet
end

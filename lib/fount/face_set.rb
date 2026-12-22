# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FaceSet < Data.define(:tables)
    def self.of(source) = SharedSource.new(source).then { new(tables(it, Collection.of(it).offsets)) }

    def self.tables(source, offsets) = offsets.uniq.to_h { [it, Tables.read(source, it)] }.then { |read| offsets.map { read.fetch(it) } }

    private_class_method :tables

    def faces = tables.map(&:face)

    def identities = tables.map { Identity.new(it) }

    def families = names.flat_map(&:families).uniq

    private def names = tables.map(&:names).uniq
  end
  private_constant :FaceSet
end

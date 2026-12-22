# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Offset < Data.define(:distances, :scaled)
    def place(transform, _contours, _composition) = transform.moved(scaled ? lengthened(transform.lengths) : distances)

    private def lengthened(lengths) =
      # Where the specification says only that the scale applies to the
      # offset, Core Text makes the offset longer or shorter, and doesn't
      # turn it.
      distances.each_with_index.map { |distance, axis| distance * lengths.fetch(axis) }
  end
  private_constant :Offset
end

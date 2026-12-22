# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class RecordedPoints < Data.define(:flags, :bytes)
    ON_CURVE = 0x01

    X = Axis.new(0x02, 0x10)

    Y = Axis.new(0x04, 0x20)

    def self.read(bytes, count) = after(FlagRun.all(bytes, count), bytes)

    def self.after(runs, bytes) = new(runs.flat_map(&:flags), bytes.from(runs.sum(&:size)))

    def points = traced(Trace.new(X, bytes), Trace.new(Y, y_bytes))

    private def y_bytes = bytes.from(X.size(flags))

    private def traced(xs, ys) = flags.map { Point.new(xs.take(it), ys.take(it), it.anybits?(ON_CURVE)) }
  end
  private_constant :RecordedPoints
end

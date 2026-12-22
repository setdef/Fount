# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Compositor < Data.define(:tables, :kerning)
    def run(text) = glyphs(text).then { Run.new(advances.advances(it), adjustments(text, it)) }

    private def adjustments(text, glyphs) =
      # Chrome sets each run of a script apart, so no pair kerns across two
      # runs.
      ScriptRuns.of(text).each.flat_map { |script, run| kerned(script, glyphs[run].to_a) }

    private def kerned(script, glyphs) = kerning.for(script).adjustments(glyphs)

    private def glyphs(text) = CharacterMap.new(tables["cmap"]).glyphs(text)

    private def advances = HorizontalMetrics.new(tables["hmtx"], lines.metric_count)

    private def lines = HorizontalHeader.new(tables["hhea"])
  end
  private_constant :Compositor
end

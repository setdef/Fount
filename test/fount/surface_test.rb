# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A caller can name these classes, and no other, so the gem can change the
# classes that only its own classes use.
class SurfaceTest < Minitest::Test
  include Casting

  PUBLIC = %i[Contour Curve Face Font FontFile Library Line Malformed Metrics Outline Point Unsupported].freeze

  def test_a_caller_can_name_only_the_public_classes = assert_equal PUBLIC, Fount.constants.sort

  def test_a_class_only_the_gem_uses_cant_be_named = assert_raises(NameError) { Fount::Bytes }

  def test_a_font_file_lists_only_its_faces = refute_respond_to Fount::FontFile.new(cast(Foundry.new.cast)), :listings

  def test_a_face_is_read_only_from_its_font_file = refute_respond_to Fount::Face, :read

  def test_a_face_sets_text_only_in_a_font = refute_respond_to face, :run

  def test_a_faces_measures_in_design_units_have_no_rounding_for_a_size = refute_respond_to face.metrics, :line

  def test_a_faces_measures_in_design_units_have_no_size_to_round_for = refute Fount::Metrics.const_defined?(:FIXED)

  def test_a_face_is_made_only_from_a_font_file = refute_respond_to Fount::Face, :new

  def test_a_face_doesnt_give_the_tables_it_reads = refute_respond_to face, :tables

  def test_a_face_doesnt_give_the_kerning_it_reads = refute_respond_to face, :kerning

  def test_a_font_is_made_only_from_a_face = refute_respond_to Fount::Font, :new

  def test_a_fonts_measures_and_widths_are_its_alone = assert_empty %i[measures compositor letterforms].select { face.at(10).respond_to?(it) }

  def test_a_faces_measures_in_design_units_are_made_only_from_a_face = refute_respond_to Fount::Metrics, :new

  def test_a_font_file_doesnt_give_its_path_back = refute_respond_to Fount::FontFile.new("proof.ttf"), :path
end

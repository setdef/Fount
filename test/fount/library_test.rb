# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class LibraryTest < Minitest::Test
  include Casting

  def family(name, *weights, italic: [], folder: "fonts")
    FileUtils.mkdir_p(File.join(@folder, folder))
    weights.each { cast(face_of(name, it).cast, name: File.join(folder, "#{name} #{it}.ttf")) }
    italic.each { cast(face_of(name, it, slant: 0x0001).cast, name: File.join(folder, "#{name} #{it} Italic.ttf")) }
  end

  def face_of(name, weight, slant: 0) = Foundry.new(names: { 1 => name, 2 => "#{weight}#{' Italic' if slant.positive?}" }, weight:, fs_selection: slant)

  def library(*folders) = Fount::Library.new((folders.empty? ? ["fonts"] : folders).map { File.join(@folder, it) })

  def chosen(weight, style: :normal, family: "Proof Sans") = library.face(family, weight:, style:).then { [it.weight, it.italic?] }

  def test_a_face_of_the_weight_asked_for_is_found
    family("Proof Sans", 400, 700)

    assert_equal [700, false], chosen(700)
  end

  def test_a_face_found_again_is_the_face_found_before
    family("Proof Sans", 400, 700)
    library = library()

    assert_same library.face("Proof Sans", weight: 700), library.face("proof sans", weight: 650)
  end

  # A library reads only the family names of other families' faces, so that
  # its first call doesn't read every face's weight.
  def test_the_weights_of_a_family_are_read_when_it_is_first_asked_for
    family("Proof Sans", 400)
    family("Proof Serif", 400, 700)
    library = library()
    library.face("Proof Sans")
    cast(face_of("Proof Serif", 900).cast, name: "fonts/Proof Serif 400.ttf")

    assert_equal 700, library.face("Proof Serif", weight: 400).weight
  end

  def test_a_family_is_found_in_any_case
    family("Proof Sans", 400)

    assert_equal "Proof Sans", library.face("PROOF sans").family
  end

  def test_a_regular_face_is_found_when_no_weight_is_asked_for
    family("Proof Sans", 300, 400, 700)

    assert_equal 400, library.face("Proof Sans").weight
  end

  def test_a_face_in_a_folder_inside_a_directory_is_found
    family("Proof Sans", 400, folder: "fonts/sans/proof")

    assert_equal 400, library.face("Proof Sans").weight
  end

  def test_a_face_without_an_os2_table_is_found
    FileUtils.mkdir_p(File.join(@folder, "fonts"))
    cast(Foundry.sfnt(face_of("Proof Mono", 400).with(mac_style: 0x0001).tables.except("OS/2"), at: 0), name: "fonts/Proof Mono Bold.ttf")

    assert_equal 700, library.face("Proof Mono", weight: 700).weight
  end

  def test_a_face_in_a_collection_is_found
    FileUtils.mkdir_p(File.join(@folder, "fonts"))
    cast(Foundry.collection(face_of("Proof Sans", 400), face_of("Proof Sans", 700)), name: "fonts/Proof Sans.ttc")

    assert_equal 700, library.face("Proof Sans", weight: 700).weight
  end

  def test_a_font_files_extension_is_found_in_any_case
    FileUtils.mkdir_p(File.join(@folder, "fonts"))
    cast(face_of("Proof Sans", 400).cast, name: "fonts/PROOF.TTF")

    assert_equal 400, library.face("Proof Sans").weight
  end

  def test_a_file_without_a_font_files_extension_is_passed_over
    FileUtils.mkdir_p(File.join(@folder, "fonts"))
    cast(face_of("Proof Sans", 400).cast, name: "fonts/proof.dfont")

    assert_raises(KeyError) { library.face("Proof Sans") }
  end

  def test_a_file_that_isnt_a_font_is_passed_over
    family("Proof Sans", 400)
    cast("<!doctype html>", name: "fonts/notes.otf")

    assert_equal 400, library.face("Proof Sans").weight
  end

  # A file whose faces have names, but no weight that can be read.
  def test_a_face_whose_weight_cant_be_read_is_passed_over
    family("Proof Sans", 700)
    cast(Foundry.sfnt(face_of("Proof Sans", 400).tables.merge("OS/2" => "\0"), at: 0), name: "fonts/cut short.ttf")

    assert_equal 700, library.face("Proof Sans").weight
  end

  def test_a_folder_named_as_a_font_file_is_passed_over
    family("Proof Sans", 400)
    FileUtils.mkdir_p(File.join(@folder, "fonts", "drafts.ttf"))

    assert_equal 400, library.face("Proof Sans").weight
  end

  def test_a_directory_that_doesnt_exist_holds_no_faces
    family("Proof Sans", 400)

    assert_equal 400, library("missing", "fonts").face("Proof Sans").weight
  end

  def test_a_face_in_an_earlier_directory_comes_first
    family("Proof Sans", 400, folder: "system")
    family("Proof Sans", 400, folder: "user")
    File.write(File.join(@folder, "user", "Proof Sans 400.ttf"), face_of("Proof Sans", 400).with(cap_height: 650).cast)

    assert_in_delta 65.0, library("user", "system").face("Proof Sans").at(100).cap_height
  end

  def test_a_family_the_directories_lack_is_a_key_error
    family("Proof Sans", 400)

    assert_raises(KeyError) { library.face("Proof Serif") }
  end

  def test_a_style_the_gem_doesnt_know_is_a_key_error
    family("Proof Sans", 400)

    assert_raises(KeyError) { library.face("Proof Sans", style: :slanted) }
  end

  def test_an_italic_face_is_found_when_italic_is_asked_for
    family("Proof Sans", 400, italic: [400])

    assert_equal [400, true], chosen(400, style: :italic)
  end

  def test_an_oblique_face_is_an_italic_one
    family("Proof Sans", 400, italic: [400])

    assert_equal [400, true], chosen(400, style: :oblique)
  end

  def test_an_upright_face_stands_in_for_italic_in_a_family_without_italics
    family("Proof Sans", 400, 700)

    assert_equal [400, false], chosen(400, style: :italic)
  end

  def test_an_italic_face_stands_in_for_upright_in_a_family_of_italics
    family("Proof Sans", italic: [400])

    assert_equal [400, true], chosen(400)
  end

  def test_the_style_is_matched_before_the_weight
    family("Proof Sans", 700, italic: [400])

    assert_equal [400, true], chosen(700, style: :italic)
  end

  # macOS's Helvetica Neue Medium Italic is upright by its tables.
  def test_a_face_is_found_by_the_weight_and_the_style_that_only_its_style_name_gives
    faces({ names: { 1 => "Proof Sans", 2 => "Italic" }, fs_selection: 0x0001 }, { names: { 1 => "Proof Sans", 2 => "Medium Italic" } })

    assert_equal [500, true], chosen(500, style: :italic)
  end

  def test_a_face_with_a_weight_class_outside_1_to_1000_is_matched_by_the_weight_it_has_without_one
    faces({ names: { 1 => "Proof Sans", 2 => "Light" }, weight: 300 }, { names: { 1 => "Proof Sans", 2 => "Regular" }, weight: 0 })

    assert_equal [400, false], chosen(400)
  end

  # CSS Fonts 4's font matching: a weight from 400 to 500 tries heavier
  # weights up to 500, then lighter ones, then those heavier than 500.
  def test_a_weight_from_400_to_500_takes_a_heavier_one_up_to_500_first
    family("Proof Sans", 300, 500, 700)

    assert_equal [500, false], chosen(400)
  end

  def test_a_weight_from_400_to_500_takes_a_lighter_one_before_one_past_500
    family("Proof Sans", 300, 600)

    assert_equal [300, false], chosen(450)
  end

  def test_a_weight_from_400_to_500_takes_one_past_500_last
    family("Proof Sans", 600, 900)

    assert_equal [600, false], chosen(400)
  end

  def test_a_weight_below_400_takes_a_lighter_one_first
    family("Proof Sans", 200, 400)

    assert_equal [200, false], chosen(300)
  end

  def test_a_weight_below_400_takes_a_heavier_one_when_none_is_lighter
    family("Proof Sans", 500, 400)

    assert_equal [400, false], chosen(300)
  end

  def test_a_weight_above_500_takes_a_heavier_one_first
    family("Proof Sans", 500, 800)

    assert_equal [800, false], chosen(600)
  end

  def test_a_weight_above_500_takes_a_lighter_one_when_none_is_heavier
    family("Proof Sans", 300, 500)

    assert_equal [500, false], chosen(600)
  end

  # The faces of Proof Sans that each of +traits+ describes, in font files
  # that a library reads in that order.
  def faces(*traits)
    FileUtils.mkdir_p(File.join(@folder, "fonts"))
    traits.each_with_index { |each, place| cast(Foundry.new(**each).cast, name: "fonts/#{place}.ttf") }
  end

  def widths(*classes) = faces(*classes.map { { width: it, names: { 1 => "Proof Sans", 2 => "Width #{it}" } } })

  def width_chosen(*classes, asking: :normal)
    widths(*classes)
    library.face("Proof Sans", width: asking).style
  end

  def test_a_face_of_normal_width_comes_before_a_condensed_one = assert_equal "Width 5", width_chosen(3, 5)

  # CSS Fonts 4's font matching: for normal width, narrower widths are
  # tried first, the nearest first, and then wider ones.
  def test_a_family_without_normal_width_gives_a_narrower_face_before_a_wider_one = assert_equal "Width 2", width_chosen(6, 2)

  def test_the_nearest_narrower_width_comes_first = assert_equal "Width 4", width_chosen(3, 4)

  def test_the_nearest_wider_width_comes_first = assert_equal "Width 7", width_chosen(9, 7)

  def test_the_width_is_matched_before_the_style
    faces({ width: 3, fs_selection: 0x0001 }, { width: 5 })

    assert_equal [400, false], chosen(400, style: :italic)
  end

  def test_the_width_is_matched_before_the_weight
    faces({ width: 3, weight: 700 }, { width: 5 })

    assert_equal [400, false], chosen(700)
  end

  def test_each_of_csss_keywords_asks_for_its_width_class
    widths(*1..9)
    keywords = %i[ultra_condensed extra_condensed condensed semi_condensed normal semi_expanded expanded extra_expanded ultra_expanded]

    assert_equal((1..9).map { "Width #{it}" }, keywords.map { library.face("Proof Sans", width: it).style })
  end

  # CSS Fonts 4's font matching: for a width narrower than normal, narrower
  # widths are tried first and then wider ones, and for a wider one, wider
  # widths first and then narrower ones, the nearest first in each group.
  def test_a_condensed_width_takes_a_narrower_face_before_a_nearer_wider_one = assert_equal "Width 1", width_chosen(4, 1, asking: :condensed)

  def test_a_condensed_width_takes_the_nearest_wider_face_when_none_is_narrower = assert_equal "Width 4", width_chosen(5, 4, asking: :condensed)

  def test_an_expanded_width_takes_a_wider_face_before_a_nearer_narrower_one = assert_equal "Width 9", width_chosen(6, 9, asking: :expanded)

  def test_an_expanded_width_takes_the_nearest_narrower_face_when_none_is_wider = assert_equal "Width 6", width_chosen(5, 6, asking: :expanded)

  def test_the_width_asked_for_is_matched_before_the_style_and_the_weight
    faces({ width: 3 }, { width: 5, weight: 700, fs_selection: 0x0001 })
    face = library.face("Proof Sans", width: :condensed, weight: 700, style: :italic)

    assert_equal [400, false], [face.weight, face.italic?]
  end

  def test_a_width_the_gem_doesnt_know_is_a_key_error
    family("Proof Sans", 400)

    assert_raises(KeyError) { library.face("Proof Sans", width: :narrow) }
  end

  # A face without an OS/2 table, as Apple's Courier is, has no width class.
  def test_a_face_without_an_os2_table_is_of_normal_width
    faces({ width: 4 })
    cast(Foundry.sfnt(Foundry.new(mac_style: 0x0001).tables.except("OS/2"), at: 0), name: "fonts/1.ttf")

    assert_equal 700, library.face("Proof Sans").weight
  end

  # The place, from 0, of the face chosen for Proof Sans among the faces that
  # each of +traits+ describes, told apart by their cap heights.
  def place_chosen(*traits)
    faces(*traits.map.with_index { |each, place| each.merge(cap_height: 100 * (place + 1)) })
    (library.face("Proof Sans").at(10).cap_height - 1).to_i
  end

  # A face of a typographic family of Proof Sans, of the family +family+, and
  # the style +style+, as Avenir Book's names are.
  def typographic(family, style) = { names: { 1 => family, 2 => style, 16 => "Proof Sans" } }

  def test_a_face_whose_family_is_the_one_asked_for_comes_before_one_of_the_typographic_family_alone = assert_equal 1, place_chosen(typographic("Proof Sans Book", "Regular"), typographic("Proof Sans", "Regular"))

  # A font file can name a Bold face's family with its weight for Windows,
  # and without it for the Macintosh.
  def test_any_of_a_faces_family_names_can_be_the_one_asked_for = assert_equal 1, place_chosen(typographic("Proof Sans Book", "Regular"), typographic("Proof Sans Bold", "Regular").merge(mac_names: { 1 => "Proof Sans" }))

  def test_a_family_name_in_another_language_can_be_the_one_asked_for
    faces({ names: { 1 => "Proof Sans Book", 16 => "Proof Sans" }, cap_height: 100 }, { names: { 1 => "Proof Sans Heavy", [1, 0x404] => "Proof Sans", 16 => "Proof Sans" }, cap_height: 200 })

    assert_in_delta 2.0, library.face("proof SANS").at(10).cap_height
  end

  def test_a_face_of_each_basic_style_comes_before_one_of_another_style = ["Regular", "Italic", "Oblique", "Bold", "Bold Italic", "Bold Oblique", "regular"].each { assert_equal 1, place_chosen(*beside_a_caption(it)), it }

  # A face of the style Caption and one of +style+, bold and italic by their
  # tables, so that no style name sets them apart in weight or slant.
  private def beside_a_caption(style) = ["Caption", style].map { typographic("Proof Sans", it).merge(weight: 700, fs_selection: 0x0001) }

  def test_any_of_a_faces_style_names_can_be_a_basic_style = assert_equal 1, place_chosen(typographic("Proof Sans", "Caption"), typographic("Proof Sans", "Roman").merge(mac_names: { 2 => "Regular" }))

  def test_the_family_name_is_preferred_before_the_basic_style = assert_equal 1, place_chosen(typographic("Proof Sans Book", "Regular"), typographic("Proof Sans", "Caption"))

  def test_the_weight_is_matched_before_the_family_name
    faces(typographic("Proof Sans Book", "Regular"), typographic("Proof Sans", "Bold").merge(weight: 700))

    assert_equal [400, false], chosen(400)
  end

  def test_faces_alike_in_their_names_are_chosen_in_the_order_they_are_read = assert_equal 0, place_chosen(typographic("Proof Sans", "Regular"), typographic("Proof Sans", "Regular"))

  # The family tried first for +generic+ on the system the tests run on.
  def usual(generic) = Fount.const_get(:GenericFamilies).standard.names(generic).first

  def test_a_generic_family_gives_a_face_of_a_family_that_stands_for_it
    family(usual(:serif), 400, 700, italic: [400])
    family("Proof Sans", 400)

    assert_equal [[usual(:serif), 700, false], [usual(:serif), 400, true]], [library.face(:serif, weight: 700), library.face(:serif, style: :italic)].map { [it.family, it.weight, it.italic?] }
  end

  def test_a_string_is_a_familys_name_even_when_it_names_a_generic_family
    family(usual(:serif), 400)
    family("serif", 400)

    assert_equal "serif", library.face("serif").family
  end

  def test_a_generic_family_without_any_of_its_families_is_a_key_error
    family("Proof Sans", 400)

    assert_raises(KeyError) { library.face(:serif) }
  end

  def test_a_symbol_that_is_no_generic_family_is_a_key_error
    family("emoji", 400)

    assert_raises(KeyError) { library.face(:emoji) }
  end

  # The listings of the faces of the family +name+ in the files cast for it.
  def listings(name) = Dir[File.join(@folder, "fonts", "#{name} *")].flat_map { Fount.const_get(:ListedFile).new(it).listings }

  # A request for the family +family+ of the weight 700.
  def bold_request(family) = Fount.const_get(:FaceRequest).new(family, Fount.const_get(:FaceTraits).new(weight: 700))

  def test_the_first_family_with_a_face_is_the_one_matched
    family("Proof Sans", 400)
    family("Proof Serif", 700)

    assert_equal ["Proof Sans 400.ttf", "Proof Serif 700.ttf"], [["Proof Mono", "Proof Sans", "Proof Serif"], ["Proof Serif", "Proof Sans"]].map { File.basename(bold_request(:serif).among(it) { |name| listings(name) }.path) }
  end

  def test_the_families_after_the_first_with_a_face_are_left_unread
    family("Proof Sans", 400)
    asked = []
    bold_request(:serif).among(["Proof Sans", "Proof Serif"]) { |name| asked.push(name) && listings(name) }

    assert_equal ["Proof Sans"], asked
  end

  def test_a_library_looks_in_the_standard_directories_unless_told_otherwise = assert_equal Fount.const_get(:FontDirectories).standard.all, Fount::Library.new.directories
end

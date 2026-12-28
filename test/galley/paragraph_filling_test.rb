# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"
require "fonts"

class ParagraphFillingTest < Minitest::Test
  include Galley

  # Each character is half the size wide, and a line box as tall as the size.
  SANS = Fonts::Face.new(Fonts::Sans)

  TENTHS = Fonts::Face.new(Fonts::Tenths)

  CAPTION = "Cutter releases each commit that passes CI."

  BOX = Box.new(x: 100.0, y: 50.0, width: 400.0, height: 300.0)

  def strings(set) = set.lines.map { it.texts.fetch(:text).string }

  def size(set) = set.lines.first.texts.fetch(:text).font.size

  def filled(string = CAPTION, space: BOX, **) = Paragraph.filling(space, SANS, string, **)

  # The 13 characters of "releases each" are as wide as the space at 400 / 6.5.
  # At any larger size there are 5 lines, which are too tall above 60.
  def test_a_paragraph_is_set_at_the_largest_size_at_which_it_fits_both_ways
    set = filled

    assert_equal [["Cutter", "releases each", "commit that", "passes CI."], 400.0 / 6.5, true], [strings(set), size(set), set.fits?]
  end

  def test_where_the_height_is_what_stops_it_the_lines_are_as_tall_as_the_space = assert_in_delta 240.0, filled(space: BOX.with(height: 240.0)).lines.then { it.last.box.bottom - it.first.box.y }, 1e-9

  def test_it_is_the_paragraph_that_the_font_at_that_size_sets_in_the_space
    how = { align: :start, stand: :finish, by: :caps, gap: 10.0 }
    set = filled(**how, wrap: :full, wide_words: :broken)

    assert_equal Paragraph.new(font: Fonts::Sans.new(size(set)), string: CAPTION, wrap: :full, wide_words: :broken).in(BOX, **how), set
  end

  def test_the_size_never_goes_past_the_most_it_may_be = assert_equal [48.0, 400.0 / 6.5], [48, 200].map { |most| size(filled(most:)) }

  # 5 lines are 4 leadings and a line box tall.
  def test_a_leading_and_a_gap_are_distances_in_the_caller_s_units
    assert_in_delta 100.0, size(filled("a\nb\nc\nd\ne", leading: 50)), 1e-12
    assert_in_delta 44.0, size(filled("a\nb\nc\nd\ne", gap: 20.0)), 1e-12
  end

  def test_a_leading_and_a_gap_of_nil_are_none = assert_equal filled, filled(gap: nil, leading: nil)

  def test_a_leading_and_a_gap_can_be_worked_out_from_the_size
    assert_in_delta 300.0 / 5.8, size(filled("a\nb\nc\nd\ne", leading: -> (size) { size * 1.2 })), 1e-12
    assert_in_delta 300.0 / 7.0, size(filled("a\nb\nc\nd\ne", gap: 0.5.method(:*))), 1e-12
  end

  def test_a_leading_worked_out_from_the_size_is_the_one_its_lines_stand_apart = assert_equal [[72.0, 72.0]], [filled("a\nb\nc", leading: -> (size) { size * 1.2 }, most: 60.0)].map { |set| set.lines.map(&:baseline).each_cons(2).map { |one, other| (other - one).round(9) } }

  def test_a_gap_and_a_leading_together_are_an_error = assert_equal "give a leading or a gap, not both", assert_raises(ArgumentError) { filled(gap: 20.0, leading: -> (size) { size }) }.message

  def test_a_misspelled_option_is_an_error = assert_raises(ArgumentError) { filled(aline: :start) }

  # Lines of 10 characters fit across at 20, but break around the long word into
  # 3, which are 60 tall. At the larger 22.2, lines of 9 break the word, and make
  # only 2.
  def test_a_larger_size_can_fit_where_a_smaller_one_doesnt
    set = filled("xxx xxxxxxxxxx xxx", space: Box.new(x: 0.0, y: 0.0, width: 100.0, height: 45.0), wide_words: :broken)

    assert_equal [["xxx xxxxx", "xxxxx xxx"], 100.0 / 4.5, true], [strings(set), size(set), set.fits?]
  end

  # "cba" is as wide as the space at a size at which "cab" is wider by a rounding
  # error, which a paragraph lets pass. So "cab" isn't broken there, and 4 lines
  # are too tall. To the last bit, it would be broken, and there'd be 3.
  def test_a_word_too_wide_by_a_rounding_error_isnt_broken = assert_equal [["a", "cab", "a", "cba"], 17.0 / 4], Paragraph.filling(Box.new(x: 0.0, y: 0.0, width: 3.0, height: 17.0), TENTHS, "a cab a\ncba", wide_words: :broken).then { [strings(it), size(it)] }

  # Texts and spaces picked by a seed, so that they're the same in every run. No
  # size from the one found up to that of a single line fits.
  def test_no_larger_size_fits
    random = Random.new(8)
    Array.new(40) { [Array.new(random.rand(1..6)) { "x" * random.rand(1..9) }.join(" "), Box.new(x: 0.0, y: 0.0, width: random.rand(20.0..400.0), height: random.rand(20.0..200.0))] }.product(%i[whole broken]).each do |(string, space), wide_words|
      set = filled(string, space:, wide_words:)
      larger = (1..60).map { size(set) + ((space.height - size(set)) * it / 60) }.select { it > size(set) * (1 + 1e-6) }

      assert set.fits?
      assert_empty(larger.select { Paragraph.new(font: Fonts::Sans.new(it), string:, wide_words:).in(space).fits? })
    end
  end

  def test_what_fills_a_space_fits_it_in_any_unit = [1e-3, 1.0, 1e15].product((1..40).to_a).each do |unit, width|
    space = Box.new(x: 0.0, y: 0.0, width: width * unit, height: 7.0 * unit)

    assert_predicate Paragraph.filling(space, TENTHS, CAPTION), :fits?
  end

  # What a face's fonts measure, by their size, when Paragraph.filling sets `string`.
  def measured(string, **)
    texts = Hash.new { |sizes, size| sizes[size] = [] }
    face = Object.new.tap { |typeface| typeface.define_singleton_method(:at) { |size| Fonts::Counting.new(texts[size]) } }
    Paragraph.filling(BOX, face, string, **)
    texts
  end

  # A line is set with the widths of its text and of "0".
  def test_each_text_is_measured_once_to_find_the_size
    measured = measured(CAPTION)

    assert_operator measured[1.0].size, :>, 10
    assert_empty measured[1.0].tally.except("", "0").select { |_, times| times > 1 }
  end

  # Setting the text measures "b" twice, once to break the text and once for the
  # line it's on.
  def test_a_text_that_fits_at_no_size_is_set_at_size_0_twice_at_most = assert_operator measured("a\nb\nc", leading: 200.0)[0.0].count("b"), :<=, 4

  def test_an_empty_string_sets_no_lines_and_fits = assert_equal [[], true], filled("").then { [it.lines, it.fits?] }

  def test_a_blank_line_is_as_tall_as_the_space = assert_equal [[""], 300.0], filled(" ").then { [strings(it), size(it)] }

  def test_in_a_space_without_room_the_size_is_0 = [[0.0, 9.0], [9.0, 0.0], [-1.0, 9.0], [9.0, -1.0]].each do |width, height|
    set = filled(space: BOX.with(width:, height:))

    assert_equal [0.0, [width, height].min.zero?], [size(set), set.fits?]
  end

  def test_when_the_leading_alone_is_too_tall_for_the_space_no_size_fits = assert_equal [0.0, false], filled("a\nb\nc", leading: 200.0).then { [size(it), it.fits?] }
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"
require "fonts"

class LettersTest < Minitest::Test
  include Galley

  # A font that kerns the second letter of "AV", so that the letter after it
  # stands 4 closer.
  FONT = Fonts::Lettered.new({ "AV" => -4.0 })

  LINE = Line.of(FONT, "to AVA fin").at(100.0, baseline: 500.0)

  # "to A" and "VA fin", side by side.
  COLORED = Line.new(texts: { start: Text.new(FONT, "to A"), end: Text.new(FONT, "VA fin") }, left: 100.0, baseline: 500.0)

  def test_a_line_s_letters_are_its_characters_in_order_spaces_included = assert_equal ["t", "o", " ", "A", "V", "A", " ", "fi", "n"], LINE.letters.map(&:string)

  def test_a_letter_s_box_is_where_the_font_puts_it_and_as_tall_as_the_line_box = assert_equal Box.new(x: 140.0, y: 492.0, width: 6.0, height: 10.0), LINE.letters[4].box

  def test_where_the_line_moves_its_letters_move = assert_equal Box.new(x: 40.0, y: 92.0, width: 6.0, height: 10.0), LINE.at(0.0, baseline: 100.0).letters[4].box

  def test_a_word_has_the_line_s_letters_that_are_in_it = assert_equal [LINE.letters[3..5], ["A", "V", "A"]], [LINE.words[1].letters, LINE.words[1].letters.map(&:string)]

  def test_a_word_s_letters_include_a_no_break_space_in_it = assert_equal ["1", "0", "\u00A0", "k", "m"], Line.of(FONT, "at 10\u00A0km").words[1].letters.map(&:string)

  def test_a_letter_that_stands_for_several_characters_counts_as_one = assert_equal %w[fi n], LINE.words[2].letters.map(&:string)

  # A pair in two texts isn't kerned.
  def test_a_word_set_in_several_texts_has_the_letters_of_each = assert_equal [["A", 130.0], ["V", 140.0], ["A", 150.0]], COLORED.words[1].letters.map { [it.string, it.box.x] }

  def test_a_run_of_letters_has_a_box_and_a_string = assert_equal [Box.new(x: 120.0, y: 492.0, width: 46.0, height: 10.0), " AVA "], LINE.letters[2..6].then { [it.box, it.string] }

  def test_a_run_without_letters_has_no_box = assert_equal [nil, "", 0], LINE.letters[0...0].then { [it.box, it.string, it.size] }

  def test_there_is_no_letter_or_run_past_the_last_letter = assert_equal [nil, nil], [LINE.letters[9], LINE.letters[10..12]]

  def test_letters_can_be_gone_through_from_either_end = assert_equal ["t", "n", "n", 9], LINE.letters.then { [it.first.string, it.last.string, it[-1].string, it.size] }

  def test_a_caret_stands_before_the_first_letter_between_any_two_and_after_the_last = assert_equal [100.0, 110.0, 120.0, 130.0, 140.0, 146.0, 156.0, 166.0, 176.0, 186.0], (0..9).map { LINE.caret(it).x }

  def test_a_caret_has_no_width_and_is_as_tall_as_the_line_box = assert_equal Box.new(x: 146.0, y: 492.0, width: 0.0, height: 10.0), LINE.caret(5)

  def test_a_line_without_letters_has_one_place_for_a_caret = assert_equal 100.0, Line.of(FONT, "").at(100.0).caret(0).x

  def test_a_caret_past_the_last_place_is_an_error = assert_raises(IndexError) { LINE.caret(10) }

  def test_a_caret_can_be_counted_back_from_the_end = assert_equal LINE.caret(9), LINE.caret(-1)

  def test_words_need_no_letters_from_the_font_and_letters_and_carets_say_that_it_lacks_them
    line = Line.of(Fonts::Sans.new(20.0), "Pay me")

    assert_equal %w[Pay me], line.words.map(&:string)
    [-> { line.letters }, -> { line.words[0].letters }, -> { line.caret(0) }].each do |asked|
      assert_equal "the font has no method letters(text), which says where each letter stands: Galley::LettersByWidth can work that out from its widths", assert_raises(NoMethodError, &asked).message
    end
  end

  # A font that calls a method that isn't there while it places letters.
  FAULTY = Class.new(Fonts::Sans) { def letters(text) = text.missing }

  def test_an_error_inside_a_font_s_letters_stays_as_it_is = assert_equal :missing, assert_raises(NoMethodError) { Line.of(FAULTY.new(20.0), "a").letters }.name

  # The "A" and the "V" are 2 closer together, and the "V" and the space 3.
  BY_WIDTH = LettersByWidth.new(Fonts::Kerned.new({ "AV" => -2.0, "V " => -3.0 }))

  def test_letters_can_be_placed_by_the_widths_of_a_font_that_doesnt_place_them = assert_equal [["A", 0.0, 8.0], ["V", 8.0, 7.0], [" ", 15.0, 10.0], ["A", 25.0, 10.0]], Line.of(BY_WIDTH, "AV A").letters.map { [it.string, it.box.x, it.box.width] }

  def test_a_letter_placed_by_width_keeps_the_marks_that_combine_with_it = assert_equal ["か\u3099", "a"], Line.of(LettersByWidth.new(Fonts::Sans.new(20.0)), "か\u3099a").letters.map(&:string)

  def test_letters_in_another_encoding_are_those_of_the_text_in_utf_8 = [Encoding::ISO_8859_1, Encoding::UTF_16LE].each do |encoding|
    line = Line.of(LettersByWidth.new(Fonts::Sans.new(20.0)), "un café".encode(encoding))

    assert_equal ["café", %w[c a f é]], [line.letters[3..].string, line.words[1].letters.map(&:string)]
  end

  def test_letters_by_width_measure_as_their_font_does
    line = Line.of(BY_WIDTH, "AV A")

    assert_equal Line.of(BY_WIDTH.font, "AV A").then { [it.box, it.caps] }, [line.box, line.caps]
  end
end

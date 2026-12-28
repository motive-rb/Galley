# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"
require "fonts"

class WordsTest < Minitest::Test
  include Galley

  # A sans at 40: each character 20 wide, its lines reaching 30 above the
  # baseline and 10 below.
  SANS = Fonts::Sans.new(40.0)

  CAPTION = Line.of(SANS, "Cutter releases each commit").at(100.0, baseline: 500.0)

  # Where each word of +text+ starts and ends across, every character 1 wide.
  def across(text) = Line.of(Fonts::Measured.new(1.0, 0.0, 1.0, 1.0), text).words.to_h { [it.string, [it.box.x, it.box.right]] }

  def test_the_words_of_a_line_are_what_stands_between_its_spaces_in_order = assert_equal %w[Cutter releases each commit], CAPTION.words.map(&:string)

  def test_a_word_s_box_is_as_wide_as_the_word_and_as_tall_as_the_line_box = assert_equal Box.new(x: 420.0, y: 470.0, width: 80.0, height: 40.0), CAPTION.words[2].box

  def test_where_the_line_moves_its_words_move = assert_equal [[420.0, 470.0], [440.0, 570.0]], [CAPTION, CAPTION.at(120.0, baseline: 600.0)].map { |line| line.words[2].box.then { [it.x, it.y] } }

  def test_however_many_spaces_there_are_and_of_whatever_width_they_only_part_words = assert_equal({ "10" => [2.0, 4.0], "km" => [5.0, 7.0], "剣" => [8.0, 9.0], "a" => [12.0, 13.0] }, across("  10\u2003km\u3000剣 \n a "))

  def test_what_a_no_break_space_joins_is_one_word_with_a_box_around_all_of_it = ["\u00A0", "\u2007", "\u202F"].each do |space|
    assert_equal({ "10#{space}km" => [0.0, 5.0], "Bonjour#{space}!" => [6.0, 15.0] }, across("10#{space}km Bonjour#{space}!"))
  end

  # The words of a line are what a paragraph can break lines between, so in a
  # space with room for none of them, each is alone on a line.
  def test_a_word_is_what_a_paragraph_keeps_on_one_line
    text = "«\u00A0Bonjour\u00A0!\u00A0» dit-il\u202F:\u300010\u00A0km\u2003en 2\u202Fh"
    set = Paragraph.new(font: SANS, string: text).in(Box.new(x: 0.0, y: 0.0, width: 1.0, height: 1.0))

    assert_equal set.lines.map { it.texts.fetch(:text).string }, Line.of(SANS, text).words.map(&:string)
    assert_equal set.words.map(&:string), Line.of(SANS, text).words.map(&:string)
  end

  def test_words_in_another_encoding_are_those_of_the_text_in_utf_8 = [Encoding::ISO_8859_1, Encoding::UTF_16LE].each do |encoding|
    assert_equal({ "un" => [0.0, 2.0], "café" => [3.0, 7.0] }, across("un café".encode(encoding)))
  end

  def test_a_word_set_in_texts_of_several_encodings_is_one_word = assert_equal ["été"], Line.new(texts: { start: Text.new(SANS, "ét"), end: Text.new(SANS, "é".encode(Encoding::ISO_8859_1)) }).words.map(&:string)

  def test_a_line_without_words_has_none = assert_equal [[], []], ["", "  "].map { Line.of(SANS, it).words }

  # The space and the "A" are 3 closer together, and so are the "V" and the
  # space, which moves what follows the word and not the word.
  def test_a_word_stands_where_its_kerning_with_the_space_before_it_puts_it
    words = Line.of(Fonts::Kerned.new({ " A" => -3.0, "AV" => -2.0, "V " => -3.0 }), "to AV on").words

    assert_equal [[0.0, 20.0], [27.0, 45.0], [52.0, 72.0]], words.map { [it.box.x, it.box.right] }
  end

  # "Cut", "t", and "er" in one word, the "t" in type twice as large.
  CUTTER = Line.new(texts: { start: Text.new(SANS, "A Cut"), letter: Text.new(Fonts::Sans.new(80.0), "t"), none: Text.new(SANS, ""), end: Text.new(SANS, "er now") })

  def test_a_word_set_in_several_texts_is_one_word = assert_equal %w[A Cutter now], CUTTER.words.map(&:string)

  def test_a_word_set_in_several_texts_has_one_box_as_tall_as_the_line_box = assert_equal Box.new(x: 40.0, y: -60.0, width: 140.0, height: 80.0), CUTTER.words[1].box

  def test_a_no_break_space_in_a_text_between_two_others_joins_their_words = assert_equal ["10\u00A0km"], Line.new(texts: { number: Text.new(SANS, "10"), space: Text.new(SANS, "\u00A0"), unit: Text.new(SANS, "km") }).words.map(&:string)

  def test_a_space_in_a_text_between_two_others_parts_their_words = assert_equal %w[a b c], Line.new(texts: { a: Text.new(SANS, "a"), space: Text.new(SANS, " "), b: Text.new(SANS, "b "), c: Text.new(SANS, "c") }).words.map(&:string)

  # Core Text puts the words of each of these strings in these places.
  def test_a_right_to_left_text_has_its_first_word_at_its_right = assert_equal({ "שלום" => [9.0, 13.0], "עולם" => [4.0, 8.0], "טוב" => [0.0, 3.0] }, across("שלום עולם טוב"))

  def test_words_from_right_to_left_among_words_from_left_to_right_go_from_the_right_of_where_they_stand = assert_equal({ "We" => [0.0, 2.0], "say" => [3.0, 6.0], "שלום" => [12.0, 16.0], "עולם" => [7.0, 11.0], "now" => [17.0, 20.0] }, across("We say שלום עולם now"))

  def test_words_from_left_to_right_among_words_from_right_to_left_go_from_the_left_of_where_they_stand = assert_equal({ "שלום" => [14.0, 18.0], "Ruby" => [5.0, 9.0], "gem" => [10.0, 13.0], "עולם" => [0.0, 4.0] }, across("שלום Ruby gem עולם"))

  def test_a_number_goes_the_way_of_the_words_before_it = assert_equal({ "Room" => [0.0, 4.0], "12" => [5.0, 7.0], "שלום" => [11.0, 15.0], "10" => [8.0, 10.0] }, across("Room 12 שלום 10"))

  def test_a_dash_between_words_that_go_different_ways_goes_the_way_of_the_text = assert_equal({ "שלום" => [7.0, 11.0], "–" => [5.0, 6.0], "Ruby" => [0.0, 4.0] }, across("שלום – Ruby"))

  def test_a_paragraph_s_words_are_in_reading_order_whichever_line_each_is_on
    set = Paragraph.new(font: SANS, string: "Cutter releases each commit that passes CI.").in(Box.new(x: 100.0, y: 50.0, width: 400.0, height: 300.0), align: :start, stand: :start)

    assert_equal %w[Cutter releases each commit that passes CI.], set.words.map(&:string)
    assert_equal [set.lines[2].words[2], Box.new(x: 340.0, y: 130.0, width: 60.0, height: 40.0)], [set.words[6], set.words[6].box]
  end

  def test_a_paragraph_without_lines_has_no_words = assert_empty Paragraph.new(font: SANS, string: "").in(Box.new(x: 0.0, y: 0.0, width: 1.0, height: 1.0)).words
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"
require "fonts"
require "pp"

class PrintingTest < Minitest::Test
  include Galley

  SANS = Fonts::Sans.new(10.0)

  LINE = Line.of(SANS, "Pay me").at(0.0, baseline: 0.0)

  WORD = LINE.words.first

  # What SANS prints.
  FONT = "#<data Fonts::Sans size=10.0>"

  TEXT = "#<Galley::Text \"Pay me\" width=30.0, font=#{FONT}>".freeze

  PRINTED_LINE = "#<Galley::Line texts={text: #{TEXT}}, left=0.0, baseline=0.0>".freeze

  PARAGRAPH = Paragraph.new(font: SANS, string: "Pay me")

  SET = PARAGRAPH.in(Box.new(x: 0.0, y: 0.0, width: 100.0, height: 10.0), align: :start)

  def test_a_text_prints_its_string_its_width_and_its_font = assert_equal TEXT, LINE.texts[:text].inspect

  def test_a_line_prints_its_texts_and_where_it_stands = assert_equal PRINTED_LINE, LINE.inspect

  def test_a_paragraph_prints_its_string_its_font_and_how_it_breaks = assert_equal "#<Galley::Paragraph \"Pay me\" font=#{FONT}, wrap=:even, wide_words=:whole>", PARAGRAPH.inspect

  def test_a_set_paragraph_prints_its_lines_and_whether_it_fits = assert_equal "#<Galley::SetParagraph lines=[#{SET.lines.first.inspect}], fits=true>", SET.inspect

  def test_what_holds_a_font_prints_the_same_with_puts = holders.each { assert_equal it.inspect, it.to_s }

  def test_what_holds_a_font_prints_the_same_in_irb = holders.each { assert_equal "#{it.inspect}\n", PP.pp(it, +"") }

  private def holders = [LINE.texts[:text], LINE, PARAGRAPH, SET]

  def test_a_word_prints_its_string_and_its_box = assert_equal '#<Galley::Word "Pay" x=0.0, y=-7.5, width=15.0, height=10.0>', WORD.inspect

  def test_a_word_prints_the_same_with_puts = assert_equal WORD.inspect, WORD.to_s

  # irb prints with pp, which lists a Data object's members by itself.
  def test_a_word_prints_the_same_in_irb = assert_equal "#{WORD.inspect}\n", PP.pp(WORD, +"")

  def test_a_words_hash_is_its_string_and_its_box = assert_equal({ string: "Pay", box: Box.new(x: 0.0, y: -7.5, width: 15.0, height: 10.0) }, WORD.to_h)

  def test_words_with_one_string_in_one_box_are_equal_whatever_lines_they_are_of = assert_equal WORD, Line.of(SANS, "Pay you").words.first

  def test_equal_words_are_one_key_of_a_hash = assert_equal 1, [WORD, Line.of(SANS, "Pay you").words.first].uniq.size

  def test_words_in_other_boxes_differ = refute_equal WORD, LINE.at(1.0).words.first

  def test_a_word_is_made_only_by_its_line = refute_respond_to Word, :new

  def test_a_word_takes_no_other_string
    error = assert_raises(ArgumentError) { WORD.with(string: "Paying") }

    assert_equal "Galley::Word#with takes only box:, since no line has a word with another string", error.message
  end

  def test_a_changed_word_still_has_its_letters
    word = Line.of(Fonts::Lettered.new({}), "Pay me").words.first

    assert_equal "Pay", word.with(box: word.box.inset(1.0)).letters.string
  end
end

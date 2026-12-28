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

  def test_a_word_prints_its_string_and_its_box = assert_equal '#<Galley::Word "Pay" x=0.0, y=-7.5, width=15.0, height=10.0>', WORD.inspect

  def test_a_word_prints_the_same_with_puts = assert_equal WORD.inspect, WORD.to_s

  # irb prints with pp, which lists a Data object's members by itself.
  def test_a_word_prints_the_same_in_irb = assert_equal "#{WORD.inspect}\n", PP.pp(WORD, +"")

  def test_a_words_hash_is_its_string_and_its_box = assert_equal({ string: "Pay", box: Box.new(x: 0.0, y: -7.5, width: 15.0, height: 10.0) }, WORD.to_h)

  def test_words_with_one_string_in_one_box_are_equal_whatever_lines_they_are_of = assert_equal WORD, Line.of(SANS, "Pay you").words.first

  def test_equal_words_are_one_key_of_a_hash = assert_equal 1, [WORD, Line.of(SANS, "Pay you").words.first].uniq.size

  def test_words_in_other_boxes_differ = refute_equal WORD, LINE.at(1.0).words.first

  def test_a_word_is_made_only_by_its_line = refute_respond_to Word, :new

  def test_a_changed_word_still_has_its_letters
    word = Line.of(Fonts::Lettered.new({}), "Pay me").words.first

    assert_equal "Pay", word.with(box: word.box.inset(1.0)).letters.string
  end
end

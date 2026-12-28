# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"
require "fonts"

class KinsokuTest < Minitest::Test
  include Galley

  # Japanese and English, with characters of both kinds that kinsoku moves, one
  # after another and beside spaces.
  TEXT = "「カードを、1枚引く。」と（彼は）言った。 see (this) now ! 「『剣』」。）です。」と"

  # A font that breaks a line after every so many characters, wherever that is,
  # and keeps every space.
  def every(count) = -> (text) { text.scan(/.{1,#{count}}/) }

  # A wrap in a room for so many characters, which makes the spaces between two
  # words one.
  def wrap(count) = Wrap.within(count, &:size).method(:broken)

  def lines(text, count) = Kinsoku.lines(text, &every(count))

  def test_lines_that_break_well_stay_as_the_font_breaks_them = assert_equal %w[カード を引く], lines("カードを引く", 3)

  def test_closing_punctuation_never_starts_a_line_so_the_line_before_carries_its_last_character_over = assert_equal %w[カードを 1枚引 く。], lines("カードを1枚引く。", 4)

  def test_opening_punctuation_never_ends_a_line = assert_equal %w[山の 「剣」], lines("山の「剣」", 3)

  def test_characters_that_mustnt_start_a_line_dont_however_many_come_together = assert_equal %w[で す。」 と], Kinsoku.lines("です。」と", &wrap(3))

  def test_no_line_starts_or_ends_wrong_in_any_room = [method(:every), method(:wrap)].product((1..30).to_a).each do |font, count|
    lines = Kinsoku.lines(TEXT, &font.call(count))

    assert_empty(lines.select { Kinsoku::NOT_AT_START.include?(it[0]) || Kinsoku::NOT_AT_END.include?(it[-1]) })
  end

  def test_only_the_spaces_where_a_line_breaks_are_lost = [TEXT, "  a  (b)  c。 "].product((1..30).to_a).each do |text, count|
    assert_match(/\A#{lines(text, count).map { Regexp.escape(it) }.join('\s*')}\s*\z/, text)
  end

  def test_words_on_one_line_keep_the_space_between_them = assert_equal ["see", "(thi", "s)", "now"], Kinsoku.lines("see (this) now", &wrap(5))

  def test_spaces_stay_as_the_font_sets_them = assert_equal [["  a  b"], ["a b"]], [every(6), wrap(6)].map { Kinsoku.lines("  a  b", &it) }

  def test_spaces_at_the_end_of_the_text_never_make_a_line = assert_equal [["abc "], ["abcd"]], [lines("abc ", 4), lines("abcd ", 4)]

  def test_characters_that_cant_be_kept_together_in_the_room_share_a_line_too_wide_for_it = assert_equal %w[山の 「剣」。], lines("山の「剣」。", 2)

  def test_a_paragraph_breaks_text_at_the_same_places = (1..30).each do |count|
    paragraph = Paragraph.new(font: Fonts::Measured.new(1.0, 0.0, 1.0, 1.0), string: TEXT, wrap: :full, wide_words: :broken)
    set = paragraph.in(Box.new(x: 0.0, y: 0.0, width: count.to_f, height: 1.0))

    assert_equal set.lines.map { it.texts.fetch(:text).string }, Kinsoku.lines(TEXT, &wrap(count))
  end

  def test_a_line_break_in_the_text_stays_and_so_does_a_blank_line = assert_equal ["カード", "", "", "を引く"], Kinsoku.lines("カード\r\n\n \nを引く\n", &wrap(8))

  def test_text_in_another_encoding_breaks_as_it_does_in_utf_8 = [Encoding::Shift_JIS, Encoding::UTF_16LE].each do |encoding|
    assert_equal %w[カードを 1枚引 く。], lines("カードを1枚引く。".encode(encoding), 4)
  end

  def test_no_text_makes_no_lines = assert_empty lines("", 4)
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"
require "fonts"

class LineFillingTest < Minitest::Test
  include Galley

  # Each character is half the size wide.
  SANS = Fonts::Face.new(Fonts::Sans)

  TENTHS = Fonts::Face.new(Fonts::Tenths)

  def sizes(lines) = lines.map { it.texts.fetch(:text).font.size }

  def test_a_line_is_as_wide_as_the_width_it_fills = assert_equal [[100.0, 450.0]], Line.filling(450.0, SANS, ["Game over"]).map { [it.texts[:text].font.size, it.width] }

  def test_the_size_is_the_exact_one_and_not_a_whole_number = assert_equal [12.5], sizes(Line.filling(100, SANS, ["Cutter releases!"]))

  def test_lines_come_in_order_at_the_one_size_at_which_the_widest_fits
    lines = Line.filling(450.0, SANS, ["We pay", "Game over", "the app."])

    assert_equal ["We pay", "Game over", "the app."], lines.map { it.texts[:text].string }
    assert_equal [100.0, 100.0, 100.0], sizes(lines)
  end

  def test_a_line_is_a_line_of_its_text_in_the_font_at_that_size = assert_equal [Line.of(Fonts::Sans.new(100.0), "Game over")], Line.filling(450.0, SANS, ["Game over"])

  def test_the_size_never_goes_past_the_most_it_may_be = assert_equal [[96.0], [100.0]], [96, 200].map { |most| sizes(Line.filling(450.0, SANS, ["Game over"], most:)) }

  # At the size that division gives, 191 of these 600 lines are too wide by a
  # rounding error.
  def test_what_fills_a_width_fits_it_to_the_last_bit = (1..200).to_a.product([1, 7, 43]).each do |width, characters|
    line = Line.filling(width, TENTHS, ["x" * characters]).first

    assert line.fits?(width)
    assert_in_delta width, line.width, width * 1e-14
  end

  def test_no_strings_are_no_lines = assert_empty Line.filling(450.0, SANS, [])

  def test_empty_lines_among_others_dont_matter = assert_equal [100.0, 100.0], sizes(Line.filling(450.0, SANS, ["", "Game over"]))

  def test_empty_lines_alone_fit_at_any_size_so_they_need_the_most_it_may_be
    assert_equal [[96.0], [96.0]], [450.0, 0.0].map { |width| sizes(Line.filling(width, SANS, [""], most: 96.0)) }
    assert_equal "it fits at any size: give the most that the size may be", assert_raises(ArgumentError) { Line.filling(450.0, SANS, [""]) }.message
  end

  def test_in_no_room_a_line_has_no_size = [0.0, -1.0].each do |width|
    lines = Line.filling(width, SANS, ["Game over"])

    assert_equal [[0.0], width.zero?], [sizes(lines), lines.first.fits?(width)]
  end
end

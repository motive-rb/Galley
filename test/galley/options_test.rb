# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"
require "fonts"

# An option that takes a name refuses any other value where it's given, even
# when there's no text to set.
class OptionsTest < Minitest::Test
  include Galley

  SPACE = Box.new(x: 0.0, y: 0.0, width: 100.0, height: 100.0)

  SANS = Fonts::Sans.new(10.0)

  LINE = Line.of(SANS, "")

  EMPTY = Paragraph.new(font: SANS, string: "")

  def test_the_error_names_the_option_shows_the_value_and_lists_what_it_takes
    error = assert_raises(ArgumentError) { Stack.new(space: SPACE, align: :centre) }

    assert_equal "align: :centre isn't one of :start, :center, :middle, :finish", error.message
  end

  def test_what_places_something_refuses_another_align_or_stand
    givings = [
      -> { Stack.new(space: SPACE, stand: :top) },
      -> { Stack.new(space: SPACE).with(align: "center") },
      -> { Row.new(space: SPACE, align: :left) },
      -> { LINE.at(0.0, align: :centre) },
      -> { LINE.across(SPACE.across, align: :call) },
      -> { EMPTY.in(SPACE, align: :centre) },
      -> { EMPTY.in(SPACE, stand: "middle") },
      -> { Paragraph.filling(SPACE, Fonts::Face.new(Fonts::Sans), "", align: :centre) },
      -> { Paragraph.filling(SPACE, Fonts::Face.new(Fonts::Sans), "", stand: :centre) },
    ]

    assert_equal ["stand: :top", 'align: "center"', "align: :left", "align: :centre", "align: :call", "align: :centre", 'stand: "middle"', "align: :centre", "stand: :centre"], givings.map { refused(&it) }
  end

  def test_a_paragraph_refuses_another_wrap_or_wide_words_when_its_made
    givings = [
      -> { Paragraph.new(font: SANS, string: "", wrap: :evn) },
      -> { EMPTY.with(wide_words: "whole") },
      -> { Paragraph.filling(SPACE, Fonts::Face.new(Fonts::Sans), "", wrap: "even") },
    ]

    assert_equal ["wrap: :evn", 'wide_words: "whole"', 'wrap: "even"'], givings.map { refused(&it) }
  end

  def test_what_stands_a_line_by_a_box_refuses_another_by
    givings = [
      -> { LINE.block(:title, by: :cap) },
      -> { Stack.new(space: SPACE).lines({}, by: "caps") },
      -> { EMPTY.in(SPACE, by: :words) },
      -> { Paragraph.filling(SPACE, Fonts::Face.new(Fonts::Sans), "", by: "box") },
    ]

    assert_equal ["by: :cap", 'by: "caps"', "by: :words", 'by: "box"'], givings.map { refused(&it) }
  end

  private def refused(&) = assert_raises(ArgumentError, &).message[/\A.*(?= isn't)/]
end

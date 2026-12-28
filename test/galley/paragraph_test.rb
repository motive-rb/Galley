# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"
require "fonts"

class ParagraphTest < Minitest::Test
  include Galley

  # A sans at 40: each character 20 wide, its lines reaching 30 above the
  # baseline and 10 below, its capitals 25 tall.
  SANS = Fonts::Sans.new(40.0)

  # Room for 20 characters across, and for 7 line boxes down.
  BOX = Box.new(x: 100.0, y: 50.0, width: 400.0, height: 300.0)

  CAPTION = Paragraph.new(font: SANS, string: "Cutter releases each commit that passes CI.")

  def strings(set) = set.lines.map { it.texts.fetch(:text).string }

  def broken(string, characters, **) = strings(Paragraph.new(font: SANS, string:, **).in(BOX.with(width: characters * 20.0)))

  def test_lines_are_as_even_as_the_words_allow = assert_equal ["Cutter releases", "each commit", "that passes CI."], strings(CAPTION.in(BOX))

  def test_lines_can_be_filled_as_full_as_they_go = assert_equal ["Cutter releases each", "commit that passes", "CI."], strings(CAPTION.with(wrap: :full).in(BOX))

  def test_a_word_is_left_alone_on_the_last_line_only_when_as_many_lines_cant_give_it_company
    assert_equal ["We ship", "the documentation"], broken("We ship the documentation", 17)
    assert_equal ["We ship the", "documentation"], broken("We ship the documentation", 16)
  end

  def test_lines_break_the_same_in_any_unit
    small = Paragraph.new(font: Fonts::Sans.new(0.1), string: CAPTION.string).in(Box.new(x: 0.0, y: 0.0, width: 1.0, height: 1.0))

    assert_equal strings(CAPTION.in(BOX)), strings(small)
  end

  def test_text_in_another_encoding_breaks_as_it_does_in_utf_8 = [Encoding::ISO_8859_1, Encoding::UTF_16LE].product(%i[whole broken]).each do |encoding, wide_words|
    assert_equal ["un café", "noir"], broken("un café noir".encode(encoding), 7, wide_words:)
  end

  # An em space, the full-width space of Japanese, and a thin space.
  def test_a_line_can_break_at_a_space_of_any_width_and_loses_it_there = ["\u2003", "\u3000", "\u2009"].product(%i[whole broken]).each do |space, wide_words|
    assert_equal %w[Cutter releases], broken("Cutter#{space}releases", 10, wide_words:)
  end

  def test_a_space_of_another_width_stays_as_it_is_inside_a_line = assert_equal ["\u3000カード\u3000を 引く"], broken("\u3000カード\u3000を  引く\u3000 ", 40)

  def test_a_space_of_any_width_at_the_end_never_makes_a_line = assert_equal [%w[カード], [""]], [broken("カード\u3000", 3), broken("\u3000", 3)]

  def test_a_line_break_that_the_writer_put_in_stays = assert_equal [["Cutter", "releases each commit"], ["Cutter", "releases"]], [broken("Cutter\nreleases each commit", 40), broken("Cutter\r\nreleases\n", 40)]

  def test_a_blank_line_that_the_writer_put_in_takes_a_line = assert_equal [["Cutter", 80.0], ["", 120.0], ["releases", 160.0]], CAPTION.with(string: "Cutter\n \nreleases").in(BOX, stand: :start).then { strings(it).zip(it.lines.map(&:baseline)) }

  def test_a_word_too_wide_for_the_space_stands_alone_and_the_paragraph_doesnt_fit = %i[even full].each do |wrap|
    set = Paragraph.new(font: SANS, string: "a supercalifragilistic b", wrap:).in(BOX.with(width: 200.0))

    assert_equal [%w[a supercalifragilistic b], false], [strings(set), set.fits?]
  end

  def test_a_word_too_wide_can_be_broken_between_characters
    assert_equal [["a supe", "rcalif", "ragili", "stic b"], ["a super", "califra", "gilisti", "c b"]], %i[even full].map { broken("a supercalifragilistic b", 7, wide_words: :broken, wrap: it) }
    assert_equal [["Cutter releases", "each commit", "that passes CI."], true], CAPTION.with(wide_words: :broken).in(BOX).then { [strings(it), it.fits?] }
  end

  def test_a_word_that_just_fits_a_line_isnt_broken = assert_equal ["go to", "releases", "now"], broken("go to releases now", 8, wide_words: :broken, wrap: :full)

  # Japanese has no spaces between words, so a sentence is one word.
  JAPANESE = "「カードを、1枚引く。」と（彼は）言った。 Ruby で（！）書く。"

  def test_a_broken_line_never_starts_or_ends_with_a_character_that_kinsoku_keeps_from_there = %i[even full].product((4..30).to_a).each do |wrap, characters|
    lines = broken(JAPANESE, characters, wide_words: :broken, wrap:)

    assert_empty lines.select { Kinsoku::NOT_AT_START.include?(it[0]) || Kinsoku::NOT_AT_END.include?(it[-1]) }
    assert_empty(lines.reject { it.size <= characters })
    assert_equal JAPANESE.delete(" "), lines.join.delete(" ")
  end

  def test_words_that_kinsoku_keeps_together_stay_together_with_their_space = assert_equal ["Go", "now !"], broken("Go now !", 6, wide_words: :broken, wrap: :full)

  def test_words_that_kinsoku_keeps_together_and_that_are_too_wide_together_are_broken = assert_equal ["release", "s !"], broken("releases !", 8, wide_words: :broken, wrap: :full)

  def test_a_broken_line_keeps_the_spaces_between_its_words = assert_equal ["see (this) now", "or see (that)", "in a while"], broken("see (this) now or see (that) in a while", 14, wide_words: :broken)

  def test_characters_that_kinsoku_keeps_together_and_that_are_too_wide_dont_fit = assert_equal [%w[山 の 「剣」。], false], Paragraph.new(font: SANS, string: "山の「剣」。", wide_words: :broken).in(BOX.with(width: 20.0)).then { [strings(it), it.fits?] }

  # A no-break space, a figure space, and a narrow no-break space.
  def test_a_line_never_breaks_beside_a_no_break_space = ["\u00A0", "\u2007", "\u202F"].product(%i[even full], (3..20).to_a).each do |space, wrap, characters|
    lines = broken("Bonjour#{space}! Encore 10#{space}km.", characters, wide_words: :broken, wrap:)

    assert_empty(lines.select { it.start_with?(space) || it.end_with?(space) })
    assert_equal "Bonjour#{space}!Encore10#{space}km.", lines.join.delete(" ")
  end

  # A kana with its voicing mark apart is two characters in the string and one
  # to a reader.
  def test_a_letter_written_with_a_combining_mark_is_never_broken = assert_equal %W[か\u3099 か\u3099], broken("か\u3099か\u3099", 3, wide_words: :broken, wrap: :full)

  def test_the_lines_stand_where_they_go_a_leading_apart
    set = CAPTION.in(BOX, align: :start, stand: :finish, leading: 58.0)

    assert_equal [[100.0, 224.0], [100.0, 282.0], [100.0, 340.0]], set.lines.map { [it.left, it.baseline] }
    assert set.fits?
  end

  def test_without_a_leading_each_line_box_starts_where_the_last_ends = assert_equal [[50.0, 90.0], [90.0, 130.0], [130.0, 170.0]], CAPTION.in(BOX, stand: :start).lines.map { [it.box.y, it.box.bottom] }

  def test_align_places_the_lines_across_the_space_in_a_stack_s_words = assert_equal [[100.0, 100.0], [150.0, 190.0], [150.0, 190.0], [200.0, 280.0]], %i[start center middle finish].map { |align| CAPTION.in(BOX, align:).lines.first(2).map(&:left) }

  def test_stand_places_the_paragraph_down_the_space_in_a_stack_s_words = assert_equal [80.0, 170.0, 170.0, 260.0], %i[start center middle finish].map { |stand| CAPTION.in(BOX, stand:).lines.first.baseline }

  def test_a_paragraph_is_centered_both_ways_as_a_stack_is = assert_equal CAPTION.in(BOX, align: :middle, stand: :center), CAPTION.in(BOX)

  def test_lines_can_stand_by_their_capitals_a_gap_from_each_baseline_to_the_next_capitals
    set = CAPTION.in(BOX, stand: :start, by: :caps, gap: 20.0)

    assert_equal 50.0, set.lines.first.caps.y
    assert_equal [20.0, 20.0], set.lines.each_cons(2).map { |line, following| following.caps.y - line.baseline }
  end

  def test_a_leading_is_from_baseline_to_baseline_by_either_box = assert_equal [[80.0, 138.0, 196.0], [75.0, 133.0, 191.0]], %i[box caps].map { |by| CAPTION.in(BOX, stand: :start, by:, leading: 58.0).lines.map(&:baseline) }

  def test_a_gap_and_a_leading_together_are_an_error = assert_equal "give a leading or a gap, not both", assert_raises(ArgumentError) { CAPTION.in(BOX, gap: 20.0, leading: 58.0) }.message

  def test_a_misspelled_option_is_an_error = assert_raises(ArgumentError) { CAPTION.in(BOX, aline: :start) }

  def test_a_misspelled_way_to_break_is_an_error = [{ wrap: :evn }, { wide_words: :brokn }].each { |way| assert_raises(ArgumentError) { CAPTION.with(**way).in(BOX) } }

  def test_a_paragraph_fits_only_when_it_fits_down_as_well_as_across = assert_equal [true, false], [120.0, 119.0].map { |height| CAPTION.in(BOX.with(height:)).fits? }

  # Each character is 0.1 wide, so three of them are 0.30000000000000004 wide.
  def test_a_line_past_the_space_by_a_rounding_error_isnt_broken
    set = Paragraph.new(font: Fonts::Measured.new(1.0, 0.0, 1.0, 0.1), string: "a b").in(Box.new(x: 0.0, y: 0.0, width: 0.3, height: 1.0))

    assert_equal [["a b"], true], [strings(set), set.fits?]
  end

  def test_one_paragraph_can_be_set_in_many_spaces = assert_equal [["Cutter releases each commit that passes CI."], ["Cutter releases", "each commit", "that passes CI."]], [CAPTION.in(BOX.with(width: 1920.0)), CAPTION.in(BOX)].map { strings(it) }

  def test_an_empty_string_sets_no_lines_and_fits = assert_equal [[], true], CAPTION.with(string: "").in(BOX.with(width: 0.0, height: 0.0)).then { [it.lines, it.fits?] }
end

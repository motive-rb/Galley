# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"
require "fonts"

# A Block, and a line that goes in a stack as one.
class BlockTest < Minitest::Test
  include Galley

  LINE = Line.of(Fonts::Sans.new(40.0), "Pay me")

  CARD = Box.new(x: 0.0, y: 0.0, width: 200.0, height: 200.0)

  def test_a_line_goes_in_a_stack_as_a_block = assert_kind_of Block, LINE.block(:title, by: :caps)

  def test_a_block_is_its_five_measures = assert_equal({ name: :title, height: 25.0, gap: 4.0, width: 120.0, drop: nil }, LINE.block(:title, by: :caps, gap: 4.0).to_h)

  def test_a_block_has_nothing_that_only_a_stack_uses = blocks.product(%i[placed lines]).each { |block, name| refute_respond_to block, name }

  private def blocks = [Block.new(name: :a, height: 1.0), LINE.block(:title, by: :caps)]

  def test_a_lines_block_prints_as_any_block_does = assert_equal "#<Galley::Block name=:title, height=25.0, gap=0.0, width=120.0, drop=nil>", LINE.block(:title, by: :caps).inspect

  def test_a_block_prints_its_five_measures = assert_equal "#<Galley::Block name=:a, height=1.0, gap=0.0, width=0.0, drop=nil>", Block.new(name: :a, height: 1.0).inspect

  # Every character of this font is as wide as each other, so "Pay me" and
  # "Pay us" measure alike, and its capitals fill its line box.
  def test_a_lines_block_is_equal_to_another_when_their_lines_boxes_and_measures_are
    me = Line.of(Fonts::Terminal.new, "Pay me")
    block = me.block(:title, by: :caps)
    others = [Line.of(Fonts::Terminal.new, "Pay me").block(:title, by: :caps), Line.of(Fonts::Terminal.new, "Pay us").block(:title, by: :caps), me.block(:title, by: :box), me.block(:title, by: :caps, gap: 1.0), Block.new(**block.to_h)]

    assert_equal [true, false, false, false, false], others.map { block == it }
  end

  def test_two_different_lines_are_two_things_in_a_set = assert_equal 2, ["Pay me", "Pay us", "Pay me"].map { Line.of(Fonts::Terminal.new, it).block(:title, by: :caps) }.uniq.size

  # A standing line keeps its line when its measures change.
  def test_a_changed_lines_block_still_stands_its_line
    places = Stack.new(space: CARD, stand: :start).place([Block.new(name: :a, height: 10.0), LINE.block(:title, by: :box).with(gap: 5.0)])

    assert_equal 45.0, places.lines.fetch(:title).baseline
  end

  def test_a_lines_block_may_be_given_a_drop_rank = assert_empty Stack.new(space: CARD.with(height: 10.0)).fit([1.0]) { [LINE.block(:title, by: :box).with(drop: 1.0)] }.lines
end

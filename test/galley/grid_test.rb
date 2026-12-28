# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"

class GridTest < Minitest::Test
  include Galley

  # Tiles 100 wide and 50 tall, 10 apart, the first at 20, 30.
  TILES = Grid.of(Box.new(x: 20.0, y: 30.0, width: 100.0, height: 50.0), columns: 3, gap: 10.0)

  def test_a_grid_is_its_first_cell_its_columns_and_its_gap = assert_equal({ cell: Box.new(x: 20.0, y: 30.0, width: 100.0, height: 50.0), columns: 3, gap: 10.0 }, TILES.to_h)

  def test_a_grid_answers_each_of_them = assert_equal [100.0, 3, 10.0], [TILES.cell.width, TILES.columns, TILES.gap]

  def test_a_grid_matches_a_pattern_of_them = assert_pattern { TILES => { cell: Box, columns: 3, gap: 10.0 } }

  def test_a_grid_prints_them = assert_equal "#<data Galley::Grid cell=#{TILES.box(0, 0).inspect}, columns=3, gap=10.0>", TILES.inspect

  def test_a_grid_made_from_what_another_answers_is_one_key_of_a_hash_with_it = assert_equal 1, [TILES, Grid.of(TILES.cell, columns: TILES.columns, gap: TILES.gap)].uniq.size

  def test_cells_go_a_cell_and_a_gap_apart_across_and_down = assert_equal Box.new(x: 240.0, y: 90.0, width: 100.0, height: 50.0), TILES.box(2, 1)

  def test_names_fill_rows_of_its_columns_from_the_top_left
    places = TILES.place(%i[stats achievements themes groups])

    assert_equal [[20.0, 30.0], [240.0, 30.0], [20.0, 90.0]], %i[stats themes groups].map { [places[it].x, places[it].y] }
  end

  def test_each_row_can_be_centered_on_a_point_a_short_row_too
    places = TILES.centered(%i[a b c d], on: 500.0)

    assert_equal [340.0, 450.0], [places[:a].x, places[:d].x]
  end

  def test_the_whole_grid_can_be_centered_on_a_point_by_its_columns = assert_equal 340.0, TILES.centered_on(500.0).box(0, 0).x

  def test_a_space_divides_into_cells_that_fill_it_gaps_and_all
    keypad = Grid.of(Box.new(x: 0.0, y: 0.0, width: 320.0, height: 430.0), columns: 3, gap: 10.0).divided(rows: 4)

    assert_equal [Box.new(x: 0.0, y: 0.0, width: 100.0, height: 100.0), Box.new(x: 220.0, y: 330.0, width: 100.0, height: 100.0)], [keypad.box(0, 0), keypad.box(2, 3)]
  end

  def test_a_row_divides_into_one_row_of_cells = assert_equal 100.0, Grid.of(Box.new(x: 0.0, y: 0.0, width: 320.0, height: 60.0), columns: 3, gap: 10.0).divided.box(1, 0).width
end

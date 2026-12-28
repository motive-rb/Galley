# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Grid < Data.define(:cell, :columns, :gap)
    private_class_method :new, :[]

    def self.of(cell, columns:, gap: 0.0) = new(cell:, columns:, gap:)

    def box(column, row) = Box.of(across.at(column), down.at(row))

    def divided(rows: 1) = beginning(across.divided(columns), down.divided(rows))

    def centered_on(point) = moved(point, columns)

    def place(names) = Cells.new(names, columns).places { self }

    def centered(names, on:) = Cells.new(names, columns).places { |size| moved(on, size) }

    private def across = Pitch.new(cell.across, gap)

    private def down = Pitch.new(cell.down, gap)

    private def moved(point, count) = beginning(across.centered_on(point, count), down)

    private def beginning(columns_pitch, rows_pitch) = with(cell: Box.of(columns_pitch.first, rows_pitch.first))
  end
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Texts < Data.define(:by_name)
    def width = lineup.length

    def type = Type.around(settings.values.map(&:type))

    def boxes(left, baseline) = starts(left).to_h { |name, start| [name, settings.fetch(name).box(start, baseline)] }

    def starts(left) = lineup.starts(left)

    def cell = by_name.values.first.cell

    def columns_within(room) = Columns.new(cell).within(room)

    private def lineup = Lineup.new(settings.transform_values(&:width), 0.0)

    private def settings = by_name.transform_values { Setting.new(it) }
  end
  private_constant :Texts
end

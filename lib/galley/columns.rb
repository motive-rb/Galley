# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Columns < Data.define(:width)
    def at(left, index) = Pitch.new(Span.new(left, width), 0.0).at(index)

    def within(room) = (0..(estimate(room) + 1)).reverse_each.find { across(it) <= room } || 0

    private def estimate(room) = [(room / width).floor, 0].max

    private def across(count) = count * width
  end
  private_constant :Columns
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Ending < Data.define(:lines)
    NONE = new([])

    def under(opening) = with(lines: [opening, *lines])

    def strings = lines.map(&:string)

    def <=>(other) = cost <=> other.cost

    def cost = [lines.size, lines.last.alone, unevenness]

    private def unevenness = lines.sum(&:square)
  end
  private_constant :Ending
end

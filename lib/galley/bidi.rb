# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Bidi < Data.define(:words, :across)
    def placed = directions.groups(based).flat_map { Part.turned(it) }

    private def based = directions.leftward? ? Part.turned(words, across) : words

    private def directions = Directions.of(words.map(&:string))
  end
  private_constant :Bidi
end

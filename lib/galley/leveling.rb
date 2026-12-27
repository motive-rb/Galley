# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Leveling < Data.define(:measure, :endings)
    # The best way to break a text is one of the lines it can start with, over
    # the best way to break what follows that line. So the endings are found
    # from the text's last piece back, each from those already found.
    def self.lines(pieces, measure) = (1..(pieces.size)).reduce(new(measure, [Ending::NONE])) { |leveling, size| leveling.add(pieces.last(size)) }.strings

    def add(pieces) = with(endings: [ways(pieces).min, *endings])

    def strings = endings.first.strings

    private def ways(pieces) = Opening.all(pieces, measure).map { after(it).under(it) }

    private def after(opening) = endings.fetch(opening.size - 1)
  end
  private_constant :Leveling
end

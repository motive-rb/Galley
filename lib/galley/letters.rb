# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Letters < Data.define(:list)
    include Enumerable

    def each(&) = list.each(&)

    def [](place) = place.is_a?(Range) ? run(place) : list[place]

    def size = list.size

    def last = list.last

    def string = map(&:string).join

    def box = (Box.around(map(&:box)) unless none?)

    private def run(places) = list[places]&.then { Letters.new(it) }
  end
end

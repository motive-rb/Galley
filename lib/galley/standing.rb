# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Standing < Data.define(:name, :line, :by, :gap)
    def height = reach.height

    def width = reach.width

    def drop = nil

    def placed(top, across, align) = block.placed(top, across, align)

    def lines(boxes) = { name => stand(boxes.fetch(name)) }

    private def stand(place) = line.at(place.x, baseline: baseline_in(place))

    private def baseline_in(place) = place.y - reach.y

    private def block = Block.new(name:, height:, gap:, width:)

    private def reach = line.with(baseline: 0.0).public_send(by)
  end
  private_constant :Standing
end

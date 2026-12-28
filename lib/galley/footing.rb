# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Footing < Data.define(:line, :by)
    def height = reach.height

    def width = reach.width

    def line_in(place) = line.at(place.x, baseline: baseline_in(place))

    private def baseline_in(place) = place.y - reach.y

    private def reach = line.with(baseline: 0.0).public_send(by)
  end
  private_constant :Footing
end

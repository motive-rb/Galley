# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Block < Data.define(:name, :height, :gap, :width, :drop)
    def initialize(name:, height:, gap: 0.0, width: 0.0, drop: nil) = super

    def placed(top, across, align) = [name, Box.new(x: Align.call(align, across, width), y: top, width:, height:)]

    def lines(_boxes) = {}
  end
end

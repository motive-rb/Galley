# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Block < Data.define(:name, :height, :gap, :width, :drop)
    include Printed

    def initialize(name:, height:, gap: 0.0, width: 0.0, drop: nil) = super

    private def placed(top, across, align) = [name, Box.new(x: Align.call(align, across, width), y: top, width:, height:)]

    private def lines(_boxes) = {}
  end
end

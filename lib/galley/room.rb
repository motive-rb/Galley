# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Room < Data.define(:space)
    def holds?(blocks) = deep_enough?(blocks) && wide_enough?(blocks)

    private def deep_enough?(blocks) = Run.of(blocks).length <= deepest

    private def wide_enough?(blocks) = blocks.all? { it.width <= widest }

    private def deepest = space.height + Stack::SLACK

    private def widest = space.width + Stack::SLACK
  end
  private_constant :Room
end

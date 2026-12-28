# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Snug < Data.define(:size)
    ENDLESS = "it fits at any size: give the most that the size may be"
    SHARES = [1.0, *(0..52).map { 1.0 - (Float::EPSILON * (2 ** it)) }].freeze
    private_constant :ENDLESS, :SHARES

    def set(&) = tries(&).find(&:fits?) || yield(0.0)

    private def tries(&) = sizes.lazy.map(&)

    private def sizes = SHARES.map { it * finite }.uniq

    private def finite = size.finite? ? size : raise(ArgumentError, ENDLESS)
  end
  private_constant :Snug
end

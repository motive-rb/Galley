# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Breaks < Data.define(:size, :lines, :others)
    def self.of(wording, gauge) = wording.filled(gauge).then { new(gauge.size, gauge.limits(it), gauge.limits(gauge.noted)) }

    def count = lines.size

    def wide? = smaller(lines).any?

    def edge = smaller(lines + others).max || 0.0

    private def smaller(limits) = limits.select { it < size }
  end
  private_constant :Breaks
end

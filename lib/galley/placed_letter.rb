# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class PlacedLetter < Data.define(:string, :x, :advance)
    def self.spaced(letters) = letters.each_cons(2).map { |pair| pair.first.to(pair.last) }

    def to(following) = with(advance: following.x - x)
  end
  private_constant :PlacedLetter
end

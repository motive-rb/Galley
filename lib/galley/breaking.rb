# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Breaking < Data.define(:measure)
    def self.of(text, measure) = new(measure).pieces(Words.of(text, measure))

    def pieces(words) = Piece.kept(Piece.kept(words).flat_map { it.within(measure) })
  end
  private_constant :Breaking
end

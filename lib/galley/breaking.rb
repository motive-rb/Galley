# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Breaking < Data.define(:measure)
    def self.of(text, measure) = new(measure).pieces(Words.of(text, measure))

    # Two words kept together can be too wide though each of them fits, so they
    # are kept together before they are measured, and the characters after.
    def pieces(words) = Fixing.kept(Fixing.kept(words).flat_map { broken(it) })

    private def broken(piece) = measure.fits?(Words.start(piece)) ? [piece] : Words.characters(piece)
  end
  private_constant :Breaking
end

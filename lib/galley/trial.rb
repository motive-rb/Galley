# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Trial < Data.define(:wrap)
    def lines(text) = text.empty? ? [""] : filled(text).map { set(it) }

    def fits?(text) = wrap.call(text).size < 2

    private def filled(text) = Filling.lines(pieces(text), self).reject(&:empty?)

    private def pieces(text) = Breaking.new(self).pieces(Piece.new("", text).words)

    private def set(line) = fits?(line) ? wrap.call(line).first.to_s : line
  end
  private_constant :Trial
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Paragraph < Data.define(:font, :string, :wrap, :wide_words)
    def initialize(font:, string:, wrap: :even, wide_words: :whole) = super

    def in(space, **how) = Frame.of(space, **how).set(wording, font)

    private def wording = Wording.new(string, wrap, wide_words)
  end
end

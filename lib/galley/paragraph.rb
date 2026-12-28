# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Paragraph < Data.define(:font, :string, :wrap, :wide_words)
    include Printed

    def self.filling(...) = Poster.new(...).set

    def initialize(font:, string:, wrap: :even, wide_words: :whole)
      Choice::WRAP.take(wrap)
      Choice::WIDE_WORDS.take(wide_words)
      super
    end

    def in(space, **how) = Frame.of(space, **how).set(Wording.of(self), font)

    private def quoted = [string.inspect]

    private def shown = { font:, wrap:, wide_words: }
  end
end

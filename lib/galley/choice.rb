# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Choice < Data.define(:option, :names)
    def take(value) = names.include?(value) ? value : refuse(value)

    private def refuse(value) = raise(ArgumentError, "#{option}: #{value.inspect} isn't one of #{list}")

    private def list = names.map(&:inspect).join(", ")

    ALIGN = new(:align, %i[start center middle finish].freeze)

    STAND = new(:stand, ALIGN.names)

    WRAP = new(:wrap, %i[even full].freeze)

    WIDE_WORDS = new(:wide_words, %i[whole broken].freeze)

    BY = new(:by, %i[caps box].freeze)
  end
  private_constant :Choice
end

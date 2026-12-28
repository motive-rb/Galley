# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Word < Data.define(:string, :box)
    include Printed

    def initialize(spelling:, first:, **members)
      @spelling = spelling
      @first = first
      super(**members)
    end

    private_class_method :new, :[]

    def with(**changes) = Word.__send__(:new, **to_h, spelling: @spelling, first: @first, **changes)

    def letters = @spelling.letters_of(@first, string.size)

    private def quoted = [string.inspect]

    private def shown = box.to_h
  end
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Word < Data.define(:string, :box, :spelling, :first)
    private :spelling, :first

    def letters = spelling.letters_of(first, string.size)
  end
end

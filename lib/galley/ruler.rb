# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Ruler < Data.define(:font, :origin)
    def start(before, string) = origin + (width("#{before}#{string}") - width(string))

    def width(string) = font.width(string)
  end
  private_constant :Ruler
end

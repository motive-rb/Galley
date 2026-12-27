# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Measure < Data.define(:room, :width)
    def fits?(text) = width.call(text) <= room
  end
  private_constant :Measure
end

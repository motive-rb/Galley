# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Framing < Data.define(:space, :how)
    def at(size) = Frame.of(space, **how, **distances(size))

    private def distances(size) = how.slice(:gap, :leading).compact.transform_values { Distance.new(it).at(size) }
  end
  private_constant :Framing
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Depth < Data.define(:framing, :face)
    def over?(count, size) = framing.at(size).over?(count, line(size))

    def largest(count, sizes) = (sizes.bsearch { over?(count, it) } || sizes.end).prev_float

    def alone = framing.at(1.0).alone(line(1.0))

    private def line(size) = Line.of(face.at(size), "")
  end
  private_constant :Depth
end

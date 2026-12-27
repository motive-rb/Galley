# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Stance < Data.define(:texts, :left, :baseline)
    def [](name) = texts.boxes(left, baseline)[name]

    def box = type.line_box(across, baseline)

    def caps = type.caps_box(across, baseline)

    def column(index) = type.line_box(columns.at(index), baseline)

    private def type = texts.type

    private def across = Span.new(left, texts.width)

    private def columns = Pitch.new(Span.new(left, texts.cell), 0.0)
  end
  private_constant :Stance
end

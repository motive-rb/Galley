# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Stance < Data.define(:texts, :left, :baseline)
    def width = texts.width

    def [](name) = texts.boxes(left, baseline)[name]

    def box = type.line_box(across, baseline)

    def caps = type.caps_box(across, baseline)

    def column(index) = type.line_box(columns.at(left, index), baseline)

    def columns_within(room) = columns.within(room)

    def words = spelling.words

    def letters = spelling.letters

    def caret(index) = spelling.caret(index)

    private def spelling = Spelling.new(texts, box)

    private def type = texts.type

    private def across = Span.new(left, width)

    private def columns = Columns.new(texts.cell)
  end
  private_constant :Stance
end

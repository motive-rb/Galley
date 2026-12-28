# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Line < Data.define(:texts, :left, :baseline)
    include Printed

    def self.of(font, string) = new(texts: { text: Text.new(font, string) })

    def self.filling(...) = Headlines.new(...).lines

    def initialize(texts:, left: 0.0, baseline: 0.0) = super

    def width = stance.width

    def fits?(room) = width <= room

    def at(point, baseline: self.baseline, align: :start) = across(Span.new(point, 0.0), baseline:, align:)

    def across(space, baseline: self.baseline, align: :start) = with(left: Align.call(Choice::ALIGN.take(align), space, width), baseline:)

    def [](name) = stance[name]

    def box = stance.box

    def caps = stance.caps

    def words = stance.words

    def letters = stance.letters

    def caret(index) = stance.caret(index)

    def column(index) = stance.column(index)

    def columns_within(room) = stance.columns_within(room)

    def block(name, by:, gap: 0.0) = Standing.of(Footing.new(self, Choice::BY.take(by)), name:, gap:)

    private def stance = Stance.new(Texts.new(texts), left, baseline)
  end
end

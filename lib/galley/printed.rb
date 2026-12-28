# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  module Printed
    def inspect
      values = shown.map { |name, value| "#{name}=#{value.inspect}" }.join(", ")
      "#<#{[kind, *quoted, values].join(' ')}>"
    end

    def to_s = inspect

    def pretty_print(printer) = printer.text(inspect)

    private def kind = self.class.name

    private def quoted = []

    private def shown = to_h
  end
  private_constant :Printed
end

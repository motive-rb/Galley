# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "rbs"

module Gate
  class Signature < Data.define(:namespace, :path, :source)
    INTERNAL = "sig/_internal/"

    def internal? = path.start_with?(INTERNAL)

    def constants = full_names.filter_map { it[/\A#{namespace}::([A-Z]\w*)/, 1] }.uniq

    def exposures(callable) = (constants - callable).map { "#{path}: #{namespace}::#{it} is private, so its signature belongs under #{INTERNAL}" }

    private def full_names = RBS::Parser.parse_signature(source)[2].flat_map { names_in(it) }

    # The namespace's own declaration stands for those inside it.
    private def names_in(declaration)
      name = declaration.name.to_s
      (name == namespace) ? nested(declaration) : [name]
    end

    private def nested(declaration) = declaration.members.grep(RBS::AST::Declarations::Base).map { "#{namespace}::#{it.name}" }
  end
end

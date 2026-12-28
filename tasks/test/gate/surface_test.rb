# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "gate/surface"

module Shop
  class Till
  end

  class Drawer
  end
  private_constant :Drawer
end

class SurfaceTest < Minitest::Test
  TILL = "module Shop\n  class Till\n  end\nend\n"
  DRAWER = "module Shop\n  class Drawer\n  end\nend\n"
  EXPOSED = "sig/drawer.rbs: Shop::Drawer is private, so its signature belongs under sig/_internal/"

  def test_a_public_class_in_a_public_file_and_a_private_one_inside_have_no_fault = assert_empty faults("sig/till.rbs" => TILL, "sig/_internal/drawer.rbs" => DRAWER)

  def test_a_public_class_can_declare_its_private_members_inside = assert_empty faults("sig/till.rbs" => TILL, "sig/_internal/till.rbs" => TILL)

  def test_a_private_class_in_a_public_file_is_a_fault = assert_equal [EXPOSED], faults("sig/till.rbs" => TILL, "sig/drawer.rbs" => DRAWER)

  def test_a_public_class_declared_only_inside_is_a_fault = assert_equal ["Shop::Till is public, and no signature outside sig/_internal/ declares it"], faults("sig/_internal/till.rbs" => TILL)

  def test_a_constant_named_in_full_counts_too = assert_equal [EXPOSED], faults("sig/till.rbs" => TILL, "sig/drawer.rbs" => "module Shop::Drawer\nend\n")

  def test_a_constant_that_holds_a_value_counts_too = assert_equal [EXPOSED], faults("sig/till.rbs" => TILL, "sig/drawer.rbs" => "module Shop\n  Drawer: Integer\nend\n")

  def test_what_declares_no_constant_of_the_namespace_is_passed_over = assert_empty faults("sig/till.rbs" => TILL, "sig/others.rbs" => "type pence = Integer\nclass Basket\nend\nmodule Shop\n  type pence = Integer\nend\n")

  def test_someone_elses_project_gets_the_files_outside_the_folder = assert_equal ["sig/till.rbs"], surface("sig/till.rbs" => TILL, "sig/_internal/till.rbs" => TILL).public_files

  private def faults(signatures) = surface(signatures).faults

  private def surface(signatures) = Gate::Surface.new(namespace: Shop, signatures:)
end

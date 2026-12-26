require "test_helper"

class PackageTest < ActiveSupport::TestCase
  test "bonus and unit price" do
    assert_equal 0, packages(:basic).bonus_percentage
    assert_equal 20, packages(:popular).bonus_percentage
    assert_equal BigDecimal("0.83"), packages(:popular).price_per_credit
  end

  test "deleting a package keeps its transactions" do
    packages(:basic).destroy!
    assert_nil transactions(:pending).reload.package
  end
end

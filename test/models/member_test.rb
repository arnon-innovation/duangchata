require "test_helper"

class MemberTest < ActiveSupport::TestCase
  test "deducts credits only when there are enough" do
    member = members(:web)

    assert member.deduct_credits!(3)
    assert_equal 7, member.reload.credits
    assert_not member.deduct_credits!(8)
    assert_equal 7, member.reload.credits
  end

  test "profile is complete only with all birth details and a phone number" do
    assert members(:web).completed_profile?
    assert_not members(:incomplete).completed_profile?
  end
end

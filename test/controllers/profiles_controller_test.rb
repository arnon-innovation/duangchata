require "test_helper"

class ProfilesControllerTest < ActionDispatch::IntegrationTest
  test "requires signing in" do
    get profile_path
    assert_redirected_to new_session_path
  end

  test "shows and updates the profile" do
    sign_in members(:web)
    get profile_path
    assert_response :success
    get edit_profile_path
    assert_response :success

    patch profile_path, params: { member: { birth_place: "ขอนแก่น" } }
    assert_redirected_to profile_path
    assert_equal "ขอนแก่น", members(:web).reload.birth_place
  end

  test "birth time stays as entered" do
    sign_in members(:web)
    get profile_path
    assert_select "div", text: /08:30/ # saved before the app used Thai time

    patch profile_path, params: { member: { birth_time: "23:45" } }
    get edit_profile_path
    assert_select "input[name='member[birth_time]'][value^='23:45']"
    assert_match(/23:45:00/, Member.connection.select_value("SELECT birth_time FROM members WHERE id = #{members(:web).id}"))
  end

  test "rejects an invalid phone number and never accepts credits" do
    sign_in members(:web)

    patch profile_path, params: { member: { phone_number: "123" } }
    assert_response :unprocessable_entity

    patch profile_path, params: { member: { name: "ใหม่", credits: 9999 } }
    assert_equal [ "ใหม่", 10 ], members(:web).reload.then { [ it.name, it.credits ] }
  end
end

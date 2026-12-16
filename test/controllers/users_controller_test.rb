require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @other_user = users(:two)
    sign_in @user
  end

  test "should get users index" do
    get users_url

    assert_response :success
    assert_select "h1", "Discover Users"
    assert_select "h2", @other_user.email
    assert_select "a[href='#{user_path(@other_user)}']", "View Profile"
  end

  test "should not list the current user" do
    get users_url

    assert_response :success
    assert_select "h2", { text: @user.email, count: 0 }
  end

  test "should show another user's public profile" do
    get user_url(@other_user)

    assert_response :success
    assert_select "h1", "User Profile"
    assert_select "h2", @other_user.email
  end

  test "should redirect when signed out from users index" do
    sign_out @user

    get users_url

    assert_redirected_to new_user_session_url
  end

  test "should redirect when signed out from a public profile" do
    sign_out @user

    get user_url(@other_user)

    assert_redirected_to new_user_session_url
  end
end

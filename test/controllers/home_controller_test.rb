require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "should get index when authenticated" do
    sign_in users(:one)

    get authenticated_root_url

    assert_response :success
  end
end

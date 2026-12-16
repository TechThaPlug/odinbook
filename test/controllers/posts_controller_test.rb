require "test_helper"

class PostsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:one)
    @post = posts(:one)
    sign_in @user
  end

  test "should get index" do
    get posts_url

    assert_response :success
  end

  test "should get new" do
    get new_post_url

    assert_response :success
  end

  test "should get show" do
    get post_url(@post)

    assert_response :success
  end
end

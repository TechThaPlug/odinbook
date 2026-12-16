require "test_helper"

class LikesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:one)
    @post = posts(:one)
    sign_in @user
  end

  test "should create like" do
    post_to_like = @user.posts.create!(
      content: "A fresh post for testing likes"
    )

    assert_difference("Like.count", 1) do
      post post_likes_url(post_to_like)
    end

    assert_redirected_to post_to_like
  end

  test "should destroy like" do
    like = likes(:one)

    assert_difference("Like.count", -1) do
      delete post_like_url(@post, like)
    end

    assert_redirected_to @post
  end
end

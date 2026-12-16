require "test_helper"

class CommentsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:one)
    @post = posts(:one)
    sign_in @user
  end

  test "should create comment" do
    assert_difference("Comment.count", 1) do
      post post_comments_url(@post), params: {
        comment: { content: "This is a test comment." }
      }
    end

    assert_redirected_to @post
  end

  test "should destroy own comment" do
    comment = comments(:one)

    assert_difference("Comment.count", -1) do
      delete post_comment_url(@post, comment)
    end

    assert_redirected_to @post
  end
end

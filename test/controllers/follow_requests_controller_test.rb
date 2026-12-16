
require "test_helper"

class FollowRequestsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @other_user = users(:two)

    sign_in @user
  end

  test "should display received and sent follow requests" do
    FollowRequest.create!(
      requester: @other_user,
      recipient: @user
    )

    third_user = User.create!(
      email: "thirduser@example.com",
      password: "password123"
    )

    FollowRequest.create!(
      requester: @user,
      recipient: third_user
    )

    get follow_requests_url

    assert_response :success
    assert_select "h1", "Follow Requests"
    assert_select "h2", "Received Requests"
    assert_select "h2", "Sent Requests"
  end

  test "should create a follow request" do
    assert_difference("FollowRequest.count", 1) do
      post follow_requests_url, params: {
        recipient_id: @other_user.id
      }
    end

    request = FollowRequest.last

    assert_equal @user.id, request.requester_id
    assert_equal @other_user.id, request.recipient_id
    assert request.pending?
    assert_redirected_to users_url
  end

  test "should not create a follow request to yourself" do
    assert_no_difference("FollowRequest.count") do
      post follow_requests_url, params: {
        recipient_id: @user.id
      }
    end

    assert_redirected_to users_url
  end

  test "should accept a received follow request" do
    request = FollowRequest.create!(
      requester: @other_user,
      recipient: @user
    )

    patch accept_follow_request_url(request)

    assert request.reload.accepted?
    assert_redirected_to follow_requests_url
  end

  test "should reject a received follow request" do
    request = FollowRequest.create!(
      requester: @other_user,
      recipient: @user
    )

    patch reject_follow_request_url(request)

    assert request.reload.rejected?
    assert_redirected_to follow_requests_url
  end

  test "should cancel a sent follow request" do
    request = FollowRequest.create!(
      requester: @user,
      recipient: @other_user
    )

    assert_difference("FollowRequest.count", -1) do
      delete follow_request_url(request)
    end

    assert_redirected_to follow_requests_url
  end

  test "should not allow another user to accept a request" do
    request = FollowRequest.create!(
      requester: @user,
      recipient: @other_user
    )

    patch accept_follow_request_url(request)

    assert_response :not_found
    assert request.reload.pending?
  end

  test "should not allow another user to reject a request" do
    request = FollowRequest.create!(
      requester: @user,
      recipient: @other_user
    )

    patch reject_follow_request_url(request)

    assert_response :not_found
    assert request.reload.pending?
  end

  test "should not allow another user to cancel a request" do
    request = FollowRequest.create!(
      requester: @other_user,
      recipient: @user
    )

    assert_no_difference("FollowRequest.count") do
      delete follow_request_url(request)
    end

    assert_response :not_found
    assert request.reload.pending?
  end

  test "should not allow cancellation of an accepted request" do
    request = FollowRequest.create!(
      requester: @user,
      recipient: @other_user,
      status: :accepted
    )

    assert_no_difference("FollowRequest.count") do
      delete follow_request_url(request)
    end

    assert_response :not_found
    assert request.reload.accepted?
  end

  test "should not allow acceptance of a rejected request" do
    request = FollowRequest.create!(
      requester: @other_user,
      recipient: @user,
      status: :rejected
    )

    patch accept_follow_request_url(request)

    assert_response :not_found
    assert request.reload.rejected?
  end
end

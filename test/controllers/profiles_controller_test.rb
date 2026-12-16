

require "test_helper"
require "stringio"

class ProfilesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    sign_in @user
    @profile = @user.create_profile!(bio: "My original bio")
  end

  test "should show the current user's profile" do
    get profile_url

    assert_response :success
    assert_select "h1", "My Profile"
    assert_select "p", "My original bio"
  end

  test "should get edit" do
    get edit_profile_url

    assert_response :success
    assert_select "h1", "Edit My Profile"
  end

  test "should update the profile bio" do
    patch profile_url, params: {
      profile: { bio: "My updated bio" }
    }

    assert_redirected_to profile_url
    assert_equal "My updated bio", @profile.reload.bio
  end

  test "should accept a valid image upload" do
    image = Rack::Test::UploadedFile.new(
      StringIO.new("fake image content"),
      "image/png",
      original_filename: "avatar.png"
    )

    patch profile_url, params: {
      profile: { avatar: image }
    }

    assert_redirected_to profile_url
    assert @profile.reload.avatar.attached?
  end

  test "should reject an unsupported file type" do
    file = Rack::Test::UploadedFile.new(
      StringIO.new("fake document"),
      "application/pdf",
      original_filename: "document.pdf"
    )

    patch profile_url, params: {
      profile: { avatar: file }
    }

    assert_response :unprocessable_entity
    assert_not @profile.reload.avatar.attached?
  end

  test "should reject an image larger than 5 MB" do
    large_image = Rack::Test::UploadedFile.new(
      StringIO.new("a" * (5.megabytes + 1)),
      "image/png",
      original_filename: "large.png"
    )

    patch profile_url, params: {
      profile: { avatar: large_image }
    }

    assert_response :unprocessable_entity
    assert_not @profile.reload.avatar.attached?
  end

  test "should not allow access when signed out" do
    sign_out @user

    get profile_url

    assert_redirected_to new_user_session_url
  end
end

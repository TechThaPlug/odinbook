
class UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :set_user, only: [ :show ]

  def index
    @users = User.where.not(id: current_user.id)
                 .includes(:profile)
                 .order(:email)

    @sent_requests = current_user.sent_follow_requests
                                .index_by(&:recipient_id)

    @following_ids = current_user.following.pluck(:id)
  end

  def show
    @profile = @user.profile
  end

  private

  def set_user
    @user = User.includes(:profile).find(params[:id])
  end
end

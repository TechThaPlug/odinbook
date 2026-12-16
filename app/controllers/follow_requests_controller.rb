
class FollowRequestsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_follow_request, only: [ :accept, :reject, :destroy ]

  def index
    @received_requests = current_user.received_follow_requests
                                    .pending
                                    .includes(:requester)

    @sent_requests = current_user.sent_follow_requests
                                 .pending
                                 .includes(:recipient)
  end

  def create
    recipient = User.find(params[:recipient_id])

    @follow_request = current_user.sent_follow_requests.build(
      recipient: recipient
    )

    if @follow_request.save
      redirect_to users_path, notice: "Follow request sent successfully."
    else
      redirect_to users_path,
                  alert: @follow_request.errors.full_messages.to_sentence
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to users_path, alert: "User not found."
  end

  def accept
    @follow_request.update!(status: :accepted)

    redirect_to follow_requests_path, notice: "Follow request accepted."
  end

  def reject
    @follow_request.update!(status: :rejected)

    redirect_to follow_requests_path, notice: "Follow request rejected."
  end

  def destroy
    @follow_request.destroy!

    redirect_to follow_requests_path, notice: "Follow request cancelled."
  end

  private

  def set_follow_request
    @follow_request =
      if action_name.in?(%w[accept reject])
        current_user.received_follow_requests.pending.find(params[:id])
      else
        current_user.sent_follow_requests.pending.find(params[:id])
      end
  end
end

class FollowRequest < ApplicationRecord
  belongs_to :requester, class_name: "User"
  belongs_to :recipient, class_name: "User"

  enum :status, {
    pending: "pending",
    accepted: "accepted",
    rejected: "rejected"
  }, default: :pending

  validates :requester_id, uniqueness: { scope: :recipient_id }
  validate :cannot_request_yourself

  private

  def cannot_request_yourself
    errors.add(:recipient, "cannot be yourself") if requester_id == recipient_id
  end
end

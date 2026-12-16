class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_one :profile, dependent: :destroy

  has_many :posts, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :likes, dependent: :destroy

  has_many :sent_follow_requests,
           class_name: "FollowRequest",
           foreign_key: :requester_id,
           dependent: :destroy

  has_many :received_follow_requests,
           class_name: "FollowRequest",
           foreign_key: :recipient_id,
           dependent: :destroy

  has_many :following,
           -> { where(follow_requests: { status: "accepted" }) },
           through: :sent_follow_requests,
           source: :recipient

  has_many :followers,
           -> { where(follow_requests: { status: "accepted" }) },
           through: :received_follow_requests,
           source: :requester

  def feed
    Post.where(user_id: [ id ] + following.pluck(:id))
        .order(created_at: :desc)
  end
end

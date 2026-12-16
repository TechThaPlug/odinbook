class AddSelfFollowConstraintToFollowRequests < ActiveRecord::Migration[8.1]
  def change
    add_check_constraint :follow_requests,
                         "requester_id <> recipient_id",
                         name: "follow_requests_prevent_self_follow"
  end
end


class LikesController < ApplicationController
  before_action :set_post

  def create
    @like = @post.likes.build(user: current_user)

    if @like.save
      redirect_to @post, notice: "Post liked successfully."
    else
      redirect_to @post, alert: "You have already liked this post."
    end
  end

  def destroy
    @like = @post.likes.find_by!(user: current_user)
    @like.destroy

    redirect_to @post, notice: "Like removed successfully."
  end

  private

  def set_post
    @post = current_user.feed.find(params[:post_id])
  end
end

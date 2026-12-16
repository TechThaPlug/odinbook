class CommentsController < ApplicationController
  before_action :set_post

  def create
    @comment = @post.comments.build(comment_params)
    @comment.user = current_user

    if @comment.save
      redirect_to @post, notice: "Comment added successfully."
    else
      redirect_to @post, alert: @comment.errors.full_messages.to_sentence
    end
  end

  def destroy
    @comment = @post.comments.find_by!(
      id: params[:id],
      user: current_user
    )

    @comment.destroy

    redirect_to @post, notice: "Comment deleted successfully."
  end

  private

  def set_post
    @post = current_user.feed.find(params[:post_id])
  end

  def comment_params
    params.require(:comment).permit(:content)
  end
end

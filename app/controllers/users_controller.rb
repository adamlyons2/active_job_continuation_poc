class UsersController < ApplicationController
  def index
    @users = User.order(:id)
  end

  def queue_continuable_job
    ContinuableUserUpdateJob.perform_later
    redirect_to root_path, notice: "Continuable job queued"
  end

  def queue_regular_job
    RegularUserUpdateJob.perform_later
    redirect_to root_path, notice: "Regular job queued"
  end
end

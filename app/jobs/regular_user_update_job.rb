class RegularUserUpdateJob < ApplicationJob
  def perform
    User.find_each do |user|
      user.touch
      sleep 1
    end
  end
end

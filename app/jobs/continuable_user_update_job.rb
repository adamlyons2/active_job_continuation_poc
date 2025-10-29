class ContinuableUserUpdateJob < ApplicationJob
  include ActiveJob::Continuable

  def perform
    step :update_users do |step|
      User.find_each(start: step.cursor) do |user|
        user.touch
        sleep 0.1
        step.advance! from: user.id
      end
    end
  end
end

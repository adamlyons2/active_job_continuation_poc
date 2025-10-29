# ActiveJob Continuation Proof of Concept - Implementation Plan

## Objective
Demonstrate the difference between ActiveJob::Continuable (resumable jobs) and regular jobs when interrupted during processing.

## Architecture Overview

### Two Job Types
1. **ContinuableUserUpdateJob** - Uses `ActiveJob::Continuable` with `step` cursors to track progress and resume after interruption
2. **RegularUserUpdateJob** - Standard job that restarts from scratch if interrupted

### Key Components

#### 1. Rails App Structure
- New Rails 8 app (Edge Rails required for Continuation support)
- User model with:
  - name
  - email
  - updated_at
  - processing_marker (to visualize progress)
- Seed exactly 100 users for testing
- Solid Queue for job processing

#### 2. Continuable Job Pattern
```ruby
class ContinuableUserUpdateJob < ApplicationJob
  include ActiveJob::Continuable

  def perform
    step :update_users do |step|
      User.find_each(start: step.cursor || User.minimum(:id)) do |user|
        user.touch
        sleep 0.1  # Simulate work
        step.advance! from: user.id
      end
    end
  end
end
```

#### 3. Regular Job Pattern
```ruby
class RegularUserUpdateJob < ApplicationJob
  def perform
    User.find_each do |user|
      user.touch
      sleep 0.1  # Simulate work
    end
  end
end
```

#### 4. Web Interface
- **User Index Page** showing:
  - List of all users with updated_at timestamps
  - Processing status indicator
  - Total count

- **Job Control Buttons:**
  - "Queue Continuable Job" button
  - "Queue Regular Job" button

- **Job Status Monitoring:**
  - Active jobs list
  - Progress tracking
  - Job history

#### 5. Testing Approach

**Scenario A: Continuable Job**
1. Seed 100 users
2. Click "Queue Continuable Job" button
3. Manually interrupt worker (Ctrl+C) at ~50% progress
4. Restart worker
5. Observe: Job resumes from last checkpoint

**Scenario B: Regular Job**
1. Reset user timestamps
2. Click "Queue Regular Job" button
3. Manually interrupt worker (Ctrl+C) at ~50% progress
4. Restart worker
5. Observe: Job restarts from beginning

**Comparison Metrics:**
- Total processing time
- Number of users processed before/after interruption
- Duplicate work avoided with continuable job

### Technical Considerations

1. **Rails Version:** Edge Rails (8.0+) required for ActiveJob::Continuable
2. **Queue Adapter:** Solid Queue provides `stopping?` method for graceful interruption
3. **Checkpointing:** Occurs at each `step.advance!` call
4. **Progress Tracking:** Processing marker field helps visualize which users were touched
5. **Sleep Delay:** 0.1s per user = ~10 seconds total processing time for manual interruption

### File Structure
```
active_job_continuation_poc/
├── app/
│   ├── models/
│   │   └── user.rb
│   ├── jobs/
│   │   ├── continuable_user_update_job.rb
│   │   └── regular_user_update_job.rb
│   ├── controllers/
│   │   └── users_controller.rb
│   └── views/
│       └── users/
│           └── index.html.erb
├── db/
│   ├── migrate/
│   │   └── create_users.rb
│   └── seeds.rb
└── README.md
```

### Implementation Steps
1. Create Rails 8 app with Edge Rails
2. Install and configure Solid Queue
3. Generate User model with required fields
4. Create both job classes
5. Build user index controller and view
6. Seed 100 test users
7. Add job trigger buttons
8. Add job status monitoring
9. Document testing procedures in README

### Expected Outcome
Clear demonstration that continuable jobs efficiently resume from checkpoints after interruption, while regular jobs must restart completely, resulting in wasted processing time and resources.

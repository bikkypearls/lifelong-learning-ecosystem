;; Career Transition and Advancement Support Smart Contract
;; This contract provides comprehensive career transition support including
;; career planning, skill gap analysis, mentorship connections, and progress tracking
;; for individuals navigating professional transitions and advancement opportunities.

;; Constants and error codes
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u500))
(define-constant ERR_NOT_FOUND (err u501))
(define-constant ERR_INVALID_INPUT (err u502))
(define-constant ERR_ALREADY_EXISTS (err u503))
(define-constant ERR_INACTIVE_PLAN (err u504))
(define-constant ERR_INVALID_PROGRESS (err u505))

;; Data variables for sequential IDs
(define-data-var next-user-id uint u1)
(define-data-var next-plan-id uint u1)
(define-data-var next-opportunity-id uint u1)
(define-data-var next-milestone-id uint u1)
(define-data-var next-mentorship-id uint u1)

;; User profile registry
(define-map user-profiles
  { user-id: uint }
  {
    wallet: principal,
    name: (string-ascii 100),
    current-role: (string-ascii 100),
    experience-level: (string-ascii 20), ;; "entry", "mid", "senior", "executive"
    industry: (string-ascii 50),
    location: (string-ascii 50),
    registration-date: uint,
    active: bool
  }
)

;; Career transition plans
(define-map transition-plans
  { plan-id: uint }
  {
    user-id: uint,
    current-role: (string-ascii 100),
    target-role: (string-ascii 100),
    timeline-months: uint,
    plan-status: (string-ascii 20), ;; "planning", "active", "completed", "paused"
    created-date: uint,
    target-completion: uint,
    progress-percentage: uint
  }
)

;; Career opportunities database
(define-map career-opportunities
  { opportunity-id: uint }
  {
    title: (string-ascii 100),
    company: (string-ascii 100),
    industry: (string-ascii 50),
    experience-level: (string-ascii 20),
    location: (string-ascii 50),
    salary-range: (string-ascii 50),
    required-skills: (string-ascii 200),
    posted-date: uint,
    active: bool
  }
)

;; Career milestones and achievements
(define-map career-milestones
  { milestone-id: uint }
  {
    plan-id: uint,
    milestone-type: (string-ascii 50), ;; "skill-acquired", "interview", "networking", "certification"
    description: (string-ascii 200),
    target-date: uint,
    completion-date: uint,
    status: (string-ascii 20), ;; "pending", "in-progress", "completed", "missed"
    impact-rating: uint ;; 1-10 scale
  }
)

;; Mentorship connections
(define-map mentorship-relationships
  { mentorship-id: uint }
  {
    mentee-id: uint,
    mentor-id: uint,
    focus-area: (string-ascii 100),
    start-date: uint,
    duration-months: uint,
    meeting-frequency: (string-ascii 20), ;; "weekly", "bi-weekly", "monthly"
    status: (string-ascii 20), ;; "active", "completed", "paused"
    satisfaction-rating: uint ;; 1-10 scale
  }
)

;; Skill assessments and gaps
(define-map skill-assessments
  { user-id: uint, skill-name: (string-ascii 50) }
  {
    current-level: uint, ;; 1-10 proficiency scale
    target-level: uint,
    gap-size: uint,
    priority: (string-ascii 10), ;; "high", "medium", "low"
    assessment-date: uint,
    improvement-plan: (string-ascii 200)
  }
)

;; Career coaching sessions
(define-map coaching-sessions
  { user-id: uint, session-date: uint }
  {
    coach-id: uint,
    session-type: (string-ascii 50), ;; "resume-review", "interview-prep", "career-planning"
    duration-minutes: uint,
    topics-covered: (string-ascii 200),
    action-items: (string-ascii 300),
    satisfaction-score: uint ;; 1-10 scale
  }
)

;; Job application tracking
(define-map job-applications
  { user-id: uint, opportunity-id: uint }
  {
    application-date: uint,
    application-status: (string-ascii 20), ;; "applied", "screening", "interview", "offer", "rejected"
    interview-stages: uint,
    feedback-received: (string-ascii 300),
    outcome: (string-ascii 100)
  }
)

;; Read-only helper functions
(define-read-only (get-user-profile (user-id uint))
  (map-get? user-profiles { user-id: user-id })
)

(define-read-only (get-transition-plan (plan-id uint))
  (map-get? transition-plans { plan-id: plan-id })
)

(define-read-only (get-career-opportunity (opportunity-id uint))
  (map-get? career-opportunities { opportunity-id: opportunity-id })
)

(define-read-only (get-career-milestone (milestone-id uint))
  (map-get? career-milestones { milestone-id: milestone-id })
)

(define-read-only (get-mentorship (mentorship-id uint))
  (map-get? mentorship-relationships { mentorship-id: mentorship-id })
)

(define-read-only (get-skill-assessment (user-id uint) (skill-name (string-ascii 50)))
  (map-get? skill-assessments { user-id: user-id, skill-name: skill-name })
)

;; Public: Register new user profile
(define-public (register-user (wallet principal) (name (string-ascii 100)) (current-role (string-ascii 100)) (experience-level (string-ascii 20)) (industry (string-ascii 50)) (location (string-ascii 50)))
  (let ((uid (var-get next-user-id)))
    (begin
      (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-eq tx-sender wallet)) ERR_UNAUTHORIZED)
      (map-set user-profiles { user-id: uid }
        {
          wallet: wallet,
          name: name,
          current-role: current-role,
          experience-level: experience-level,
          industry: industry,
          location: location,
          registration-date: block-height,
          active: true
        }
      )
      (var-set next-user-id (+ uid u1))
      (ok uid)
    )
  )
)

;; Public: Create career transition plan
(define-public (create-transition-plan (user-id uint) (current-role (string-ascii 100)) (target-role (string-ascii 100)) (timeline-months uint))
  (let ((pid (var-get next-plan-id)))
    (begin
      (asserts! (is-some (get-user-profile user-id)) ERR_NOT_FOUND)
      (asserts! (> timeline-months u0) ERR_INVALID_INPUT)
      (map-set transition-plans { plan-id: pid }
        {
          user-id: user-id,
          current-role: current-role,
          target-role: target-role,
          timeline-months: timeline-months,
          plan-status: "planning",
          created-date: block-height,
          target-completion: (+ block-height (* timeline-months u30)), ;; Simplified: 30 blocks per month
          progress-percentage: u0
        }
      )
      (var-set next-plan-id (+ pid u1))
      (ok pid)
    )
  )
)

;; Public: Add career opportunity
(define-public (add-career-opportunity (title (string-ascii 100)) (company (string-ascii 100)) (industry (string-ascii 50)) (experience-level (string-ascii 20)) (location (string-ascii 50)) (salary-range (string-ascii 50)) (required-skills (string-ascii 200)))
  (let ((oid (var-get next-opportunity-id)))
    (begin
      (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
      (map-set career-opportunities { opportunity-id: oid }
        {
          title: title,
          company: company,
          industry: industry,
          experience-level: experience-level,
          location: location,
          salary-range: salary-range,
          required-skills: required-skills,
          posted-date: block-height,
          active: true
        }
      )
      (var-set next-opportunity-id (+ oid u1))
      (ok oid)
    )
  )
)

;; Public: Record career milestone
(define-public (record-milestone (plan-id uint) (milestone-type (string-ascii 50)) (description (string-ascii 200)) (target-date uint) (impact-rating uint))
  (let ((mid (var-get next-milestone-id)))
    (begin
      (asserts! (is-some (get-transition-plan plan-id)) ERR_NOT_FOUND)
      (asserts! (<= impact-rating u10) ERR_INVALID_INPUT)
      (map-set career-milestones { milestone-id: mid }
        {
          plan-id: plan-id,
          milestone-type: milestone-type,
          description: description,
          target-date: target-date,
          completion-date: u0,
          status: "pending",
          impact-rating: impact-rating
        }
      )
      (var-set next-milestone-id (+ mid u1))
      (ok mid)
    )
  )
)

;; Public: Complete milestone
(define-public (complete-milestone (milestone-id uint))
  (let ((milestone (unwrap! (get-career-milestone milestone-id) ERR_NOT_FOUND)))
    (begin
      (map-set career-milestones { milestone-id: milestone-id }
        {
          plan-id: (get plan-id milestone),
          milestone-type: (get milestone-type milestone),
          description: (get description milestone),
          target-date: (get target-date milestone),
          completion-date: block-height,
          status: "completed",
          impact-rating: (get impact-rating milestone)
        }
      )
      ;; Update transition plan progress
      (unwrap! (update-transition-progress (get plan-id milestone)) ERR_INVALID_PROGRESS)
      (ok true)
    )
  )
)

;; Public: Create mentorship relationship
(define-public (create-mentorship (mentee-id uint) (mentor-id uint) (focus-area (string-ascii 100)) (duration-months uint) (meeting-frequency (string-ascii 20)))
  (let ((mid (var-get next-mentorship-id)))
    (begin
      (asserts! (is-some (get-user-profile mentee-id)) ERR_NOT_FOUND)
      (asserts! (is-some (get-user-profile mentor-id)) ERR_NOT_FOUND)
      (asserts! (not (is-eq mentee-id mentor-id)) ERR_INVALID_INPUT)
      (map-set mentorship-relationships { mentorship-id: mid }
        {
          mentee-id: mentee-id,
          mentor-id: mentor-id,
          focus-area: focus-area,
          start-date: block-height,
          duration-months: duration-months,
          meeting-frequency: meeting-frequency,
          status: "active",
          satisfaction-rating: u0
        }
      )
      (var-set next-mentorship-id (+ mid u1))
      (ok mid)
    )
  )
)

;; Public: Conduct skill assessment
(define-public (assess-skill (user-id uint) (skill-name (string-ascii 50)) (current-level uint) (target-level uint) (priority (string-ascii 10)) (improvement-plan (string-ascii 200)))
  (begin
    (asserts! (is-some (get-user-profile user-id)) ERR_NOT_FOUND)
    (asserts! (and (<= current-level u10) (<= target-level u10)) ERR_INVALID_INPUT)
    (let ((gap-size (if (> target-level current-level) (- target-level current-level) u0)))
      (map-set skill-assessments { user-id: user-id, skill-name: skill-name }
        {
          current-level: current-level,
          target-level: target-level,
          gap-size: gap-size,
          priority: priority,
          assessment-date: block-height,
          improvement-plan: improvement-plan
        }
      )
      (ok gap-size)
    )
  )
)

;; Public: Track job application
(define-public (track-application (user-id uint) (opportunity-id uint) (application-status (string-ascii 20)))
  (begin
    (asserts! (is-some (get-user-profile user-id)) ERR_NOT_FOUND)
    (asserts! (is-some (get-career-opportunity opportunity-id)) ERR_NOT_FOUND)
    (map-set job-applications { user-id: user-id, opportunity-id: opportunity-id }
      {
        application-date: block-height,
        application-status: application-status,
        interview-stages: u0,
        feedback-received: "",
        outcome: ""
      }
    )
    (ok true)
  )
)

;; Private: Update transition plan progress based on completed milestones
(define-private (update-transition-progress (plan-id uint))
  (let ((plan (unwrap! (get-transition-plan plan-id) ERR_NOT_FOUND)))
    (begin
      ;; Simplified progress calculation - would normally count completed milestones
      (let ((calc-progress (+ (get progress-percentage plan) u10))
            (new-progress (if (> calc-progress u100) u100 calc-progress)))
        (map-set transition-plans { plan-id: plan-id }
          {
            user-id: (get user-id plan),
            current-role: (get current-role plan),
            target-role: (get target-role plan),
            timeline-months: (get timeline-months plan),
            plan-status: (if (>= new-progress u100) "completed" (get plan-status plan)),
            created-date: (get created-date plan),
            target-completion: (get target-completion plan),
            progress-percentage: new-progress
          }
        )
        (ok true)
      )
    )
  )
)

;; Read-only: Get career transition progress
(define-read-only (get-career-progress (user-id uint))
  ;; Simplified - would aggregate across all user's active plans
  (ok u50) ;; Placeholder value
)

;; Read-only: Match career opportunities based on user profile
(define-read-only (match-opportunities (user-id uint))
  (let ((user (get-user-profile user-id)))
    (match user
      profile (ok u5) ;; Simplified - would return count of matched opportunities
      (ok u0)
    )
  )
)

;; Read-only: Calculate skill gap score for user
(define-read-only (calculate-skill-gaps (user-id uint))
  ;; Simplified implementation - would sum all skill gaps for user
  (ok u15) ;; Placeholder representing total skill gap points
)

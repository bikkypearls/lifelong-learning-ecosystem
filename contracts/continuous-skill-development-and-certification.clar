;; Continuous Skill Development and Certification Smart Contract
;; This contract manages lifelong learning through skill tracking, learning programs,
;; assessments, certifications, and portfolio management for continuous professional development.

;; Constants and error codes
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u600))
(define-constant ERR_NOT_FOUND (err u601))
(define-constant ERR_INVALID_INPUT (err u602))
(define-constant ERR_ALREADY_ENROLLED (err u603))
(define-constant ERR_CERTIFICATION_FAILED (err u604))
(define-constant ERR_INVALID_SCORE (err u605))
(define-constant ERR_PROGRAM_INACTIVE (err u606))

;; Data variables for sequential IDs
(define-data-var next-learner-id uint u1)
(define-data-var next-program-id uint u1)
(define-data-var next-course-id uint u1)
(define-data-var next-assessment-id uint u1)
(define-data-var next-certification-id uint u1)
(define-data-var next-portfolio-id uint u1)

;; Learner profiles for skill development
(define-map learner-profiles
  { learner-id: uint }
  {
    wallet: principal,
    name: (string-ascii 100),
    profession: (string-ascii 100),
    learning-goals: (string-ascii 300),
    preferred-learning-style: (string-ascii 50), ;; "visual", "auditory", "kinesthetic", "reading"
    time-commitment-hours-weekly: uint,
    registration-date: uint,
    active: bool
  }
)

;; Learning programs and curricula
(define-map learning-programs
  { program-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 300),
    category: (string-ascii 50), ;; "technical", "leadership", "creative", "business"
    difficulty-level: (string-ascii 20), ;; "beginner", "intermediate", "advanced", "expert"
    duration-hours: uint,
    prerequisite-skills: (string-ascii 200),
    learning-objectives: (string-ascii 400),
    created-date: uint,
    active: bool
  }
)

;; Individual courses within programs
(define-map courses
  { course-id: uint }
  {
    program-id: uint,
    course-title: (string-ascii 100),
    content-type: (string-ascii 30), ;; "video", "interactive", "reading", "hands-on"
    duration-minutes: uint,
    learning-outcomes: (string-ascii 200),
    assessment-required: bool,
    order-sequence: uint
  }
)

;; Learner program enrollments
(define-map program-enrollments
  { learner-id: uint, program-id: uint }
  {
    enrollment-date: uint,
    completion-percentage: uint,
    current-course-id: uint,
    status: (string-ascii 20), ;; "enrolled", "in-progress", "completed", "paused", "dropped"
    estimated-completion-date: uint,
    actual-completion-date: uint
  }
)

;; Course completion records
(define-map course-completions
  { learner-id: uint, course-id: uint }
  {
    completion-date: uint,
    time-spent-minutes: uint,
    comprehension-score: uint, ;; 0-100 percentage
    satisfaction-rating: uint, ;; 1-10 scale
    notes: (string-ascii 200)
  }
)

;; Skills taxonomy and proficiency tracking
(define-map skill-proficiency
  { learner-id: uint, skill-name: (string-ascii 50) }
  {
    current-level: uint, ;; 1-10 proficiency scale
    previous-level: uint,
    evidence-sources: (string-ascii 200), ;; courses, projects, assessments
    last-assessment-date: uint,
    improvement-rate: uint, ;; points gained per month
    validation-status: (string-ascii 20) ;; "self-reported", "assessed", "certified"
  }
)

;; Assessments and evaluations
(define-map skill-assessments
  { assessment-id: uint }
  {
    learner-id: uint,
    skill-name: (string-ascii 50),
    assessment-type: (string-ascii 30), ;; "quiz", "project", "peer-review", "practical"
    max-score: uint,
    achieved-score: uint,
    assessment-date: uint,
    assessor-id: uint,
    feedback: (string-ascii 300),
    retake-allowed: bool
  }
)

;; Professional certifications
(define-map certifications
  { certification-id: uint }
  {
    learner-id: uint,
    skill-name: (string-ascii 50),
    certification-title: (string-ascii 100),
    issuing-authority: (string-ascii 100),
    proficiency-level: (string-ascii 20), ;; "foundation", "intermediate", "advanced", "expert"
    issue-date: uint,
    expiry-date: uint,
    verification-hash: (string-ascii 64),
    revoked: bool
  }
)

;; Professional portfolios
(define-map skill-portfolios
  { portfolio-id: uint }
  {
    learner-id: uint,
    portfolio-name: (string-ascii 100),
    skills-demonstrated: (string-ascii 300),
    projects-included: (string-ascii 400),
    certifications-count: uint,
    last-updated: uint,
    visibility: (string-ascii 10), ;; "public", "private", "employers"
    endorsements: uint
  }
)

;; Learning analytics and insights
(define-map learning-analytics
  { learner-id: uint }
  {
    total-learning-hours: uint,
    programs-completed: uint,
    skills-acquired: uint,
    average-assessment-score: uint,
    learning-streak-days: uint,
    preferred-learning-time: (string-ascii 20), ;; "morning", "afternoon", "evening", "flexible"
    completion-rate: uint, ;; percentage of started programs completed
    last-activity-date: uint
  }
)

;; Peer learning and collaboration
(define-map peer-interactions
  { learner-id: uint, peer-id: uint }
  {
    interaction-type: (string-ascii 30), ;; "study-group", "project-collaboration", "mentoring"
    skill-focus: (string-ascii 50),
    start-date: uint,
    duration-weeks: uint,
    mutual-rating: uint, ;; 1-10 scale
    outcomes-achieved: (string-ascii 200)
  }
)

;; Read-only helper functions
(define-read-only (get-learner-profile (learner-id uint))
  (map-get? learner-profiles { learner-id: learner-id })
)

(define-read-only (get-learning-program (program-id uint))
  (map-get? learning-programs { program-id: program-id })
)

(define-read-only (get-course (course-id uint))
  (map-get? courses { course-id: course-id })
)

(define-read-only (get-enrollment (learner-id uint) (program-id uint))
  (map-get? program-enrollments { learner-id: learner-id, program-id: program-id })
)

(define-read-only (get-skill-proficiency (learner-id uint) (skill-name (string-ascii 50)))
  (map-get? skill-proficiency { learner-id: learner-id, skill-name: skill-name })
)

(define-read-only (get-certification (certification-id uint))
  (map-get? certifications { certification-id: certification-id })
)

(define-read-only (get-portfolio (portfolio-id uint))
  (map-get? skill-portfolios { portfolio-id: portfolio-id })
)

;; Public: Register learner profile
(define-public (register-learner (wallet principal) (name (string-ascii 100)) (profession (string-ascii 100)) (learning-goals (string-ascii 300)) (learning-style (string-ascii 50)) (time-commitment uint))
  (let ((lid (var-get next-learner-id)))
    (begin
      (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-eq tx-sender wallet)) ERR_UNAUTHORIZED)
      (map-set learner-profiles { learner-id: lid }
        {
          wallet: wallet,
          name: name,
          profession: profession,
          learning-goals: learning-goals,
          preferred-learning-style: learning-style,
          time-commitment-hours-weekly: time-commitment,
          registration-date: block-height,
          active: true
        }
      )
      ;; Initialize learning analytics
      (map-set learning-analytics { learner-id: lid }
        {
          total-learning-hours: u0,
          programs-completed: u0,
          skills-acquired: u0,
          average-assessment-score: u0,
          learning-streak-days: u0,
          preferred-learning-time: "flexible",
          completion-rate: u0,
          last-activity-date: block-height
        }
      )
      (var-set next-learner-id (+ lid u1))
      (ok lid)
    )
  )
)

;; Public: Create learning program
(define-public (create-learning-program (title (string-ascii 100)) (description (string-ascii 300)) (category (string-ascii 50)) (difficulty (string-ascii 20)) (duration-hours uint) (prerequisites (string-ascii 200)) (objectives (string-ascii 400)))
  (let ((pid (var-get next-program-id)))
    (begin
      (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
      (asserts! (> duration-hours u0) ERR_INVALID_INPUT)
      (map-set learning-programs { program-id: pid }
        {
          title: title,
          description: description,
          category: category,
          difficulty-level: difficulty,
          duration-hours: duration-hours,
          prerequisite-skills: prerequisites,
          learning-objectives: objectives,
          created-date: block-height,
          active: true
        }
      )
      (var-set next-program-id (+ pid u1))
      (ok pid)
    )
  )
)

;; Public: Add course to program
(define-public (add-course (program-id uint) (title (string-ascii 100)) (content-type (string-ascii 30)) (duration-minutes uint) (outcomes (string-ascii 200)) (assessment-required bool) (sequence uint))
  (let ((cid (var-get next-course-id)))
    (begin
      (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
      (asserts! (is-some (get-learning-program program-id)) ERR_NOT_FOUND)
      (map-set courses { course-id: cid }
        {
          program-id: program-id,
          course-title: title,
          content-type: content-type,
          duration-minutes: duration-minutes,
          learning-outcomes: outcomes,
          assessment-required: assessment-required,
          order-sequence: sequence
        }
      )
      (var-set next-course-id (+ cid u1))
      (ok cid)
    )
  )
)

;; Public: Enroll in learning program
(define-public (enroll-in-program (learner-id uint) (program-id uint))
  (begin
    (asserts! (is-some (get-learner-profile learner-id)) ERR_NOT_FOUND)
    (asserts! (is-some (get-learning-program program-id)) ERR_NOT_FOUND)
    (asserts! (is-none (get-enrollment learner-id program-id)) ERR_ALREADY_ENROLLED)
    (let ((program (unwrap! (get-learning-program program-id) ERR_NOT_FOUND)))
      (map-set program-enrollments { learner-id: learner-id, program-id: program-id }
        {
          enrollment-date: block-height,
          completion-percentage: u0,
          current-course-id: u1, ;; Start with first course
          status: "enrolled",
          estimated-completion-date: (+ block-height (* (get duration-hours program) u7)), ;; Simplified estimation
          actual-completion-date: u0
        }
      )
      (ok true)
    )
  )
)

;; Public: Complete course
(define-public (complete-course (learner-id uint) (course-id uint) (time-spent uint) (comprehension-score uint) (satisfaction uint))
  (begin
    (asserts! (is-some (get-learner-profile learner-id)) ERR_NOT_FOUND)
    (asserts! (is-some (get-course course-id)) ERR_NOT_FOUND)
    (asserts! (<= comprehension-score u100) ERR_INVALID_INPUT)
    (asserts! (and (>= satisfaction u1) (<= satisfaction u10)) ERR_INVALID_INPUT)
    
    (map-set course-completions { learner-id: learner-id, course-id: course-id }
      {
        completion-date: block-height,
        time-spent-minutes: time-spent,
        comprehension-score: comprehension-score,
        satisfaction-rating: satisfaction,
        notes: ""
      }
    )
    
    ;; Update learning analytics
    (unwrap! (update-learning-progress learner-id time-spent comprehension-score) ERR_INVALID_INPUT)
    (ok true)
  )
)

;; Public: Conduct skill assessment
(define-public (conduct-assessment (learner-id uint) (skill-name (string-ascii 50)) (assessment-type (string-ascii 30)) (max-score uint) (achieved-score uint) (assessor-id uint) (feedback (string-ascii 300)))
  (let ((aid (var-get next-assessment-id)))
    (begin
      (asserts! (is-some (get-learner-profile learner-id)) ERR_NOT_FOUND)
      (asserts! (<= achieved-score max-score) ERR_INVALID_SCORE)
      
      (map-set skill-assessments { assessment-id: aid }
        {
          learner-id: learner-id,
          skill-name: skill-name,
          assessment-type: assessment-type,
          max-score: max-score,
          achieved-score: achieved-score,
          assessment-date: block-height,
          assessor-id: assessor-id,
          feedback: feedback,
          retake-allowed: (< (* achieved-score u100) (* max-score u70)) ;; Allow retake if below 70%
        }
      )
      
      ;; Update skill proficiency based on assessment
      (unwrap! (update-skill-proficiency learner-id skill-name achieved-score max-score) ERR_INVALID_INPUT)
      (var-set next-assessment-id (+ aid u1))
      (ok aid)
    )
  )
)

;; Public: Issue certification
(define-public (issue-certification (learner-id uint) (skill-name (string-ascii 50)) (cert-title (string-ascii 100)) (authority (string-ascii 100)) (proficiency (string-ascii 20)) (expiry-months uint))
  (let ((cid (var-get next-certification-id)))
    (begin
      (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
      (asserts! (is-some (get-learner-profile learner-id)) ERR_NOT_FOUND)
      
      (map-set certifications { certification-id: cid }
        {
          learner-id: learner-id,
          skill-name: skill-name,
          certification-title: cert-title,
          issuing-authority: authority,
          proficiency-level: proficiency,
          issue-date: block-height,
          expiry-date: (+ block-height (* expiry-months u30)), ;; Simplified: 30 blocks per month
          verification-hash: "placeholder-hash", ;; Would be computed hash in real implementation
          revoked: false
        }
      )
      
      (var-set next-certification-id (+ cid u1))
      (ok cid)
    )
  )
)

;; Public: Create skill portfolio
(define-public (create-portfolio (learner-id uint) (name (string-ascii 100)) (skills (string-ascii 300)) (projects (string-ascii 400)) (visibility (string-ascii 10)))
  (let ((pid (var-get next-portfolio-id)))
    (begin
      (asserts! (is-some (get-learner-profile learner-id)) ERR_NOT_FOUND)
      
      (map-set skill-portfolios { portfolio-id: pid }
        {
          learner-id: learner-id,
          portfolio-name: name,
          skills-demonstrated: skills,
          projects-included: projects,
          certifications-count: u0, ;; Would be calculated from actual certifications
          last-updated: block-height,
          visibility: visibility,
          endorsements: u0
        }
      )
      
      (var-set next-portfolio-id (+ pid u1))
      (ok pid)
    )
  )
)

;; Private: Update learning progress analytics
(define-private (update-learning-progress (learner-id uint) (time-spent uint) (score uint))
  (let (
        (current-analytics (default-to
          {
            total-learning-hours: u0,
            programs-completed: u0,
            skills-acquired: u0,
            average-assessment-score: u0,
            learning-streak-days: u0,
            preferred-learning-time: "flexible",
            completion-rate: u0,
            last-activity-date: u0
          }
          (map-get? learning-analytics { learner-id: learner-id })
        ))
        (new-total-hours (+ (get total-learning-hours current-analytics) (/ time-spent u60)))
        (new-avg-score (/ (+ (* (get average-assessment-score current-analytics) u3) score) u4)) ;; Weighted average
       )
    (map-set learning-analytics { learner-id: learner-id }
      {
        total-learning-hours: new-total-hours,
        programs-completed: (get programs-completed current-analytics),
        skills-acquired: (get skills-acquired current-analytics),
        average-assessment-score: new-avg-score,
        learning-streak-days: (get learning-streak-days current-analytics),
        preferred-learning-time: (get preferred-learning-time current-analytics),
        completion-rate: (get completion-rate current-analytics),
        last-activity-date: block-height
      }
    )
    (ok true)
  )
)

;; Private: Update skill proficiency based on assessment
(define-private (update-skill-proficiency (learner-id uint) (skill-name (string-ascii 50)) (score uint) (max-score uint))
  (let (
        (proficiency-level (/ (* score u10) max-score)) ;; Convert to 1-10 scale
        (current-skill (map-get? skill-proficiency { learner-id: learner-id, skill-name: skill-name }))
       )
    (match current-skill
      existing
        (map-set skill-proficiency { learner-id: learner-id, skill-name: skill-name }
          {
            current-level: proficiency-level,
            previous-level: (get current-level existing),
            evidence-sources: "assessment",
            last-assessment-date: block-height,
            improvement-rate: (if (> proficiency-level (get current-level existing))
                                 (- proficiency-level (get current-level existing))
                                 u0),
            validation-status: "assessed"
          }
        )
      (map-set skill-proficiency { learner-id: learner-id, skill-name: skill-name }
        {
          current-level: proficiency-level,
          previous-level: u0,
          evidence-sources: "assessment",
          last-assessment-date: block-height,
          improvement-rate: proficiency-level,
          validation-status: "assessed"
        }
      )
    )
    (ok true)
  )
)

;; Read-only: Get learner progress overview
(define-read-only (get-learner-progress (learner-id uint))
  (let ((analytics (map-get? learning-analytics { learner-id: learner-id })))
    (match analytics
      data (ok (get completion-rate data))
      (ok u0)
    )
  )
)

;; Read-only: Verify certification
(define-read-only (verify-certification (certification-id uint))
  (let ((cert (get-certification certification-id)))
    (match cert
      certification 
        (ok (and (not (get revoked certification)) 
                 (> (get expiry-date certification) block-height)))
      (ok false)
    )
  )
)


;; title: DigitalDetox - Wellness Technology & Screen Time Management
;; version: 1.0.0
;; summary: A synthetic assets smart contract for tracking digital wellness and screen time management
;; description: Enables users to set wellness goals, track screen time, and earn wellness tokens for achieving digital detox milestones

;; traits
;;

;; token definitions
(define-fungible-token wellness-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-insufficient-balance (err u104))
(define-constant err-goal-not-active (err u105))

;; Wellness goal types
(define-constant goal-type-screen-time u1)
(define-constant goal-type-app-usage u2)
(define-constant goal-type-digital-break u3)

;; data vars
(define-data-var total-users uint u0)
(define-data-var wellness-token-supply uint u0)

;; data maps
;; User profiles storing wellness metrics
(define-map user-profiles
  { user: principal }
  {
    daily-screen-time-limit: uint,
    current-screen-time: uint,
    wellness-score: uint,
    total-detox-days: uint,
    last-update: uint,
    is-active: bool
  }
)

;; Wellness goals set by users
(define-map wellness-goals
  { user: principal, goal-id: uint }
  {
    goal-type: uint,
    target-value: uint,
    current-progress: uint,
    start-block: uint,
    end-block: uint,
    reward-amount: uint,
    is-completed: bool,
    is-active: bool
  }
)

;; Daily screen time logs
(define-map daily-logs
  { user: principal, day: uint }
  {
    screen-time-minutes: uint,
    app-usage-count: uint,
    break-sessions: uint,
    wellness-activities: uint
  }
)

;; Wellness achievements and milestones
(define-map user-achievements
  { user: principal, achievement-id: uint }
  {
    achievement-type: (string-ascii 50),
    earned-block: uint,
    reward-claimed: bool
  }
)

;; Goal counter for each user
(define-map user-goal-counter
  { user: principal }
  { counter: uint }
)

;; public functions

;; Register a new user profile
(define-public (register-user (daily-limit uint))
  (let ((user tx-sender))
    (asserts! (is-none (map-get? user-profiles { user: user })) err-already-exists)
    (asserts! (> daily-limit u0) err-invalid-amount)
    (map-set user-profiles
      { user: user }
      {
        daily-screen-time-limit: daily-limit,
        current-screen-time: u0,
        wellness-score: u100,
        total-detox-days: u0,
        last-update: block-height,
        is-active: true
      }
    )
    (map-set user-goal-counter { user: user } { counter: u0 })
    (var-set total-users (+ (var-get total-users) u1))
    (ok true)
  )
)

;; Create a new wellness goal
(define-public (create-wellness-goal (goal-type uint) (target-value uint) (duration-blocks uint) (reward-amount uint))
  (let (
    (user tx-sender)
    (goal-counter (default-to { counter: u0 } (map-get? user-goal-counter { user: user })))
    (new-goal-id (+ (get counter goal-counter) u1))
  )
    (asserts! (is-some (map-get? user-profiles { user: user })) err-not-found)
    (asserts! (> target-value u0) err-invalid-amount)
    (asserts! (> duration-blocks u0) err-invalid-amount)
    (asserts! (or (is-eq goal-type goal-type-screen-time)
                  (is-eq goal-type goal-type-app-usage)
                  (is-eq goal-type goal-type-digital-break)) err-invalid-amount)

    (map-set wellness-goals
      { user: user, goal-id: new-goal-id }
      {
        goal-type: goal-type,
        target-value: target-value,
        current-progress: u0,
        start-block: block-height,
        end-block: (+ block-height duration-blocks),
        reward-amount: reward-amount,
        is-completed: false,
        is-active: true
      }
    )
    (map-set user-goal-counter { user: user } { counter: new-goal-id })
    (ok new-goal-id)
  )
)

;; Log daily screen time and update progress
(define-public (log-screen-time (screen-time-minutes uint) (app-usage-count uint) (break-sessions uint))
  (let (
    (user tx-sender)
    (current-day (/ block-height u144)) ;; Assuming ~144 blocks per day
    (user-profile (unwrap! (map-get? user-profiles { user: user }) err-not-found))
  )
    (asserts! (get is-active user-profile) err-goal-not-active)

    ;; Update daily log
    (map-set daily-logs
      { user: user, day: current-day }
      {
        screen-time-minutes: screen-time-minutes,
        app-usage-count: app-usage-count,
        break-sessions: break-sessions,
        wellness-activities: break-sessions
      }
    )

    ;; Update user profile
    (map-set user-profiles
      { user: user }
      (merge user-profile {
        current-screen-time: screen-time-minutes,
        last-update: block-height,
        wellness-score: (calculate-wellness-score user-profile screen-time-minutes break-sessions)
      })
    )

    ;; Check if daily goal is met and reward
    (if (<= screen-time-minutes (get daily-screen-time-limit user-profile))
      (begin
        (try! (mint-wellness-tokens user u10))
        (map-set user-profiles
          { user: user }
          (merge (unwrap-panic (map-get? user-profiles { user: user })) {
            total-detox-days: (+ (get total-detox-days user-profile) u1)
          })
        )
      )
      true
    )
    (ok true)
  )
)

;; Claim rewards for completed goals
(define-public (claim-goal-reward (goal-id uint))
  (let (
    (user tx-sender)
    (goal (unwrap! (map-get? wellness-goals { user: user, goal-id: goal-id }) err-not-found))
  )
    (asserts! (get is-completed goal) err-goal-not-active)
    (asserts! (get is-active goal) err-goal-not-active)

    ;; Mint reward tokens
    (try! (mint-wellness-tokens user (get reward-amount goal)))

    ;; Deactivate the goal
    (map-set wellness-goals
      { user: user, goal-id: goal-id }
      (merge goal { is-active: false })
    )
    (ok (get reward-amount goal))
  )
)

;; Update goal progress (can be called by external integrations)
(define-public (update-goal-progress (goal-id uint) (progress uint))
  (let (
    (user tx-sender)
    (goal (unwrap! (map-get? wellness-goals { user: user, goal-id: goal-id }) err-not-found))
  )
    (asserts! (get is-active goal) err-goal-not-active)
    (asserts! (<= block-height (get end-block goal)) err-goal-not-active)

    (let ((new-progress (+ (get current-progress goal) progress)))
      (map-set wellness-goals
        { user: user, goal-id: goal-id }
        (merge goal {
          current-progress: new-progress,
          is-completed: (>= new-progress (get target-value goal))
        })
      )
      (ok new-progress)
    )
  )
)

;; Mint wellness tokens (internal function made public for transparency)
(define-public (mint-wellness-tokens (recipient principal) (amount uint))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-mint? wellness-token amount recipient))
    (var-set wellness-token-supply (+ (var-get wellness-token-supply) amount))
    (ok amount)
  )
)

;; Transfer wellness tokens between users
(define-public (transfer-wellness-tokens (recipient principal) (amount uint))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (ft-transfer? wellness-token amount tx-sender recipient)
  )
)

;; read only functions

;; Get user profile
(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles { user: user })
)

;; Get wellness goal details
(define-read-only (get-wellness-goal (user principal) (goal-id uint))
  (map-get? wellness-goals { user: user, goal-id: goal-id })
)

;; Get daily log
(define-read-only (get-daily-log (user principal) (day uint))
  (map-get? daily-logs { user: user, day: day })
)

;; Get wellness token balance
(define-read-only (get-wellness-token-balance (user principal))
  (ft-get-balance wellness-token user)
)

;; Get total wellness token supply
(define-read-only (get-total-wellness-token-supply)
  (var-get wellness-token-supply)
)

;; Get total users count
(define-read-only (get-total-users)
  (var-get total-users)
)

;; Get user's goal counter
(define-read-only (get-user-goal-counter (user principal))
  (map-get? user-goal-counter { user: user })
)

;; Check if user has active goals
(define-read-only (get-user-active-goals (user principal))
  (let ((counter-data (map-get? user-goal-counter { user: user })))
    (if (is-some counter-data)
      (get counter (unwrap-panic counter-data))
      u0
    )
  )
)

;; private functions

;; Calculate wellness score based on screen time and breaks
(define-private (calculate-wellness-score (profile { daily-screen-time-limit: uint, current-screen-time: uint, wellness-score: uint, total-detox-days: uint, last-update: uint, is-active: bool }) (screen-time uint) (breaks uint))
  (let (
    (limit (get daily-screen-time-limit profile))
    (base-score u100)
    (time-penalty (if (> screen-time limit) (- screen-time limit) u0))
    (break-bonus (* breaks u5))
  )
    (if (>= (+ base-score break-bonus) time-penalty)
      (- (+ base-score break-bonus) time-penalty)
      u0
    )
  )
)

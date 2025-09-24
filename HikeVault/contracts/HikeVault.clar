;; HikeVault - Digital Hiking Community Platform
;; A blockchain-based platform for trail logs, hiking reviews,
;; and outdoor adventure rewards

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; Token constants
(define-constant token-name "HikeVault Trail Token")
(define-constant token-symbol "HVT")
(define-constant token-decimals u6)
(define-constant token-max-supply u38000000000) ;; 38k tokens with 6 decimals

;; Reward amounts (in micro-tokens)
(define-constant reward-hike u1600000) ;; 1.6 HVT
(define-constant reward-review u2400000) ;; 2.4 HVT
(define-constant reward-milestone u7800000) ;; 7.8 HVT

;; Data variables
(define-data-var total-supply uint u0)
(define-data-var next-trail-id uint u1)
(define-data-var next-hike-id uint u1)

;; Token balances
(define-map token-balances principal uint)

;; Hiker profiles
(define-map hiker-profiles
  principal
  {
    username: (string-ascii 24),
    hiking-style: (string-ascii 12), ;; "casual", "moderate", "advanced", "extreme", "family"
    trails-hiked: uint,
    reviews-posted: uint,
    total-distance: uint, ;; kilometers
    hiker-level: uint, ;; 1-5
    join-date: uint
  }
)

;; Trail registry
(define-map trail-registry
  uint
  {
    trail-name: (string-ascii 40),
    location: (string-ascii 32),
    difficulty: (string-ascii 8), ;; "easy", "moderate", "hard"
    distance-km: uint,
    elevation-gain: uint, ;; meters
    submitter: principal,
    hike-count: uint,
    average-rating: uint
  }
)

;; Hike logs
(define-map hike-logs
  uint
  {
    trail-id: uint,
    hiker: principal,
    hike-duration: uint, ;; minutes
    weather-condition: (string-ascii 12), ;; "sunny", "cloudy", "rainy", "snowy"
    hike-notes: (string-ascii 128),
    hike-date: uint,
    completed: bool
  }
)

;; Trail reviews
(define-map trail-reviews
  { trail-id: uint, reviewer: principal }
  {
    rating: uint, ;; 1-10
    review-text: (string-ascii 180),
    trail-condition: (string-ascii 12), ;; "excellent", "good", "fair", "poor"
    review-date: uint,
    helpful-votes: uint
  }
)

;; Hiker milestones
(define-map hiker-milestones
  { hiker: principal, milestone: (string-ascii 12) }
  {
    achievement-date: uint,
    trail-count: uint
  }
)

;; Helper function to get or create profile
(define-private (get-or-create-profile (hiker principal))
  (match (map-get? hiker-profiles hiker)
    profile profile
    {
      username: "",
      hiking-style: "casual",
      trails-hiked: u0,
      reviews-posted: u0,
      total-distance: u0,
      hiker-level: u1,
      join-date: stacks-block-height
    }
  )
)

;; Token functions
(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (user principal))
  (ok (default-to u0 (map-get? token-balances user)))
)

(define-private (mint-tokens (recipient principal) (amount uint))
  (let (
    (current-balance (default-to u0 (map-get? token-balances recipient)))
    (new-balance (+ current-balance amount))
    (new-total-supply (+ (var-get total-supply) amount))
  )
    (asserts! (<= new-total-supply token-max-supply) err-invalid-input)
    (map-set token-balances recipient new-balance)
    (var-set total-supply new-total-supply)
    (ok amount)
  )
)

;; Add trail to registry
(define-public (add-trail (trail-name (string-ascii 40)) (location (string-ascii 32)) (difficulty (string-ascii 8)) (distance-km uint) (elevation-gain uint))
  (let (
    (trail-id (var-get next-trail-id))
  )
    (asserts! (> (len trail-name) u0) err-invalid-input)
    (asserts! (> (len location) u0) err-invalid-input)
    (asserts! (> distance-km u0) err-invalid-input)
    (asserts! (>= elevation-gain u0) err-invalid-input)
    
    (map-set trail-registry trail-id {
      trail-name: trail-name,
      location: location,
      difficulty: difficulty,
      distance-km: distance-km,
      elevation-gain: elevation-gain,
      submitter: tx-sender,
      hike-count: u0,
      average-rating: u0
    })
    
    (var-set next-trail-id (+ trail-id u1))
    (print {action: "trail-added", trail-id: trail-id, submitter: tx-sender})
    (ok trail-id)
  )
)

;; Log hike session
(define-public (log-hike (trail-id uint) (hike-duration uint) (weather-condition (string-ascii 12)) (hike-notes (string-ascii 128)) (completed bool))
  (let (
    (hike-id (var-get next-hike-id))
    (trail (unwrap! (map-get? trail-registry trail-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> hike-duration u0) err-invalid-input)
    
    (map-set hike-logs hike-id {
      trail-id: trail-id,
      hiker: tx-sender,
      hike-duration: hike-duration,
      weather-condition: weather-condition,
      hike-notes: hike-notes,
      hike-date: stacks-block-height,
      completed: completed
    })
    
    ;; Update trail hike count
    (map-set trail-registry trail-id
      (merge trail {hike-count: (+ (get hike-count trail) u1)})
    )
    
    ;; Update profile if completed
    (if completed
      (begin
        (map-set hiker-profiles tx-sender
          (merge profile {
            trails-hiked: (+ (get trails-hiked profile) u1),
            total-distance: (+ (get total-distance profile) (get distance-km trail)),
            hiker-level: (+ (get hiker-level profile) (/ (get distance-km trail) u5))
          })
        )
        (try! (mint-tokens tx-sender reward-hike))
        true
      )
      (begin
        (try! (mint-tokens tx-sender (/ reward-hike u2)))
        true
      )
    )
    
    (var-set next-hike-id (+ hike-id u1))
    (print {action: "hike-logged", hike-id: hike-id, trail-id: trail-id})
    (ok hike-id)
  )
)

;; Write trail review
(define-public (write-review (trail-id uint) (rating uint) (review-text (string-ascii 180)) (trail-condition (string-ascii 12)))
  (let (
    (trail (unwrap! (map-get? trail-registry trail-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (and (>= rating u1) (<= rating u10)) err-invalid-input)
    (asserts! (> (len review-text) u0) err-invalid-input)
    (asserts! (is-none (map-get? trail-reviews {trail-id: trail-id, reviewer: tx-sender})) err-already-exists)
    
    (map-set trail-reviews {trail-id: trail-id, reviewer: tx-sender} {
      rating: rating,
      review-text: review-text,
      trail-condition: trail-condition,
      review-date: stacks-block-height,
      helpful-votes: u0
    })
    
    ;; Update trail average rating (simplified calculation)
    (let (
      (current-avg (get average-rating trail))
      (hike-count (get hike-count trail))
      (new-avg (if (> hike-count u0)
                 (/ (+ (* current-avg hike-count) rating) (+ hike-count u1))
                 rating))
    )
      (map-set trail-registry trail-id (merge trail {average-rating: new-avg}))
    )
    
    ;; Update profile
    (map-set hiker-profiles tx-sender
      (merge profile {reviews-posted: (+ (get reviews-posted profile) u1)})
    )
    
    ;; Award review tokens
    (try! (mint-tokens tx-sender reward-review))
    
    (print {action: "review-written", trail-id: trail-id, reviewer: tx-sender})
    (ok true)
  )
)

;; Vote review helpful
(define-public (vote-helpful (trail-id uint) (reviewer principal))
  (let (
    (review (unwrap! (map-get? trail-reviews {trail-id: trail-id, reviewer: reviewer}) err-not-found))
  )
    (asserts! (not (is-eq tx-sender reviewer)) err-unauthorized)
    
    (map-set trail-reviews {trail-id: trail-id, reviewer: reviewer}
      (merge review {helpful-votes: (+ (get helpful-votes review) u1)})
    )
    
    (print {action: "review-voted-helpful", trail-id: trail-id, reviewer: reviewer})
    (ok true)
  )
)

;; Update hiking style
(define-public (update-hiking-style (new-hiking-style (string-ascii 12)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-hiking-style) u0) err-invalid-input)
    
    (map-set hiker-profiles tx-sender (merge profile {hiking-style: new-hiking-style}))
    
    (print {action: "hiking-style-updated", hiker: tx-sender, style: new-hiking-style})
    (ok true)
  )
)

;; Claim milestone
(define-public (claim-milestone (milestone (string-ascii 12)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (is-none (map-get? hiker-milestones {hiker: tx-sender, milestone: milestone})) err-already-exists)
    
    ;; Check milestone requirements
    (let (
      (milestone-met
        (if (is-eq milestone "explorer-20") (>= (get trails-hiked profile) u20)
        (if (is-eq milestone "reviewer-10") (>= (get reviews-posted profile) u10)
        false)))
    )
      (asserts! milestone-met err-unauthorized)
      
      ;; Record milestone
      (map-set hiker-milestones {hiker: tx-sender, milestone: milestone} {
        achievement-date: stacks-block-height,
        trail-count: (get trails-hiked profile)
      })
      
      ;; Award milestone tokens
      (try! (mint-tokens tx-sender reward-milestone))
      
      (print {action: "milestone-claimed", hiker: tx-sender, milestone: milestone})
      (ok true)
    )
  )
)

;; Update username
(define-public (update-username (new-username (string-ascii 24)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-username) u0) err-invalid-input)
    (map-set hiker-profiles tx-sender (merge profile {username: new-username}))
    (print {action: "username-updated", hiker: tx-sender})
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-hiker-profile (hiker principal))
  (map-get? hiker-profiles hiker)
)

(define-read-only (get-trail (trail-id uint))
  (map-get? trail-registry trail-id)
)

(define-read-only (get-hike-log (hike-id uint))
  (map-get? hike-logs hike-id)
)

(define-read-only (get-trail-review (trail-id uint) (reviewer principal))
  (map-get? trail-reviews {trail-id: trail-id, reviewer: reviewer})
)

(define-read-only (get-milestone (hiker principal) (milestone (string-ascii 12)))
  (map-get? hiker-milestones {hiker: hiker, milestone: milestone})
)
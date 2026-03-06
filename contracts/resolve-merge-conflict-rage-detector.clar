;; title: resolve-merge-conflict-rage-detector
;; version: 1.0.0
;; summary: Analyzes commit timestamps after merge conflicts to measure frustration
;; description: A smart contract that tracks post-merge-conflict commit patterns
;; to detect and quantify developer rage and stress levels during conflict resolution

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-CONFLICT (err u201))
(define-constant ERR-CONFLICT-NOT-FOUND (err u202))
(define-constant ERR-INVALID-TIMESTAMP (err u203))
(define-constant ERR-DEVELOPER-NOT-FOUND (err u204))
(define-constant ERR-INVALID-RAGE-LEVEL (err u205))
(define-constant ERR-CONFLICT-ALREADY-RESOLVED (err u206))

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-REPO-NAME-LENGTH u50)
(define-constant MAX-BRANCH-NAME-LENGTH u50)

;; Rage level thresholds (in seconds between commits)
(define-constant RAGE-THRESHOLD-CALM u3600)      ;; > 1 hour = calm
(define-constant RAGE-THRESHOLD-ANNOYED u1800)   ;; 30min-1hr = annoyed
(define-constant RAGE-THRESHOLD-FRUSTRATED u600) ;; 10min-30min = frustrated
(define-constant RAGE-THRESHOLD-ANGRY u300)      ;; 5min-10min = angry
;; < 5 minutes = rage mode

;; Rage level constants
(define-constant RAGE-LEVEL-CALM u0)
(define-constant RAGE-LEVEL-ANNOYED u1)
(define-constant RAGE-LEVEL-FRUSTRATED u2)
(define-constant RAGE-LEVEL-ANGRY u3)
(define-constant RAGE-LEVEL-RAGE u4)

;; Data variables
(define-data-var total-conflicts-tracked uint u0)
(define-data-var total-rage-incidents uint u0)
(define-data-var total-developers-tracked uint u0)

;; Data maps

;; Store merge conflict events
(define-map merge-conflicts
  { conflict-id: uint }
  {
    developer: principal,
    repo-name: (string-ascii 50),
    branch-name: (string-ascii 50),
    conflict-start-timestamp: uint,
    conflict-resolved-timestamp: uint,
    post-conflict-commits: uint,
    average-commit-interval: uint,
    rage-level: uint,
    is-resolved: bool
  }
)

;; Track individual post-conflict commits
(define-map post-conflict-commits
  { commit-id: uint }
  {
    conflict-id: uint,
    developer: principal,
    timestamp: uint,
    time-since-last-commit: uint,
    commit-order: uint
  }
)

;; Developer rage statistics
(define-map developer-rage-stats
  { developer: principal }
  {
    total-conflicts: uint,
    total-rage-commits: uint,
    highest-rage-level: uint,
    average-rage-level: uint,
    total-resolution-time: uint,
    fastest-resolution: uint,
    slowest-resolution: uint
  }
)

;; Track active conflicts per developer
(define-map active-conflicts
  { developer: principal }
  { conflict-id: uint, last-commit-timestamp: uint, commit-count: uint }
)

;; Public functions

;; Record a new merge conflict
(define-public (record-merge-conflict 
                (repo-name (string-ascii 50)) 
                (branch-name (string-ascii 50)) 
                (timestamp uint))
  (let
    (
      (conflict-id (+ (var-get total-conflicts-tracked) u1))
      (developer tx-sender)
    )
    ;; Validate inputs
    (asserts! (> timestamp u0) ERR-INVALID-TIMESTAMP)
    
    ;; Store conflict record
    (map-set merge-conflicts
      { conflict-id: conflict-id }
      {
        developer: developer,
        repo-name: repo-name,
        branch-name: branch-name,
        conflict-start-timestamp: timestamp,
        conflict-resolved-timestamp: u0,
        post-conflict-commits: u0,
        average-commit-interval: u0,
        rage-level: RAGE-LEVEL-CALM,
        is-resolved: false
      }
    )
    
    ;; Update counters
    (var-set total-conflicts-tracked conflict-id)
    
    ;; Set as active conflict
    (map-set active-conflicts
      { developer: developer }
      { conflict-id: conflict-id, last-commit-timestamp: timestamp, commit-count: u0 }
    )
    
    ;; Initialize or update developer stats
    (initialize-developer-stats developer)
    
    (ok conflict-id)
  )
)

;; Record a post-conflict commit
(define-public (record-post-conflict-commit (conflict-id uint) (timestamp uint))
  (let
    (
      (conflict-data (unwrap! (map-get? merge-conflicts { conflict-id: conflict-id })
                              ERR-CONFLICT-NOT-FOUND))
      (developer tx-sender)
      (active-conflict (unwrap! (map-get? active-conflicts { developer: developer })
                                ERR-CONFLICT-NOT-FOUND))
      (last-timestamp (get last-commit-timestamp active-conflict))
      (time-diff (if (> timestamp last-timestamp) (- timestamp last-timestamp) u0))
      (commit-count (+ (get commit-count active-conflict) u1))
      (total-commits (var-get total-conflicts-tracked))
      (commit-id (+ total-commits commit-count))
    )
    ;; Validate
    (asserts! (is-eq developer (get developer conflict-data)) ERR-NOT-AUTHORIZED)
    (asserts! (not (get is-resolved conflict-data)) ERR-CONFLICT-ALREADY-RESOLVED)
    (asserts! (> timestamp u0) ERR-INVALID-TIMESTAMP)
    
    ;; Store commit record
    (map-set post-conflict-commits
      { commit-id: commit-id }
      {
        conflict-id: conflict-id,
        developer: developer,
        timestamp: timestamp,
        time-since-last-commit: time-diff,
        commit-order: commit-count
      }
    )
    
    ;; Update active conflict
    (map-set active-conflicts
      { developer: developer }
      { conflict-id: conflict-id, last-commit-timestamp: timestamp, commit-count: commit-count }
    )
    
    ;; Update conflict data
    (map-set merge-conflicts
      { conflict-id: conflict-id }
      (merge conflict-data { post-conflict-commits: commit-count })
    )
    
    (ok commit-id)
  )
)

;; Resolve a conflict and calculate rage metrics
(define-public (resolve-conflict (conflict-id uint) (resolution-timestamp uint))
  (let
    (
      (conflict-data (unwrap! (map-get? merge-conflicts { conflict-id: conflict-id })
                              ERR-CONFLICT-NOT-FOUND))
      (developer tx-sender)
      (start-time (get conflict-start-timestamp conflict-data))
      (resolution-time (if (> resolution-timestamp start-time)
                          (- resolution-timestamp start-time)
                          u0))
      (commit-count (get post-conflict-commits conflict-data))
      (avg-interval (if (> commit-count u0)
                       (/ resolution-time commit-count)
                       u0))
      (rage-level (calculate-rage-level avg-interval))
    )
    ;; Validate
    (asserts! (is-eq developer (get developer conflict-data)) ERR-NOT-AUTHORIZED)
    (asserts! (not (get is-resolved conflict-data)) ERR-CONFLICT-ALREADY-RESOLVED)
    (asserts! (> resolution-timestamp start-time) ERR-INVALID-TIMESTAMP)
    
    ;; Update conflict as resolved
    (map-set merge-conflicts
      { conflict-id: conflict-id }
      (merge conflict-data {
        conflict-resolved-timestamp: resolution-timestamp,
        average-commit-interval: avg-interval,
        rage-level: rage-level,
        is-resolved: true
      })
    )
    
    ;; Update developer stats
    (update-developer-rage-stats developer rage-level resolution-time)
    
    ;; Track rage incidents
    (if (>= rage-level RAGE-LEVEL-FRUSTRATED)
      (var-set total-rage-incidents (+ (var-get total-rage-incidents) u1))
      false
    )
    
    (ok rage-level)
  )
)

;; Private helper functions

;; Initialize developer statistics
(define-private (initialize-developer-stats (developer principal))
  (if (is-none (map-get? developer-rage-stats { developer: developer }))
    (begin
      (map-set developer-rage-stats
        { developer: developer }
        {
          total-conflicts: u1,
          total-rage-commits: u0,
          highest-rage-level: u0,
          average-rage-level: u0,
          total-resolution-time: u0,
          fastest-resolution: u0,
          slowest-resolution: u0
        }
      )
      (var-set total-developers-tracked (+ (var-get total-developers-tracked) u1))
      true
    )
    (let
      (
        (stats (unwrap-panic (map-get? developer-rage-stats { developer: developer })))
      )
      (map-set developer-rage-stats
        { developer: developer }
        (merge stats { total-conflicts: (+ (get total-conflicts stats) u1) })
      )
      true
    )
  )
)

;; Update developer rage statistics
(define-private (update-developer-rage-stats (developer principal) (rage-level uint) (resolution-time uint))
  (match (map-get? developer-rage-stats { developer: developer })
    stats
      (let
        (
          (new-total-rage (if (>= rage-level RAGE-LEVEL-FRUSTRATED)
                             (+ (get total-rage-commits stats) u1)
                             (get total-rage-commits stats)))
          (new-highest (if (> rage-level (get highest-rage-level stats))
                          rage-level
                          (get highest-rage-level stats)))
          (new-total-time (+ (get total-resolution-time stats) resolution-time))
          (new-fastest (if (or (is-eq (get fastest-resolution stats) u0)
                              (< resolution-time (get fastest-resolution stats)))
                          resolution-time
                          (get fastest-resolution stats)))
          (new-slowest (if (> resolution-time (get slowest-resolution stats))
                          resolution-time
                          (get slowest-resolution stats)))
        )
        (map-set developer-rage-stats
          { developer: developer }
          (merge stats {
            total-rage-commits: new-total-rage,
            highest-rage-level: new-highest,
            total-resolution-time: new-total-time,
            fastest-resolution: new-fastest,
            slowest-resolution: new-slowest
          })
        )
        true
      )
    false
  )
)

;; Calculate rage level based on average commit interval
(define-private (calculate-rage-level (avg-interval uint))
  (if (>= avg-interval RAGE-THRESHOLD-CALM)
    RAGE-LEVEL-CALM
    (if (>= avg-interval RAGE-THRESHOLD-ANNOYED)
      RAGE-LEVEL-ANNOYED
      (if (>= avg-interval RAGE-THRESHOLD-FRUSTRATED)
        RAGE-LEVEL-FRUSTRATED
        (if (>= avg-interval RAGE-THRESHOLD-ANGRY)
          RAGE-LEVEL-ANGRY
          RAGE-LEVEL-RAGE
        )
      )
    )
  )
)

;; Read-only functions

;; Get conflict details
(define-read-only (get-conflict (conflict-id uint))
  (map-get? merge-conflicts { conflict-id: conflict-id })
)

;; Get post-conflict commit details
(define-read-only (get-post-conflict-commit (commit-id uint))
  (map-get? post-conflict-commits { commit-id: commit-id })
)

;; Get developer rage statistics
(define-read-only (get-developer-rage-stats (developer principal))
  (map-get? developer-rage-stats { developer: developer })
)

;; Get active conflict for developer
(define-read-only (get-active-conflict (developer principal))
  (map-get? active-conflicts { developer: developer })
)

;; Get total conflicts tracked
(define-read-only (get-total-conflicts)
  (ok (var-get total-conflicts-tracked))
)

;; Get total rage incidents
(define-read-only (get-total-rage-incidents)
  (ok (var-get total-rage-incidents))
)

;; Get total developers tracked
(define-read-only (get-total-developers)
  (ok (var-get total-developers-tracked))
)

;; Calculate stress level percentage (0-100)
(define-read-only (calculate-stress-percentage (developer principal))
  (match (map-get? developer-rage-stats { developer: developer })
    stats
      (let
        (
          (total (get total-conflicts stats))
          (rage-count (get total-rage-commits stats))
          (percentage (if (> total u0)
                         (/ (* rage-count u100) total)
                         u0))
        )
        (ok percentage)
      )
    ERR-DEVELOPER-NOT-FOUND
  )
)


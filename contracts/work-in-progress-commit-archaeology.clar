;; title: work-in-progress-commit-archaeology
;; version: 1.0.0
;; summary: Tracks consecutive WIP, temp, and asdf commits before squashing
;; description: A smart contract that records and analyzes lazy commit message patterns
;; to provide insights into developer procrastination and commit history honesty

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-COMMIT (err u101))
(define-constant ERR-DEVELOPER-NOT-FOUND (err u102))
(define-constant ERR-INVALID-MESSAGE-TYPE (err u103))
(define-constant ERR-SEQUENCE-NOT-FOUND (err u104))
(define-constant ERR-INVALID-TIMESTAMP (err u105))

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-MESSAGE-LENGTH u100)
(define-constant MAX-REPO-NAME-LENGTH u50)

;; Message type constants
(define-constant MESSAGE-TYPE-WIP u1)
(define-constant MESSAGE-TYPE-TEMP u2)
(define-constant MESSAGE-TYPE-ASDF u3)
(define-constant MESSAGE-TYPE-OTHER u4)

;; Data variables
(define-data-var total-commits-tracked uint u0)
(define-data-var total-wip-sequences uint u0)
(define-data-var total-developers uint u0)

;; Data maps

;; Store individual commit records
(define-map commits
  { commit-id: uint }
  {
    developer: principal,
    message-type: uint,
    timestamp: uint,
    repo-name: (string-ascii 50),
    sequence-id: uint,
    is-squashed: bool
  }
)

;; Track developer statistics
(define-map developer-stats
  { developer: principal }
  {
    total-wip-commits: uint,
    total-temp-commits: uint,
    total-asdf-commits: uint,
    total-sequences: uint,
    longest-sequence: uint,
    last-commit-timestamp: uint,
    honesty-score: uint
  }
)

;; Track commit sequences
(define-map commit-sequences
  { sequence-id: uint }
  {
    developer: principal,
    start-commit-id: uint,
    end-commit-id: uint,
    sequence-length: uint,
    is-squashed: bool,
    squash-timestamp: uint
  }
)

;; Map developers to their current active sequence
(define-map active-sequences
  { developer: principal }
  { sequence-id: uint, commit-count: uint }
)

;; Public functions

;; Record a new commit
(define-public (record-commit (message-type uint) (repo-name (string-ascii 50)) (timestamp uint))
  (let
    (
      (commit-id (+ (var-get total-commits-tracked) u1))
      (developer tx-sender)
      (current-sequence (get-or-create-sequence developer))
    )
    ;; Validate inputs
    (asserts! (or (is-eq message-type MESSAGE-TYPE-WIP)
                  (is-eq message-type MESSAGE-TYPE-TEMP)
                  (is-eq message-type MESSAGE-TYPE-ASDF)
                  (is-eq message-type MESSAGE-TYPE-OTHER))
              ERR-INVALID-MESSAGE-TYPE)
    (asserts! (> timestamp u0) ERR-INVALID-TIMESTAMP)
    
    ;; Store commit record
    (map-set commits
      { commit-id: commit-id }
      {
        developer: developer,
        message-type: message-type,
        timestamp: timestamp,
        repo-name: repo-name,
        sequence-id: current-sequence,
        is-squashed: false
      }
    )
    
    ;; Update counters
    (var-set total-commits-tracked commit-id)
    
    ;; Update developer stats
    (update-developer-stats developer message-type current-sequence)
    
    ;; Update active sequence
    (update-active-sequence developer current-sequence)
    
    (ok commit-id)
  )
)

;; Mark a sequence as squashed
(define-public (mark-sequence-squashed (sequence-id uint) (squash-timestamp uint))
  (let
    (
      (sequence-data (unwrap! (map-get? commit-sequences { sequence-id: sequence-id })
                               ERR-SEQUENCE-NOT-FOUND))
    )
    ;; Only the developer who owns the sequence can squash it
    (asserts! (is-eq tx-sender (get developer sequence-data)) ERR-NOT-AUTHORIZED)
    (asserts! (> squash-timestamp u0) ERR-INVALID-TIMESTAMP)
    
    ;; Update sequence
    (map-set commit-sequences
      { sequence-id: sequence-id }
      (merge sequence-data { is-squashed: true, squash-timestamp: squash-timestamp })
    )
    
    (ok true)
  )
)

;; Register a new developer (called automatically)
(define-private (register-developer (developer principal))
  (begin
    (if (is-none (map-get? developer-stats { developer: developer }))
      (begin
        (map-set developer-stats
          { developer: developer }
          {
            total-wip-commits: u0,
            total-temp-commits: u0,
            total-asdf-commits: u0,
            total-sequences: u0,
            longest-sequence: u0,
            last-commit-timestamp: u0,
            honesty-score: u100
          }
        )
        (var-set total-developers (+ (var-get total-developers) u1))
      )
      false
    )
    (ok true)
  )
)

;; Private helper functions

;; Get or create a sequence for a developer
(define-private (get-or-create-sequence (developer principal))
  (match (map-get? active-sequences { developer: developer })
    active-seq (get sequence-id active-seq)
    (let
      (
        (new-sequence-id (+ (var-get total-wip-sequences) u1))
      )
      (var-set total-wip-sequences new-sequence-id)
      (map-set active-sequences
        { developer: developer }
        { sequence-id: new-sequence-id, commit-count: u0 }
      )
      (map-set commit-sequences
        { sequence-id: new-sequence-id }
        {
          developer: developer,
          start-commit-id: (+ (var-get total-commits-tracked) u1),
          end-commit-id: u0,
          sequence-length: u0,
          is-squashed: false,
          squash-timestamp: u0
        }
      )
      new-sequence-id
    )
  )
)

;; Update developer statistics
(define-private (update-developer-stats (developer principal) (message-type uint) (sequence-id uint))
  (let
    (
      (stats (default-to
               {
                 total-wip-commits: u0,
                 total-temp-commits: u0,
                 total-asdf-commits: u0,
                 total-sequences: u0,
                 longest-sequence: u0,
                 last-commit-timestamp: u0,
                 honesty-score: u100
               }
               (map-get? developer-stats { developer: developer })))
      (new-wip (if (is-eq message-type MESSAGE-TYPE-WIP) (+ (get total-wip-commits stats) u1) (get total-wip-commits stats)))
      (new-temp (if (is-eq message-type MESSAGE-TYPE-TEMP) (+ (get total-temp-commits stats) u1) (get total-temp-commits stats)))
      (new-asdf (if (is-eq message-type MESSAGE-TYPE-ASDF) (+ (get total-asdf-commits stats) u1) (get total-asdf-commits stats)))
    )
    (map-set developer-stats
      { developer: developer }
      (merge stats {
        total-wip-commits: new-wip,
        total-temp-commits: new-temp,
        total-asdf-commits: new-asdf
      })
    )
    true
  )
)

;; Update active sequence tracking
(define-private (update-active-sequence (developer principal) (sequence-id uint))
  (match (map-get? active-sequences { developer: developer })
    active-seq
      (map-set active-sequences
        { developer: developer }
        { sequence-id: sequence-id, commit-count: (+ (get commit-count active-seq) u1) }
      )
    false
  )
)

;; Read-only functions

;; Get commit details
(define-read-only (get-commit (commit-id uint))
  (map-get? commits { commit-id: commit-id })
)

;; Get developer statistics
(define-read-only (get-developer-stats (developer principal))
  (map-get? developer-stats { developer: developer })
)

;; Get sequence information
(define-read-only (get-sequence (sequence-id uint))
  (map-get? commit-sequences { sequence-id: sequence-id })
)

;; Get active sequence for a developer
(define-read-only (get-active-sequence (developer principal))
  (map-get? active-sequences { developer: developer })
)

;; Get total commits tracked
(define-read-only (get-total-commits)
  (ok (var-get total-commits-tracked))
)

;; Get total WIP sequences
(define-read-only (get-total-sequences)
  (ok (var-get total-wip-sequences))
)

;; Get total developers
(define-read-only (get-total-developers)
  (ok (var-get total-developers))
)

;; Calculate honesty score for a developer (higher score = more honest)
(define-read-only (calculate-honesty-score (developer principal))
  (match (map-get? developer-stats { developer: developer })
    stats
      (let
        (
          (total-lazy-commits (+ (+ (get total-wip-commits stats)
                                    (get total-temp-commits stats))
                                 (get total-asdf-commits stats)))
          (score (if (> total-lazy-commits u0)
                    (- u100 (/ (* total-lazy-commits u100) (+ total-lazy-commits u10)))
                    u100))
        )
        (ok score)
      )
    ERR-DEVELOPER-NOT-FOUND
  )
)


;; title: DevPriority
;; version: 1.0.0
;; summary: A roadmap governance framework with stakeholder input
;; description: This contract enables decentralized governance for project roadmaps,
;; allowing stakeholders to propose features, vote on priorities, and track implementation status.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-voted (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-proposal-closed (err u105))
(define-constant err-insufficient-stake (err u106))

;; Minimum stake required to create proposals (in microSTX)
(define-constant min-stake u1000000)

;; Proposal statuses
(define-constant status-proposed u0)
(define-constant status-active u1)
(define-constant status-approved u2)
(define-constant status-in-progress u3)
(define-constant status-completed u4)
(define-constant status-rejected u5)

;; Data Variables
(define-data-var proposal-id-nonce uint u0)
(define-data-var voting-period uint u1440) ;; ~10 days in blocks (assuming 10 min blocks)

;; Data Maps

;; Store proposal details
(define-map proposals
  { proposal-id: uint }
  {
    proposer: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    status: uint,
    votes-for: uint,
    votes-against: uint,
    created-at: uint,
    voting-ends-at: uint
  }
)

;; Track stakeholder voting power based on their stake
(define-map stakeholders
  { stakeholder: principal }
  {
    stake: uint,
    reputation: uint,
    proposals-created: uint
  }
)

;; Track votes to prevent double voting
(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool, weight: uint }
)

;; Track proposal comments/feedback
(define-map proposal-comments
  { proposal-id: uint, comment-id: uint }
  {
    commenter: principal,
    comment: (string-utf8 280),
    timestamp: uint
  }
)

(define-map proposal-comment-count
  { proposal-id: uint }
  { count: uint }
)

;; Public Functions

;; Register as a stakeholder with initial stake
(define-public (register-stakeholder (stake-amount uint))
  (let
    (
      (stakeholder tx-sender)
      (existing-stake (default-to { stake: u0, reputation: u0, proposals-created: u0 }
                                   (map-get? stakeholders { stakeholder: stakeholder })))
    )
    (ok (map-set stakeholders
      { stakeholder: stakeholder }
      {
        stake: (+ (get stake existing-stake) stake-amount),
        reputation: (get reputation existing-stake),
        proposals-created: (get proposals-created existing-stake)
      }
    ))
  )
)

;; Create a new roadmap proposal
(define-public (create-proposal (title (string-ascii 100)) (description (string-utf8 500)))
  (let
    (
      (proposer tx-sender)
      (new-proposal-id (+ (var-get proposal-id-nonce) u1))
      (stakeholder-info (map-get? stakeholders { stakeholder: proposer }))
    )
    ;; Check if proposer has minimum stake
    (asserts! (is-some stakeholder-info) err-insufficient-stake)
    (asserts! (>= (get stake (unwrap-panic stakeholder-info)) min-stake) err-insufficient-stake)

    ;; Create the proposal
    (map-set proposals
      { proposal-id: new-proposal-id }
      {
        proposer: proposer,
        title: title,
        description: description,
        status: status-active,
        votes-for: u0,
        votes-against: u0,
        created-at: stacks-block-height,
        voting-ends-at: (+ stacks-block-height (var-get voting-period))
      }
    )

    ;; Update proposer's stats
    (map-set stakeholders
      { stakeholder: proposer }
      (merge (unwrap-panic stakeholder-info)
             { proposals-created: (+ (get proposals-created (unwrap-panic stakeholder-info)) u1) })
    )

    ;; Increment proposal ID nonce
    (var-set proposal-id-nonce new-proposal-id)

    (ok new-proposal-id)
  )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
  (let
    (
      (voter tx-sender)
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (stakeholder-info (unwrap! (map-get? stakeholders { stakeholder: voter }) err-unauthorized))
      (vote-weight (get stake stakeholder-info))
      (existing-vote (map-get? votes { proposal-id: proposal-id, voter: voter }))
    )
    ;; Check if voting is still open
    (asserts! (< stacks-block-height (get voting-ends-at proposal)) err-proposal-closed)
    (asserts! (is-eq (get status proposal) status-active) err-invalid-status)

    ;; Check if already voted
    (asserts! (is-none existing-vote) err-already-voted)

    ;; Record the vote
    (map-set votes
      { proposal-id: proposal-id, voter: voter }
      { vote: vote-for, weight: vote-weight }
    )

    ;; Update proposal vote counts
    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal
        {
          votes-for: (if vote-for
                        (+ (get votes-for proposal) vote-weight)
                        (get votes-for proposal)),
          votes-against: (if vote-for
                            (get votes-against proposal)
                            (+ (get votes-against proposal) vote-weight))
        }
      )
    )

    (ok true)
  )
)

;; Add a comment to a proposal
(define-public (add-comment (proposal-id uint) (comment (string-utf8 280)))
  (let
    (
      (commenter tx-sender)
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (comment-count-data (default-to { count: u0 }
                                       (map-get? proposal-comment-count { proposal-id: proposal-id })))
      (new-comment-id (+ (get count comment-count-data) u1))
    )
    ;; Verify stakeholder
    (asserts! (is-some (map-get? stakeholders { stakeholder: commenter })) err-unauthorized)

    ;; Add comment
    (map-set proposal-comments
      { proposal-id: proposal-id, comment-id: new-comment-id }
      {
        commenter: commenter,
        comment: comment,
        timestamp: stacks-block-height
      }
    )

    ;; Update comment count
    (map-set proposal-comment-count
      { proposal-id: proposal-id }
      { count: new-comment-id }
    )

    (ok new-comment-id)
  )
)

;; Update proposal status (owner or proposer only)
(define-public (update-proposal-status (proposal-id uint) (new-status uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (caller tx-sender)
    )
    ;; Check authorization
    (asserts! (or (is-eq caller contract-owner)
                  (is-eq caller (get proposer proposal)))
              err-unauthorized)

    ;; Validate status
    (asserts! (<= new-status status-rejected) err-invalid-status)

    ;; Update status
    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal { status: new-status })
    )

    (ok true)
  )
)

;; Finalize voting and determine outcome
(define-public (finalize-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (votes-for (get votes-for proposal))
      (votes-against (get votes-against proposal))
    )
    ;; Check if voting period has ended
    (asserts! (>= stacks-block-height (get voting-ends-at proposal)) err-proposal-closed)
    (asserts! (is-eq (get status proposal) status-active) err-invalid-status)

    ;; Determine outcome and update status
    (let
      (
        (new-status (if (> votes-for votes-against) status-approved status-rejected))
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { status: new-status })
      )

      (ok new-status)
    )
  )
)

;; Update voting period (owner only)
(define-public (set-voting-period (new-period uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set voting-period new-period))
  )
)

;; Read-only Functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (ok (map-get? proposals { proposal-id: proposal-id }))
)

;; Get stakeholder info
(define-read-only (get-stakeholder (stakeholder principal))
  (ok (map-get? stakeholders { stakeholder: stakeholder }))
)

;; Get vote details
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (ok (map-get? votes { proposal-id: proposal-id, voter: voter }))
)

;; Get comment
(define-read-only (get-comment (proposal-id uint) (comment-id uint))
  (ok (map-get? proposal-comments { proposal-id: proposal-id, comment-id: comment-id }))
)

;; Get comment count for a proposal
(define-read-only (get-comment-count (proposal-id uint))
  (ok (default-to { count: u0 } (map-get? proposal-comment-count { proposal-id: proposal-id })))
)

;; Get current proposal ID nonce
(define-read-only (get-proposal-count)
  (ok (var-get proposal-id-nonce))
)

;; Get voting period
(define-read-only (get-voting-period)
  (ok (var-get voting-period))
)

;; Check if proposal voting is open
(define-read-only (is-voting-open (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal (ok (and (< stacks-block-height (get voting-ends-at proposal))
                      (is-eq (get status proposal) status-active)))
    (err err-not-found)
  )
)

;; Get proposal vote results
(define-read-only (get-vote-results (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal (ok {
      votes-for: (get votes-for proposal),
      votes-against: (get votes-against proposal),
      total-votes: (+ (get votes-for proposal) (get votes-against proposal))
    })
    (err err-not-found)
  )
)

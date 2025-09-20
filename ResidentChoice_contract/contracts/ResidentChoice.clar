
;; title: ResidentChoice
;; version: 1.0.0
;; summary: A transparent voting system for community improvement projects and local initiatives
;; description: This contract allows residents to propose community projects, vote on them,
;;              and track the implementation status with full transparency

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u101))
(define-constant ERR_VOTING_ENDED (err u102))
(define-constant ERR_ALREADY_VOTED (err u103))
(define-constant ERR_VOTING_NOT_ENDED (err u104))
(define-constant ERR_PROPOSAL_ALREADY_EXISTS (err u105))
(define-constant ERR_INVALID_VOTE (err u106))

;; Voting duration in blocks (approximately 7 days assuming 10-minute blocks)
(define-constant VOTING_DURATION u1008)

;; data vars
(define-data-var proposal-counter uint u0)

;; data maps
;; Proposals mapping
(define-map proposals
  { proposal-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposer: principal,
    votes-for: uint,
    votes-against: uint,
    start-block: uint,
    end-block: uint,
    status: (string-ascii 20), ;; "active", "passed", "failed", "executed"
    execution-block: (optional uint)
  }
)

;; Track who voted on which proposal
(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool } ;; true for yes, false for no
)

;; Authorized voters (residents)
(define-map authorized-voters
  { voter: principal }
  { authorized: bool }
)

;; public functions

;; Initialize contract - authorize the deployer as first voter and admin
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (map-set authorized-voters { voter: CONTRACT_OWNER } { authorized: true })
    (ok true)
  )
)

;; Authorize a new voter (only contract owner can do this)
(define-public (authorize-voter (voter principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (map-set authorized-voters { voter: voter } { authorized: true })
    (ok true)
  )
)

;; Revoke voter authorization (only contract owner can do this)
(define-public (revoke-voter (voter principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (map-set authorized-voters { voter: voter } { authorized: false })
    (ok true)
  )
)

;; Create a new proposal
(define-public (create-proposal (title (string-ascii 100)) (description (string-ascii 500)))
  (let (
    (proposal-id (+ (var-get proposal-counter) u1))
    (start-block block-height)
    (end-block (+ block-height VOTING_DURATION))
  )
    (asserts! (is-authorized-voter tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-none (map-get? proposals { proposal-id: proposal-id })) ERR_PROPOSAL_ALREADY_EXISTS)

    (map-set proposals
      { proposal-id: proposal-id }
      {
        title: title,
        description: description,
        proposer: tx-sender,
        votes-for: u0,
        votes-against: u0,
        start-block: start-block,
        end-block: end-block,
        status: "active",
        execution-block: none
      }
    )

    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

;; Vote on a proposal
(define-public (vote (proposal-id uint) (vote-yes bool))
  (let (
    (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
    (voter tx-sender)
  )
    (asserts! (is-authorized-voter voter) ERR_UNAUTHORIZED)
    (asserts! (<= block-height (get end-block proposal)) ERR_VOTING_ENDED)
    (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: voter })) ERR_ALREADY_VOTED)

    ;; Record the vote
    (map-set votes { proposal-id: proposal-id, voter: voter } { vote: vote-yes })

    ;; Update vote counts
    (if vote-yes
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-for: (+ (get votes-for proposal) u1) })
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-against: (+ (get votes-against proposal) u1) })
      )
    )

    (ok true)
  )
)

;; Finalize a proposal (mark as passed or failed)
(define-public (finalize-proposal (proposal-id uint))
  (let (
    (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
  )
    (asserts! (> block-height (get end-block proposal)) ERR_VOTING_NOT_ENDED)
    (asserts! (is-eq (get status proposal) "active") ERR_VOTING_NOT_ENDED)

    (let (
      (votes-for (get votes-for proposal))
      (votes-against (get votes-against proposal))
      (new-status (if (> votes-for votes-against) "passed" "failed"))
    )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { status: new-status })
      )
      (ok new-status)
    )
  )
)

;; Mark a proposal as executed (only contract owner)
(define-public (mark-executed (proposal-id uint))
  (let (
    (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status proposal) "passed") ERR_INVALID_VOTE)

    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal {
        status: "executed",
        execution-block: (some block-height)
      })
    )
    (ok true)
  )
)

;; read only functions

;; Check if a principal is an authorized voter
(define-read-only (is-authorized-voter (voter principal))
  (default-to false (get authorized (map-get? authorized-voters { voter: voter })))
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

;; Get current proposal counter
(define-read-only (get-proposal-count)
  (var-get proposal-counter)
)

;; Check if a voter has voted on a specific proposal
(define-read-only (has-voted (proposal-id uint) (voter principal))
  (is-some (map-get? votes { proposal-id: proposal-id, voter: voter }))
)

;; Get vote details for a specific voter and proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get voting results for a proposal
(define-read-only (get-voting-results (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal (ok {
      votes-for: (get votes-for proposal),
      votes-against: (get votes-against proposal),
      status: (get status proposal),
      end-block: (get end-block proposal),
      current-block: block-height
    })
    ERR_PROPOSAL_NOT_FOUND
  )
)

;; Check if voting is still active for a proposal
(define-read-only (is-voting-active (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal (and
      (is-eq (get status proposal) "active")
      (<= block-height (get end-block proposal))
    )
    false
  )
)

;; private functions
;;

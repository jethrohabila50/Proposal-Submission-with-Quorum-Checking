(define-constant contract-owner tx-sender)

(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-VOTED (err u102))
(define-constant ERR-VOTING-ENDED (err u103))
(define-constant ERR-INVALID-VOTE (err u104))
(define-constant ERR-QUORUM-NOT-MET (err u105))
(define-constant ERR-PROPOSAL-ACTIVE (err u106))
(define-constant ERR-INSUFFICIENT-STAKE (err u107))
(define-constant ERR-NO-VOTE-TO-MODIFY (err u108))
(define-constant ERR-SAME-VOTE (err u109))

(define-data-var proposal-counter uint u0)
(define-data-var min-proposal-stake uint u1000000)
(define-data-var voting-period uint u1440)
(define-data-var quorum-threshold uint u20)
(define-data-var min-approval-threshold uint u51)

(define-map proposals 
  uint 
  {
    proposer: principal,
    title: (string-utf8 256),
    description: (string-utf8 1024),
    start-block: uint,
    end-block: uint,
    votes-for: uint,
    votes-against: uint,
    total-votes: uint,
    status: (string-ascii 16),
    stake-amount: uint
  })

(define-map votes 
  {proposal-id: uint, voter: principal}
  {vote: bool, voting-power: uint, block-height: uint})

(define-map member-voting-power 
  principal 
  uint)

(define-map proposal-stakes
  {proposal-id: uint, staker: principal}
  uint)

(define-map voting-delegations
  {delegator: principal, delegate: principal}
  {amount: uint, expiry-block: uint})

(define-constant ERR-DELEGATION-EXPIRED (err u110))
(define-constant ERR-INVALID-DELEGATION-PERIOD (err u111))
(define-constant ERR-SELF-DELEGATION (err u112))

(define-constant ERR-EMPTY-COMMENT (err u113))
(define-constant ERR-TIMELOCK-ACTIVE (err u114))

(define-data-var execution-delay uint u144)
(define-map proposal-timelocks uint uint)

(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id))

(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes {proposal-id: proposal-id, voter: voter}))

(define-read-only (get-voting-power (member principal))
  (default-to u0 (map-get? member-voting-power member)))

(define-read-only (get-proposal-count)
  (var-get proposal-counter))

(define-read-only (get-governance-parameters)
  {
    min-proposal-stake: (var-get min-proposal-stake),
    voting-period: (var-get voting-period),
    quorum-threshold: (var-get quorum-threshold),
    min-approval-threshold: (var-get min-approval-threshold)
  })

(define-read-only (calculate-quorum-requirement (eligible-voters uint))
  (/ (* eligible-voters (var-get quorum-threshold)) u100))

(define-data-var total-eligible-voters uint u1)

(define-read-only (get-total-eligible-voters)
  (var-get total-eligible-voters))



(define-read-only (is-proposal-active (proposal-id uint))
  (match (get-proposal proposal-id)
    proposal-data 
      (and 
        (is-eq (get status proposal-data) "active")
        (<= stacks-block-height (get end-block proposal-data)))
    false))

(define-read-only (has-quorum-been-met (proposal-id uint))
  (match (get-proposal proposal-id)
    proposal-data
      (let 
        (
          (total-votes (get total-votes proposal-data))
          (total-eligible (get-total-eligible-voters))
          (required-quorum (calculate-quorum-requirement total-eligible))
        )
        (>= total-votes required-quorum))
    false))

(define-read-only (is-proposal-approved (proposal-id uint))
  (match (get-proposal proposal-id)
    proposal-data
      (let 
        (
          (votes-for (get votes-for proposal-data))
          (total-votes (get total-votes proposal-data))
          (approval-threshold (var-get min-approval-threshold))
        )
        (and 
          (> total-votes u0)
          (>= (/ (* votes-for u100) total-votes) approval-threshold)))
    false))

(define-public (set-voting-power (member principal) (power uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) ERR-NOT-AUTHORIZED)
    (let ((old-power (get-voting-power member)))
      (map-set member-voting-power member power)
      (if (and (is-eq old-power u0) (> power u0))
        (var-set total-eligible-voters (+ (var-get total-eligible-voters) u1))
        (if (and (> old-power u0) (is-eq power u0))
          (var-set total-eligible-voters (- (var-get total-eligible-voters) u1))
          true))
      (ok true))))

(define-public (update-governance-parameters 
  (new-min-stake uint)
  (new-voting-period uint) 
  (new-quorum-threshold uint)
  (new-approval-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (<= new-quorum-threshold u100) ERR-INVALID-VOTE)
    (asserts! (<= new-approval-threshold u100) ERR-INVALID-VOTE)
    (asserts! (> new-voting-period u0) ERR-INVALID-VOTE)
    (var-set min-proposal-stake new-min-stake)
    (var-set voting-period new-voting-period)
    (var-set quorum-threshold new-quorum-threshold)
    (var-set min-approval-threshold new-approval-threshold)
    (ok true)))

(define-public (submit-proposal 
  (title (string-utf8 256))
  (description (string-utf8 1024)))
  (let 
    (
      (proposal-id (+ (var-get proposal-counter) u1))
      (voter-power (get-voting-power tx-sender))
      (required-stake (var-get min-proposal-stake))
      (end-block (+ stacks-block-height (var-get voting-period)))
    )
    (asserts! (> voter-power u0) ERR-NOT-AUTHORIZED)
    (asserts! (>= voter-power required-stake) ERR-INSUFFICIENT-STAKE)
    
    (map-set proposals proposal-id
      {
        proposer: tx-sender,
        title: title,
        description: description,
        start-block: stacks-block-height,
        end-block: end-block,
        votes-for: u0,
        votes-against: u0,
        total-votes: u0,
        status: "active",
        stake-amount: required-stake
      })
    
    (map-set proposal-stakes 
      {proposal-id: proposal-id, staker: tx-sender}
      required-stake)
    
    (var-set proposal-counter proposal-id)
    (ok proposal-id)))

(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
  (let 
    (
      (voter-power (get-voting-power tx-sender))
      (existing-vote (get-vote proposal-id tx-sender))
    )
    (asserts! (> voter-power u0) ERR-NOT-AUTHORIZED)
    (asserts! (is-none existing-vote) ERR-ALREADY-VOTED)
    (asserts! (is-proposal-active proposal-id) ERR-VOTING-ENDED)
    
    (match (get-proposal proposal-id)
      proposal-data
        (let 
          (
            (new-votes-for (if vote-for (+ (get votes-for proposal-data) voter-power) (get votes-for proposal-data)))
            (new-votes-against (if vote-for (get votes-against proposal-data) (+ (get votes-against proposal-data) voter-power)))
            (new-total-votes (+ (get total-votes proposal-data) voter-power))
          )
          (map-set votes 
            {proposal-id: proposal-id, voter: tx-sender}
            {vote: vote-for, voting-power: voter-power, block-height: stacks-block-height})
          
          (map-set proposals proposal-id
            (merge proposal-data 
              {
                votes-for: new-votes-for,
                votes-against: new-votes-against,
                total-votes: new-total-votes
              }))
          (ok true))
      ERR-PROPOSAL-NOT-FOUND)))

(define-public (change-vote (proposal-id uint) (new-vote-for bool))
  (let 
    (
      (voter-power (get-voting-power tx-sender))
      (existing-vote (get-vote proposal-id tx-sender))
    )
    (asserts! (> voter-power u0) ERR-NOT-AUTHORIZED)
    (asserts! (is-some existing-vote) ERR-NO-VOTE-TO-MODIFY)
    (asserts! (is-proposal-active proposal-id) ERR-VOTING-ENDED)
    
    (let ((old-vote-data (unwrap-panic existing-vote)))
      (asserts! (not (is-eq (get vote old-vote-data) new-vote-for)) ERR-SAME-VOTE)
      
      (match (get-proposal proposal-id)
        proposal-data
          (let 
            (
              (old-vote-for (get vote old-vote-data))
              (vote-power (get voting-power old-vote-data))
              (new-votes-for (if new-vote-for 
                              (+ (get votes-for proposal-data) vote-power)
                              (- (get votes-for proposal-data) vote-power)))
              (new-votes-against (if new-vote-for 
                                  (- (get votes-against proposal-data) vote-power)
                                  (+ (get votes-against proposal-data) vote-power)))
            )
            (map-set votes 
              {proposal-id: proposal-id, voter: tx-sender}
              {vote: new-vote-for, voting-power: vote-power, block-height: stacks-block-height})
            
            (map-set proposals proposal-id
              (merge proposal-data 
                {
                  votes-for: new-votes-for,
                  votes-against: new-votes-against
                }))
            (ok true))
        ERR-PROPOSAL-NOT-FOUND))))

(define-public (withdraw-vote (proposal-id uint))
  (let 
    (
      (voter-power (get-voting-power tx-sender))
      (existing-vote (get-vote proposal-id tx-sender))
    )
    (asserts! (> voter-power u0) ERR-NOT-AUTHORIZED)
    (asserts! (is-some existing-vote) ERR-NO-VOTE-TO-MODIFY)
    (asserts! (is-proposal-active proposal-id) ERR-VOTING-ENDED)
    
    (let ((old-vote-data (unwrap-panic existing-vote)))
      (match (get-proposal proposal-id)
        proposal-data
          (let 
            (
              (old-vote-for (get vote old-vote-data))
              (vote-power (get voting-power old-vote-data))
              (new-votes-for (if old-vote-for 
                              (- (get votes-for proposal-data) vote-power)
                              (get votes-for proposal-data)))
              (new-votes-against (if old-vote-for 
                                  (get votes-against proposal-data)
                                  (- (get votes-against proposal-data) vote-power)))
              (new-total-votes (- (get total-votes proposal-data) vote-power))
            )
            (map-delete votes {proposal-id: proposal-id, voter: tx-sender})
            
            (map-set proposals proposal-id
              (merge proposal-data 
                {
                  votes-for: new-votes-for,
                  votes-against: new-votes-against,
                  total-votes: new-total-votes
                }))
            (ok true))
        ERR-PROPOSAL-NOT-FOUND))))

(define-read-only (has-voted (proposal-id uint) (voter principal))
  (is-some (get-vote proposal-id voter)))

(define-read-only (can-modify-vote (proposal-id uint) (voter principal))
  (and 
    (has-voted proposal-id voter)
    (is-proposal-active proposal-id)
    (> (get-voting-power voter) u0)))

(define-public (finalize-proposal (proposal-id uint))
  (match (get-proposal proposal-id)
    proposal-data
      (let 
        (
          (current-block stacks-block-height)
          (end-block (get end-block proposal-data))
          (has-quorum (has-quorum-been-met proposal-id))
          (is-approved (is-proposal-approved proposal-id))
        )
        (asserts! (>= current-block end-block) ERR-PROPOSAL-ACTIVE)
        (asserts! (is-eq (get status proposal-data) "active") ERR-VOTING-ENDED)
        
        (let ((final-status (if (and has-quorum is-approved) "passed" "rejected")))
          (map-set proposals proposal-id
            (merge proposal-data {status: final-status}))
          (if (is-eq final-status "passed")
            (map-set proposal-timelocks proposal-id (+ stacks-block-height (var-get execution-delay)))
            true)
          (ok final-status)))
    ERR-PROPOSAL-NOT-FOUND))

(define-public (execute-proposal (proposal-id uint))
  (match (get-proposal proposal-id)
    proposal-data
      (let ((timelock-end (default-to u0 (map-get? proposal-timelocks proposal-id))))
        (asserts! (is-eq (get status proposal-data) "passed") ERR-INVALID-VOTE)
        (asserts! (>= stacks-block-height timelock-end) ERR-TIMELOCK-ACTIVE)
        (map-set proposals proposal-id
          (merge proposal-data {status: "executed"}))
        (ok true))
    ERR-PROPOSAL-NOT-FOUND))

(define-public (withdraw-proposal (proposal-id uint))
  (match (get-proposal proposal-id)
    proposal-data
      (begin
        (asserts! (is-eq tx-sender (get proposer proposal-data)) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get status proposal-data) "active") ERR-VOTING-ENDED)
        (map-set proposals proposal-id
          (merge proposal-data {status: "withdrawn"}))
        (ok true))
    ERR-PROPOSAL-NOT-FOUND))

(define-read-only (get-proposal-summary (proposal-id uint))
  (match (get-proposal proposal-id)
    proposal-data
      (ok {
        title: (get title proposal-data),
        status: (get status proposal-data),
        votes-for: (get votes-for proposal-data),
        votes-against: (get votes-against proposal-data),
        total-votes: (get total-votes proposal-data),
        quorum-met: (has-quorum-been-met proposal-id),
        approved: (is-proposal-approved proposal-id),
        blocks-remaining: (if (> (get end-block proposal-data) stacks-block-height) 
                           (- (get end-block proposal-data) stacks-block-height) 
                           u0)
      })
    ERR-PROPOSAL-NOT-FOUND))

(define-read-only (get-voter-eligibility (voter principal))
  (let ((power (get-voting-power voter)))
    {
      voting-power: power,
      eligible: (> power u0)
    }))

(define-public (delegate-voting-power (delegate principal) (amount uint))
  (let
    (
      (delegator-power (get-voting-power tx-sender))
      (delegate-power (get-voting-power delegate))
    )
    (asserts! (>= delegator-power amount) ERR-INSUFFICIENT-STAKE)
    (map-set member-voting-power tx-sender (- delegator-power amount))
    (map-set member-voting-power delegate (+ delegate-power amount))
    (ok true)))

(define-public (delegate-voting-power-timed (delegate principal) (amount uint) (duration-blocks uint))
  (let
    (
      (delegator-power (get-voting-power tx-sender))
      (expiry-block (+ stacks-block-height duration-blocks))
    )
    (asserts! (not (is-eq tx-sender delegate)) ERR-SELF-DELEGATION)
    (asserts! (> duration-blocks u0) ERR-INVALID-DELEGATION-PERIOD)
    (asserts! (>= delegator-power amount) ERR-INSUFFICIENT-STAKE)
    (asserts! (> amount u0) ERR-INSUFFICIENT-STAKE)

    (map-set voting-delegations
      {delegator: tx-sender, delegate: delegate}
      {amount: amount, expiry-block: expiry-block})

    (map-set member-voting-power tx-sender (- delegator-power amount))
    (map-set member-voting-power delegate (+ (get-voting-power delegate) amount))

    (ok {delegator: tx-sender, delegate: delegate, amount: amount, expiry-block: expiry-block})))

(define-public (reclaim-delegated-voting-power (delegate principal))
  (let
    (
      (delegation (map-get? voting-delegations {delegator: tx-sender, delegate: delegate}))
    )
    (asserts! (is-some delegation) ERR-NO-VOTE-TO-MODIFY)

    (let
      (
        (delegation-data (unwrap-panic delegation))
        (amount (get amount delegation-data))
        (expiry-block (get expiry-block delegation-data))
        (current-block stacks-block-height)
      )
      (asserts! (>= current-block expiry-block) ERR-DELEGATION-EXPIRED)

      (map-delete voting-delegations {delegator: tx-sender, delegate: delegate})

      (map-set member-voting-power tx-sender (+ (get-voting-power tx-sender) amount))
      (map-set member-voting-power delegate (- (get-voting-power delegate) amount))

      (ok {delegator: tx-sender, delegate: delegate, amount: amount, reclaimed-at-block: current-block}))))

(define-read-only (get-delegation (delegator principal) (delegate principal))
  (map-get? voting-delegations {delegator: delegator, delegate: delegate}))

(define-read-only (is-delegation-active (delegator principal) (delegate principal))
  (match (get-delegation delegator delegate)
    delegation-data
      (< stacks-block-height (get expiry-block delegation-data))
    false))

(define-map proposal-comment-counters
  uint
  uint)

(define-map proposal-comments
  {proposal-id: uint, index: uint}
  {author: principal, content: (string-utf8 512), block-height: uint})

(define-public (post-proposal-comment (proposal-id uint) (content (string-utf8 512)))
  (let
    (
      (proposal (map-get? proposals proposal-id))
      (count (default-to u0 (map-get? proposal-comment-counters proposal-id)))
    )
    (asserts! (is-some proposal) ERR-PROPOSAL-NOT-FOUND)
    (asserts! (> (len content) u0) ERR-EMPTY-COMMENT)
    (let ((index (+ count u1)))
      (map-set proposal-comments {proposal-id: proposal-id, index: index} {author: tx-sender, content: content, block-height: stacks-block-height})
      (map-set proposal-comment-counters proposal-id index)
      (ok {proposal-id: proposal-id, index: index}))))

(define-read-only (get-proposal-comment-count (proposal-id uint))
  (default-to u0 (map-get? proposal-comment-counters proposal-id)))

(define-read-only (get-proposal-comment (proposal-id uint) (index uint))
  (map-get? proposal-comments {proposal-id: proposal-id, index: index}))

(define-public (emergency-halt-proposal (proposal-id uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) ERR-NOT-AUTHORIZED)
    (match (get-proposal proposal-id)
      proposal-data
        (begin
          (map-set proposals proposal-id
            (merge proposal-data {status: "halted"}))
          (ok true))
      ERR-PROPOSAL-NOT-FOUND)))

(define-read-only (get-proposal-metrics)
  (let 
    (
      (total-proposals (var-get proposal-counter))
      (eligible-voters (get-total-eligible-voters))
    )
    {
      total-proposals: total-proposals,
      total-eligible-voters: eligible-voters,
      required-quorum: (calculate-quorum-requirement eligible-voters),
      governance-params: (get-governance-parameters)
    }))

(define-public (set-execution-delay (new-delay uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) ERR-NOT-AUTHORIZED)
    (var-set execution-delay new-delay)
    (ok true)))

(define-read-only (get-execution-delay)
  (var-get execution-delay))

(define-read-only (get-proposal-timelock (proposal-id uint))
  (map-get? proposal-timelocks proposal-id))

(define-private (batch-vote-step (entry {proposal-id: uint, vote-for: bool}) (result (response bool uint)))
  (match result
    previous-success (vote-on-proposal (get proposal-id entry) (get vote-for entry))
    previous-error result))

(define-public (batch-vote (vote-batch (list 20 {proposal-id: uint, vote-for: bool})))
  (fold batch-vote-step vote-batch (ok true)))

(map-set member-voting-power contract-owner u10000)

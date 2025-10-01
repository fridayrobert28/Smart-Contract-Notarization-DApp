(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_DELEGATION_NOT_FOUND (err u201))
(define-constant ERR_DELEGATION_EXPIRED (err u202))
(define-constant ERR_DELEGATION_EXISTS (err u203))
(define-constant ERR_INVALID_DURATION (err u204))

(define-map delegations
  { document-id: uint, delegator: principal, delegate: principal }
  {
    granted-at: uint,
    expires-at: (optional uint),
    revoked: bool,
    revoked-at: (optional uint),
    access-count: uint,
    delegation-type: (string-ascii 20)
  }
)

(define-map delegation-index
  { delegate: principal }
  { delegated-documents: (list 50 uint) }
)

(define-map revocation-log
  { document-id: uint, delegator: principal, delegate: principal, revocation-id: uint }
  {
    revoked-at: uint,
    revoked-by: principal,
    reason: (string-ascii 50)
  }
)

(define-data-var total-delegations uint u0)
(define-data-var total-revocations uint u0)

(define-public (grant-access (document-id uint) (delegate principal) (duration (optional uint)) (delegation-type (string-ascii 20)))
  (let ((delegation-key { document-id: document-id, delegator: tx-sender, delegate: delegate }))
    (asserts! (not (is-eq tx-sender delegate)) ERR_UNAUTHORIZED)
    (asserts! (is-none (map-get? delegations delegation-key)) ERR_DELEGATION_EXISTS)
    (asserts! (match duration d (> d u0) true) ERR_INVALID_DURATION)
    
    (let ((expires-at (match duration d (some (+ stacks-block-height d)) none)))
      (map-set delegations
        delegation-key
        {
          granted-at: stacks-block-height,
          expires-at: expires-at,
          revoked: false,
          revoked-at: none,
          access-count: u0,
          delegation-type: delegation-type
        }
      )
      
      (let ((current-index (default-to { delegated-documents: (list) } 
                                       (map-get? delegation-index { delegate: delegate }))))
        (map-set delegation-index
          { delegate: delegate }
          { delegated-documents: (unwrap-panic (as-max-len? (append (get delegated-documents current-index) document-id) u50)) }
        )
      )
      
      (var-set total-delegations (+ (var-get total-delegations) u1))
      (ok true)
    )
  )
)

(define-public (revoke-access (document-id uint) (delegate principal) (reason (string-ascii 50)))
  (let ((delegation-key { document-id: document-id, delegator: tx-sender, delegate: delegate })
        (delegation-info (unwrap! (map-get? delegations delegation-key) ERR_DELEGATION_NOT_FOUND)))
    (asserts! (not (get revoked delegation-info)) ERR_DELEGATION_NOT_FOUND)
    
    (map-set delegations
      delegation-key
      (merge delegation-info { revoked: true, revoked-at: (some stacks-block-height) })
    )
    
    (let ((revocation-count (var-get total-revocations)))
      (map-set revocation-log
        { document-id: document-id, delegator: tx-sender, delegate: delegate, revocation-id: revocation-count }
        {
          revoked-at: stacks-block-height,
          revoked-by: tx-sender,
          reason: reason
        }
      )
      (var-set total-revocations (+ revocation-count u1))
    )
    (ok true)
  )
)

(define-read-only (has-access (document-id uint) (delegator principal) (delegate principal))
  (match (map-get? delegations { document-id: document-id, delegator: delegator, delegate: delegate })
    delegation (and
      (not (get revoked delegation))
      (match (get expires-at delegation)
        exp (< stacks-block-height exp)
        true
      )
    )
    false
  )
)

(define-read-only (get-delegation-info (document-id uint) (delegator principal) (delegate principal))
  (map-get? delegations { document-id: document-id, delegator: delegator, delegate: delegate })
)

(define-read-only (get-delegated-documents (delegate principal))
  (map-get? delegation-index { delegate: delegate })
)

(define-read-only (get-delegation-stats)
  (ok {
    total-delegations: (var-get total-delegations),
    total-revocations: (var-get total-revocations),
    active-delegations: (- (var-get total-delegations) (var-get total-revocations))
  })
)
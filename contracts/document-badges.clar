(define-constant ERR_UNAUTHORIZED (err u300))
(define-constant ERR_DOCUMENT_NOT_FOUND (err u301))
(define-constant ERR_VERIFIER_NOT_REGISTERED (err u302))
(define-constant ERR_BADGE_ALREADY_ISSUED (err u303))
(define-constant ERR_INVALID_BADGE_LEVEL (err u304))
(define-constant ERR_INSUFFICIENT_REPUTATION (err u305))

(define-map verifiers
  { verifier: principal }
  {
    registered-at: uint,
    reputation-score: uint,
    total-verifications: uint,
    revoked-count: uint,
    verified: bool
  }
)

(define-map document-badges
  { document-id: uint, verifier: principal }
  {
    badge-level: (string-ascii 10),
    issued-at: uint,
    verification-notes: (string-ascii 100),
    revoked: bool
  }
)

(define-map badge-index
  { document-id: uint }
  { 
    badge-count: uint,
    trust-score: uint,
    verifiers: (list 20 principal)
  }
)

(define-data-var total-verifiers uint u0)
(define-data-var total-badges uint u0)

(define-private (get-badge-weight (badge-level (string-ascii 10)))
  (if (is-eq badge-level "Bronze")
    u10
    (if (is-eq badge-level "Silver")
      u25
      (if (is-eq badge-level "Gold")
        u50
        (if (is-eq badge-level "Platinum")
          u100
          u0
        )
      )
    )
  )
)

(define-private (get-required-reputation (badge-level (string-ascii 10)))
  (if (is-eq badge-level "Bronze")
    u0
    (if (is-eq badge-level "Silver")
      u50
      (if (is-eq badge-level "Gold")
        u150
        (if (is-eq badge-level "Platinum")
          u300
          u0
        )
      )
    )
  )
)

(define-public (register-verifier)
  (let ((verifier-key { verifier: tx-sender }))
    (asserts! (is-none (map-get? verifiers verifier-key)) ERR_UNAUTHORIZED)
    (map-set verifiers
      verifier-key
      {
        registered-at: stacks-block-height,
        reputation-score: u0,
        total-verifications: u0,
        revoked-count: u0,
        verified: true
      }
    )
    (var-set total-verifiers (+ (var-get total-verifiers) u1))
    (ok true)
  )
)

(define-public (issue-badge (document-id uint) (badge-level (string-ascii 10)) (notes (string-ascii 100)))
  (let ((verifier-info (unwrap! (map-get? verifiers { verifier: tx-sender }) ERR_VERIFIER_NOT_REGISTERED))
        (badge-key { document-id: document-id, verifier: tx-sender }))
    (asserts! (get verified verifier-info) ERR_UNAUTHORIZED)
    (asserts! (is-none (map-get? document-badges badge-key)) ERR_BADGE_ALREADY_ISSUED)
    (asserts! (> (get-badge-weight badge-level) u0) ERR_INVALID_BADGE_LEVEL)
    (asserts! (>= (get reputation-score verifier-info) (get-required-reputation badge-level)) ERR_INSUFFICIENT_REPUTATION)
    
    (map-set document-badges
      badge-key
      {
        badge-level: badge-level,
        issued-at: stacks-block-height,
        verification-notes: notes,
        revoked: false
      }
    )
    
    (let ((current-index (default-to { badge-count: u0, trust-score: u0, verifiers: (list) }
                                     (map-get? badge-index { document-id: document-id })))
          (new-trust-score (+ (get trust-score current-index) (get-badge-weight badge-level))))
      (map-set badge-index
        { document-id: document-id }
        {
          badge-count: (+ (get badge-count current-index) u1),
          trust-score: new-trust-score,
          verifiers: (unwrap-panic (as-max-len? (append (get verifiers current-index) tx-sender) u20))
        }
      )
    )
    
    (map-set verifiers
      { verifier: tx-sender }
      (merge verifier-info {
        total-verifications: (+ (get total-verifications verifier-info) u1),
        reputation-score: (+ (get reputation-score verifier-info) (get-badge-weight badge-level))
      })
    )
    
    (var-set total-badges (+ (var-get total-badges) u1))
    (ok true)
  )
)

(define-public (revoke-badge (document-id uint) (verifier principal))
  (let ((badge-info (unwrap! (map-get? document-badges { document-id: document-id, verifier: verifier }) ERR_DOCUMENT_NOT_FOUND))
        (verifier-info (unwrap! (map-get? verifiers { verifier: verifier }) ERR_VERIFIER_NOT_REGISTERED)))
    (asserts! (is-eq tx-sender verifier) ERR_UNAUTHORIZED)
    (asserts! (not (get revoked badge-info)) ERR_DOCUMENT_NOT_FOUND)
    
    (map-set document-badges
      { document-id: document-id, verifier: verifier }
      (merge badge-info { revoked: true })
    )
    
    (map-set verifiers
      { verifier: verifier }
      (merge verifier-info { revoked-count: (+ (get revoked-count verifier-info) u1) })
    )
    
    (ok true)
  )
)

(define-read-only (get-document-trust-score (document-id uint))
  (map-get? badge-index { document-id: document-id })
)

(define-read-only (get-badge-info (document-id uint) (verifier principal))
  (map-get? document-badges { document-id: document-id, verifier: verifier })
)

(define-read-only (get-verifier-profile (verifier principal))
  (map-get? verifiers { verifier: verifier })
)

(define-read-only (get-system-stats)
  (ok {
    total-verifiers: (var-get total-verifiers),
    total-badges: (var-get total-badges)
  })
)

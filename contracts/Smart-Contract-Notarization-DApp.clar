(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_DOCUMENT_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_SIGNED (err u102))
(define-constant ERR_INVALID_PARTY (err u103))
(define-constant ERR_DOCUMENT_ALREADY_NOTARIZED (err u104))
(define-constant ERR_BOTH_PARTIES_MUST_SIGN (err u105))

(define-constant ERR_DOCUMENT_EXPIRED (err u106))
(define-constant ERR_INVALID_EXPIRATION (err u107))
(define-constant ERR_RENEWAL_NOT_ALLOWED (err u108))

(define-constant ERR_VERSION_NOT_FOUND (err u109))
(define-constant ERR_INVALID_VERSION (err u110))
(define-constant ERR_VERSION_LOCKED (err u111))


(define-map documents
  { document-id: uint }
  { 
    hash: (buff 32),
    title: (string-ascii 100),
    party-a: principal,
    party-b: principal,
    party-a-signed: bool,
    party-b-signed: bool,
    created-at: uint,
    notarized-at: (optional uint),
    notarized: bool
  }
)

(define-map document-signatures
  { document-id: uint, signer: principal }
  {
    signature-hash: (buff 32),
    signed-at: uint
  }
)

(define-data-var next-document-id uint u1)

(define-public (create-document (hash (buff 32)) (title (string-ascii 100)) (party-a principal) (party-b principal))
  (let ((document-id (var-get next-document-id)))
    (asserts! (not (is-eq party-a party-b)) ERR_INVALID_PARTY)
    (map-set documents
      { document-id: document-id }
      {
        hash: hash,
        title: title,
        party-a: party-a,
        party-b: party-b,
        party-a-signed: false,
        party-b-signed: false,
        created-at: stacks-block-height,
        notarized-at: none,
        notarized: false
      }
    )
    (var-set next-document-id (+ document-id u1))
    (ok document-id)
  )
)

(define-public (sign-document (document-id uint) (signature-hash (buff 32)))
  (let ((document (unwrap! (map-get? documents { document-id: document-id }) ERR_DOCUMENT_NOT_FOUND)))
    (asserts! (not (get notarized document)) ERR_DOCUMENT_ALREADY_NOTARIZED)
    (asserts! (or (is-eq tx-sender (get party-a document)) (is-eq tx-sender (get party-b document))) ERR_UNAUTHORIZED)
    (asserts! (is-none (map-get? document-signatures { document-id: document-id, signer: tx-sender })) ERR_ALREADY_SIGNED)
    
    (map-set document-signatures
      { document-id: document-id, signer: tx-sender }
      {
        signature-hash: signature-hash,
        signed-at: stacks-block-height
      }
    )
    
    (let ((updated-document
      (if (is-eq tx-sender (get party-a document))
        (merge document { party-a-signed: true })
        (merge document { party-b-signed: true })
      )
    ))
      (map-set documents { document-id: document-id } updated-document)
      (ok true)
    )
  )
)

(define-public (notarize-document (document-id uint))
  (let ((document (unwrap! (map-get? documents { document-id: document-id }) ERR_DOCUMENT_NOT_FOUND)))
    (asserts! (not (get notarized document)) ERR_DOCUMENT_ALREADY_NOTARIZED)
    (asserts! (and (get party-a-signed document) (get party-b-signed document)) ERR_BOTH_PARTIES_MUST_SIGN)
    
    (map-set documents
      { document-id: document-id }
      (merge document {
        notarized: true,
        notarized-at: (some stacks-block-height)
      })
    )
    (ok true)
  )
)

(define-read-only (get-document (document-id uint))
  (map-get? documents { document-id: document-id })
)

(define-read-only (get-signature (document-id uint) (signer principal))
  (map-get? document-signatures { document-id: document-id, signer: signer })
)

(define-read-only (verify-document-hash (document-id uint) (provided-hash (buff 32)))
  (match (map-get? documents { document-id: document-id })
    document (is-eq (get hash document) provided-hash)
    false
  )
)

(define-read-only (is-document-notarized (document-id uint))
  (match (map-get? documents { document-id: document-id })
    document (get notarized document)
    false
  )
)

(define-read-only (get-document-parties (document-id uint))
  (match (map-get? documents { document-id: document-id })
    document (some {
      party-a: (get party-a document),
      party-b: (get party-b document)
    })
    none
  )
)

(define-read-only (get-signature-status (document-id uint))
  (match (map-get? documents { document-id: document-id })
    document (some {
      party-a-signed: (get party-a-signed document),
      party-b-signed: (get party-b-signed document),
      both-signed: (and (get party-a-signed document) (get party-b-signed document))
    })
    none
  )
)

(define-read-only (get-document-timeline (document-id uint))
  (match (map-get? documents { document-id: document-id })
    document (some {
      created-at: (get created-at document),
      notarized-at: (get notarized-at document),
      is-notarized: (get notarized document)
    })
    none
  )
)

(define-read-only (get-next-document-id)
  (var-get next-document-id)
)

(define-read-only (get-document-count)
  (- (var-get next-document-id) u1)
)

(define-public (update-document-title (document-id uint) (new-title (string-ascii 100)))
  (let ((document (unwrap! (map-get? documents { document-id: document-id }) ERR_DOCUMENT_NOT_FOUND)))
    (asserts! (or (is-eq tx-sender (get party-a document)) (is-eq tx-sender (get party-b document))) ERR_UNAUTHORIZED)
    (asserts! (not (get notarized document)) ERR_DOCUMENT_ALREADY_NOTARIZED)
    
    (map-set documents
      { document-id: document-id }
      (merge document { title: new-title })
    )
    (ok true)
  )
)

(define-read-only (get-documents-by-party (party principal))
  (get results (fold check-party-document (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20 u21 u22 u23 u24 u25 u26 u27 u28 u29 u30 u31 u32 u33 u34 u35 u36 u37 u38 u39 u40 u41 u42 u43 u44 u45 u46 u47 u48 u49 u50 u51 u52 u53 u54 u55 u56 u57 u58 u59 u60 u61 u62 u63 u64 u65 u66 u67 u68 u69 u70 u71 u72 u73 u74 u75 u76 u77 u78 u79 u80 u81 u82 u83 u84 u85 u86 u87 u88 u89 u90 u91 u92 u93 u94 u95 u96 u97 u98 u99 u100) (tuple (party party) (results (list)))))
)

(define-private (check-party-document (doc-id uint) (acc (tuple (party principal) (results (list 100 uint)))))
  (let ((party (get party acc))
        (results (get results acc)))
    (match (map-get? documents { document-id: doc-id })
      document (if (or (is-eq party (get party-a document)) (is-eq party (get party-b document)))
        (tuple (party party) (results (unwrap-panic (as-max-len? (append results doc-id) u100))))
        acc
      )
      acc
    )
  )
)

(define-read-only (get-notarized-documents)
  (fold check-notarized-document (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20 u21 u22 u23 u24 u25 u26 u27 u28 u29 u30 u31 u32 u33 u34 u35 u36 u37 u38 u39 u40 u41 u42 u43 u44 u45 u46 u47 u48 u49 u50 u51 u52 u53 u54 u55 u56 u57 u58 u59 u60 u61 u62 u63 u64 u65 u66 u67 u68 u69 u70 u71 u72 u73 u74 u75 u76 u77 u78 u79 u80 u81 u82 u83 u84 u85 u86 u87 u88 u89 u90 u91 u92 u93 u94 u95 u96 u97 u98 u99 u100) (list))
)

(define-private (check-notarized-document (doc-id uint) (acc (list 100 uint)))
  (match (map-get? documents { document-id: doc-id })
    document (if (get notarized document)
      (unwrap-panic (as-max-len? (append acc doc-id) u100))
      acc
    )
    acc
  )
)

(define-map document-expiration
  { document-id: uint }
  { 
    expires-at: (optional uint),
    renewable: bool,
    renewal-period: uint,
    auto-renew: bool
  }
)

(define-map renewal-history
  { document-id: uint, renewal-count: uint }
  {
    renewed-at: uint,
    renewed-by: principal,
    previous-expiry: uint,
    new-expiry: uint
  }
)

(define-data-var global-renewal-count uint u0)

(define-public (set-document-expiration (document-id uint) (expires-at (optional uint)) (renewable bool) (renewal-period uint))
  (let ((document (unwrap! (map-get? documents { document-id: document-id }) ERR_DOCUMENT_NOT_FOUND)))
    (asserts! (or (is-eq tx-sender (get party-a document)) (is-eq tx-sender (get party-b document))) ERR_UNAUTHORIZED)
    (asserts! (not (get notarized document)) ERR_DOCUMENT_ALREADY_NOTARIZED)
    (asserts! (match expires-at exp (> exp stacks-block-height) true) ERR_INVALID_EXPIRATION)
    
    (map-set document-expiration
      { document-id: document-id }
      {
        expires-at: expires-at,
        renewable: renewable,
        renewal-period: renewal-period,
        auto-renew: false
      }
    )
    (ok true)
  )
)

(define-public (renew-document (document-id uint))
  (let ((document (unwrap! (map-get? documents { document-id: document-id }) ERR_DOCUMENT_NOT_FOUND))
        (expiry-info (unwrap! (map-get? document-expiration { document-id: document-id }) ERR_DOCUMENT_NOT_FOUND)))
    (asserts! (get notarized document) ERR_BOTH_PARTIES_MUST_SIGN)
    (asserts! (or (is-eq tx-sender (get party-a document)) (is-eq tx-sender (get party-b document))) ERR_UNAUTHORIZED)
    (asserts! (get renewable expiry-info) ERR_RENEWAL_NOT_ALLOWED)
    
    (let ((current-expiry (unwrap! (get expires-at expiry-info) ERR_INVALID_EXPIRATION))
          (renewal-period (get renewal-period expiry-info))
          (new-expiry (+ current-expiry renewal-period))
          (renewal-count (var-get global-renewal-count)))
      
      (map-set document-expiration
        { document-id: document-id }
        (merge expiry-info { expires-at: (some new-expiry) })
      )
      
      (map-set renewal-history
        { document-id: document-id, renewal-count: renewal-count }
        {
          renewed-at: stacks-block-height,
          renewed-by: tx-sender,
          previous-expiry: current-expiry,
          new-expiry: new-expiry
        }
      )
      
      (var-set global-renewal-count (+ renewal-count u1))
      (ok new-expiry)
    )
  )
)

(define-read-only (is-document-expired (document-id uint))
  (match (map-get? document-expiration { document-id: document-id })
    expiry-info (match (get expires-at expiry-info)
      expires-at (>= stacks-block-height expires-at)
      false
    )
    false
  )
)

(define-read-only (get-document-expiration-info (document-id uint))
  (map-get? document-expiration { document-id: document-id })
)

(define-read-only (get-renewal-history (document-id uint) (renewal-count uint))
  (map-get? renewal-history { document-id: document-id, renewal-count: renewal-count })
)

(define-read-only (get-expiring-documents (within-blocks uint))
  (let ((target-block (+ stacks-block-height within-blocks)))
    (fold check-expiring-document 
      (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20) 
      (tuple (target-block target-block) (results (list)))
    )
  )
)

(define-private (check-expiring-document (doc-id uint) (acc (tuple (target-block uint) (results (list 20 uint)))))
  (let ((target-block (get target-block acc))
        (results (get results acc)))
    (match (map-get? document-expiration { document-id: doc-id })
      expiry-info (match (get expires-at expiry-info)
        expires-at (if (and (<= expires-at target-block) (>= expires-at stacks-block-height))
          (tuple (target-block target-block) (results (unwrap-panic (as-max-len? (append results doc-id) u20))))
          acc
        )
        acc
      )
      acc
    )
  )
)

(define-map document-versions
  { document-id: uint, version-id: uint }
  {
    hash: (buff 32),
    title: (string-ascii 100),
    created-at: uint,
    created-by: principal,
    parent-version: (optional uint),
    is-current: bool,
    locked: bool
  }
)

(define-map version-metadata
  { document-id: uint }
  {
    current-version: uint,
    total-versions: uint,
    version-history: (list 10 uint)
  }
)

(define-public (create-document-version (document-id uint) (hash (buff 32)) (title (string-ascii 100)))
  (let ((document (unwrap! (map-get? documents { document-id: document-id }) ERR_DOCUMENT_NOT_FOUND))
        (metadata (default-to { current-version: u0, total-versions: u0, version-history: (list) }
                               (map-get? version-metadata { document-id: document-id }))))
    (asserts! (or (is-eq tx-sender (get party-a document)) (is-eq tx-sender (get party-b document))) ERR_UNAUTHORIZED)
    (asserts! (not (get notarized document)) ERR_DOCUMENT_ALREADY_NOTARIZED)
    
    (let ((new-version (+ (get total-versions metadata) u1))
          (current-version (get current-version metadata)))
      
      (if (> current-version u0)
        (map-set document-versions
          { document-id: document-id, version-id: current-version }
          (merge (unwrap-panic (map-get? document-versions { document-id: document-id, version-id: current-version }))
                 { is-current: false }))
        true)
      
      (map-set document-versions
        { document-id: document-id, version-id: new-version }
        {
          hash: hash,
          title: title,
          created-at: stacks-block-height,
          created-by: tx-sender,
          parent-version: (if (> current-version u0) (some current-version) none),
          is-current: true,
          locked: false
        })
      
      (map-set version-metadata
        { document-id: document-id }
        {
          current-version: new-version,
          total-versions: new-version,
          version-history: (unwrap-panic (as-max-len? (append (get version-history metadata) new-version) u10))
        })
      
      (ok new-version)
    )
  )
)

(define-public (rollback-to-version (document-id uint) (target-version uint))
  (let ((document (unwrap! (map-get? documents { document-id: document-id }) ERR_DOCUMENT_NOT_FOUND))
        (target (unwrap! (map-get? document-versions { document-id: document-id, version-id: target-version }) ERR_VERSION_NOT_FOUND))
        (metadata (unwrap! (map-get? version-metadata { document-id: document-id }) ERR_VERSION_NOT_FOUND)))
    (asserts! (or (is-eq tx-sender (get party-a document)) (is-eq tx-sender (get party-b document))) ERR_UNAUTHORIZED)
    (asserts! (not (get notarized document)) ERR_DOCUMENT_ALREADY_NOTARIZED)
    (asserts! (not (get locked target)) ERR_VERSION_LOCKED)
    
    (let ((current-version (get current-version metadata)))
      (map-set document-versions
        { document-id: document-id, version-id: current-version }
        (merge (unwrap-panic (map-get? document-versions { document-id: document-id, version-id: current-version }))
               { is-current: false }))
      
      (map-set document-versions
        { document-id: document-id, version-id: target-version }
        (merge target { is-current: true }))
      
      (map-set version-metadata
        { document-id: document-id }
        (merge metadata { current-version: target-version }))
      
      (ok target-version)
    )
  )
)

(define-read-only (get-document-version (document-id uint) (version-id uint))
  (map-get? document-versions { document-id: document-id, version-id: version-id })
)

(define-read-only (get-current-version (document-id uint))
  (match (map-get? version-metadata { document-id: document-id })
    metadata (map-get? document-versions { document-id: document-id, version-id: (get current-version metadata) })
    none
  )
)

(define-read-only (get-version-history (document-id uint))
  (map-get? version-metadata { document-id: document-id })
)
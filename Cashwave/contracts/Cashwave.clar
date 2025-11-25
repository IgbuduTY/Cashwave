;; Cashwave - Digital Payment Flow Management
;; A decentralized system for streamlined payment handling on Stacks

;; Constants
(define-constant operator tx-sender)
(define-constant err-operator-only (err u100))
(define-constant err-claim-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-claim-finalized (err u103))
(define-constant err-invalid-data (err u104))
(define-constant err-claim-elapsed (err u105))

;; Data Variables
(define-data-var claim-counter uint u0)

;; Claim Status Types
(define-constant status-open u0)
(define-constant status-processed u1)
(define-constant status-withdrawn u2)

;; Data Maps
(define-map claims
  { claim-id: uint }
  {
    holder: principal,
    contributor: (optional principal),
    sum: uint,
    label: (string-ascii 256),
    status: uint,
    initialized: uint,
    expiry: uint,
    processed: (optional uint),
    processor: (optional principal)
  }
)

(define-map holder-claims
  { holder: principal, claim-id: uint }
  { registered: bool }
)

(define-map contributor-claims
  { contributor: principal, claim-id: uint }
  { registered: bool }
)

;; Read-only functions

(define-read-only (query-claim (claim-id uint))
  (map-get? claims { claim-id: claim-id })
)

(define-read-only (query-claim-counter)
  (var-get claim-counter)
)

(define-read-only (is-processed (claim-id uint))
  (match (map-get? claims { claim-id: claim-id })
    claim (is-eq (get status claim) status-processed)
    false
  )
)

(define-read-only (is-elapsed (claim-id uint))
  (match (map-get? claims { claim-id: claim-id })
    claim (> stacks-block-height (get expiry claim))
    false
  )
)

;; Public functions

(define-public (submit-claim 
  (sum uint)
  (label (string-ascii 256))
  (expiry uint)
  (contributor (optional principal))
)
  (let
    (
      (claim-id (+ (var-get claim-counter) u1))
    )
    (asserts! (> sum u0) err-invalid-data)
    (asserts! (> expiry stacks-block-height) err-invalid-data)
    
    (map-set claims
      { claim-id: claim-id }
      {
        holder: tx-sender,
        contributor: contributor,
        sum: sum,
        label: label,
        status: status-open,
        initialized: stacks-block-height,
        expiry: expiry,
        processed: none,
        processor: none
      }
    )
    
    (map-set holder-claims
      { holder: tx-sender, claim-id: claim-id }
      { registered: true }
    )
    
    ;; If contributor is specified, add to their claim list
    (match contributor
      assigned-contributor (map-set contributor-claims
        { contributor: assigned-contributor, claim-id: claim-id }
        { registered: true }
      )
      true
    )
    
    (var-set claim-counter claim-id)
    (ok claim-id)
  )
)

(define-public (process-claim (claim-id uint))
  (let
    (
      (claim (unwrap! (map-get? claims { claim-id: claim-id }) err-claim-not-found))
      (sum (get sum claim))
    )
    ;; Check claim is not already processed
    (asserts! (is-eq (get status claim) status-open) err-claim-finalized)
    
    ;; Check claim is not elapsed
    (asserts! (<= stacks-block-height (get expiry claim)) err-claim-elapsed)
    
    ;; If contributor is specified, ensure only they can process
    (match (get contributor claim)
      assigned-contributor (asserts! (is-eq tx-sender assigned-contributor) err-unauthorized)
      true
    )
    
    ;; Transfer STX from processor to holder
    (try! (stx-transfer? sum tx-sender (get holder claim)))
    
    ;; Update claim status
    (map-set claims
      { claim-id: claim-id }
      (merge claim {
        status: status-processed,
        processed: (some stacks-block-height),
        processor: (some tx-sender)
      })
    )
    
    ;; Add to contributor's processed claims if not already tracked
    (map-set contributor-claims
      { contributor: tx-sender, claim-id: claim-id }
      { registered: true }
    )
    
    (ok true)
  )
)

(define-public (withdraw-claim (claim-id uint))
  (let
    (
      (claim (unwrap! (map-get? claims { claim-id: claim-id }) err-claim-not-found))
    )
    ;; Only holder can withdraw
    (asserts! (is-eq tx-sender (get holder claim)) err-unauthorized)
    
    ;; Can only withdraw open claims
    (asserts! (is-eq (get status claim) status-open) err-claim-finalized)
    
    ;; Update claim status
    (map-set claims
      { claim-id: claim-id }
      (merge claim { status: status-withdrawn })
    )
    
    (ok true)
  )
)

(define-public (extend-expiry (claim-id uint) (new-expiry uint))
  (let
    (
      (claim (unwrap! (map-get? claims { claim-id: claim-id }) err-claim-not-found))
    )
    ;; Only holder can extend
    (asserts! (is-eq tx-sender (get holder claim)) err-unauthorized)
    
    ;; Can only extend open claims
    (asserts! (is-eq (get status claim) status-open) err-claim-finalized)
    
    ;; New expiry must be in the future
    (asserts! (> new-expiry stacks-block-height) err-invalid-data)
    
    ;; Update expiry
    (map-set claims
      { claim-id: claim-id }
      (merge claim { expiry: new-expiry })
    )
    
    (ok true)
  )
)
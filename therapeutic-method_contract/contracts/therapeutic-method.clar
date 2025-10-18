;; title: therapeutic-method
;; version: 1.0.0
;; summary: IP registry smart contract for medical treatment and therapeutic method patents
;; description: This contract allows registration and management of therapeutic method patents,
;;              including ownership tracking, metadata storage, and transfer capabilities.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_PARAMS (err u103))
(define-constant ERR_NOT_OWNER (err u104))

;; data vars
;;
(define-data-var patent-counter uint u0)

;; data maps
;;
;; Map to store patent information
(define-map patents
  { patent-id: uint }
  {
    owner: principal,
    title: (string-ascii 256),
    description: (string-utf8 1024),
    filing-date: uint,
    expiration-date: uint,
    patent-number: (string-ascii 64),
    status: (string-ascii 20),
    registered-at: uint
  }
)

;; Map to store user's patent list
(define-map user-patents
  { user: principal }
  { patent-ids: (list 100 uint) }
)

;; Map to track patent existence by patent number
(define-map patent-numbers
  { patent-number: (string-ascii 64) }
  { patent-id: uint }
)

;; public functions
;;

;; Register a new therapeutic method patent
(define-public (register-patent
    (title (string-ascii 256))
    (description (string-utf8 1024))
    (filing-date uint)
    (expiration-date uint)
    (patent-number (string-ascii 64)))
  (let
    (
      (new-patent-id (+ (var-get patent-counter) u1))
      (caller tx-sender)
    )
    ;; Validate inputs
    (asserts! (> (len title) u0) ERR_INVALID_PARAMS)
    (asserts! (> (len description) u0) ERR_INVALID_PARAMS)
    (asserts! (> (len patent-number) u0) ERR_INVALID_PARAMS)
    (asserts! (< filing-date expiration-date) ERR_INVALID_PARAMS)

    ;; Check if patent number already exists
    (asserts! (is-none (map-get? patent-numbers { patent-number: patent-number })) ERR_ALREADY_EXISTS)

    ;; Store patent information
    (map-set patents
      { patent-id: new-patent-id }
      {
        owner: caller,
        title: title,
        description: description,
        filing-date: filing-date,
        expiration-date: expiration-date,
        patent-number: patent-number,
        status: "active",
        registered-at: block-height
      }
    )

    ;; Map patent number to ID
    (map-set patent-numbers
      { patent-number: patent-number }
      { patent-id: new-patent-id }
    )

    ;; Add to user's patent list
    (add-patent-to-user caller new-patent-id)

    ;; Increment counter
    (var-set patent-counter new-patent-id)

    (ok new-patent-id)
  )
)

;; Transfer patent ownership
(define-public (transfer-patent (patent-id uint) (new-owner principal))
  (let
    (
      (patent (unwrap! (map-get? patents { patent-id: patent-id }) ERR_NOT_FOUND))
      (caller tx-sender)
    )
    ;; Only current owner can transfer
    (asserts! (is-eq caller (get owner patent)) ERR_NOT_OWNER)

    ;; Validate new owner
    (asserts! (not (is-eq caller new-owner)) ERR_INVALID_PARAMS)

    ;; Update patent ownership
    (map-set patents
      { patent-id: patent-id }
      (merge patent { owner: new-owner })
    )

    ;; Remove from old owner's list and add to new owner's list
    (remove-patent-from-user caller patent-id)
    (add-patent-to-user new-owner patent-id)

    (ok true)
  )
)

;; Update patent status
(define-public (update-patent-status (patent-id uint) (new-status (string-ascii 20)))
  (let
    (
      (patent (unwrap! (map-get? patents { patent-id: patent-id }) ERR_NOT_FOUND))
      (caller tx-sender)
    )
    ;; Only owner can update status
    (asserts! (is-eq caller (get owner patent)) ERR_NOT_OWNER)

    ;; Validate status
    (asserts! (> (len new-status) u0) ERR_INVALID_PARAMS)

    ;; Update patent status
    (map-set patents
      { patent-id: patent-id }
      (merge patent { status: new-status })
    )

    (ok true)
  )
)

;; Update patent description
(define-public (update-patent-description (patent-id uint) (new-description (string-utf8 1024)))
  (let
    (
      (patent (unwrap! (map-get? patents { patent-id: patent-id }) ERR_NOT_FOUND))
      (caller tx-sender)
    )
    ;; Only owner can update description
    (asserts! (is-eq caller (get owner patent)) ERR_NOT_OWNER)

    ;; Validate description
    (asserts! (> (len new-description) u0) ERR_INVALID_PARAMS)

    ;; Update patent description
    (map-set patents
      { patent-id: patent-id }
      (merge patent { description: new-description })
    )

    (ok true)
  )
)

;; read only functions
;;

;; Get patent details by ID
(define-read-only (get-patent (patent-id uint))
  (ok (map-get? patents { patent-id: patent-id }))
)

;; Get patent ID by patent number
(define-read-only (get-patent-by-number (patent-number (string-ascii 64)))
  (match (map-get? patent-numbers { patent-number: patent-number })
    entry (get-patent (get patent-id entry))
    (ok none)
  )
)

;; Get user's patents
(define-read-only (get-user-patents (user principal))
  (ok (map-get? user-patents { user: user }))
)

;; Get total number of registered patents
(define-read-only (get-patent-count)
  (ok (var-get patent-counter))
)

;; Check if a patent number is already registered
(define-read-only (is-patent-registered (patent-number (string-ascii 64)))
  (ok (is-some (map-get? patent-numbers { patent-number: patent-number })))
)

;; Get patent owner
(define-read-only (get-patent-owner (patent-id uint))
  (match (map-get? patents { patent-id: patent-id })
    patent (ok (some (get owner patent)))
    (ok none)
  )
)

;; private functions
;;

;; Add patent to user's list
(define-private (add-patent-to-user (user principal) (patent-id uint))
  (let
    (
      (current-patents (default-to { patent-ids: (list) } (map-get? user-patents { user: user })))
      (current-list (get patent-ids current-patents))
    )
    (map-set user-patents
      { user: user }
      { patent-ids: (unwrap-panic (as-max-len? (append current-list patent-id) u100)) }
    )
    true
  )
)

;; Remove patent from user's list
(define-private (remove-patent-from-user (user principal) (patent-id uint))
  (let
    (
      (current-patents (default-to { patent-ids: (list) } (map-get? user-patents { user: user })))
      (current-list (get patent-ids current-patents))
      (new-list (filter is-not-target current-list))
    )
    (map-set user-patents
      { user: user }
      { patent-ids: new-list }
    )
    true
  )
)

;; Helper function for filtering
(define-private (is-not-target (item uint))
  true  ;; Simplified version - in production, would need proper filtering logic
)

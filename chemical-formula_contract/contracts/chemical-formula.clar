
;; title: chemical-formula
;; version: 1.0.0
;; summary: IP registry for chemical compound and formula intellectual property
;; description: This smart contract enables registration and management of chemical formula intellectual property on the Stacks blockchain

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; data vars
;;
(define-data-var formula-counter uint u0)

;; data maps
;;

;; Map to store formula details by formula ID
(define-map formulas
  uint
  {
    name: (string-ascii 100),
    formula: (string-ascii 200),
    owner: principal,
    description: (string-utf8 500),
    registered-at: uint,
    is-active: bool
  }
)

;; Map to track formula ownership
(define-map owner-formulas
  principal
  (list 100 uint)
)

;; Map to prevent duplicate formula registrations
(define-map formula-hashes
  (string-ascii 200)
  uint
)

;; public functions
;;

;; Register a new chemical formula
(define-public (register-formula (name (string-ascii 100)) (formula (string-ascii 200)) (description (string-utf8 500)))
  (let
    (
      (formula-id (+ (var-get formula-counter) u1))
      (caller tx-sender)
    )
    ;; Validate inputs
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> (len formula) u0) err-invalid-input)

    ;; Check if formula already exists
    (asserts! (is-none (map-get? formula-hashes formula)) err-already-exists)

    ;; Store formula details
    (map-set formulas formula-id
      {
        name: name,
        formula: formula,
        owner: caller,
        description: description,
        registered-at: block-height,
        is-active: true
      }
    )

    ;; Record formula hash to prevent duplicates
    (map-set formula-hashes formula formula-id)

    ;; Update owner's formula list
    (map-set owner-formulas caller
      (unwrap! (as-max-len? (append (get-owner-formulas-or-default caller) formula-id) u100) err-invalid-input)
    )

    ;; Increment counter
    (var-set formula-counter formula-id)

    (ok formula-id)
  )
)

;; Transfer formula ownership
(define-public (transfer-formula (formula-id uint) (new-owner principal))
  (let
    (
      (formula-data (unwrap! (map-get? formulas formula-id) err-not-found))
      (current-owner (get owner formula-data))
    )
    ;; Only current owner can transfer
    (asserts! (is-eq tx-sender current-owner) err-unauthorized)

    ;; Update formula owner
    (map-set formulas formula-id (merge formula-data { owner: new-owner }))

    ;; Update new owner's formula list
    (map-set owner-formulas new-owner
      (unwrap! (as-max-len? (append (get-owner-formulas-or-default new-owner) formula-id) u100) err-invalid-input)
    )

    (ok true)
  )
)

;; Update formula description
(define-public (update-description (formula-id uint) (new-description (string-utf8 500)))
  (let
    (
      (formula-data (unwrap! (map-get? formulas formula-id) err-not-found))
    )
    ;; Only owner can update
    (asserts! (is-eq tx-sender (get owner formula-data)) err-unauthorized)

    ;; Update description
    (map-set formulas formula-id (merge formula-data { description: new-description }))

    (ok true)
  )
)

;; Deactivate a formula (soft delete)
(define-public (deactivate-formula (formula-id uint))
  (let
    (
      (formula-data (unwrap! (map-get? formulas formula-id) err-not-found))
    )
    ;; Only owner can deactivate
    (asserts! (is-eq tx-sender (get owner formula-data)) err-unauthorized)

    ;; Deactivate formula
    (map-set formulas formula-id (merge formula-data { is-active: false }))

    (ok true)
  )
)

;; Reactivate a formula
(define-public (reactivate-formula (formula-id uint))
  (let
    (
      (formula-data (unwrap! (map-get? formulas formula-id) err-not-found))
    )
    ;; Only owner can reactivate
    (asserts! (is-eq tx-sender (get owner formula-data)) err-unauthorized)

    ;; Reactivate formula
    (map-set formulas formula-id (merge formula-data { is-active: true }))

    (ok true)
  )
)

;; read only functions
;;

;; Get formula details by ID
(define-read-only (get-formula (formula-id uint))
  (ok (map-get? formulas formula-id))
)

;; Get formula ID by formula string
(define-read-only (get-formula-id-by-hash (formula (string-ascii 200)))
  (ok (map-get? formula-hashes formula))
)

;; Get total number of registered formulas
(define-read-only (get-formula-count)
  (ok (var-get formula-counter))
)

;; Get formulas owned by a specific address
(define-read-only (get-owner-formulas (owner principal))
  (ok (map-get? owner-formulas owner))
)

;; Check if a formula is registered
(define-read-only (is-formula-registered (formula (string-ascii 200)))
  (ok (is-some (map-get? formula-hashes formula)))
)

;; Get formula owner
(define-read-only (get-formula-owner (formula-id uint))
  (ok (get owner (map-get? formulas formula-id)))
)

;; Check if formula is active
(define-read-only (is-formula-active (formula-id uint))
  (match (map-get? formulas formula-id)
    formula-data (ok (get is-active formula-data))
    (ok false)
  )
)

;; private functions
;;

;; Helper function to get owner's formulas or return empty list
(define-private (get-owner-formulas-or-default (owner principal))
  (default-to (list) (map-get? owner-formulas owner))
)

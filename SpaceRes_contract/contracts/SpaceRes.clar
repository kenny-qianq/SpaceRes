;; title: SpaceRes
;; version: 1.0.0
;; summary: Space resource index for tracking asteroid mining, orbital manufacturing, and extraterrestrial extraction ventures
;; description: A comprehensive registry system for managing space resource ventures including asteroids, operations, and resource claims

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

;; Resource types
(define-constant RESOURCE-TYPE-ASTEROID u1)
(define-constant RESOURCE-TYPE-ORBITAL u2)
(define-constant RESOURCE-TYPE-EXTRATERRESTRIAL u3)

;; Operation status
(define-constant STATUS-PROPOSED u1)
(define-constant STATUS-ACTIVE u2)
(define-constant STATUS-COMPLETED u3)
(define-constant STATUS-SUSPENDED u4)

;; data vars
;;
(define-data-var venture-nonce uint u0)
(define-data-var resource-nonce uint u0)

;; data maps
;;

;; Venture registry - tracks mining/manufacturing ventures
(define-map ventures
  { venture-id: uint }
  {
    owner: principal,
    name: (string-ascii 50),
    resource-type: uint,
    location: (string-ascii 100),
    status: uint,
    start-block: uint,
    total-resources: uint
  }
)

;; Resource claims - individual resource deposits/claims
(define-map resource-claims
  { resource-id: uint }
  {
    venture-id: uint,
    resource-name: (string-ascii 50),
    quantity: uint,
    unit: (string-ascii 20),
    quality-score: uint,
    verified: bool,
    claimed-at: uint
  }
)

;; Venture ownership index
(define-map venture-ownership
  { owner: principal, venture-id: uint }
  { active: bool }
)

;; Resource extraction logs
(define-map extraction-logs
  { venture-id: uint, log-id: uint }
  {
    resource-id: uint,
    amount-extracted: uint,
    extraction-date: uint,
    operator: principal
  }
)

;; public functions
;;

;; Register a new space resource venture
(define-public (register-venture (name (string-ascii 50)) (resource-type uint) (location (string-ascii 100)))
  (let
    (
      (venture-id (+ (var-get venture-nonce) u1))
    )
    ;; Validate resource type
    (asserts! (or (is-eq resource-type RESOURCE-TYPE-ASTEROID)
                  (or (is-eq resource-type RESOURCE-TYPE-ORBITAL)
                      (is-eq resource-type RESOURCE-TYPE-EXTRATERRESTRIAL)))
              err-invalid-input)

    ;; Create venture
    (map-set ventures
      { venture-id: venture-id }
      {
        owner: tx-sender,
        name: name,
        resource-type: resource-type,
        location: location,
        status: STATUS-PROPOSED,
        start-block: block-height,
        total-resources: u0
      }
    )

    ;; Update ownership index
    (map-set venture-ownership
      { owner: tx-sender, venture-id: venture-id }
      { active: true }
    )

    ;; Increment nonce
    (var-set venture-nonce venture-id)

    (ok venture-id)
  )
)

;; Register a resource claim for a venture
(define-public (register-resource-claim
    (venture-id uint)
    (resource-name (string-ascii 50))
    (quantity uint)
    (unit (string-ascii 20))
    (quality-score uint))
  (let
    (
      (resource-id (+ (var-get resource-nonce) u1))
      (venture (unwrap! (map-get? ventures { venture-id: venture-id }) err-not-found))
    )
    ;; Only venture owner can register resources
    (asserts! (is-eq (get owner venture) tx-sender) err-unauthorized)

    ;; Validate quality score (0-100)
    (asserts! (<= quality-score u100) err-invalid-input)

    ;; Create resource claim
    (map-set resource-claims
      { resource-id: resource-id }
      {
        venture-id: venture-id,
        resource-name: resource-name,
        quantity: quantity,
        unit: unit,
        quality-score: quality-score,
        verified: false,
        claimed-at: block-height
      }
    )

    ;; Update venture total resources
    (map-set ventures
      { venture-id: venture-id }
      (merge venture { total-resources: (+ (get total-resources venture) u1) })
    )

    ;; Increment resource nonce
    (var-set resource-nonce resource-id)

    (ok resource-id)
  )
)

;; Update venture status
(define-public (update-venture-status (venture-id uint) (new-status uint))
  (let
    (
      (venture (unwrap! (map-get? ventures { venture-id: venture-id }) err-not-found))
    )
    ;; Only venture owner can update status
    (asserts! (is-eq (get owner venture) tx-sender) err-unauthorized)

    ;; Validate status
    (asserts! (or (is-eq new-status STATUS-PROPOSED)
                  (or (is-eq new-status STATUS-ACTIVE)
                      (or (is-eq new-status STATUS-COMPLETED)
                          (is-eq new-status STATUS-SUSPENDED))))
              err-invalid-input)

    ;; Update status
    (map-set ventures
      { venture-id: venture-id }
      (merge venture { status: new-status })
    )

    (ok true)
  )
)

;; Verify a resource claim (contract owner only)
(define-public (verify-resource-claim (resource-id uint))
  (let
    (
      (resource (unwrap! (map-get? resource-claims { resource-id: resource-id }) err-not-found))
    )
    ;; Only contract owner can verify
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    ;; Update verification status
    (map-set resource-claims
      { resource-id: resource-id }
      (merge resource { verified: true })
    )

    (ok true)
  )
)

;; Log resource extraction
(define-public (log-extraction
    (venture-id uint)
    (resource-id uint)
    (amount-extracted uint)
    (log-id uint))
  (let
    (
      (venture (unwrap! (map-get? ventures { venture-id: venture-id }) err-not-found))
      (resource (unwrap! (map-get? resource-claims { resource-id: resource-id }) err-not-found))
    )
    ;; Only venture owner can log extraction
    (asserts! (is-eq (get owner venture) tx-sender) err-unauthorized)

    ;; Verify resource belongs to this venture
    (asserts! (is-eq (get venture-id resource) venture-id) err-unauthorized)

    ;; Create extraction log
    (map-set extraction-logs
      { venture-id: venture-id, log-id: log-id }
      {
        resource-id: resource-id,
        amount-extracted: amount-extracted,
        extraction-date: block-height,
        operator: tx-sender
      }
    )

    (ok true)
  )
)

;; Transfer venture ownership
(define-public (transfer-venture (venture-id uint) (new-owner principal))
  (let
    (
      (venture (unwrap! (map-get? ventures { venture-id: venture-id }) err-not-found))
    )
    ;; Only current owner can transfer
    (asserts! (is-eq (get owner venture) tx-sender) err-unauthorized)

    ;; Update old owner index
    (map-set venture-ownership
      { owner: tx-sender, venture-id: venture-id }
      { active: false }
    )

    ;; Update new owner index
    (map-set venture-ownership
      { owner: new-owner, venture-id: venture-id }
      { active: true }
    )

    ;; Update venture owner
    (map-set ventures
      { venture-id: venture-id }
      (merge venture { owner: new-owner })
    )

    (ok true)
  )
)

;; read only functions
;;

;; Get venture details
(define-read-only (get-venture (venture-id uint))
  (ok (map-get? ventures { venture-id: venture-id }))
)

;; Get resource claim details
(define-read-only (get-resource-claim (resource-id uint))
  (ok (map-get? resource-claims { resource-id: resource-id }))
)

;; Get extraction log
(define-read-only (get-extraction-log (venture-id uint) (log-id uint))
  (ok (map-get? extraction-logs { venture-id: venture-id, log-id: log-id }))
)

;; Check if user owns a venture
(define-read-only (is-venture-owner (owner principal) (venture-id uint))
  (default-to false
    (get active (map-get? venture-ownership { owner: owner, venture-id: venture-id }))
  )
)

;; Get current venture nonce
(define-read-only (get-venture-nonce)
  (ok (var-get venture-nonce))
)

;; Get current resource nonce
(define-read-only (get-resource-nonce)
  (ok (var-get resource-nonce))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; private functions
;;

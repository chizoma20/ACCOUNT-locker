;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Lock & Unlock Registry (Elaborate Version)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; -------------------------
;; Ownership & Admins
;; -------------------------

(define-data-var contract-owner principal tx-sender)

(define-map admins
  { admin: principal }
  { enabled: bool }
)

;; -------------------------
;; Global Emergency Lock
;; -------------------------

(define-data-var global-lock bool false)

;; -------------------------
;; Lock Registry
;; -------------------------

(define-map lock-registry
  { user: principal }
  {
    locked: bool,
    unlock-height: (optional uint),
    reason: (optional uint)
  }
)

;; -------------------------
;; Constants
;; -------------------------

(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-ALREADY-LOCKED (err u101))
(define-constant ERR-NOT-LOCKED (err u102))
(define-constant ERR-GLOBAL-LOCK (err u103))

;; -------------------------
;; Internal Helpers
;; -------------------------

(define-private (is-owner (caller principal))
  (is-eq caller (var-get contract-owner))
)

(define-private (is-admin (caller principal))
  (or
    (is-owner caller)
    (default-to false
      (get enabled (map-get? admins { admin: caller }))
    )
  )
)

(define-private (current-lock (user principal))
  (map-get? lock-registry { user: user })
)

;; -------------------------
;; Read-Only Views
;; -------------------------

(define-read-only (is-globally-locked)
  (var-get global-lock)
)

(define-read-only (is-locked (user principal))
  (let ((entry (current-lock user)))
    (if (is-none entry)
        false
        (let (
              (locked (get locked (unwrap-panic entry)))
              (unlock-height (get unlock-height (unwrap-panic entry)))
             )
          (if (not locked)
              false
              (match unlock-height
                height (> height burn-block-height)
                true
              )
          )
        )
    )
  )
)

(define-read-only (get-lock-info (user principal))
  (current-lock user)
)

;; -------------------------
;; User Actions
;; -------------------------

(define-public (lock-self (reason (optional uint)))
  (begin
    (asserts! (not (is-locked tx-sender)) ERR-ALREADY-LOCKED)
    (map-set lock-registry
      { user: tx-sender }
      {
        locked: true,
        unlock-height: none,
        reason: reason
      }
    )
    (ok true)
  )
)

(define-public (unlock-self)
  (begin
    (asserts! (is-locked tx-sender) ERR-NOT-LOCKED)
    (map-set lock-registry
      { user: tx-sender }
      {
        locked: false,
        unlock-height: none,
        reason: none
      }
    )
    (ok true)
  )
)

;; -------------------------
;; Admin Actions
;; -------------------------

(define-public (admin-lock
  (user principal)
  (unlock-height (optional uint))
  (reason (optional uint))
)
  (begin
    (asserts! (is-admin tx-sender) ERR-UNAUTHORIZED)
    (map-set lock-registry
      { user: user }
      {
        locked: true,
        unlock-height: unlock-height,
        reason: reason
      }
    )
    (ok true)
  )
)

(define-public (admin-unlock (user principal))
  (begin
    (asserts! (is-admin tx-sender) ERR-UNAUTHORIZED)
    (map-set lock-registry
      { user: user }
      {
        locked: false,
        unlock-height: none,
        reason: none
      }
    )
    (ok true)
  )
)

;; -------------------------
;; Admin Management
;; -------------------------

(define-public (add-admin (admin principal))
  (begin
    (asserts! (is-owner tx-sender) ERR-UNAUTHORIZED)
    (map-set admins { admin: admin } { enabled: true })
    (ok true)
  )
)

(define-public (remove-admin (admin principal))
  (begin
    (asserts! (is-owner tx-sender) ERR-UNAUTHORIZED)
    (map-delete admins { admin: admin })
    (ok true)
  )
)

;; -------------------------
;; Emergency Controls
;; -------------------------

(define-public (enable-global-lock)
  (begin
    (asserts! (is-owner tx-sender) ERR-UNAUTHORIZED)
    (var-set global-lock true)
    (ok true)
  )
)

(define-public (disable-global-lock)
  (begin
    (asserts! (is-owner tx-sender) ERR-UNAUTHORIZED)
    (var-set global-lock false)
    (ok true)
  )
)

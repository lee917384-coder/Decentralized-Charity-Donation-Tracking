(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED u1)
(define-constant ERR_ALREADY_DONATED u2)
(define-constant ERR_NOT_FOUND u3)
(define-constant ERR_INSUFFICIENT_FUNDS u4)
(define-constant ERR_NOT_VERIFIED u5)
(define-constant ERR_ALREADY_ALLOCATED u6)

(define-map donations
  { donor: principal, project-id: uint }
  {
    amount: uint,
    timestamp: uint
  }
)

(define-map projects
  { project-id: uint }
  {
    charity: principal,
    goal: uint,
    funds-allocated: uint,
    funds-released: uint,
    verified: bool
  }
)

(define-data-var project-counter uint u0)
(define-data-var oracle-address principal 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Donate to a project
(define-public (donate (project-id uint) (amount uint))
  (let ((donor tx-sender)
        (project (unwrap! (map-get? projects { project-id: project-id }) (err ERR_NOT_FOUND))))
    (if (is-eq amount u0)
      (err ERR_INSUFFICIENT_FUNDS)
      (begin
        (match (map-get? donations { donor: donor, project-id: project-id })
          existing (err ERR_ALREADY_DONATED)
          (begin
            (try! (stx-transfer? amount donor (as-contract tx-sender)))
            (map-insert donations { donor: donor, project-id: project-id }
              { amount: amount, timestamp: block-height })
            (map-set projects { project-id: project-id }
              (merge project { funds-allocated: (+ (get funds-allocated project) amount) }))
            (ok true)
          )
        )
      )
    )
  )
)

;; Create a new project (charity only)
(define-public (create-project (goal uint) (charity principal))
  (let ((project-id (var-get project-counter)))
    (if (is-eq tx-sender CONTRACT_OWNER)
      (begin
        (map-insert projects { project-id: project-id }
          { charity: charity, goal: goal, funds-allocated: u0, funds-released: u0, verified: false })
        (var-set project-counter (+ project-id u1))
        (ok project-id)
      )
      (err ERR_NOT_AUTHORIZED)
    )
  )
)

;; Oracle verifies project outcome
(define-public (verify-project (project-id uint))
  (let ((project (unwrap! (map-get? projects { project-id: project-id }) (err ERR_NOT_FOUND))))
    (if (is-eq tx-sender (var-get oracle-address))
      (begin
        (map-set projects { project-id: project-id }
          (merge project { verified: true }))
        (ok true)
      )
      (err ERR_NOT_AUTHORIZED)
    )
  )
)

;; Release funds to charity (after verification)
(define-public (release-funds (project-id uint))
  (let ((project (unwrap! (map-get? projects { project-id: project-id }) (err ERR_NOT_FOUND))))
    (if (is-eq tx-sender CONTRACT_OWNER)
      (if (get verified project)
        (begin
          (try! (as-contract (stx-transfer? (get funds-allocated project) tx-sender (get charity project))))
          (map-set projects { project-id: project-id }
            (merge project { funds-released: (get funds-allocated project) }))
          (ok true)
        )
        (err ERR_NOT_VERIFIED)
      )
      (err ERR_NOT_AUTHORIZED)
    )
  )
)

;; Set oracle address (contract owner only)
(define-public (set-oracle-address (new-oracle principal))
  (if (is-eq tx-sender CONTRACT_OWNER)
    (ok (var-set oracle-address new-oracle))
    (err ERR_NOT_AUTHORIZED)
  )
)

;; Read-only: Get donation details
(define-read-only (get-donation (donor principal) (project-id uint))
  (map-get? donations { donor: donor, project-id: project-id })
)

;; Read-only: Get project details
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)
;; LumiCore - A Bitcoin-native reputation and reward ecosystem on Stacks
;; This contract manages contributor profiles, achievement milestones, and community rewards

(define-constant ECOSYSTEM-LEAD tx-sender)
(define-constant ERR-NOT-LEAD (err u401))
(define-constant ERR-INSUFFICIENT-CONTRIBUTION (err u402))
(define-constant ERR-INVALID-MILESTONE (err u403))
(define-constant ERR-ALREADY-ACHIEVED (err u404))
(define-constant ERR-MILESTONE-UNAVAILABLE (err u405))

;; Data structures
(define-map contributors
  { contributor: principal }
  {
    reputation-score: uint,
    achievement-points: uint,
    reward-pool: uint,
    milestones-completed: uint,
    last-contribution: uint
  }
)

(define-map milestones
  { milestone-id: uint }
  {
    description: (string-ascii 50),
    reward-value: uint,
    difficulty-score: uint,
    is-available: bool
  }
)

(define-map contributor-milestone-log
  { contributor: principal, milestone-id: uint }
  {
    contribution-score: uint,
    achievement-unlocked: bool,
    verified-block: uint
  }
)

(define-data-var milestone-registry uint u0)
(define-data-var total-rewards-earned uint u0)

;; Initialize a new contributor
(define-public (initialize-contributor)
  (let ((contributor-exists (map-get? contributors { contributor: tx-sender })))
    (if (is-some contributor-exists)
      (err u406) ;; Contributor already registered
      (ok (map-set contributors
        { contributor: tx-sender }
        {
          reputation-score: u1,
          achievement-points: u0,
          reward-pool: u0,
          milestones-completed: u0,
          last-contribution: u0
        }
      ))
    )
  )
)

;; Create a new milestone (lead only)
(define-public (create-milestone (description (string-ascii 50)) (reward-value uint) (difficulty-score uint))
  (if (is-eq tx-sender ECOSYSTEM-LEAD)
    (let ((new-milestone-id (var-get milestone-registry)))
      (map-set milestones
        { milestone-id: new-milestone-id }
        {
          description: description,
          reward-value: reward-value,
          difficulty-score: difficulty-score,
          is-available: true
        }
      )
      (var-set milestone-registry (+ new-milestone-id u1))
      (ok new-milestone-id)
    )
    ERR-NOT-LEAD
  )
)

;; Start working toward milestone
(define-public (begin-milestone (milestone-id uint))
  (let ((milestone (map-get? milestones { milestone-id: milestone-id })))
    (if (is-none milestone)
      ERR-INVALID-MILESTONE
      (if (not (get is-available (unwrap! milestone ERR-INVALID-MILESTONE)))
        ERR-MILESTONE-UNAVAILABLE
        (ok (map-set contributor-milestone-log
          { contributor: tx-sender, milestone-id: milestone-id }
          {
            contribution-score: u0,
            achievement-unlocked: false,
            verified-block: u0
          }
        ))
      )
    )
  )
)

;; Complete milestone and earn rewards
(define-public (complete-milestone (milestone-id uint) (contribution-level uint))
  (let (
    (milestone (map-get? milestones { milestone-id: milestone-id }))
    (contributor (map-get? contributors { contributor: tx-sender }))
    (log (map-get? contributor-milestone-log { contributor: tx-sender, milestone-id: milestone-id }))
  )
    (if (is-none milestone)
      ERR-INVALID-MILESTONE
      (if (is-none contributor)
        (err u407) ;; Contributor not registered
        (if (is-none log)
          (err u408) ;; Not started milestone
          (if (get achievement-unlocked (unwrap! log ERR-MILESTONE-UNAVAILABLE))
            ERR-ALREADY-ACHIEVED
            (let (
              (reward (get reward-value (unwrap! milestone ERR-INVALID-MILESTONE)))
              (current-contributor (unwrap! contributor (err u407)))
              (new-achievement (+ (get achievement-points current-contributor) u35))
              (new-reward-pool (+ (get reward-pool current-contributor) reward))
              (new-reputation (/ new-achievement u100))
            )
              (map-set contributor-milestone-log
                { contributor: tx-sender, milestone-id: milestone-id }
                {
                  contribution-score: u100,
                  achievement-unlocked: true,
                  verified-block: u1
                }
              )
              (map-set contributors
                { contributor: tx-sender }
                {
                  reputation-score: (if (> new-reputation (get reputation-score current-contributor)) new-reputation (get reputation-score current-contributor)),
                  achievement-points: new-achievement,
                  reward-pool: new-reward-pool,
                  milestones-completed: (+ (get milestones-completed current-contributor) u1),
                  last-contribution: u0
                }
              )
              (var-set total-rewards-earned (+ (var-get total-rewards-earned) reward))
              (ok { reward: reward, new-reputation: new-reputation })
            )
          )
        )
      )
    )
  )
)

;; Claim accumulated rewards
(define-public (claim-rewards)
  (let ((contributor (map-get? contributors { contributor: tx-sender })))
    (if (is-none contributor)
      (err u407)
      (let ((claimable-rewards (get reward-pool (unwrap! contributor (err u407)))))
        (if (> claimable-rewards u0)
          (ok {
            claimed-rewards: claimable-rewards,
            remaining-pool: u0
          })
          (err u402)
        )
      )
    )
  )
)

;; Read-only functions
(define-read-only (get-contributor-profile (contributor principal))
  (map-get? contributors { contributor: contributor })
)

(define-read-only (get-milestone-details (milestone-id uint))
  (map-get? milestones { milestone-id: milestone-id })
)

(define-read-only (get-contributor-milestone-log (contributor principal) (milestone-id uint))
  (map-get? contributor-milestone-log { contributor: contributor, milestone-id: milestone-id })
)

(define-read-only (get-total-rewards-earned)
  (var-get total-rewards-earned)
)
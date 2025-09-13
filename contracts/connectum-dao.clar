;; connectum-dao-v1
;; This contract manages the operations of a community-owned internet mesh network.
;; It handles node registration, member subscriptions, and the distribution of revenue
;; to node operators as rewards.
;; version 1.0.0

;; --- Constants and Errors ---
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_NODE_ALREADY_REGISTERED (err u101))
(define-constant ERR_NODE_NOT_FOUND (err u102))
(define-constant ERR_INSUFFICIENT_FUNDS (err u103))
(define-constant ERR_INVALID_SUBSCRIPTION_FEE (err u104))
(define-constant ERR_MEMBER_ALREADY_SUBSCRIBED (err u105))
(define-constant ERR_MEMBER_NOT_SUBSCRIBED (err u106))
(define-constant ERR_REWARDS_NOT_PROCESSED (err u107))
(define-constant ERR_NO_ACTIVE_NODES (err u108))

;; --- Data Storage ---

;; Map of mesh network nodes
(define-map nodes principal {
  owner: principal,
  location: (string-ascii 128),
  is-active: bool,
  uptime-points: uint
})

;; Map of subscribed members
(define-map members principal {
  is-active: bool,
  subscription-paid-until-cycle: uint
})

;; --- Variables ---
(define-data-var node-id-counter uint u0) ;; To ensure unique node identifiers if needed
(define-data-var current-cycle uint u0)
(define-data-var subscription-fee-ustx uint u5000000) ;; 5 STX
(define-data-var total-uptime-points-in-cycle uint u0)
(define-data-var revenue-pool-ustx uint u0)
(define-data-var treasury-address principal tx-sender)

;; --- Private Functions ---

(define-private (is-owner)
  (is-eq tx-sender CONTRACT_OWNER)
)

;; --- Admin Functions ---

(define-public (set-subscription-fee (new-fee-ustx uint))
  (begin
    (asserts! (is-owner) ERR_NOT_AUTHORIZED)
    (asserts! (> new-fee-ustx u0) ERR_INVALID_SUBSCRIPTION_FEE)
    (ok (var-set subscription-fee-ustx new-fee-ustx))
  )
)

(define-public (set-treasury-address (new-address principal))
    (begin
        (asserts! (is-owner) ERR_NOT_AUTHORIZED)
        (ok (var-set treasury-address new-address))
    )
)

;; --- Public User Functions ---

;; Register a new node in the mesh network
(define-public (register-node (location (string-ascii 128)))
  (begin
    (asserts! (is-none (map-get? nodes tx-sender)) ERR_NODE_ALREADY_REGISTERED)
    (map-set nodes tx-sender {
      owner: tx-sender,
      location: location,
      is-active: true,
      uptime-points: u0
    })
    (var-set node-id-counter (+ (var-get node-id-counter) u1))
    (print { event: "register-node", owner: tx-sender })
    (ok true)
  )
)

;; Deactivate a node
(define-public (deactivate-node)
  (begin
    (let ((node (unwrap! (map-get? nodes tx-sender) ERR_NODE_NOT_FOUND)))
      (map-set nodes tx-sender (merge node { is-active: false }))
      (print { event: "deactivate-node", owner: tx-sender })
      (ok true)
    )
  )
)

;; Subscribe to the network service for one cycle
(define-public (subscribe)
  (begin
    (let ((current-member-status (default-to { is-active: false, subscription-paid-until-cycle: u0 } (map-get? members tx-sender)))
          (fee (var-get subscription-fee-ustx))
          (cycle (var-get current-cycle)))

      (asserts! (is-eq (get is-active current-member-status) false) ERR_MEMBER_ALREADY_SUBSCRIBED)
      (try! (stx-transfer? fee tx-sender (as-contract tx-sender)))
      (var-set revenue-pool-ustx (+ (var-get revenue-pool-ustx) fee))

      (map-set members tx-sender {
        is-active: true,
        subscription-paid-until-cycle: (+ cycle u1)
      })
      (print { event: "subscribe", member: tx-sender, cycle: cycle })
      (ok true)
    )
  )
)

;; Admin function to log uptime points for a node (simulating oracle data)
(define-public (log-uptime (node-principal principal) (points uint))
  (begin
    (asserts! (is-owner) ERR_NOT_AUTHORIZED)
    (let ((node (unwrap! (map-get? nodes node-principal) ERR_NODE_NOT_FOUND)))
      (asserts! (get is-active node) ERR_NODE_NOT_FOUND)
      (map-set nodes node-principal
        (merge node { uptime-points: (+ (get uptime-points node) points) })
      )
      (var-set total-uptime-points-in-cycle (+ (var-get total-uptime-points-in-cycle) points))
      (print { event: "log-uptime", node: node-principal, points: points })
      (ok true)
    )
  )
)

;; Admin function to trigger the end of a cycle and start reward distribution
(define-public (start-next-cycle)
    (begin
        (asserts! (is-owner) ERR_NOT_AUTHORIZED)
        (var-set current-cycle (+ u1 (var-get current-cycle)))
        (var-set total-uptime-points-in-cycle u0)
        (var-set revenue-pool-ustx u0)
        (print { event: "next-cycle-started", cycle: (var-get current-cycle) })
        (ok true)
    )
)

;; Node operator calls this to claim their rewards for the previous cycle
(define-public (claim-rewards)
    (begin
        (let ((node (unwrap! (map-get? nodes tx-sender) ERR_NODE_NOT_FOUND))
              (total-points (var-get total-uptime-points-in-cycle))
              (total-revenue (var-get revenue-pool-ustx)))

            (asserts! (get is-active node) ERR_NODE_NOT_FOUND)
            (asserts! (> total-points u0) ERR_NO_ACTIVE_NODES)
            (asserts! (> (get uptime-points node) u0) ERR_INSUFFICIENT_FUNDS)

            (let ((node-points (get uptime-points node))
                  (treasury-cut (/ (* total-revenue u10) u100)) ;; 10% treasury fee
                  (reward-pool (- total-revenue treasury-cut))
                  (claimable-amount (/ (* reward-pool node-points) total-points)))

                (asserts! (> claimable-amount u0) ERR_INSUFFICIENT_FUNDS)

                ;; Transfer reward to node operator
                (try! (as-contract (stx-transfer? claimable-amount (as-contract tx-sender) tx-sender)))

                ;; Reset points for the node for the new cycle
                (map-set nodes tx-sender (merge node { uptime-points: u0 }))

                (print { event: "claim-rewards", node: tx-sender, amount: claimable-amount })
                (ok claimable-amount)
            )
        )
    )
)

;; --- Read-Only Functions ---

(define-read-only (get-node-info (who principal))
  (map-get? nodes who)
)

(define-read-only (get-member-info (who principal))
  (map-get? members who)
)

(define-read-only (get-contract-state)
  (ok {
    current-cycle: (var-get current-cycle),
    subscription-fee: (var-get subscription-fee-ustx),
    revenue-pool: (var-get revenue-pool-ustx),
    total-uptime-points: (var-get total-uptime-points-in-cycle)
  })
)
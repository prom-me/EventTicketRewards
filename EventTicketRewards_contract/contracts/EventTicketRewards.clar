
;; title: EventTicketRewards
;; version: 1.0.0
;; summary: Token reward distribution system for concert and event attendance
;; description: This contract manages reward tokens for event attendees, allowing event organizers to distribute rewards and attendees to claim them

;; traits
;; Note: SIP-010 trait implementation would be added when deploying to mainnet/testnet

;; token definitions
(define-fungible-token event-reward-token)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u401))
(define-constant ERR-INSUFFICIENT-BALANCE (err u402))
(define-constant ERR-EVENT-NOT-FOUND (err u404))
(define-constant ERR-ALREADY-CLAIMED (err u409))
(define-constant ERR-EVENT-EXPIRED (err u410))
(define-constant ERR-INVALID-AMOUNT (err u400))

;; data vars
(define-data-var token-name (string-ascii 32) "EventRewardToken")
(define-data-var token-symbol (string-ascii 10) "ERT")
(define-data-var token-uri (optional (string-utf8 256)) none)
(define-data-var token-decimals uint u6)
(define-data-var next-event-id uint u1)

;; data maps
;; Event details: event-id -> {organizer, reward-amount, expiry-block, active}
(define-map events
  uint 
  {
    organizer: principal,
    reward-amount: uint,
    expiry-block: uint,
    active: bool,
    total-rewards: uint
  }
)

;; Event attendees: event-id -> attendee -> claimed?
(define-map event-claims 
  {event-id: uint, attendee: principal} 
  bool
)

;; Approved event organizers
(define-map organizers principal bool)

;; public functions

;; SIP-010 Standard Functions
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (or (is-eq tx-sender sender) (is-eq contract-caller sender)) ERR-NOT-AUTHORIZED)
    (ft-transfer? event-reward-token amount sender recipient)
  )
)

(define-read-only (get-name)
  (ok (var-get token-name))
)

(define-read-only (get-symbol)
  (ok (var-get token-symbol))
)

(define-read-only (get-decimals)
  (ok (var-get token-decimals))
)

(define-read-only (get-balance (who principal))
  (ok (ft-get-balance event-reward-token who))
)

(define-read-only (get-total-supply)
  (ok (ft-get-supply event-reward-token))
)

(define-read-only (get-token-uri)
  (ok (var-get token-uri))
)

;; Admin Functions
(define-public (add-organizer (organizer principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set organizers organizer true))
  )
)

(define-public (remove-organizer (organizer principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-delete organizers organizer))
  )
)

(define-public (mint-tokens (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (ft-mint? event-reward-token amount recipient)
  )
)

;; Event Management Functions
(define-public (create-event (reward-amount uint) (expiry-block uint))
  (let 
    (
      (event-id (var-get next-event-id))
      (is-organizer (default-to false (map-get? organizers tx-sender)))
    )
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) is-organizer) ERR-NOT-AUTHORIZED)
    (asserts! (> reward-amount u0) ERR-INVALID-AMOUNT)
    (asserts! (> expiry-block block-height) ERR-EVENT-EXPIRED)
    
    (map-set events event-id {
      organizer: tx-sender,
      reward-amount: reward-amount,
      expiry-block: expiry-block,
      active: true,
      total-rewards: u0
    })
    
    (var-set next-event-id (+ event-id u1))
    (ok event-id)
  )
)

(define-public (deactivate-event (event-id uint))
  (let 
    (
      (event (unwrap! (map-get? events event-id) ERR-EVENT-NOT-FOUND))
    )
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) 
                  (is-eq tx-sender (get organizer event))) ERR-NOT-AUTHORIZED)
    
    (ok (map-set events event-id (merge event {active: false})))
  )
)

;; Reward Distribution Functions
(define-public (distribute-rewards (event-id uint) (attendees (list 200 principal)))
  (let 
    (
      (event (unwrap! (map-get? events event-id) ERR-EVENT-NOT-FOUND))
    )
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) 
                  (is-eq tx-sender (get organizer event))) ERR-NOT-AUTHORIZED)
    (asserts! (get active event) ERR-EVENT-EXPIRED)
    (asserts! (<= block-height (get expiry-block event)) ERR-EVENT-EXPIRED)
    
    (let 
      (
        (reward-amount (get reward-amount event))
        (distribution-result (fold distribute-to-attendee attendees {event-id: event-id, reward-amount: reward-amount, success-count: u0}))
      )
      ;; Update total rewards distributed
      (map-set events event-id 
        (merge event {
          total-rewards: (+ (get total-rewards event) 
                          (* reward-amount (get success-count distribution-result)))
        }))
      
      (ok (get success-count distribution-result))
    )
  )
)

(define-public (claim-reward (event-id uint))
  (let 
    (
      (event (unwrap! (map-get? events event-id) ERR-EVENT-NOT-FOUND))
      (claim-key {event-id: event-id, attendee: tx-sender})
    )
    (asserts! (get active event) ERR-EVENT-EXPIRED)
    (asserts! (<= block-height (get expiry-block event)) ERR-EVENT-EXPIRED)
    (asserts! (is-none (map-get? event-claims claim-key)) ERR-ALREADY-CLAIMED)
    
    ;; Mark as claimed
    (map-set event-claims claim-key true)
    
    ;; Transfer reward tokens
    (ft-mint? event-reward-token (get reward-amount event) tx-sender)
  )
)

;; read only functions
(define-read-only (get-event (event-id uint))
  (map-get? events event-id)
)

(define-read-only (has-claimed (event-id uint) (attendee principal))
  (default-to false (map-get? event-claims {event-id: event-id, attendee: attendee}))
)

(define-read-only (is-organizer (user principal))
  (default-to false (map-get? organizers user))
)

(define-read-only (get-next-event-id)
  (var-get next-event-id)
)

;; private functions
(define-private (distribute-to-attendee (attendee principal) (ctx {event-id: uint, reward-amount: uint, success-count: uint}))
  (let 
    (
      (claim-key {event-id: (get event-id ctx), attendee: attendee})
    )
    (if (is-none (map-get? event-claims claim-key))
      (begin
        ;; Mark as claimed
        (map-set event-claims claim-key true)
        ;; Mint tokens to attendee
        (match (ft-mint? event-reward-token (get reward-amount ctx) attendee)
          success (merge ctx {success-count: (+ (get success-count ctx) u1)})
          error ctx
        )
      )
      ctx ;; Already claimed, skip
    )
  )
)

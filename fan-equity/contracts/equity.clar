;; Fan Equity - Sports Team Tokenization Contract
;; Tokenizes sports teams for fan ownership and revenue sharing

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-team-inactive (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-already-exists (err u106))
(define-constant err-sale-ended (err u107))
(define-constant err-sale-not-started (err u108))

;; Data Variables
(define-data-var team-counter uint u0)
(define-data-var revenue-distribution-id uint u0)
(define-data-var platform-fee-percentage uint u250) ;; 2.5%

;; Data Maps
(define-map teams
    uint
    {
        name: (string-ascii 64),
        symbol: (string-ascii 10),
        owner: principal,
        total-supply: uint,
        tokens-sold: uint,
        price-per-token: uint,
        created-at: uint,
        is-active: bool,
        sale-end-block: uint,
        total-revenue: uint
    }
)

(define-map token-balances
    {team-id: uint, holder: principal}
    uint
)

(define-map team-metadata
    uint
    {
        description: (string-utf8 256),
        logo-uri: (optional (string-ascii 256)),
        sport-type: (string-ascii 32),
        founding-year: uint
    }
)

(define-map revenue-distributions
    uint
    {
        team-id: uint,
        amount: uint,
        distributed-at: uint,
        per-token-share: uint,
        total-holders: uint
    }
)

(define-map holder-claims
    {distribution-id: uint, holder: principal}
    bool
)

(define-map team-holders
    uint
    (list 200 principal)
)

;; Read-Only Functions
(define-read-only (get-team-info (team-id uint))
    (map-get? teams team-id)
)

(define-read-only (get-team-metadata (team-id uint))
    (map-get? team-metadata team-id)
)

(define-read-only (get-token-balance (team-id uint) (holder principal))
    (default-to u0 (map-get? token-balances {team-id: team-id, holder: holder}))
)

(define-read-only (get-distribution-info (distribution-id uint))
    (map-get? revenue-distributions distribution-id)
)

(define-read-only (has-claimed (distribution-id uint) (holder principal))
    (default-to false (map-get? holder-claims {distribution-id: distribution-id, holder: holder}))
)

(define-read-only (get-team-holders (team-id uint))
    (default-to (list) (map-get? team-holders team-id))
)

(define-read-only (get-total-teams)
    (var-get team-counter)
)

(define-read-only (calculate-ownership-percentage (team-id uint) (holder principal))
    (let (
        (balance (get-token-balance team-id holder))
        (team (unwrap! (get-team-info team-id) (err u0)))
    )
        (ok (/ (* balance u10000) (get total-supply team)))
    )
)

;; Private Functions
(define-private (add-to-holders (team-id uint) (holder principal))
    (let ((current-list (default-to (list) (map-get? team-holders team-id))))
        (if (is-none (index-of current-list holder))
            (map-set team-holders team-id 
                (unwrap-panic (as-max-len? (append current-list holder) u200))
            )
            true
        )
    )
)

;; Public Functions
(define-public (tokenize-team
    (name (string-ascii 64))
    (symbol (string-ascii 10))
    (total-supply uint)
    (price-per-token uint)
    (sale-duration uint)
    (description (string-utf8 256))
    (logo-uri (optional (string-ascii 256)))
    (sport-type (string-ascii 32))
    (founding-year uint)
)
    (let ((team-id (+ (var-get team-counter) u1)))
        (asserts! (> total-supply u0) err-invalid-amount)
        (asserts! (> price-per-token u0) err-invalid-amount)
        (asserts! (> sale-duration u0) err-invalid-amount)
        
        (map-set teams team-id {
            name: name,
            symbol: symbol,
            owner: tx-sender,
            total-supply: total-supply,
            tokens-sold: u0,
            price-per-token: price-per-token,
            created-at: stacks-block-height,
            is-active: true,
            sale-end-block: (+ stacks-block-height sale-duration),
            total-revenue: u0
        })
        
        (map-set team-metadata team-id {
            description: description,
            logo-uri: logo-uri,
            sport-type: sport-type,
            founding-year: founding-year
        })
        
        (var-set team-counter team-id)
        (ok team-id)
    )
)

(define-public (purchase-tokens (team-id uint) (amount uint))
    (let (
        (team (unwrap! (get-team-info team-id) err-not-found))
        (current-balance (get-token-balance team-id tx-sender))
        (total-cost (* amount (get price-per-token team)))
    )
        (asserts! (get is-active team) err-team-inactive)
        (asserts! (<= stacks-block-height (get sale-end-block team)) err-sale-ended)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (<= (+ (get tokens-sold team) amount) (get total-supply team)) err-invalid-amount)
        
        (map-set token-balances 
            {team-id: team-id, holder: tx-sender}
            (+ current-balance amount)
        )
        
        (map-set teams team-id
            (merge team {
                tokens-sold: (+ (get tokens-sold team) amount),
                total-revenue: (+ (get total-revenue team) total-cost)
            })
        )
        
        (add-to-holders team-id tx-sender)
        
        (ok true)
    )
)

(define-public (transfer-tokens 
    (team-id uint) 
    (amount uint) 
    (recipient principal)
)
    (let (
        (sender-balance (get-token-balance team-id tx-sender))
        (recipient-balance (get-token-balance team-id recipient))
    )
        (asserts! (>= sender-balance amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)
        
        (map-set token-balances 
            {team-id: team-id, holder: tx-sender}
            (- sender-balance amount)
        )
        
        (map-set token-balances 
            {team-id: team-id, holder: recipient}
            (+ recipient-balance amount)
        )
        
        (add-to-holders team-id recipient)
        
        (ok true)
    )
)

(define-public (distribute-revenue (team-id uint) (amount uint))
    (let (
        (team (unwrap! (get-team-info team-id) err-not-found))
        (distribution-id (+ (var-get revenue-distribution-id) u1))
        (per-token-share (/ amount (get tokens-sold team)))
        (holders (get-team-holders team-id))
    )
        (asserts! (is-eq tx-sender (get owner team)) err-unauthorized)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (> (get tokens-sold team) u0) err-invalid-amount)
        
        (map-set revenue-distributions distribution-id {
            team-id: team-id,
            amount: amount,
            distributed-at: stacks-block-height,
            per-token-share: per-token-share,
            total-holders: (len holders)
        })
        
        (var-set revenue-distribution-id distribution-id)
        
        (ok distribution-id)
    )
)

(define-public (claim-revenue (distribution-id uint))
    (let (
        (distribution (unwrap! (get-distribution-info distribution-id) err-not-found))
        (team-id (get team-id distribution))
        (holder-balance (get-token-balance team-id tx-sender))
        (payout (* holder-balance (get per-token-share distribution)))
    )
        (asserts! (> holder-balance u0) err-unauthorized)
        (asserts! (not (has-claimed distribution-id tx-sender)) err-already-exists)
        
        (map-set holder-claims 
            {distribution-id: distribution-id, holder: tx-sender}
            true
        )
        
        (ok payout)
    )
)

(define-public (update-team-status (team-id uint) (new-status bool))
    (let ((team (unwrap! (get-team-info team-id) err-not-found)))
        (asserts! (is-eq tx-sender (get owner team)) err-unauthorized)
        
        (map-set teams team-id
            (merge team {is-active: new-status})
        )
        
        (ok true)
    )
)

(define-public (extend-sale (team-id uint) (additional-blocks uint))
    (let ((team (unwrap! (get-team-info team-id) err-not-found)))
        (asserts! (is-eq tx-sender (get owner team)) err-unauthorized)
        (asserts! (> additional-blocks u0) err-invalid-amount)
        
        (map-set teams team-id
            (merge team {
                sale-end-block: (+ (get sale-end-block team) additional-blocks)
            })
        )
        
        (ok true)
    )
)

(define-public (update-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee u1000) err-invalid-amount) ;; Max 10%
        (var-set platform-fee-percentage new-fee)
        (ok true)
    )
)

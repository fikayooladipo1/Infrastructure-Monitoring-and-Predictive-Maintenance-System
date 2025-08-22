;; Asset Manager Contract
;; Manages infrastructure asset registry and lifecycle tracking

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-INVALID-INPUT (err u501))
(define-constant ERR-ASSET-NOT-FOUND (err u502))
(define-constant ERR-ASSET-EXISTS (err u503))

;; Asset types
(define-constant ASSET-BUILDING "building")
(define-constant ASSET-BRIDGE "bridge")
(define-constant ASSET-ROAD "road")
(define-constant ASSET-UTILITY "utility")
(define-constant ASSET-OTHER "other")

;; Asset conditions
(define-constant CONDITION-EXCELLENT u5)
(define-constant CONDITION-GOOD u4)
(define-constant CONDITION-FAIR u3)
(define-constant CONDITION-POOR u2)
(define-constant CONDITION-CRITICAL u1)

;; Data Variables
(define-data-var next-asset-id uint u1)

;; Data Maps
(define-map assets
  { asset-id: uint }
  {
    name: (string-ascii 100),
    asset-type: (string-ascii 20),
    location: (string-ascii 100),
    latitude: int,
    longitude: int,
    construction-date: uint,
    last-inspection: uint,
    condition: uint,
    estimated-value: uint,
    replacement-cost: uint,
    useful-life: uint,
    owner: principal,
    manager: principal
  }
)

(define-map asset-sensors
  { asset-id: uint }
  { sensor-ids: (list 20 uint) }
)

(define-map depreciation-schedules
  { asset-id: uint }
  {
    initial-value: uint,
    current-value: uint,
    depreciation-rate: uint,
    last-updated: uint,
    method: (string-ascii 20)
  }
)

(define-map maintenance-costs
  { asset-id: uint }
  {
    total-spent: uint,
    annual-budget: uint,
    last-major-repair: uint,
    next-major-repair: uint,
    cost-per-year: uint
  }
)

(define-map asset-performance
  { asset-id: uint }
  {
    uptime-percentage: uint,
    failure-count: uint,
    last-failure: uint,
    mtbf: uint,
    performance-score: uint
  }
)

;; Public Functions

;; Register new asset
(define-public (register-asset
  (name (string-ascii 100))
  (asset-type (string-ascii 20))
  (location (string-ascii 100))
  (latitude int)
  (longitude int)
  (construction-date uint)
  (estimated-value uint)
  (replacement-cost uint)
  (useful-life uint)
  (manager principal))
  (let ((asset-id (var-get next-asset-id)))
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (or (is-eq asset-type ASSET-BUILDING)
                  (is-eq asset-type ASSET-BRIDGE)
                  (is-eq asset-type ASSET-ROAD)
                  (is-eq asset-type ASSET-UTILITY)
                  (is-eq asset-type ASSET-OTHER)) ERR-INVALID-INPUT)
    (asserts! (> (len location) u0) ERR-INVALID-INPUT)
    (asserts! (and (>= latitude -90000000) (<= latitude 90000000)) ERR-INVALID-INPUT)
    (asserts! (and (>= longitude -180000000) (<= longitude 180000000)) ERR-INVALID-INPUT)
    (asserts! (> estimated-value u0) ERR-INVALID-INPUT)
    (asserts! (> useful-life u0) ERR-INVALID-INPUT)

    (map-set assets
      { asset-id: asset-id }
      {
        name: name,
        asset-type: asset-type,
        location: location,
        latitude: latitude,
        longitude: longitude,
        construction-date: construction-date,
        last-inspection: block-height,
        condition: CONDITION-EXCELLENT,
        estimated-value: estimated-value,
        replacement-cost: replacement-cost,
        useful-life: useful-life,
        owner: tx-sender,
        manager: manager
      }
    )

    ;; Initialize depreciation schedule
    (map-set depreciation-schedules
      { asset-id: asset-id }
      {
        initial-value: estimated-value,
        current-value: estimated-value,
        depreciation-rate: (/ estimated-value useful-life),
        last-updated: block-height,
        method: "straight-line"
      }
    )

    ;; Initialize maintenance costs
    (map-set maintenance-costs
      { asset-id: asset-id }
      {
        total-spent: u0,
        annual-budget: (/ estimated-value u20),
        last-major-repair: u0,
        next-major-repair: (+ block-height (/ useful-life u4)),
        cost-per-year: u0
      }
    )

    ;; Initialize performance tracking
    (map-set asset-performance
      { asset-id: asset-id }
      {
        uptime-percentage: u100,
        failure-count: u0,
        last-failure: u0,
        mtbf: u0,
        performance-score: u100
      }
    )

    (var-set next-asset-id (+ asset-id u1))
    (ok asset-id)
  )
)

;; Update asset condition
(define-public (update-condition (asset-id uint) (new-condition uint))
  (let ((asset (unwrap! (map-get? assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND)))
    (asserts! (or (is-eq tx-sender (get owner asset))
                  (is-eq tx-sender (get manager asset))
                  (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= new-condition CONDITION-CRITICAL)
                   (<= new-condition CONDITION-EXCELLENT)) ERR-INVALID-INPUT)

    (map-set assets
      { asset-id: asset-id }
      (merge asset {
        condition: new-condition,
        last-inspection: block-height
      })
    )
    (ok true)
  )
)

;; Associate sensors with asset
(define-public (add-sensors (asset-id uint) (sensor-ids (list 20 uint)))
  (let ((asset (unwrap! (map-get? assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND)))
    (asserts! (or (is-eq tx-sender (get owner asset))
                  (is-eq tx-sender (get manager asset))) ERR-NOT-AUTHORIZED)

    (map-set asset-sensors
      { asset-id: asset-id }
      { sensor-ids: sensor-ids }
    )
    (ok true)
  )
)

;; Record maintenance cost
(define-public (record-maintenance-cost (asset-id uint) (cost uint) (is-major-repair bool))
  (let ((asset (unwrap! (map-get? assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
        (costs (unwrap! (map-get? maintenance-costs { asset-id: asset-id }) ERR-ASSET-NOT-FOUND)))
    (asserts! (or (is-eq tx-sender (get owner asset))
                  (is-eq tx-sender (get manager asset))) ERR-NOT-AUTHORIZED)
    (asserts! (> cost u0) ERR-INVALID-INPUT)

    (let ((updated-costs (merge costs {
            total-spent: (+ (get total-spent costs) cost),
            cost-per-year: (+ (get cost-per-year costs) cost)
          })))
      (if is-major-repair
        (map-set maintenance-costs
          { asset-id: asset-id }
          (merge updated-costs {
            last-major-repair: block-height,
            next-major-repair: (+ block-height u52560) ;; ~1 year in blocks
          }))
        (map-set maintenance-costs
          { asset-id: asset-id }
          updated-costs))
    )
    (ok true)
  )
)

;; Update depreciation
(define-public (update-depreciation (asset-id uint))
  (let ((asset (unwrap! (map-get? assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
        (depreciation (unwrap! (map-get? depreciation-schedules { asset-id: asset-id }) ERR-ASSET-NOT-FOUND)))

    (let ((blocks-elapsed (- block-height (get last-updated depreciation)))
          (depreciation-amount (* (get depreciation-rate depreciation) blocks-elapsed))
          (new-value (if (> (get current-value depreciation) depreciation-amount)
                       (- (get current-value depreciation) depreciation-amount)
                       u0)))

      (map-set depreciation-schedules
        { asset-id: asset-id }
        (merge depreciation {
          current-value: new-value,
          last-updated: block-height
        })
      )
      (ok new-value)
    )
  )
)

;; Record asset failure
(define-public (record-failure (asset-id uint) (downtime-blocks uint))
  (let ((asset (unwrap! (map-get? assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
        (performance (unwrap! (map-get? asset-performance { asset-id: asset-id }) ERR-ASSET-NOT-FOUND)))
    (asserts! (or (is-eq tx-sender (get owner asset))
                  (is-eq tx-sender (get manager asset))) ERR-NOT-AUTHORIZED)

    (let ((new-failure-count (+ (get failure-count performance) u1))
          (total-blocks (- block-height (get construction-date asset)))
          (new-uptime (if (> total-blocks downtime-blocks)
                        (/ (* (- total-blocks downtime-blocks) u100) total-blocks)
                        u0))
          (new-mtbf (if (> new-failure-count u0)
                      (/ total-blocks new-failure-count)
                      u0)))

      (map-set asset-performance
        { asset-id: asset-id }
        {
          uptime-percentage: new-uptime,
          failure-count: new-failure-count,
          last-failure: block-height,
          mtbf: new-mtbf,
          performance-score: (calculate-performance-score new-uptime new-failure-count)
        }
      )
      (ok true)
    )
  )
)

;; Calculate performance score
(define-private (calculate-performance-score (uptime uint) (failure-count uint))
  (let ((uptime-score (if (> uptime u95) u50 (/ (* uptime u50) u100)))
        (reliability-score (if (< failure-count u5) u50 (- u50 (* failure-count u5)))))
    (+ uptime-score reliability-score)
  )
)

;; Read-only Functions

;; Get asset details
(define-read-only (get-asset (asset-id uint))
  (map-get? assets { asset-id: asset-id })
)

;; Get asset sensors
(define-read-only (get-asset-sensors (asset-id uint))
  (map-get? asset-sensors { asset-id: asset-id })
)

;; Get depreciation schedule
(define-read-only (get-depreciation (asset-id uint))
  (map-get? depreciation-schedules { asset-id: asset-id })
)

;; Get maintenance costs
(define-read-only (get-maintenance-costs (asset-id uint))
  (map-get? maintenance-costs { asset-id: asset-id })
)

;; Get asset performance
(define-read-only (get-performance (asset-id uint))
  (map-get? asset-performance { asset-id: asset-id })
)

;; Get condition description
(define-read-only (get-condition-description (condition uint))
  (if (is-eq condition CONDITION-EXCELLENT)
    "Excellent"
    (if (is-eq condition CONDITION-GOOD)
      "Good"
      (if (is-eq condition CONDITION-FAIR)
        "Fair"
        (if (is-eq condition CONDITION-POOR)
          "Poor"
          "Critical"))))
)

;; Calculate remaining useful life
(define-read-only (get-remaining-life (asset-id uint))
  (let ((asset (map-get? assets { asset-id: asset-id })))
    (match asset
      asset-data
        (let ((age (- block-height (get construction-date asset-data)))
              (useful-life (get useful-life asset-data)))
          (if (> useful-life age)
            (- useful-life age)
            u0))
      u0
    )
  )
)

;; Check if major maintenance is due
(define-read-only (is-major-maintenance-due (asset-id uint))
  (let ((costs (map-get? maintenance-costs { asset-id: asset-id })))
    (match costs
      cost-data (<= (get next-major-repair cost-data) block-height)
      false
    )
  )
)

;; Get next asset ID
(define-read-only (get-next-asset-id)
  (var-get next-asset-id)
)

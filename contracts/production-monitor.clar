;; title: production-monitor
;; version: 1.0.0
;; summary: Smart contract for monitoring real-time production metrics and equipment status
;; description: Provides comprehensive production monitoring, equipment tracking, and performance analytics

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u300))
(define-constant err-not-found (err u301))
(define-constant err-invalid-data (err u302))
(define-constant err-unauthorized (err u303))
(define-constant err-equipment-exists (err u304))
(define-constant err-equipment-offline (err u305))
(define-constant err-production-line-busy (err u306))
(define-constant err-maintenance-required (err u307))

;; data vars
(define-data-var next-equipment-id uint u1)
(define-data-var next-production-batch-id uint u1)
(define-data-var next-maintenance-id uint u1)
(define-data-var total-production-output uint u0)
(define-data-var facility-efficiency-rating uint u100)

;; data maps
;; Equipment registry and status tracking
(define-map equipment-registry
  { equipment-id: uint }
  {
    name: (string-ascii 100),
    equipment-type: (string-ascii 50),
    manufacturer: (string-ascii 50),
    model: (string-ascii 50),
    serial-number: (string-ascii 50),
    installation-date: uint,
    location: (string-ascii 100),
    status: (string-ascii 20),
    registered-by: principal,
    active: bool
  }
)

;; Real-time equipment performance metrics
(define-map equipment-performance
  { equipment-id: uint }
  {
    current-status: (string-ascii 20),
    utilization-rate: uint,
    throughput-rate: uint,
    efficiency-score: uint,
    temperature: uint,
    pressure: uint,
    vibration-level: uint,
    power-consumption: uint,
    last-updated: uint,
    operator-id: uint
  }
)

;; Production batch tracking
(define-map production-batches
  { batch-id: uint }
  {
    batch-number: (string-ascii 50),
    product-type: (string-ascii 100),
    equipment-id: uint,
    start-time: uint,
    end-time: (optional uint),
    planned-quantity: uint,
    actual-quantity: uint,
    status: (string-ascii 20),
    priority: uint,
    supervisor: principal
  }
)

;; Equipment maintenance records
(define-map maintenance-records
  { maintenance-id: uint }
  {
    equipment-id: uint,
    maintenance-type: (string-ascii 50),
    scheduled-date: uint,
    completed-date: (optional uint),
    technician: (string-ascii 50),
    description: (string-ascii 500),
    status: (string-ascii 20),
    cost: uint,
    downtime-hours: uint,
    created-by: principal
  }
)

;; Production line configuration
(define-map production-lines
  { line-id: uint }
  {
    name: (string-ascii 100),
    equipment-list: (list 20 uint),
    capacity: uint,
    current-production: uint,
    efficiency: uint,
    status: (string-ascii 20),
    shift-supervisor: principal,
    last-updated: uint
  }
)

;; Operator performance tracking
(define-map operator-performance
  { operator-id: uint }
  {
    name: (string-ascii 50),
    employee-id: (string-ascii 20),
    skill-level: uint,
    equipment-certifications: (list 10 uint),
    shift-hours: uint,
    efficiency-rating: uint,
    safety-score: uint,
    active: bool
  }
)

;; Production alerts and notifications
(define-map production-alerts
  { alert-id: uint }
  {
    equipment-id: uint,
    alert-type: (string-ascii 50),
    severity: uint,
    message: (string-ascii 500),
    timestamp: uint,
    acknowledged: bool,
    resolved: bool,
    resolved-by: (optional principal)
  }
)

;; Key Performance Indicators (KPIs)
(define-map production-kpis
  { period-id: uint }
  {
    start-date: uint,
    end-date: uint,
    total-output: uint,
    planned-output: uint,
    efficiency-percentage: uint,
    downtime-hours: uint,
    defect-rate: uint,
    oee-score: uint,
    analyzed-by: principal
  }
)

;; private functions
(define-private (is-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (is-valid-equipment-status (status (string-ascii 20)))
  (or
    (is-eq status "online")
    (is-eq status "offline")
    (is-eq status "maintenance")
    (is-eq status "fault")
    (is-eq status "idle")
  )
)

(define-private (calculate-efficiency-score (actual-output uint) (planned-output uint))
  (if (> planned-output u0)
    (/ (* actual-output u100) planned-output)
    u0
  )
)

(define-private (calculate-oee (availability uint) (performance uint) (quality uint))
  (/ (* (* availability performance) quality) u10000)
)

(define-private (update-facility-efficiency)
  (let (
    (current-efficiency (var-get facility-efficiency-rating))
    ;; Simplified calculation - in reality would aggregate all equipment
    (new-efficiency (if (> current-efficiency u50) (- current-efficiency u1) u50))
  )
    (var-set facility-efficiency-rating new-efficiency)
    new-efficiency
  )
)

(define-private (check-maintenance-requirements (equipment-id uint))
  (match (map-get? equipment-performance { equipment-id: equipment-id })
    performance-data
    (let (
      (efficiency (get efficiency-score performance-data))
      (temperature (get temperature performance-data))
      (vibration (get vibration-level performance-data))
    )
      (or 
        (< efficiency u70)  ;; Low efficiency indicates maintenance need
        (> temperature u8000)  ;; High temperature threshold
        (> vibration u500)  ;; High vibration threshold
      )
    )
    false
  )
)

;; public functions

;; Register new equipment in the facility
(define-public (register-equipment
    (name (string-ascii 100))
    (equipment-type (string-ascii 50))
    (manufacturer (string-ascii 50))
    (model (string-ascii 50))
    (serial-number (string-ascii 50))
    (location (string-ascii 100))
  )
  (let ((equipment-id (var-get next-equipment-id)))
    (asserts! (is-owner) err-owner-only)
    
    (map-set equipment-registry
      { equipment-id: equipment-id }
      {
        name: name,
        equipment-type: equipment-type,
        manufacturer: manufacturer,
        model: model,
        serial-number: serial-number,
        installation-date: block-height,
        location: location,
        status: "offline",
        registered-by: tx-sender,
        active: true
      }
    )
    
    ;; Initialize performance metrics
    (map-set equipment-performance
      { equipment-id: equipment-id }
      {
        current-status: "offline",
        utilization-rate: u0,
        throughput-rate: u0,
        efficiency-score: u100,
        temperature: u2000,
        pressure: u1000,
        vibration-level: u100,
        power-consumption: u0,
        last-updated: block-height,
        operator-id: u0
      }
    )
    
    (var-set next-equipment-id (+ equipment-id u1))
    (ok equipment-id)
  )
)

;; Update real-time equipment performance metrics
(define-public (update-equipment-performance
    (equipment-id uint)
    (status (string-ascii 20))
    (utilization-rate uint)
    (throughput-rate uint)
    (temperature uint)
    (pressure uint)
    (vibration-level uint)
    (power-consumption uint)
    (operator-id uint)
  )
  (let (
    (equipment-data (unwrap! (map-get? equipment-registry { equipment-id: equipment-id }) err-not-found))
    (efficiency (calculate-efficiency-score throughput-rate u1000))  ;; Assuming 1000 as baseline
  )
    (asserts! (is-valid-equipment-status status) err-invalid-data)
    (asserts! (get active equipment-data) err-equipment-offline)
    
    (map-set equipment-performance
      { equipment-id: equipment-id }
      {
        current-status: status,
        utilization-rate: utilization-rate,
        throughput-rate: throughput-rate,
        efficiency-score: efficiency,
        temperature: temperature,
        pressure: pressure,
        vibration-level: vibration-level,
        power-consumption: power-consumption,
        last-updated: block-height,
        operator-id: operator-id
      }
    )
    
    ;; Check if maintenance is required
    (if (check-maintenance-requirements equipment-id)
      (begin
        ;; Create maintenance alert (simplified)
        (var-set next-maintenance-id (+ (var-get next-maintenance-id) u1))
        (ok "maintenance-required")
      )
      (ok "updated")
    )
  )
)

;; Start a new production batch
(define-public (start-production-batch
    (batch-number (string-ascii 50))
    (product-type (string-ascii 100))
    (equipment-id uint)
    (planned-quantity uint)
    (priority uint)
  )
  (let (
    (batch-id (var-get next-production-batch-id))
    (equipment-data (unwrap! (map-get? equipment-registry { equipment-id: equipment-id }) err-not-found))
    (performance-data (unwrap! (map-get? equipment-performance { equipment-id: equipment-id }) err-not-found))
  )
    (asserts! (get active equipment-data) err-equipment-offline)
    (asserts! (is-eq (get current-status performance-data) "online") err-equipment-offline)
    
    (map-set production-batches
      { batch-id: batch-id }
      {
        batch-number: batch-number,
        product-type: product-type,
        equipment-id: equipment-id,
        start-time: block-height,
        end-time: none,
        planned-quantity: planned-quantity,
        actual-quantity: u0,
        status: "in-progress",
        priority: priority,
        supervisor: tx-sender
      }
    )
    
    (var-set next-production-batch-id (+ batch-id u1))
    (ok batch-id)
  )
)

;; Complete a production batch
(define-public (complete-production-batch
    (batch-id uint)
    (actual-quantity uint)
  )
  (let (
    (batch-data (unwrap! (map-get? production-batches { batch-id: batch-id }) err-not-found))
    (efficiency (calculate-efficiency-score actual-quantity (get planned-quantity batch-data)))
  )
    (asserts! (is-eq (get status batch-data) "in-progress") err-invalid-data)
    (asserts! (is-eq (get supervisor batch-data) tx-sender) err-unauthorized)
    
    (map-set production-batches
      { batch-id: batch-id }
      (merge batch-data {
        end-time: (some block-height),
        actual-quantity: actual-quantity,
        status: "completed"
      })
    )
    
    ;; Update total production output
    (var-set total-production-output (+ (var-get total-production-output) actual-quantity))
    
    ;; Update facility efficiency
    (update-facility-efficiency)
    
    (ok batch-id)
  )
)

;; Schedule equipment maintenance
(define-public (schedule-maintenance
    (equipment-id uint)
    (maintenance-type (string-ascii 50))
    (scheduled-date uint)
    (technician (string-ascii 50))
    (description (string-ascii 500))
    (estimated-cost uint)
  )
  (let (
    (maintenance-id (var-get next-maintenance-id))
    (equipment-data (unwrap! (map-get? equipment-registry { equipment-id: equipment-id }) err-not-found))
  )
    (asserts! (get active equipment-data) err-equipment-offline)
    
    (map-set maintenance-records
      { maintenance-id: maintenance-id }
      {
        equipment-id: equipment-id,
        maintenance-type: maintenance-type,
        scheduled-date: scheduled-date,
        completed-date: none,
        technician: technician,
        description: description,
        status: "scheduled",
        cost: estimated-cost,
        downtime-hours: u0,
        created-by: tx-sender
      }
    )
    
    (var-set next-maintenance-id (+ maintenance-id u1))
    (ok maintenance-id)
  )
)

;; Complete maintenance activity
(define-public (complete-maintenance
    (maintenance-id uint)
    (actual-cost uint)
    (downtime-hours uint)
  )
  (let (
    (maintenance-data (unwrap! (map-get? maintenance-records { maintenance-id: maintenance-id }) err-not-found))
  )
    (asserts! (is-eq (get status maintenance-data) "scheduled") err-invalid-data)
    
    (map-set maintenance-records
      { maintenance-id: maintenance-id }
      (merge maintenance-data {
        completed-date: (some block-height),
        status: "completed",
        cost: actual-cost,
        downtime-hours: downtime-hours
      })
    )
    
    (ok maintenance-id)
  )
)

;; Register production operator
(define-public (register-operator
    (operator-id uint)
    (name (string-ascii 50))
    (employee-id (string-ascii 20))
    (skill-level uint)
    (certifications (list 10 uint))
  )
  (begin
    (asserts! (is-owner) err-owner-only)
    
    (map-set operator-performance
      { operator-id: operator-id }
      {
        name: name,
        employee-id: employee-id,
        skill-level: skill-level,
        equipment-certifications: certifications,
        shift-hours: u0,
        efficiency-rating: u100,
        safety-score: u100,
        active: true
      }
    )
    
    (ok operator-id)
  )
)

;; read only functions

;; Get equipment information
(define-read-only (get-equipment (equipment-id uint))
  (map-get? equipment-registry { equipment-id: equipment-id })
)

;; Get equipment performance metrics
(define-read-only (get-equipment-performance (equipment-id uint))
  (map-get? equipment-performance { equipment-id: equipment-id })
)

;; Get production batch information
(define-read-only (get-production-batch (batch-id uint))
  (map-get? production-batches { batch-id: batch-id })
)

;; Get maintenance record
(define-read-only (get-maintenance-record (maintenance-id uint))
  (map-get? maintenance-records { maintenance-id: maintenance-id })
)

;; Get operator performance data
(define-read-only (get-operator-performance (operator-id uint))
  (map-get? operator-performance { operator-id: operator-id })
)

;; Get facility metrics
(define-read-only (get-facility-metrics)
  {
    total-production: (var-get total-production-output),
    efficiency-rating: (var-get facility-efficiency-rating),
    next-equipment-id: (var-get next-equipment-id),
    next-batch-id: (var-get next-production-batch-id)
  }
)

;; Get next available IDs
(define-read-only (get-next-equipment-id)
  (var-get next-equipment-id)
)

(define-read-only (get-next-batch-id)
  (var-get next-production-batch-id)
)

(define-read-only (get-next-maintenance-id)
  (var-get next-maintenance-id)
)

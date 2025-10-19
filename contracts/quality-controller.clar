;; title: quality-controller
;; version: 1.0.0
;; summary: Smart contract for tracking quality control measurements and defect rates
;; description: Manages quality standards, inspection results, and compliance monitoring for manufacturing processes

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u400))
(define-constant err-not-found (err u401))
(define-constant err-invalid-data (err u402))
(define-constant err-unauthorized (err u403))
(define-constant err-inspection-exists (err u404))
(define-constant err-standard-violation (err u405))
(define-constant err-defective-batch (err u406))
(define-constant err-compliance-failure (err u407))

;; data vars
(define-data-var next-inspection-id uint u1)
(define-data-var next-quality-standard-id uint u1)
(define-data-var next-defect-report-id uint u1)
(define-data-var total-inspections-performed uint u0)
(define-data-var overall-quality-score uint u100)

;; data maps
;; Quality standards and specifications
(define-map quality-standards
  { standard-id: uint }
  {
    name: (string-ascii 100),
    category: (string-ascii 50),
    min-threshold: uint,
    max-threshold: uint,
    unit: (string-ascii 20),
    tolerance: uint,
    compliance-level: (string-ascii 30),
    created-by: principal,
    active: bool
  }
)

;; Quality inspection records
(define-map quality-inspections
  { inspection-id: uint }
  {
    batch-id: uint,
    product-type: (string-ascii 100),
    inspector-id: uint,
    inspection-date: uint,
    measurements: (list 10 uint),
    standards-checked: (list 10 uint),
    pass-status: bool,
    overall-score: uint,
    notes: (string-ascii 500),
    certified: bool
  }
)

;; Defect tracking and analysis
(define-map defect-reports
  { defect-id: uint }
  {
    inspection-id: uint,
    defect-type: (string-ascii 50),
    severity: uint,
    description: (string-ascii 500),
    root-cause: (string-ascii 500),
    corrective-action: (string-ascii 500),
    detected-by: uint,
    detection-date: uint,
    resolved: bool,
    resolution-date: (optional uint)
  }
)

;; Inspector qualifications and performance
(define-map inspector-registry
  { inspector-id: uint }
  {
    name: (string-ascii 50),
    employee-id: (string-ascii 20),
    certifications: (list 10 (string-ascii 50)),
    skill-areas: (list 10 (string-ascii 50)),
    experience-years: uint,
    accuracy-rating: uint,
    inspections-completed: uint,
    active: bool
  }
)

;; Quality metrics and KPIs
(define-map quality-metrics
  { period-id: uint }
  {
    start-date: uint,
    end-date: uint,
    total-inspections: uint,
    passed-inspections: uint,
    defect-rate: uint,
    first-pass-yield: uint,
    customer-complaints: uint,
    cost-of-quality: uint,
    analyzed-by: principal
  }
)

;; Compliance tracking
(define-map compliance-records
  { compliance-id: uint }
  {
    regulation-name: (string-ascii 100),
    requirement: (string-ascii 500),
    compliance-status: (string-ascii 20),
    last-audit-date: uint,
    next-audit-date: uint,
    auditor: (string-ascii 50),
    findings: (string-ascii 1000),
    corrective-actions: (string-ascii 1000)
  }
)

;; Batch quality tracking
(define-map batch-quality
  { batch-id: uint }
  {
    product-line: (string-ascii 100),
    production-date: uint,
    quantity-produced: uint,
    samples-tested: uint,
    defects-found: uint,
    quality-grade: (string-ascii 1),
    release-status: (string-ascii 8),
    customer-feedback: uint,
    recall-status: bool
  }
)

;; Quality alerts and notifications
(define-map quality-alerts
  { alert-id: uint }
  {
    alert-type: (string-ascii 50),
    severity-level: uint,
    description: (string-ascii 500),
    affected-batches: (list 10 uint),
    timestamp: uint,
    acknowledged: bool,
    resolved: bool,
    assigned-to: principal
  }
)

;; Statistical Process Control (SPC) data
(define-map spc-data
  { spc-id: uint }
  {
    process-parameter: (string-ascii 50),
    measurement-values: (list 20 uint),
    control-limits-upper: uint,
    control-limits-lower: uint,
    mean-value: uint,
    standard-deviation: uint,
    in-control: bool,
    recorded-date: uint
  }
)

;; private functions
(define-private (is-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (is-authorized-inspector (inspector-id uint))
  (match (map-get? inspector-registry { inspector-id: inspector-id })
    inspector-data
    (get active inspector-data)
    false
  )
)

(define-private (calculate-quality-score (measurements (list 10 uint)) (standards (list 10 uint)))
  ;; Simplified calculation - in practice would compare against actual standards
  (let (
    (total-measurements (len measurements))
    (passed-count u8)  ;; Simplified - would calculate based on actual comparisons
  )
    (if (> total-measurements u0)
      (/ (* passed-count u100) total-measurements)
      u0
    )
  )
)

(define-private (calculate-defect-rate (defects uint) (total-inspected uint))
  (if (> total-inspected u0)
    (/ (* defects u10000) total-inspected)  ;; Rate per 10,000 units
    u0
  )
)

(define-private (update-overall-quality-score (new-score uint))
  (let (
    (current-score (var-get overall-quality-score))
    (total-inspections (var-get total-inspections-performed))
    (weighted-average (if (> total-inspections u1)
                       (/ (+ (* current-score (- total-inspections u1)) new-score) total-inspections)
                       new-score))
  )
    (var-set overall-quality-score weighted-average)
    weighted-average
  )
)

(define-private (check-compliance-violations (measurements (list 10 uint)) (standards (list 10 uint)))
  ;; Simplified check - would implement actual standard comparisons
  (let (
    (violations-found u0)  ;; Would be calculated based on actual measurements vs standards
  )
    (> violations-found u0)
  )
)

;; public functions

;; Define quality standards for products
(define-public (define-quality-standard
    (name (string-ascii 100))
    (category (string-ascii 50))
    (min-threshold uint)
    (max-threshold uint)
    (unit (string-ascii 20))
    (tolerance uint)
    (compliance-level (string-ascii 30))
  )
  (let ((standard-id (var-get next-quality-standard-id)))
    (asserts! (is-owner) err-owner-only)
    (asserts! (< min-threshold max-threshold) err-invalid-data)
    
    (map-set quality-standards
      { standard-id: standard-id }
      {
        name: name,
        category: category,
        min-threshold: min-threshold,
        max-threshold: max-threshold,
        unit: unit,
        tolerance: tolerance,
        compliance-level: compliance-level,
        created-by: tx-sender,
        active: true
      }
    )
    
    (var-set next-quality-standard-id (+ standard-id u1))
    (ok standard-id)
  )
)

;; Register quality inspector
(define-public (register-inspector
    (inspector-id uint)
    (name (string-ascii 50))
    (employee-id (string-ascii 20))
    (certifications (list 10 (string-ascii 50)))
    (skill-areas (list 10 (string-ascii 50)))
    (experience-years uint)
  )
  (begin
    (asserts! (is-owner) err-owner-only)
    
    (map-set inspector-registry
      { inspector-id: inspector-id }
      {
        name: name,
        employee-id: employee-id,
        certifications: certifications,
        skill-areas: skill-areas,
        experience-years: experience-years,
        accuracy-rating: u100,
        inspections-completed: u0,
        active: true
      }
    )
    
    (ok inspector-id)
  )
)

;; Perform quality inspection
(define-public (perform-quality-inspection
    (batch-id uint)
    (product-type (string-ascii 100))
    (inspector-id uint)
    (measurements (list 10 uint))
    (standards-checked (list 10 uint))
    (notes (string-ascii 500))
  )
  (let (
    (inspection-id (var-get next-inspection-id))
    (quality-score (calculate-quality-score measurements standards-checked))
    (pass-status (>= quality-score u80))  ;; 80% minimum passing score
    (compliance-violations (check-compliance-violations measurements standards-checked))
  )
    (asserts! (is-authorized-inspector inspector-id) err-unauthorized)
    (asserts! (not compliance-violations) err-compliance-failure)
    
    (map-set quality-inspections
      { inspection-id: inspection-id }
      {
        batch-id: batch-id,
        product-type: product-type,
        inspector-id: inspector-id,
        inspection-date: block-height,
        measurements: measurements,
        standards-checked: standards-checked,
        pass-status: pass-status,
        overall-score: quality-score,
        notes: notes,
        certified: pass-status
      }
    )
    
    ;; Update batch quality record
    (map-set batch-quality
      { batch-id: batch-id }
      {
        product-line: product-type,
        production-date: block-height,
        quantity-produced: u1000,  ;; Simplified
        samples-tested: (len measurements),
        defects-found: (if pass-status u0 u1),
        quality-grade: (if (>= quality-score u95) "A" (if (>= quality-score u85) "B" "C")),
        release-status: (if pass-status "approved" "hold"),
        customer-feedback: u5,
        recall-status: false
      }
    )
    
    ;; Update inspector performance
    (match (map-get? inspector-registry { inspector-id: inspector-id })
      inspector-data
      (map-set inspector-registry
        { inspector-id: inspector-id }
        (merge inspector-data {
          inspections-completed: (+ (get inspections-completed inspector-data) u1)
        })
      )
      false
    )
    
    ;; Update global metrics
    (var-set total-inspections-performed (+ (var-get total-inspections-performed) u1))
    (update-overall-quality-score quality-score)
    
    (var-set next-inspection-id (+ inspection-id u1))
    (ok inspection-id)
  )
)

;; Report quality defect
(define-public (report-defect
    (inspection-id uint)
    (defect-type (string-ascii 50))
    (severity uint)
    (description (string-ascii 500))
    (root-cause (string-ascii 500))
    (corrective-action (string-ascii 500))
    (detected-by uint)
  )
  (let (
    (defect-id (var-get next-defect-report-id))
    (inspection-data (unwrap! (map-get? quality-inspections { inspection-id: inspection-id }) err-not-found))
  )
    (asserts! (<= severity u5) err-invalid-data)  ;; Severity scale 1-5
    
    (map-set defect-reports
      { defect-id: defect-id }
      {
        inspection-id: inspection-id,
        defect-type: defect-type,
        severity: severity,
        description: description,
        root-cause: root-cause,
        corrective-action: corrective-action,
        detected-by: detected-by,
        detection-date: block-height,
        resolved: false,
        resolution-date: none
      }
    )
    
    ;; Update inspection record to reflect defect
    (map-set quality-inspections
      { inspection-id: inspection-id }
      (merge inspection-data {
        pass-status: false,
        certified: false
      })
    )
    
    (var-set next-defect-report-id (+ defect-id u1))
    (ok defect-id)
  )
)

;; Resolve quality defect
(define-public (resolve-defect (defect-id uint))
  (let (
    (defect-data (unwrap! (map-get? defect-reports { defect-id: defect-id }) err-not-found))
  )
    (asserts! (not (get resolved defect-data)) err-invalid-data)
    
    (map-set defect-reports
      { defect-id: defect-id }
      (merge defect-data {
        resolved: true,
        resolution-date: (some block-height)
      })
    )
    
    (ok defect-id)
  )
)

;; Generate quality metrics report
(define-public (generate-quality-metrics
    (period-id uint)
    (start-date uint)
    (end-date uint)
    (total-inspections uint)
    (passed-inspections uint)
    (customer-complaints uint)
    (cost-of-quality uint)
  )
  (let (
    (defect-rate (calculate-defect-rate (- total-inspections passed-inspections) total-inspections))
    (first-pass-yield (if (> total-inspections u0)
                       (/ (* passed-inspections u100) total-inspections)
                       u0))
  )
    (asserts! (is-owner) err-owner-only)
    (asserts! (< start-date end-date) err-invalid-data)
    
    (map-set quality-metrics
      { period-id: period-id }
      {
        start-date: start-date,
        end-date: end-date,
        total-inspections: total-inspections,
        passed-inspections: passed-inspections,
        defect-rate: defect-rate,
        first-pass-yield: first-pass-yield,
        customer-complaints: customer-complaints,
        cost-of-quality: cost-of-quality,
        analyzed-by: tx-sender
      }
    )
    
    (ok period-id)
  )
)

;; Record compliance audit
(define-public (record-compliance-audit
    (compliance-id uint)
    (regulation-name (string-ascii 100))
    (requirement (string-ascii 500))
    (compliance-status (string-ascii 20))
    (auditor (string-ascii 50))
    (findings (string-ascii 1000))
    (corrective-actions (string-ascii 1000))
    (next-audit-date uint)
  )
  (begin
    (asserts! (is-owner) err-owner-only)
    
    (map-set compliance-records
      { compliance-id: compliance-id }
      {
        regulation-name: regulation-name,
        requirement: requirement,
        compliance-status: compliance-status,
        last-audit-date: block-height,
        next-audit-date: next-audit-date,
        auditor: auditor,
        findings: findings,
        corrective-actions: corrective-actions
      }
    )
    
    (ok compliance-id)
  )
)

;; Update batch quality status
(define-public (update-batch-quality
    (batch-id uint)
    (release-status (string-ascii 8))
    (customer-feedback uint)
  )
  (let (
    (batch-data (unwrap! (map-get? batch-quality { batch-id: batch-id }) err-not-found))
  )
    (map-set batch-quality
      { batch-id: batch-id }
      (merge batch-data {
        release-status: release-status,
        customer-feedback: customer-feedback
      })
    )
    
    (ok batch-id)
  )
)

;; read only functions

;; Get quality standard
(define-read-only (get-quality-standard (standard-id uint))
  (map-get? quality-standards { standard-id: standard-id })
)

;; Get quality inspection
(define-read-only (get-quality-inspection (inspection-id uint))
  (map-get? quality-inspections { inspection-id: inspection-id })
)

;; Get defect report
(define-read-only (get-defect-report (defect-id uint))
  (map-get? defect-reports { defect-id: defect-id })
)

;; Get inspector information
(define-read-only (get-inspector (inspector-id uint))
  (map-get? inspector-registry { inspector-id: inspector-id })
)

;; Get quality metrics
(define-read-only (get-quality-metrics (period-id uint))
  (map-get? quality-metrics { period-id: period-id })
)

;; Get batch quality data
(define-read-only (get-batch-quality (batch-id uint))
  (map-get? batch-quality { batch-id: batch-id })
)

;; Get compliance record
(define-read-only (get-compliance-record (compliance-id uint))
  (map-get? compliance-records { compliance-id: compliance-id })
)

;; Get overall quality metrics
(define-read-only (get-overall-quality-metrics)
  {
    total-inspections: (var-get total-inspections-performed),
    overall-quality-score: (var-get overall-quality-score),
    next-inspection-id: (var-get next-inspection-id),
    next-standard-id: (var-get next-quality-standard-id)
  }
)

;; Get next available IDs
(define-read-only (get-next-inspection-id)
  (var-get next-inspection-id)
)

(define-read-only (get-next-standard-id)
  (var-get next-quality-standard-id)
)

(define-read-only (get-next-defect-id)
  (var-get next-defect-report-id)
)

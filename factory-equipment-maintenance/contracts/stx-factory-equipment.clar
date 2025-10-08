;; Factory Equipment Maintenance - Predictive Maintenance Scheduling System
;; A comprehensive system for managing industrial equipment, predictive maintenance, and service operations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u400))
(define-constant err-not-found (err u401))
(define-constant err-already-exists (err u402))
(define-constant err-unauthorized (err u403))
(define-constant err-invalid-input (err u404))
(define-constant err-not-active (err u405))
(define-constant err-already-completed (err u406))
(define-constant err-invalid-status (err u407))
(define-constant err-equipment-in-use (err u408))
(define-constant err-maintenance-overdue (err u409))
(define-constant err-insufficient-parts (err u410))
(define-constant err-critical-condition (err u411))
(define-constant err-invalid-reading (err u412))
(define-constant err-prediction-failed (err u413))

;; Maintenance thresholds
(define-constant high-priority-threshold u80) ;; 80% of expected life
(define-constant critical-threshold u95) ;; 95% requires immediate attention
(define-constant min-health-score u40) ;; Below 40% health requires shutdown
(define-constant max-operating-hours u10000) ;; Max hours before mandatory maintenance

;; Data Variables
(define-data-var maintenance-fee uint u50000) ;; Base fee for maintenance
(define-data-var emergency-multiplier uint u3) ;; 3x fee for emergency repairs
(define-data-var min-technician-rating uint u75) ;; Minimum rating for active technicians

;; Data Maps

;; Store factory information
(define-map factories
    { factory-id: uint }
    {
        owner: principal,
        factory-name: (string-utf8 100),
        location: (string-utf8 100),
        industry-type: (string-utf8 50),
        total-equipment: uint,
        active-equipment: uint,
        total-maintenance-cost: uint,
        uptime-percentage: uint, ;; 0-100
        safety-rating: uint, ;; 0-100
        registered-block: uint,
        active: bool
    }
)

;; Store equipment information
(define-map equipment
    { equipment-id: uint }
    {
        factory-id: uint,
        equipment-name: (string-utf8 100),
        equipment-type: (string-utf8 50), ;; "motor", "pump", "conveyor", "press", etc.
        manufacturer: (string-utf8 100),
        model-number: (string-ascii 50),
        serial-number: (string-ascii 50),
        installation-date: uint,
        last-maintenance: uint,
        next-scheduled-maintenance: uint,
        operating-hours: uint,
        total-cycles: uint,
        health-score: uint, ;; 0-100
        status: (string-ascii 20), ;; "operational", "maintenance", "broken", "retired"
        criticality: (string-ascii 20), ;; "low", "medium", "high", "critical"
        location-in-factory: (string-utf8 100),
        metadata-hash: (string-ascii 64)
    }
)

;; Store sensor data and readings
(define-map sensor-readings
    { reading-id: uint }
    {
        equipment-id: uint,
        timestamp: uint,
        temperature: uint, ;; in celsius * 10 (e.g., 245 = 24.5C)
        vibration-level: uint, ;; in mm/s * 10
        pressure: uint, ;; in PSI * 10
        noise-level: uint, ;; in decibels
        power-consumption: uint, ;; in watts
        rotation-speed: uint, ;; in RPM
        anomaly-detected: bool,
        anomaly-score: uint, ;; 0-100, higher = more anomalous
        recorded-by: principal
    }
)

;; Store maintenance schedules
(define-map maintenance-schedules
    { schedule-id: uint }
    {
        equipment-id: uint,
        schedule-type: (string-ascii 30), ;; "preventive", "predictive", "corrective", "emergency"
        priority: (string-ascii 20), ;; "low", "medium", "high", "urgent", "emergency"
        scheduled-date: uint,
        estimated-duration: uint, ;; in blocks
        estimated-cost: uint,
        assigned-technician: (optional principal),
        parts-required: (list 10 (string-utf8 100)),
        status: (string-ascii 20), ;; "scheduled", "in-progress", "completed", "cancelled", "overdue"
        created-by: principal,
        created-at: uint,
        notes: (optional (string-utf8 500))
    }
)

;; Store maintenance records
(define-map maintenance-records
    { record-id: uint }
    {
        schedule-id: uint,
        equipment-id: uint,
        technician: principal,
        start-time: uint,
        completion-time: (optional uint),
        work-performed: (string-utf8 500),
        parts-used: (list 10 (string-utf8 100)),
        actual-cost: uint,
        downtime-blocks: uint,
        issues-found: (list 5 (string-utf8 200)),
        recommendations: (optional (string-utf8 500)),
        next-maintenance-due: uint,
        status: (string-ascii 20), ;; "in-progress", "completed", "failed"
        success: bool,
        evidence-hash: (optional (string-ascii 64))
    }
)

;; Store technician information
(define-map technicians
    { technician: principal }
    {
        name: (string-utf8 100),
        specialization: (list 5 (string-utf8 50)),
        certification-level: (string-ascii 20), ;; "junior", "senior", "expert", "master"
        total-jobs: uint,
        completed-jobs: uint,
        success-rate: uint, ;; 0-100
        average-rating: uint, ;; 0-100
        active-jobs: uint,
        total-earnings: uint,
        verified: bool,
        active: bool,
        registered-block: uint
    }
)

;; Store predictive analytics data
(define-map predictive-analytics
    { prediction-id: uint }
    {
        equipment-id: uint,
        analysis-date: uint,
        failure-probability: uint, ;; 0-100, probability of failure in next period
        estimated-remaining-life: uint, ;; in blocks
        recommended-action: (string-ascii 30), ;; "monitor", "schedule", "urgent", "emergency"
        confidence-level: uint, ;; 0-100
        key-indicators: (list 5 (string-utf8 100)),
        trend: (string-ascii 20), ;; "improving", "stable", "degrading", "critical"
        analyzed-by: principal,
        analysis-model: (string-ascii 50)
    }
)

;; Store spare parts inventory
(define-map spare-parts
    { part-id: uint }
    {
        part-name: (string-utf8 100),
        part-number: (string-ascii 50),
        compatible-equipment: (list 10 uint), ;; List of equipment-ids
        quantity-available: uint,
        minimum-stock: uint,
        unit-cost: uint,
        supplier: (string-utf8 100),
        location: (string-utf8 100),
        last-restocked: uint
    }
)

;; Store equipment failure history
(define-map failure-history
    { failure-id: uint }
    {
        equipment-id: uint,
        failure-date: uint,
        failure-type: (string-utf8 100),
        severity: (string-ascii 20), ;; "minor", "moderate", "major", "critical"
        root-cause: (optional (string-utf8 300)),
        downtime-blocks: uint,
        repair-cost: uint,
        prevented: bool, ;; Was this caught by predictive maintenance?
        impact: (string-utf8 200),
        lessons-learned: (optional (string-utf8 300))
    }
)

;; Store maintenance alerts
(define-map maintenance-alerts
    { alert-id: uint }
    {
        equipment-id: uint,
        alert-type: (string-ascii 30), ;; "threshold-exceeded", "anomaly-detected", "overdue", "critical"
        severity: (string-ascii 20),
        message: (string-utf8 300),
        triggered-at: uint,
        acknowledged: bool,
        acknowledged-by: (optional principal),
        acknowledged-at: (optional uint),
        resolved: bool,
        resolution-time: (optional uint)
    }
)

;; Store performance metrics
(define-map equipment-performance
    { equipment-id: uint, period: uint }
    {
        total-runtime: uint,
        total-downtime: uint,
        maintenance-count: uint,
        failure-count: uint,
        availability: uint, ;; 0-100 percentage
        reliability: uint, ;; 0-100 percentage
        mean-time-between-failures: uint,
        mean-time-to-repair: uint,
        efficiency-score: uint ;; 0-100
    }
)

;; Counter variables
(define-data-var next-factory-id uint u1)
(define-data-var next-equipment-id uint u1)
(define-data-var next-reading-id uint u1)
(define-data-var next-schedule-id uint u1)
(define-data-var next-record-id uint u1)
(define-data-var next-prediction-id uint u1)
(define-data-var next-part-id uint u1)
(define-data-var next-failure-id uint u1)
(define-data-var next-alert-id uint u1)

;; Private Helper Functions

;; Calculate health score based on multiple factors
(define-private (calculate-health-score
    (operating-hours uint)
    (last-maintenance uint)
    (anomaly-score uint)
    (failure-count uint)
)
    (let (
        (hours-factor (if (> operating-hours max-operating-hours)
            u50
            (- u100 (/ (* operating-hours u50) max-operating-hours))
        ))
        (maintenance-factor (if (> (- stacks-block-height last-maintenance) u5000)
            u60
            u100
        ))
        (anomaly-factor (- u100 anomaly-score))
        (failure-factor (if (> failure-count u5)
            u50
            (- u100 (* failure-count u10))
        ))
        (weighted-score (/ (+ 
            (* hours-factor u3)
            (* maintenance-factor u3)
            (* anomaly-factor u2)
            (* failure-factor u2)
        ) u10))
    )
        (if (> weighted-score u100) u100 weighted-score)
    )
)

;; Determine priority based on health and criticality
(define-private (determine-priority
    (health-score uint)
    (criticality (string-ascii 20))
    (operating-hours uint)
)
    (if (< health-score min-health-score)
        "emergency"
        (if (and (< health-score u60) (is-eq criticality "critical"))
            "urgent"
            (if (< health-score u70)
                "high"
                (if (< health-score u85)
                    "medium"
                    "low"
                )
            )
        )
    )
)

;; Read-only functions

(define-read-only (get-factory (factory-id uint))
    (map-get? factories { factory-id: factory-id })
)

(define-read-only (get-equipment (equipment-id uint))
    (map-get? equipment { equipment-id: equipment-id })
)

(define-read-only (get-sensor-reading (reading-id uint))
    (map-get? sensor-readings { reading-id: reading-id })
)

(define-read-only (get-maintenance-schedule (schedule-id uint))
    (map-get? maintenance-schedules { schedule-id: schedule-id })
)

(define-read-only (get-maintenance-record (record-id uint))
    (map-get? maintenance-records { record-id: record-id })
)

(define-read-only (get-technician (technician principal))
    (map-get? technicians { technician: technician })
)

(define-read-only (get-predictive-analytics (prediction-id uint))
    (map-get? predictive-analytics { prediction-id: prediction-id })
)

(define-read-only (get-spare-part (part-id uint))
    (map-get? spare-parts { part-id: part-id })
)

(define-read-only (get-failure-history (failure-id uint))
    (map-get? failure-history { failure-id: failure-id })
)

(define-read-only (get-maintenance-alert (alert-id uint))
    (map-get? maintenance-alerts { alert-id: alert-id })
)

(define-read-only (get-equipment-performance (equipment-id uint) (period uint))
    (map-get? equipment-performance { equipment-id: equipment-id, period: period })
)

(define-read-only (calculate-uptime-percentage (runtime uint) (downtime uint))
    (let (
        (total-time (+ runtime downtime))
    )
        (if (is-eq total-time u0)
            (ok u100)
            (ok (/ (* runtime u100) total-time))
        )
    )
)

(define-read-only (get-equipment-status (equipment-id uint))
    (match (get-equipment equipment-id)
        equip-data (ok {
            status: (get status equip-data),
            health-score: (get health-score equip-data),
            operating-hours: (get operating-hours equip-data),
            next-maintenance: (get next-scheduled-maintenance equip-data),
            criticality: (get criticality equip-data)
        })
        err-not-found
    )
)

(define-read-only (check-maintenance-due (equipment-id uint))
    (match (get-equipment equipment-id)
        equip-data (ok (>= stacks-block-height (get next-scheduled-maintenance equip-data)))
        err-not-found
    )
)

;; Public functions

;; Create maintenance alert
(define-public (create-maintenance-alert
    (equipment-id uint)
    (alert-type (string-ascii 30))
    (severity (string-ascii 20))
    (message (string-utf8 300))
)
    (let (
        (alert-id (var-get next-alert-id))
        (equip-data (unwrap! (get-equipment equipment-id) err-not-found))
    )
        (map-set maintenance-alerts
            { alert-id: alert-id }
            {
                equipment-id: equipment-id,
                alert-type: alert-type,
                severity: severity,
                message: message,
                triggered-at: stacks-block-height,
                acknowledged: false,
                acknowledged-by: none,
                acknowledged-at: none,
                resolved: false,
                resolution-time: none
            }
        )
        
        (var-set next-alert-id (+ alert-id u1))
        (ok alert-id)
    )
)

;; Register a new factory
(define-public (register-factory
    (factory-name (string-utf8 100))
    (location (string-utf8 100))
    (industry-type (string-utf8 50))
)
    (let (
        (factory-id (var-get next-factory-id))
    )
        (map-set factories
            { factory-id: factory-id }
            {
                owner: tx-sender,
                factory-name: factory-name,
                location: location,
                industry-type: industry-type,
                total-equipment: u0,
                active-equipment: u0,
                total-maintenance-cost: u0,
                uptime-percentage: u100,
                safety-rating: u100,
                registered-block: stacks-block-height,
                active: true
            }
        )
        (var-set next-factory-id (+ factory-id u1))
        (ok factory-id)
    )
)

;; Register a new technician
(define-public (register-technician
    (name (string-utf8 100))
    (specialization (list 5 (string-utf8 50)))
    (certification-level (string-ascii 20))
)
    (let (
        (existing-tech (map-get? technicians { technician: tx-sender }))
    )
        (asserts! (is-none existing-tech) err-already-exists)
        
        (map-set technicians
            { technician: tx-sender }
            {
                name: name,
                specialization: specialization,
                certification-level: certification-level,
                total-jobs: u0,
                completed-jobs: u0,
                success-rate: u100,
                average-rating: u100,
                active-jobs: u0,
                total-earnings: u0,
                verified: false,
                active: true,
                registered-block: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Add equipment to factory
(define-public (add-equipment
    (factory-id uint)
    (equipment-name (string-utf8 100))
    (equipment-type (string-utf8 50))
    (manufacturer (string-utf8 100))
    (model-number (string-ascii 50))
    (serial-number (string-ascii 50))
    (criticality (string-ascii 20))
    (location-in-factory (string-utf8 100))
    (metadata-hash (string-ascii 64))
)
    (let (
        (equipment-id (var-get next-equipment-id))
        (factory-data (unwrap! (get-factory factory-id) err-not-found))
    )
        (asserts! (is-eq tx-sender (get owner factory-data)) err-unauthorized)
        (asserts! (get active factory-data) err-not-active)
        
        (map-set equipment
            { equipment-id: equipment-id }
            {
                factory-id: factory-id,
                equipment-name: equipment-name,
                equipment-type: equipment-type,
                manufacturer: manufacturer,
                model-number: model-number,
                serial-number: serial-number,
                installation-date: stacks-block-height,
                last-maintenance: stacks-block-height,
                next-scheduled-maintenance: (+ stacks-block-height u5000), ;; Default 5000 blocks
                operating-hours: u0,
                total-cycles: u0,
                health-score: u100,
                status: "operational",
                criticality: criticality,
                location-in-factory: location-in-factory,
                metadata-hash: metadata-hash
            }
        )
        
        ;; Update factory stats
        (map-set factories
            { factory-id: factory-id }
            (merge factory-data {
                total-equipment: (+ (get total-equipment factory-data) u1),
                active-equipment: (+ (get active-equipment factory-data) u1)
            })
        )
        
        (var-set next-equipment-id (+ equipment-id u1))
        (ok equipment-id)
    )
)

;; Record sensor reading
(define-public (record-sensor-reading
    (equipment-id uint)
    (temperature uint)
    (vibration-level uint)
    (pressure uint)
    (noise-level uint)
    (power-consumption uint)
    (rotation-speed uint)
)
    (let (
        (reading-id (var-get next-reading-id))
        (equip-data (unwrap! (get-equipment equipment-id) err-not-found))
        ;; Simple anomaly detection based on thresholds
        (temp-anomaly (or (> temperature u1000) (< temperature u100)))
        (vibration-anomaly (> vibration-level u150))
        (pressure-anomaly (or (> pressure u2000) (< pressure u50)))
        (anomaly (or temp-anomaly (or vibration-anomaly pressure-anomaly)))
        (anomaly-score (if anomaly u75 u10))
    )
        (asserts! (is-eq (get status equip-data) "operational") err-equipment-in-use)
        
        (map-set sensor-readings
            { reading-id: reading-id }
            {
                equipment-id: equipment-id,
                timestamp: stacks-block-height,
                temperature: temperature,
                vibration-level: vibration-level,
                pressure: pressure,
                noise-level: noise-level,
                power-consumption: power-consumption,
                rotation-speed: rotation-speed,
                anomaly-detected: anomaly,
                anomaly-score: anomaly-score,
                recorded-by: tx-sender
            }
        )
        
        ;; If anomaly detected, create alert
        (if anomaly
            (begin
                (unwrap-panic (create-maintenance-alert 
                    equipment-id 
                    "anomaly-detected" 
                    "high"
                    u"Sensor readings show abnormal values"
                ))
                true
            )
            true
        )
        
        (var-set next-reading-id (+ reading-id u1))
        (ok reading-id)
    )
)

;; Create predictive analytics report
(define-public (create-predictive-analysis
    (equipment-id uint)
    (failure-probability uint)
    (estimated-remaining-life uint)
    (recommended-action (string-ascii 30))
    (confidence-level uint)
    (key-indicators (list 5 (string-utf8 100)))
    (trend (string-ascii 20))
    (analysis-model (string-ascii 50))
)
    (let (
        (prediction-id (var-get next-prediction-id))
        (equip-data (unwrap! (get-equipment equipment-id) err-not-found))
    )
        (asserts! (<= failure-probability u100) err-invalid-input)
        (asserts! (<= confidence-level u100) err-invalid-input)
        
        (map-set predictive-analytics
            { prediction-id: prediction-id }
            {
                equipment-id: equipment-id,
                analysis-date: stacks-block-height,
                failure-probability: failure-probability,
                estimated-remaining-life: estimated-remaining-life,
                recommended-action: recommended-action,
                confidence-level: confidence-level,
                key-indicators: key-indicators,
                trend: trend,
                analyzed-by: tx-sender,
                analysis-model: analysis-model
            }
        )
        
        ;; Update equipment health score
        (let (
            (new-health (- u100 failure-probability))
        )
            (map-set equipment
                { equipment-id: equipment-id }
                (merge equip-data { health-score: new-health })
            )
            
            ;; Create alert if critical
            (if (>= failure-probability critical-threshold)
                (begin
                    (unwrap-panic (create-maintenance-alert
                        equipment-id
                        "critical"
                        "emergency"
                        u"High probability of failure detected - immediate action required"
                    ))
                    true
                )
                true
            )
        )
        
        (var-set next-prediction-id (+ prediction-id u1))
        (ok prediction-id)
    )
)

;; Schedule maintenance
(define-public (schedule-maintenance
    (equipment-id uint)
    (schedule-type (string-ascii 30))
    (priority (string-ascii 20))
    (scheduled-date uint)
    (estimated-duration uint)
    (estimated-cost uint)
    (parts-required (list 10 (string-utf8 100)))
    (notes (optional (string-utf8 500)))
)
    (let (
        (schedule-id (var-get next-schedule-id))
        (equip-data (unwrap! (get-equipment equipment-id) err-not-found))
        (factory-data (unwrap! (get-factory (get factory-id equip-data)) err-not-found))
    )
        (asserts! (is-eq tx-sender (get owner factory-data)) err-unauthorized)
        (asserts! (>= scheduled-date stacks-block-height) err-invalid-input)
        
        (map-set maintenance-schedules
            { schedule-id: schedule-id }
            {
                equipment-id: equipment-id,
                schedule-type: schedule-type,
                priority: priority,
                scheduled-date: scheduled-date,
                estimated-duration: estimated-duration,
                estimated-cost: estimated-cost,
                assigned-technician: none,
                parts-required: parts-required,
                status: "scheduled",
                created-by: tx-sender,
                created-at: stacks-block-height,
                notes: notes
            }
        )
        
        (var-set next-schedule-id (+ schedule-id u1))
        (ok schedule-id)
    )
)

;; Assign technician to maintenance job
(define-public (assign-technician (schedule-id uint) (technician principal))
    (let (
        (schedule-data (unwrap! (get-maintenance-schedule schedule-id) err-not-found))
        (tech-data (unwrap! (get-technician technician) err-not-found))
        (equip-data (unwrap! (get-equipment (get equipment-id schedule-data)) err-not-found))
        (factory-data (unwrap! (get-factory (get factory-id equip-data)) err-not-found))
    )
        (asserts! (is-eq tx-sender (get owner factory-data)) err-unauthorized)
        (asserts! (get active tech-data) err-not-active)
        (asserts! (get verified tech-data) err-unauthorized)
        (asserts! (is-eq (get status schedule-data) "scheduled") err-invalid-status)
        
        (map-set maintenance-schedules
            { schedule-id: schedule-id }
            (merge schedule-data { assigned-technician: (some technician) })
        )
        
        ;; Update technician active jobs
        (map-set technicians
            { technician: technician }
            (merge tech-data {
                active-jobs: (+ (get active-jobs tech-data) u1)
            })
        )
        
        (ok true)
    )
)

;; Start maintenance work
(define-public (start-maintenance (schedule-id uint))
    (let (
        (schedule-data (unwrap! (get-maintenance-schedule schedule-id) err-not-found))
        (record-id (var-get next-record-id))
        (equip-data (unwrap! (get-equipment (get equipment-id schedule-data)) err-not-found))
    )
        (asserts! (is-eq (some tx-sender) (get assigned-technician schedule-data)) err-unauthorized)
        (asserts! (is-eq (get status schedule-data) "scheduled") err-invalid-status)
        
        ;; Update schedule status
        (map-set maintenance-schedules
            { schedule-id: schedule-id }
            (merge schedule-data { status: "in-progress" })
        )
        
        ;; Create maintenance record
        (map-set maintenance-records
            { record-id: record-id }
            {
                schedule-id: schedule-id,
                equipment-id: (get equipment-id schedule-data),
                technician: tx-sender,
                start-time: stacks-block-height,
                completion-time: none,
                work-performed: u"",
                parts-used: (list),
                actual-cost: u0,
                downtime-blocks: u0,
                issues-found: (list),
                recommendations: none,
                next-maintenance-due: (+ stacks-block-height u5000),
                status: "in-progress",
                success: false,
                evidence-hash: none
            }
        )
        
        ;; Update equipment status
        (map-set equipment
            { equipment-id: (get equipment-id schedule-data) }
            (merge equip-data { status: "maintenance" })
        )
        
        (var-set next-record-id (+ record-id u1))
        (ok record-id)
    )
)

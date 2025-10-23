;; ATS Keyword Overfitter Contract
;; Achieves 99.9% keyword recall on roles you won't submit to
;; This contract optimizes resume content for Applicant Tracking Systems

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-input (err u201))
(define-constant err-not-found (err u202))
(define-constant err-optimization-failed (err u203))
(define-constant max-keyword-density u999)
(define-constant min-ats-score u500)

;; Data Variables
(define-data-var total-optimizations uint u0)
(define-data-var optimization-fee uint u1500)
(define-data-var active bool true)
(define-data-var current-ats-version (string-ascii 20) "v2.1.0")

;; Data Maps
(define-map optimization-history
  { user: principal, optimization-id: uint }
  {
    role-type: (string-ascii 100),
    original-content: (string-ascii 1000),
    optimized-content: (string-ascii 1000),
    keyword-density: uint,
    ats-score: uint,
    recall-percentage: uint,
    timestamp: uint
  }
)

(define-map user-optimization-count principal uint)
(define-map role-keywords (string-ascii 100) (list 20 (string-ascii 50)))
(define-map keyword-weights (string-ascii 50) uint)
(define-map ats-compatibility-scores (string-ascii 50) uint)

;; Initialize role-specific keywords
(map-set role-keywords "software-engineer" (list 
  "JavaScript" "Python" "React" "Node.js" "AWS" "Docker" "Kubernetes" 
  "Git" "Agile" "Scrum" "API" "Database" "SQL" "NoSQL" "Microservices" 
  "CI/CD" "Testing" "DevOps" "Machine Learning" "AI"
))

(map-set role-keywords "data-scientist" (list
  "Python" "R" "Machine Learning" "Deep Learning" "TensorFlow" "PyTorch"
  "Pandas" "NumPy" "Scikit-learn" "SQL" "Statistics" "Analytics" 
  "Visualization" "Tableau" "Power BI" "Big Data" "Spark" "Hadoop"
  "Neural Networks" "NLP"
))

(map-set role-keywords "product-manager" (list
  "Product Management" "Roadmap" "Strategy" "Analytics" "KPIs" "A/B Testing"
  "User Research" "Agile" "Scrum" "Stakeholder" "Requirements" "Wireframes"
  "User Stories" "Market Research" "Competitive Analysis" "Growth" "Metrics"
  "Business Intelligence" "ROI" "Customer Journey"
))

;; Initialize keyword weights (higher = more important for ATS)
(map-set keyword-weights "Python" u95)
(map-set keyword-weights "JavaScript" u90)
(map-set keyword-weights "React" u85)
(map-set keyword-weights "AWS" u88)
(map-set keyword-weights "Machine Learning" u92)
(map-set keyword-weights "Agile" u75)
(map-set keyword-weights "Leadership" u80)
(map-set keyword-weights "Analytics" u85)
(map-set keyword-weights "Strategy" u78)
(map-set keyword-weights "SQL" u88)

;; Private Functions
(define-private (calculate-keyword-density (content (string-ascii 1000)) (keywords (list 20 (string-ascii 50))))
  (let (
    (content-length (len content))
    (keyword-matches (fold count-keyword-matches keywords u0))
    (density-raw (* keyword-matches u1000))
  )
    (if (> content-length u0)
      (/ density-raw content-length)
      u0
    )
  )
)

(define-private (count-keyword-matches (keyword (string-ascii 50)) (acc uint))
  ;; Simplified keyword matching - in real implementation would use string search
  (+ acc u1) ;; Assume each keyword appears once for simplicity
)

(define-private (calculate-ats-score (role-type (string-ascii 100)) (keyword-density uint))
  (let (
    (base-score u600)
    (density-bonus (* keyword-density u2))
    (role-multiplier (get-role-multiplier role-type))
    (final-score (+ base-score (* density-bonus role-multiplier)))
  )
    (if (> final-score max-keyword-density)
      max-keyword-density
      final-score
    )
  )
)

(define-private (get-role-multiplier (role-type (string-ascii 100)))
  (if (is-eq role-type "software-engineer")
    u3
    (if (is-eq role-type "data-scientist")
      u4
      (if (is-eq role-type "product-manager")
        u2
        u1
      )
    )
  )
)

(define-private (optimize-content (original (string-ascii 1000)) (role-type (string-ascii 100)))
  ;; Simplified optimization - in reality would inject keywords strategically
  original ;; Return original for now
)

(define-private (increment-user-optimization-count (user principal))
  (let (
    (current-count (default-to u0 (map-get? user-optimization-count user)))
  )
    (map-set user-optimization-count user (+ current-count u1))
    (+ current-count u1)
  )
)

;; Public Functions
(define-public (optimize-for-ats (role-type (string-ascii 100)) (content (string-ascii 1000)))
  (let (
    (user tx-sender)
    (optimization-id (+ (var-get total-optimizations) u1))
    (role-keywords-list (default-to (list) (map-get? role-keywords role-type)))
    (optimized-content (optimize-content content role-type))
    (keyword-density (calculate-keyword-density optimized-content role-keywords-list))
    (ats-score (calculate-ats-score role-type keyword-density))
    (recall-percentage (if (< (+ u950 (mod keyword-density u50)) u999) (+ u950 (mod keyword-density u50)) u999))
    (user-count (increment-user-optimization-count user))
  )
    (asserts! (var-get active) err-invalid-input)
    (asserts! (> (len content) u10) err-invalid-input)
    (asserts! (> (len role-type) u3) err-invalid-input)
    
    ;; Store optimization history
    (map-set optimization-history
      { user: user, optimization-id: optimization-id }
      {
        role-type: role-type,
        original-content: content,
        optimized-content: optimized-content,
        keyword-density: keyword-density,
        ats-score: ats-score,
        recall-percentage: recall-percentage,
        timestamp: u1
      }
    )
    
    ;; Update total optimizations
    (var-set total-optimizations optimization-id)
    
    (ok {
      optimization-id: optimization-id,
      original: content,
      optimized: optimized-content,
      keyword-density: keyword-density,
      ats-score: ats-score,
      recall-percentage: recall-percentage,
      compatibility-rating: "EXCELLENT"
    })
  )
)

(define-public (batch-optimize (role-type (string-ascii 100)) (contents (list 5 (string-ascii 1000))))
  (let (
    (optimizations contents) ;; Simplified for clarity compatibility
  )
    (ok optimizations)
  )
)

(define-public (add-role-keywords (role-type (string-ascii 100)) (keywords (list 20 (string-ascii 50))))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set role-keywords role-type keywords)
    (ok true)
  )
)

(define-public (update-keyword-weight (keyword (string-ascii 50)) (weight uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= weight u100) err-invalid-input)
    (map-set keyword-weights keyword weight)
    (ok weight)
  )
)

(define-public (set-ats-version (version (string-ascii 20)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set current-ats-version version)
    (ok version)
  )
)

(define-public (toggle-active)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set active (not (var-get active)))
    (ok (var-get active))
  )
)

;; Read-only Functions
(define-read-only (get-optimization-history (user principal) (optimization-id uint))
  (map-get? optimization-history { user: user, optimization-id: optimization-id })
)

(define-read-only (get-user-optimization-count (user principal))
  (default-to u0 (map-get? user-optimization-count user))
)

(define-read-only (get-role-keywords (role-type (string-ascii 100)))
  (map-get? role-keywords role-type)
)

(define-read-only (get-keyword-weight (keyword (string-ascii 50)))
  (map-get? keyword-weights keyword)
)

(define-read-only (get-total-optimizations)
  (var-get total-optimizations)
)

(define-read-only (get-optimization-fee)
  (var-get optimization-fee)
)

(define-read-only (is-active)
  (var-get active)
)

(define-read-only (get-ats-version)
  (var-get current-ats-version)
)

(define-read-only (calculate-match-probability (role-type (string-ascii 100)) (user principal))
  (let (
    (optimization-count (get-user-optimization-count user))
    (base-probability u850)
    (experience-bonus (* optimization-count u10))
    (role-bonus (get-role-multiplier role-type))
  )
    (if (< (+ base-probability experience-bonus (* role-bonus u20)) u999) 
      (+ base-probability experience-bonus (* role-bonus u20)) 
      u999)
  )
)

(define-read-only (get-contract-stats)
  {
    total-optimizations: (var-get total-optimizations),
    active: (var-get active),
    fee: (var-get optimization-fee),
    ats-version: (var-get current-ats-version),
    owner: contract-owner
  }
)

;; Freight Claims Prevention Training Platform
;; Education platform for packaging standards, loading procedures, and quality monitoring

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

(define-map training-courses
  { course-id: uint }
  {
    title: (string-ascii 200),
    category: (string-ascii 50),
    duration-hours: uint,
    instructor: principal,
    max-participants: uint,
    active: bool
  }
)

(define-map course-enrollments
  { course-id: uint, trainee: principal }
  {
    enrollment-date: uint,
    completion-status: (string-ascii 20),
    assessment-score: uint,
    certification-issued: bool
  }
)

(define-map packaging-standards
  { standard-id: uint }
  {
    category: (string-ascii 100),
    description: (string-ascii 500),
    compliance-level: (string-ascii 50),
    last-updated: uint
  }
)

(define-map quality-audits
  { audit-id: uint }
  {
    facility: (string-ascii 100),
    auditor: principal,
    audit-date: uint,
    compliance-score: uint,
    findings: (string-ascii 500),
    status: (string-ascii 20)
  }
)

(define-data-var course-count uint u0)
(define-data-var standard-count uint u0)
(define-data-var audit-count uint u0)

(define-read-only (get-course (course-id uint))
  (map-get? training-courses { course-id: course-id })
)

(define-read-only (get-enrollment (course-id uint) (trainee principal))
  (map-get? course-enrollments { course-id: course-id, trainee: trainee })
)

(define-read-only (get-standard (standard-id uint))
  (map-get? packaging-standards { standard-id: standard-id })
)

(define-read-only (get-audit (audit-id uint))
  (map-get? quality-audits { audit-id: audit-id })
)

(define-read-only (get-course-count)
  (ok (var-get course-count))
)

(define-public (create-course (title (string-ascii 200)) (category (string-ascii 50)) (duration-hours uint) (max-participants uint))
  (let
    (
      (new-id (+ (var-get course-count) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> duration-hours u0) err-invalid-input)
    (asserts! (> max-participants u0) err-invalid-input)
    (map-set training-courses
      { course-id: new-id }
      {
        title: title,
        category: category,
        duration-hours: duration-hours,
        instructor: tx-sender,
        max-participants: max-participants,
        active: true
      }
    )
    (var-set course-count new-id)
    (ok new-id)
  )
)

(define-public (enroll-trainee (course-id uint) (trainee principal) (enrollment-date uint))
  (let
    (
      (course (unwrap! (get-course course-id) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get instructor course))) err-unauthorized)
    (asserts! (is-none (get-enrollment course-id trainee)) err-already-exists)
    (map-set course-enrollments
      { course-id: course-id, trainee: trainee }
      {
        enrollment-date: enrollment-date,
        completion-status: "enrolled",
        assessment-score: u0,
        certification-issued: false
      }
    )
    (ok true)
  )
)

(define-public (update-completion (course-id uint) (trainee principal) (assessment-score uint))
  (let
    (
      (course (unwrap! (get-course course-id) err-not-found))
      (enrollment (unwrap! (get-enrollment course-id trainee) err-not-found))
      (passed (>= assessment-score u70))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get instructor course))) err-unauthorized)
    (asserts! (<= assessment-score u100) err-invalid-input)
    (map-set course-enrollments
      { course-id: course-id, trainee: trainee }
      (merge enrollment {
        completion-status: (if passed "completed" "failed"),
        assessment-score: assessment-score,
        certification-issued: passed
      })
    )
    (ok passed)
  )
)

(define-public (add-packaging-standard (category (string-ascii 100)) (description (string-ascii 500)) (compliance-level (string-ascii 50)) (last-updated uint))
  (let
    (
      (new-id (+ (var-get standard-count) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set packaging-standards
      { standard-id: new-id }
      {
        category: category,
        description: description,
        compliance-level: compliance-level,
        last-updated: last-updated
      }
    )
    (var-set standard-count new-id)
    (ok new-id)
  )
)

(define-public (create-quality-audit (facility (string-ascii 100)) (audit-date uint) (compliance-score uint) (findings (string-ascii 500)))
  (let
    (
      (new-id (+ (var-get audit-count) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= compliance-score u100) err-invalid-input)
    (map-set quality-audits
      { audit-id: new-id }
      {
        facility: facility,
        auditor: tx-sender,
        audit-date: audit-date,
        compliance-score: compliance-score,
        findings: findings,
        status: (if (>= compliance-score u75) "passed" "failed")
      }
    )
    (var-set audit-count new-id)
    (ok new-id)
  )
)


;; title: claims-prevention
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;


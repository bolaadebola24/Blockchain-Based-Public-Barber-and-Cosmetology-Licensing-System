;; Beauty School Accreditation Contract
;; Monitors training programs and ensures educational standards

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-SCHOOL-NOT-FOUND (err u201))
(define-constant ERR-PROGRAM-NOT-FOUND (err u202))
(define-constant ERR-STUDENT-NOT-FOUND (err u203))
(define-constant ERR-ALREADY-ACCREDITED (err u204))
(define-constant ERR-INVALID-HOURS (err u205))

;; Program types
(define-constant PROGRAM-COSMETOLOGY u1)
(define-constant PROGRAM-BARBERING u2)
(define-constant PROGRAM-NAIL-TECHNOLOGY u3)
(define-constant PROGRAM-ESTHETICS u4)
(define-constant PROGRAM-MASSAGE-THERAPY u5)

;; Data structures
(define-map accredited-schools
  { school-id: uint }
  {
    name: (string-ascii 100),
    address: (string-ascii 200),
    accreditation-date: uint,
    expiry-date: uint,
    status: (string-ascii 20),
    programs-offered: (list 10 uint)
  }
)

(define-map training-programs
  { program-id: uint }
  {
    school-id: uint,
    program-type: uint,
    required-hours: uint,
    curriculum-approved: bool,
    instructor-count: uint,
    max-students: uint
  }
)

(define-map student-records
  { student-id: uint }
  {
    student-address: principal,
    school-id: uint,
    program-id: uint,
    enrollment-date: uint,
    completion-date: (optional uint),
    hours-completed: uint,
    status: (string-ascii 20)
  }
)

(define-data-var next-school-id uint u1)
(define-data-var next-program-id uint u1)
(define-data-var next-student-id uint u1)
(define-data-var contract-admin principal CONTRACT-OWNER)

;; Authorization functions
(define-private (is-authorized)
  (is-eq tx-sender (var-get contract-admin))
)

;; School accreditation functions
(define-public (accredit-school
  (name (string-ascii 100))
  (address (string-ascii 200))
  (duration-blocks uint)
  (programs (list 10 uint))
)
  (let (
    (school-id (var-get next-school-id))
    (current-block block-height)
    (expiry-block (+ current-block duration-blocks))
  )
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)

    (map-set accredited-schools
      { school-id: school-id }
      {
        name: name,
        address: address,
        accreditation-date: current-block,
        expiry-date: expiry-block,
        status: "active",
        programs-offered: programs
      }
    )

    (var-set next-school-id (+ school-id u1))
    (ok school-id)
  )
)

(define-public (add-training-program
  (school-id uint)
  (program-type uint)
  (required-hours uint)
  (instructor-count uint)
  (max-students uint)
)
  (let (
    (program-id (var-get next-program-id))
    (school-data (unwrap! (map-get? accredited-schools { school-id: school-id }) ERR-SCHOOL-NOT-FOUND))
  )
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= program-type u1) (<= program-type u5)) ERR-INVALID-HOURS)
    (asserts! (> required-hours u0) ERR-INVALID-HOURS)

    (map-set training-programs
      { program-id: program-id }
      {
        school-id: school-id,
        program-type: program-type,
        required-hours: required-hours,
        curriculum-approved: true,
        instructor-count: instructor-count,
        max-students: max-students
      }
    )

    (var-set next-program-id (+ program-id u1))
    (ok program-id)
  )
)

(define-public (enroll-student
  (student-address principal)
  (school-id uint)
  (program-id uint)
)
  (let (
    (student-id (var-get next-student-id))
    (current-block block-height)
    (program-data (unwrap! (map-get? training-programs { program-id: program-id }) ERR-PROGRAM-NOT-FOUND))
  )
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get school-id program-data) school-id) ERR-PROGRAM-NOT-FOUND)

    (map-set student-records
      { student-id: student-id }
      {
        student-address: student-address,
        school-id: school-id,
        program-id: program-id,
        enrollment-date: current-block,
        completion-date: none,
        hours-completed: u0,
        status: "enrolled"
      }
    )

    (var-set next-student-id (+ student-id u1))
    (ok student-id)
  )
)

(define-public (update-student-hours (student-id uint) (hours-completed uint))
  (let (
    (student-data (unwrap! (map-get? student-records { student-id: student-id }) ERR-STUDENT-NOT-FOUND))
    (program-data (unwrap! (map-get? training-programs { program-id: (get program-id student-data) }) ERR-PROGRAM-NOT-FOUND))
    (required-hours (get required-hours program-data))
  )
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)

    (let (
      (new-status (if (>= hours-completed required-hours) "completed" "enrolled"))
      (completion-date (if (>= hours-completed required-hours) (some block-height) none))
    )
      (map-set student-records
        { student-id: student-id }
        (merge student-data {
          hours-completed: hours-completed,
          status: new-status,
          completion-date: completion-date
        })
      )

      (ok true)
    )
  )
)

;; Read-only functions
(define-read-only (get-school (school-id uint))
  (map-get? accredited-schools { school-id: school-id })
)

(define-read-only (get-program (program-id uint))
  (map-get? training-programs { program-id: program-id })
)

(define-read-only (get-student-record (student-id uint))
  (map-get? student-records { student-id: student-id })
)

(define-read-only (is-school-accredited (school-id uint))
  (match (map-get? accredited-schools { school-id: school-id })
    school-data
      (and
        (is-eq (get status school-data) "active")
        (> (get expiry-date school-data) block-height)
      )
    false
  )
)

(define-read-only (get-student-progress (student-id uint))
  (match (map-get? student-records { student-id: student-id })
    student-data
      (match (map-get? training-programs { program-id: (get program-id student-data) })
        program-data
          (let (
            (completed (get hours-completed student-data))
            (required (get required-hours program-data))
          )
            (ok {
              completed: completed,
              required: required,
              percentage: (/ (* completed u100) required)
            })
          )
        ERR-PROGRAM-NOT-FOUND
      )
    ERR-STUDENT-NOT-FOUND
  )
)

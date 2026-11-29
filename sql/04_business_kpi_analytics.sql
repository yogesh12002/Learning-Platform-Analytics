SELECT
    COUNT(DISTINCT learner_id) AS TotalEnrolledLearners,
    COUNT(*) AS TotalEnrollmentRecords,
    COUNT(DISTINCT course_id) AS TotalCourses
FROM dbo.FactEnrollment;


SELECT
    COUNT(DISTINCT learner_id) AS ActiveLearners,
    COUNT(*) AS TotalLearningEvents,
    COUNT(DISTINCT course_id) AS CoursesWithActivity
FROM dbo.FactLearningEvent;


SELECT
    COUNT(*) AS TotalEnrollments,
    SUM(CASE
        WHEN enrollment_status = 'COMPLETED' THEN 1
        ELSE 0
    END) AS CompletedEnrollments,
    CAST(
        100.0 * SUM(CASE
            WHEN enrollment_status = 'COMPLETED' THEN 1
            ELSE 0
        END) / COUNT(*) AS DECIMAL(5,2)
    ) AS CompletionRate
FROM dbo.FactEnrollment;



SELECT
    c.course_id,
    c.course_name,
    c.category,
    COUNT(*) AS TotalEnrollments,
    SUM(CASE
        WHEN e.enrollment_status = 'COMPLETED' THEN 1
        ELSE 0
    END) AS CompletedEnrollments,
    SUM(CASE
        WHEN e.enrollment_status = 'ACTIVE' THEN 1
        ELSE 0
    END) AS ActiveEnrollments,
    SUM(CASE
        WHEN e.enrollment_status = 'DROPPED' THEN 1
        ELSE 0
    END) AS DroppedEnrollments,
    CAST(
        100.0 * SUM(CASE
            WHEN e.enrollment_status = 'COMPLETED' THEN 1
            ELSE 0
        END) / COUNT(*) AS DECIMAL(5,2)
    ) AS CompletionRate
FROM dbo.FactEnrollment e
INNER JOIN dbo.DimCourse c
    ON e.course_id = c.course_id
GROUP BY
    c.course_id,
    c.course_name,
    c.category
ORDER BY CompletionRate DESC;



SELECT
    event_type,
    COUNT(*) AS TotalEvents,
    COUNT(DISTINCT learner_id) AS UniqueLearners,
    COUNT(DISTINCT course_id) AS CoursesInvolved,
    CAST(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER () AS DECIMAL(5,2)
    ) AS EventPercentage
FROM dbo.FactLearningEvent
GROUP BY event_type
ORDER BY TotalEvents DESC;



WITH LearnerCourseActivity AS
(
    SELECT
        learner_id,
        course_id,
        COUNT(DISTINCT event_date) AS ActiveDays,
        MIN(event_date) AS FirstActivityDate,
        MAX(event_date) AS LastActivityDate,
        DATEDIFF(
            DAY,
            MIN(event_date),
            MAX(event_date)
        ) AS ActivityDurationDays
    FROM dbo.FactLearningEvent
    GROUP BY
        learner_id,
        course_id
)
SELECT
    COUNT(*) AS EligibleLearnerCoursePairs,
    CAST(
        AVG(CAST(ActivityDurationDays AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS AverageActivityDurationDays,
    MIN(ActivityDurationDays) AS MinimumDurationDays,
    MAX(ActivityDurationDays) AS MaximumDurationDays
FROM LearnerCourseActivity
WHERE ActiveDays >= 2;


SELECT
    enrollment_status,
    COUNT(*) AS EnrollmentCount
FROM dbo.FactEnrollment
GROUP BY enrollment_status;
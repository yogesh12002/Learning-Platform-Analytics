SELECT 'DimLearner' AS TableName, COUNT(*) AS RowCnt FROM dbo.DimLearner
UNION ALL
SELECT 'DimCourse', COUNT(*) FROM dbo.DimCourse
UNION ALL
SELECT 'FactEnrollment', COUNT(*) FROM dbo.FactEnrollment
UNION ALL
SELECT 'FactLearningEvent', COUNT(*) FROM dbo.FactLearningEvent;


SELECT
    COUNT(*) AS TotalEvents,
    COUNT(DISTINCT event_id) AS UniqueEvents,
    COUNT(DISTINCT learner_id) AS ActiveLearners,
    COUNT(DISTINCT course_id) AS ActiveCourses
FROM dbo.FactLearningEvent;


-- Events with missing learner references
SELECT COUNT(*) AS InvalidLearnerReferences
FROM dbo.FactLearningEvent f
LEFT JOIN dbo.DimLearner d
    ON f.learner_id = d.learner_id
WHERE d.learner_id IS NULL;

-- Events with missing course references
SELECT COUNT(*) AS InvalidCourseReferences
FROM dbo.FactLearningEvent f
LEFT JOIN dbo.DimCourse d
    ON f.course_id = d.course_id
WHERE d.course_id IS NULL;

-- Enrollments with missing learner or course references
SELECT COUNT(*) AS InvalidEnrollmentReferences
FROM dbo.FactEnrollment f
LEFT JOIN dbo.DimLearner l
    ON f.learner_id = l.learner_id
LEFT JOIN dbo.DimCourse c
    ON f.course_id = c.course_id
WHERE l.learner_id IS NULL
   OR c.course_id IS NULL;
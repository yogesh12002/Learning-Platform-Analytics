
-- Create analytics tables

-- 1. LEARNER DIMENSION
IF OBJECT_ID('dbo.DimLearner', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.DimLearner
    (
        learner_id VARCHAR(20) NOT NULL,
        learner_name VARCHAR(150) NOT NULL,
        experience_level VARCHAR(30) NOT NULL,

        CONSTRAINT PK_DimLearner
            PRIMARY KEY (learner_id)
    );
END;


-- 2. COURSE DIMENSION
IF OBJECT_ID('dbo.DimCourse', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.DimCourse
    (
        course_id VARCHAR(20) NOT NULL,
        course_name VARCHAR(200) NOT NULL,
        category VARCHAR(50) NOT NULL,

        CONSTRAINT PK_DimCourse
            PRIMARY KEY (course_id)
    );
END;


-- 3. ENROLLMENT FACT TABLE
IF OBJECT_ID('dbo.FactEnrollment', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.FactEnrollment
    (
        enrollment_id VARCHAR(20) NOT NULL,
        learner_id VARCHAR(20) NOT NULL,
        course_id VARCHAR(20) NOT NULL,
        enrollment_date DATE NOT NULL,
        enrollment_status VARCHAR(20) NOT NULL,

        CONSTRAINT PK_FactEnrollment
            PRIMARY KEY (enrollment_id),

        CONSTRAINT FK_FactEnrollment_Learner
            FOREIGN KEY (learner_id)
            REFERENCES dbo.DimLearner(learner_id),

        CONSTRAINT FK_FactEnrollment_Course
            FOREIGN KEY (course_id)
            REFERENCES dbo.DimCourse(course_id)
    );
END;


-- 4. LEARNING EVENT FACT TABLE
IF OBJECT_ID('dbo.FactLearningEvent', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.FactLearningEvent
    (
        event_id VARCHAR(20) NOT NULL,
        learner_id VARCHAR(20) NOT NULL,
        course_id VARCHAR(20) NOT NULL,
        event_date DATE NOT NULL,
        event_type VARCHAR(30) NOT NULL,

        CONSTRAINT PK_FactLearningEvent
            PRIMARY KEY (event_id),

        CONSTRAINT FK_FactLearningEvent_Learner
            FOREIGN KEY (learner_id)
            REFERENCES dbo.DimLearner(learner_id),

        CONSTRAINT FK_FactLearningEvent_Course
            FOREIGN KEY (course_id)
            REFERENCES dbo.DimCourse(course_id)
    );
END;

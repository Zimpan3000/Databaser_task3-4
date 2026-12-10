CREATE VIEW BasicInformation AS 
    SELECT idnr,name,login,Students.program,branch
    FROM Students
    LEFT JOIN StudentBranches ON (idnr = student );

CREATE VIEW FinishedCourses AS 
    SELECT student,course,name AS coursename,grade,credits
    FROM TAKEN
    LEFT JOIN Courses ON (course=code);

CREATE VIEW Registrations AS
    (SELECT student, course , 'registered' AS status  FROM Registered)
    UNION
    (SELECT student,course,'waiting' AS status FROM WaitingList);


CREATE VIEW PassedCourses AS
    SELECT student, course,credits
    FROM FinishedCourses
    WHERE FinishedCourses.grade IN ('3','4','5');

CREATE VIEW UnreadMandatory AS
    SELECT idnr AS student,MandatoryProgram.course
    FROM Students
    JOIN MandatoryProgram ON (Students.program = MandatoryProgram.program)
    
    UNION

    SELECT student,MandatoryBranch.course
    FROM StudentBranches
    JOIN MandatoryBranch ON (StudentBranches.program,StudentBranches.branch)=(MandatoryBranch.program,MandatoryBranch.branch)
    
    EXCEPT
    SELECT student,course
    FROM PassedCourses;
    

CREATE VIEW HelperRecommendedCourses AS
    SELECT Passedcourses.student,Passedcourses.course,credits,StudentBranches.branch,StudentBranches.program
    FROM PassedCourses
    JOIN StudentBranches ON (StudentBranches.student=Passedcourses.student);

CREATE VIEW RecommendedCourses AS
    SELECT HelperRecommendedCourses.student,RecommendedBranch.course,credits
    FROM HelperRecommendedCourses
    JOIN RecommendedBranch ON (RecommendedBranch.course,RecommendedBranch.program,RecommendedBranch.branch) =(HelperRecommendedCourses.course,HelperRecommendedCourses.program,HelperRecommendedCourses.branch);

CREATE VIEW HelperMath AS
    SELECT Taken.student,Taken.course,PassedCourses.credits
    FROM Taken
    JOIN PassedCourses ON (Taken.student,Taken.course) = (PassedCourses.student,PassedCourses.course)
    JOIN Classified ON (Taken.course =Classified.course)
    WHERE Classified.course = Taken.course AND Classified.classification= 'math';







CREATE VIEW PathToGraduation AS
    WITH totalCreditsquery AS(
    SELECT student, SUM(credits) AS totalCredits
    FROM PassedCourses
    GROUP BY student
    ),

    mandatoryLeftquery AS(
    SELECT student,COUNT(course) AS courseCount
    FROM UnreadMandatory
    GROUP BY student
    ),

    mathCreditsquery AS(
    SELECT student,SUM(credits) AS credits
    FROM HelperMath
    GROUP BY student
    ),

    Seminaryquery AS(
    SELECT Taken.student ,COUNT(PassedCourses.course) AS SeminarCount
    FROM Taken
    JOIN PassedCourses ON (Taken.student,Taken.course) = (PassedCourses.student,PassedCourses.course)
    JOIN Classified ON (Taken.course =Classified.course)
    WHERE Classified.classification ='seminar'
    GROUP BY Taken.student
    ),

    RecommendedCoursesQuery AS(
    SELECT student, SUM(credits) AS credits
    FROM RecommendedCourses
    GROUP BY student
    )


    SELECT 
        Students.idnr AS student,
        COALESCE(totalCreditsquery.totalCredits,0) AS totalCredits,
        COALESCE(mandatoryLeftquery.courseCount,0) AS mandatoryLeft,
        COALESCE(mathCreditsquery.credits,0) AS mathCredits,
        COALESCE(Seminaryquery.SeminarCount,0) AS seminarCourses,
        (
            COALESCE(mandatoryLeftquery.courseCount, 0) = 0
            AND COALESCE(RecommendedCoursesQuery.credits, 0) >= 10
            AND COALESCE(mathCreditsquery.credits, 0) >= 20
            AND COALESCE(Seminaryquery.SeminarCount, 0) >= 1
        ) AS qualified
    FROM Students
    LEFT JOIN totalCreditsquery ON(totalCreditsquery.student = Students.idnr)
    LEFT JOIN mandatoryLeftquery ON(Students.idnr = mandatoryLeftquery.student)
    LEFT JOIN mathCreditsquery ON(Students.idnr = mathCreditsquery.student)
    LEFT JOIN Seminaryquery ON(Students.idnr = Seminaryquery.student)
    LEFT JOIN RecommendedCoursesQuery ON (Students.idnr = RecommendedCoursesQuery.student );

    
    


    
    
    

    
    
   
    
CREATE VIEW warnRecMand AS
    SELECT course,branch,program
    FROM RecommendedBranch
    NATURAL JOIN MandatoryProgram;

CREATE VIEW warnOverfull AS
    SELECT code AS course
    FROM LimitedCourses
    WHERE capacity < (
    SELECT COUNT(*)
    FROM Registered
    WHERE Registered.course = LimitedCourses.code
);
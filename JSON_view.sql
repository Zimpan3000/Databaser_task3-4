CREATE OR REPLACE VIEW studentData AS
SELECT idnr, jsonb_build_object(
  'student', idnr,
  'name', name,
  'login', login,
  'program', program,
  'branch', branch,
  'seminarCourses',seminarCourses,
  'mathCredits', mathCredits,
  'totalCredits',totalCredits,
  'canGraduate',qualified,
  'finished', COALESCE ((SELECT jsonb_agg(jsonb_build_object(
                'course', coursename,
                'code', course,
                'credits', credits,
                'grade', grade))
               FROM FinishedCourses -- You'll likely need more stuff here
               WHERE student = B.idnr)
              -- jsonb_agg has the quirk that it produces null instead of [] for empty results,
              --   so we coalesce the whole function result to an empty JSON array
              , jsonb_build_array()),
  'registered',COALESCE((SELECT jsonb_agg(jsonb_build_object(
                'course', Courses.name,
                'code', course,
                'status', status))
                FROM Registrations
                JOIN Courses ON Courses.code = Registrations.course
                WHERE student = B.idnr),
                jsonb_build_array()
))
  AS jsonData
  FROM BasicInformation B
  JOIN PathToGraduation ON B.idnr = PathToGraduation.student; -- You'll probably want a join here
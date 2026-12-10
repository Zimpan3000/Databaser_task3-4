CREATE FUNCTION register_student() RETURNS trigger AS $register_student$
BEGIN
    IF EXISTS (
        (SELECT *
        FROM PassedCourses
        WHERE NEW.course = PassedCourses.course
        AND NEW.student = PassedCourses.student)
        )THEN
        RAISE EXCEPTION 'You have already passed course';
    END IF;

    IF EXISTS (
        (SELECT *
        FROM Registered
        WHERE NEW.course = Registered.course
        AND  NEW.student = Registered.student)
        ) THEN 
        RAISE EXCEPTION 'You have already registered';
    END IF;

    IF EXISTS (
        SELECT prerequesites
        FROM PrerequesitesOf
        WHERE NEW.course = PrerequesitesOf.course
        AND NOT EXISTS (
            SELECT course
            FROM PassedCourses
            WHERE NEW.student = PassedCourses.student
            AND
            PrerequesitesOf.prerequesites = course
        )
        ) THEN
        RAISE EXCEPTION 'You dont have the prerequisites';
    END IF;


    IF EXISTS (
        (SELECT *
        FROM WaitingList
        WHERE NEW.student = WaitingList.student
        AND
        NEW.course = WaitingList.course)
        )THEN
        RAISE EXCEPTION 'You are already on waitinglist';
    END IF;
    

    
    IF (
        (SELECT COUNT(*)
        FROM Registered
        WHERE NEW.course = Registered.course)
        >=
        (SELECT capacity
        FROM LimitedCourses
        WHERE NEW.course = LimitedCourses.code)
        ) THEN
        INSERT INTO WaitingList (student, course, position)
        VALUES (NEW.student, NEW.course,(SELECT COUNT(*) FROM WaitingList WHERE NEW.course = course) +1 );
        ELSE 
            INSERT INTO Registered (student, course)
            VALUES (NEW.student,NEW.course);

    END IF;

RETURN NEW;
END;
$register_student$ LANGUAGE plpgsql;



CREATE FUNCTION unregister_student() RETURNS trigger AS $unregister_student$
    BEGIN
        IF EXISTS(
            SELECT * 
            FROM Registered
            WHERE OLD.student = Registered.student
            AND OLD.course = Registered.course
        ) THEN

            DELETE FROM Registered
            WHERE student = OLD.student
            AND course = OLD.course;

            IF EXISTS (
                SELECT *
                FROM WaitingList
                WHERE position = 1
                AND course = OLD.course
            ) AND (
                (SELECT COUNT(*)
                FROM Registered
                WHERE course = OLD.course)
                <
                (SELECT capacity
                FROM LimitedCourses
                WHERE code = OLD.course)
            
            ) THEN
                INSERT INTO Registered (student, course)
                SELECT student, course
                FROM WaitingList
                WHERE position = 1
                AND course = OLD.course;

                DELETE FROM waitinglist
                WHERE position = 1 
                AND course = OLD.course;
            END IF;

        ELSIF EXISTS (
            SELECT *
            FROM WaitingList
            WHERE student = OLD.student
            AND course = OLD.course
        ) THEN

            DELETE FROM WaitingList
            WHERE student = OLD.student
            AND course = OLD.course;

        ELSE
            RAISE EXCEPTION 'Student is not registered or waiting';

        END IF;
    RETURN OLD;
END;
$unregister_student$ LANGUAGE plpgsql;
    


CREATE FUNCTION compact()
    RETURNS trigger AS $$
BEGIN
    UPDATE WaitingList SET position = position-1
        WHERE course = OLD.course AND position > OLD.position;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql; 



CREATE FUNCTION check_course_conflict() RETURNS TRIGGER AS $$
    BEGIN

        IF TG_TABLE_NAME = 'mandatoryprogram' THEN

            IF EXISTS (
                SELECT *
                FROM MandatoryBranch
                WHERE course = NEW.course
                AND program = NEW.program
            ) OR EXISTS (
                SELECT *
                FROM RecommendedBranch
                WHERE course = NEW.course
                AND program = NEW.program
            ) THEN
                RAISE EXCEPTION 'Conflicting course requirements';
            END IF;

        ELSIF TG_TABLE_NAME = 'mandatorybranch' THEN

            IF EXISTS (
                SELECT *
                FROM MandatoryProgram
                WHERE course = NEW.course
                AND program = NEW.program
            ) OR EXISTS (
                SELECT *
                FROM RecommendedBranch
                WHERE course = NEW.course
                AND program = NEW.program
                AND branch = NEW.branch
            ) THEN
                RAISE EXCEPTION 'Conflicting course requirements';
            END IF;

        ELSIF TG_TABLE_NAME = 'recommendedbranch' THEN

            IF EXISTS (
                SELECT *
                FROM MandatoryProgram
                WHERE course = NEW.course
                AND program = NEW.program
            ) OR EXISTS (
                SELECT *
                FROM MandatoryBranch
                WHERE course = NEW.course
                AND program = NEW.program
                AND branch = NEW.branch
            ) THEN
                RAISE EXCEPTION 'Conflicting course requirements';
            END IF;

        END IF;

        RETURN NEW;

END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER unregister_student
    INSTEAD OF DELETE ON Registrations
    FOR EACH ROW EXECUTE FUNCTION unregister_student();

CREATE TRIGGER register_student
    INSTEAD OF INSERT ON Registrations 
    FOR EACH ROW EXECUTE FUNCTION register_student();

CREATE TRIGGER waiting_deleted
    AFTER DELETE
    ON WaitingList
    FOR EACH ROW
    EXECUTE PROCEDURE compact();


CREATE TRIGGER check_mandatory_program
BEFORE INSERT OR UPDATE 
ON MandatoryProgram
FOR EACH ROW
EXECUTE FUNCTION check_course_conflict();


CREATE TRIGGER check_mandatory_branch
BEFORE INSERT OR UPDATE
 ON MandatoryBranch
FOR EACH ROW
EXECUTE FUNCTION check_course_conflict();


CREATE TRIGGER check_recommended_branch
BEFORE INSERT OR UPDATE 
ON RecommendedBranch
FOR EACH ROW
EXECUTE FUNCTION check_course_conflict();

CREATE TABLE Program(
name TEXT,
abbreviation CHAR(6) NOT NULL,
PRIMARY KEY (name)

);

CREATE TABLE Students(
idnr CHAR(10) ,
name TEXT NOT NULL,
login TEXT NOT NULL,
program TEXT NOT NULL,
UNIQUE(login),
UNIQUE(idnr,program),
PRIMARY KEY (idnr),
FOREIGN KEY (program) REFERENCES Program(name)

);

CREATE TABLE Branches(
name TEXT,
program TEXT,
FOREIGN KEY (program) REFERENCES Program(name),
PRIMARY KEY (name, program)

);

CREATE TABLE Department(
name TEXT,
abbreviation CHAR(6) NOT NULL,
PRIMARY KEY (name),
UNIQUE(abbreviation)
);

CREATE TABLE Courses(
    code CHAR(6),
    name TEXT NOT NULL,
    credits NUMERIC(3,1) NOT NULL,
    department TEXT NOT NULL,
    CHECK (credits >= 0),
    PRIMARY KEY (code),
    FOREIGN KEY (department) REFERENCES Department(name)
);

CREATE TABLE LimitedCourses(
    code CHAR(6),
    capacity INT NOT NULL,
    CHECK (capacity >= 0),
    PRIMARY KEY (code),
    FOREIGN KEY (code) REFERENCES Courses(code)
    
);

CREATE TABLE StudentBranches(
    student CHAR(10),
    branch TEXT NOT NULL,
    program TEXT NOT NULL,
    PRIMARY KEY (student),
    FOREIGN KEY (student,program) REFERENCES Students(idnr,program),
    FOREIGN KEY (branch,program) REFERENCES Branches(name,program)
);



CREATE TABLE Classifications (
    name TEXT PRIMARY KEY
);

CREATE TABLE Classified (
    course CHAR(6),
    classification TEXT,

    PRIMARY KEY (course, classification),

    FOREIGN KEY (course) REFERENCES Courses(code),
    FOREIGN KEY (classification) REFERENCES Classifications(name)
);


CREATE TABLE MandatoryProgram(
    course CHAR(6),
    program TEXT,
    PRIMARY KEY (course,program),
    FOREIGN KEY (course) REFERENCES Courses(code),
    FOREIGN KEY (program) REFERENCES Program(name)
    
);

CREATE TABLE MandatoryBranch(
    course CHAR(6),
    branch TEXT,
    program TEXT,
    PRIMARY KEY (course,branch,program),
    FOREIGN KEY (course) REFERENCES Courses(code),
    FOREIGN KEY (branch, program) REFERENCES Branches(name,program)
);

CREATE TABLE RecommendedBranch(
    course CHAR(6),
    branch TEXT,
    program TEXT,
    PRIMARY KEY (course,branch,program),
    FOREIGN KEY (course) REFERENCES Courses(code),
    FOREIGN KEY (branch, program) REFERENCES Branches(name,program)
);

CREATE TABLE Registered(
    student CHAR(10),
    course CHAR(6),
    PRIMARY KEY (student,course),
    FOREIGN KEY (student) REFERENCES Students(idnr),
    FOREIGN KEY (course) REFERENCES Courses(code)

);

CREATE TABLE Taken(
    student CHAR(10),
    course CHAR(6),
    grade CHAR(1) NOT NULL,
    CHECK (grade IN ('U','3','4','5')),
    PRIMARY KEY (student,course),
    FOREIGN KEY (student) REFERENCES Students(idnr),
    FOREIGN KEY (course) REFERENCES Courses(code)
);


CREATE TABLE WaitingList(
    student CHAR(10),
    course CHAR(6),
    position INT NOT NULL,
    CHECK (position >0),
    PRIMARY KEY (student,course),
    FOREIGN KEY (student) REFERENCES Students(idnr),
    FOREIGN KEY (course) REFERENCES LimitedCourses(code),
    UNIQUE(course,position)
);

CREATE TABLE PrerequesitesOf(
    course CHAR(6),
    prerequesites CHAR(6),
    PRIMARY KEY(course,prerequesites),
    FOREIGN KEY (course) REFERENCES Courses(code),
    FOREIGN KEY (prerequesites) REFERENCES Courses(code)
    
);

CREATE TABLE Hosts(
    program TEXT,
    department TEXT,
    PRIMARY KEY (program,department),
    FOREIGN KEY (program) REFERENCES Program(name),
    FOREIGN KEY (department) REFERENCES Department(name)
);




CREATE DATABASE AcademyDBS
USE AcademyDBS


CREATE TABLE Faculties(
    Id INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
    Name NVARCHAR(100) NOT NULL UNIQUE,

    CONSTRAINT FacultyNameCheck CHECK(LEN(Name) > 0)
);

CREATE TABLE Departments(
    Id INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
    Financing MONEY NOT NULL DEFAULT 0,
    Name NVARCHAR(100) NOT NULL UNIQUE,
    FacultyId INT NOT NULL,

    CONSTRAINT DepartmentFinancingCheck CHECK(Financing >= 0),
    CONSTRAINT DepartmentNameCheck CHECK(LEN(Name) > 0),
    CONSTRAINT FK_DepartmentFacultyId
    FOREIGN KEY (FacultyId)
    REFERENCES Faculties(Id)
);

CREATE TABLE Groups(
    Id INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
    Name NVARCHAR(10) NOT NULL UNIQUE,
    Year INT NOT NULL,
    DepartmentId INT NOT NULL,


    CONSTRAINT GroupNameCheck CHECK (LEN(Name) > 0),
    CONSTRAINT GroupYearCheck CHECK(Year BETWEEN 1 AND 5),
    CONSTRAINT FK_GroupDepartmentId
    FOREIGN KEY (DepartmentId)
    REFERENCES Departments(Id)
);

CREATE TABLE Subjects(
    Id INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
    Name NVARCHAR(100) NOT NULL UNIQUE,

    CONSTRAINT SubjectNameCheck CHECK(LEN(Name) > 0)
);

CREATE TABLE Teachers(
    Id INT IDENTITY (1,1) PRIMARY KEY NOT NULL,
    Name NVARCHAR(MAX) NOT NULL,
     --ну коли вже такі змінні перестануть бути MAXXX
    Salary MONEY NOT NULL,
    Surname NVARCHAR(MAX) NOT NULL,


    CONSTRAINT TeacherNameCheck CHECK (LEN(Name) > 0),
    CONSTRAINT TeacherSalaryCheck CHECK (Salary > 0),
    CONSTRAINT TeacherSurnameCheck CHECK(LEN(Surname) > 0)
);

CREATE TABLE Lectures(
     Id INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
     DayOfWeek INT NOT NULL,
     LectureRoom NVARCHAR(MAX) NOT NULL,
     SubjectId INT NOT NULL,
     TeacherId INT NOT NULL,

    CONSTRAINT LectureRoomCheck CHECK(LEN(LectureRoom) > 0),
    CONSTRAINT LectureDayOfWeekCheck CHECK(DayOfWeek BETWEEN 1 AND 7),

    CONSTRAINT FK_LectureSubjectId
    FOREIGN KEY (SubjectId)
    REFERENCES Subjects(Id),

    CONSTRAINT FK_LectureTeacherId
    FOREIGN KEY (TeacherId)
    REFERENCES Teachers(Id)
);

CREATE TABLE Students(
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(MAX) NOT NULL,
    Surname NVARCHAR(MAX) NOT NULL,

    CONSTRAINT StudentNameCheck CHECK(LEN(Name) > 0),
    CONSTRAINT StudentSurnameCheck CHECK(LEN(Surname) > 0)
);

CREATE TABLE GroupStudents(
    StudentId INT NOT NULL,
    GroupId INT NOT NULL,

    PRIMARY KEY (StudentId, GroupId),

    CONSTRAINT FK_GroupStudents_Student
    FOREIGN KEY (StudentId)
    REFERENCES Students(Id),

    CONSTRAINT FK_GroupStudents_Group
    FOREIGN KEY (GroupId)
    REFERENCES Groups(Id)
);

CREATE TABLE GroupsLectures(
    LectureId INT NOT NULL,
    GroupId INT NOT NULL,

    PRIMARY KEY (LectureId,GroupId),
    --не розумію чомув завданні просить звичайний
    -- id якщо тут треба складений ключ

    CONSTRAINT FK_GroupsLectures_LectureId
    FOREIGN KEY (LectureId)
    REFERENCES Lectures(Id),

    CONSTRAINT FK_GroupsLectures_GroupId
    FOREIGN KEY (GroupId)
    REFERENCES Groups(Id),
);


SELECT COUNT(DISTINCT T.Id)
FROM Teachers AS T
INNER JOIN Lectures AS L ON L.TeacherId = T.Id
INNER JOIN GroupsLectures AS GL ON GL.LectureId = L.Id
INNER JOIN Groups AS G ON G.Id = GL.GroupId
INNER JOIN Departments AS D ON G.DepartmentId = D.Id
WHERE D.Name = 'Software Development';

SELECT COUNT(DISTINCT L.Id)
FROM Teachers AS T
INNER JOIN Lectures AS L ON L.TeacherId = T.Id
WHERE T.Name = 'Dave McQueen';

SELECT COUNT(DISTINCT L.Id)
FROM Lectures AS L
WHERE L.LectureRoom = 'D201';

SELECT L.LectureRoom,COUNT(DISTINCT L.Id)
FROM Lectures AS L
GROUP BY L.LectureRoom;

SELECT COUNT(DISTINCT S.Id)
FROM Students AS S
INNER JOIN GroupStudents AS GS ON GS.StudentId = S.Id
INNER JOIN GroupsLectures AS GL ON GL.GroupId = GS.GroupId
INNER JOIN Lectures AS L ON L.Id = GL.LectureId
INNER JOIN Teachers AS T ON T.Id = L.TeacherId
WHERE T.Name = 'Jack Underhill';


SELECT AVG(Salary) AS AvgSalary
FROM Teachers
WHERE Id IN (
    SELECT DISTINCT L.TeacherId
    FROM Lectures AS L
    INNER JOIN GroupsLectures AS GL ON GL.LectureId = L.Id
    INNER JOIN Groups AS G ON G.Id = GL.GroupId
    INNER JOIN Departments AS D ON D.Id = G.DepartmentId
    INNER JOIN Faculties AS F ON F.Id = D.FacultyId
    WHERE F.Name = 'Computer Science'
);

SELECT MIN(StudentCount) AS MinStudents,
       MAX(StudentCount) AS MaxStudents
FROM (
    SELECT GroupId, COUNT(*) AS StudentCount
    FROM GroupStudents
    GROUP BY GroupId
) AS GroupCounts;

SELECT AVG(D.Financing)
FROM Departments AS D;

SELECT T.Name + ' ' + T.Surname AS FullName,
       COUNT(DISTINCT S.Id) AS SubjectCount
FROM Teachers AS T
INNER JOIN Lectures AS L ON L.TeacherId = T.Id
INNER JOIN Subjects AS S ON L.SubjectId = S.Id
GROUP BY T.Name + ' ' + T.Surname;

SELECT L.DayOfWeek, COUNT(*) AS LectureCount
FROM Lectures AS L
GROUP BY L.DayOfWeek
ORDER BY L.DayOfWeek;


SELECT L.LectureRoom,COUNT(DISTINCT D.Id) AS DepartmentCount
FROM Lectures AS L
INNER JOIN GroupsLectures AS GL ON GL.LectureId = L.Id
INNER JOIN Groups AS G ON G.Id = GL.GroupId
INNER JOIN Departments AS D ON D.Id = G.DepartmentId
GROUP BY L.LectureRoom
ORDER BY L.LectureRoom;

SELECT F.Name,COUNT(DISTINCT S.Id) AS CountSubjects
FROM Faculties AS F
INNER JOIN Departments AS D on F.Id = D.FacultyId
INNER JOIN Groups AS G ON G.DepartmentId = D.Id
INNER JOIN GroupsLectures AS GL ON GL.GroupId = G.Id
INNER JOIN Lectures AS L ON L.Id = GL.LectureId
INNER JOIN Subjects AS S ON S.Id = L.SubjectId
GROUP BY F.Name
ORDER BY F.Name;

SELECT T.Name + ' ' + T.Surname AS TeacherFullName,
       L.LectureRoom,
       COUNT(*) AS LectureCount
FROM Lectures AS L
INNER JOIN Teachers AS T ON L.TeacherId = T.Id
GROUP BY T.Name + ' ' + T.Surname, L.LectureRoom
ORDER BY TeacherFullName, L.LectureRoom;



INSERT INTO Faculties (Name)
VALUES
('Computer Science'),
('Mathematics'),
('Physics');

INSERT INTO Departments (Financing, Name, FacultyId)
VALUES
(50000, 'Software Engineering', 1),
(40000, 'Applied Mathematics', 2),
(60000, 'Quantum Physics', 3);

INSERT INTO Groups (Name, Year, DepartmentId)
VALUES
('CS-101', 1, 1),
('CS-201', 2, 1),
('MATH-101', 1, 2),
('PHY-101', 1, 3);

INSERT INTO Subjects (Name)
VALUES
('Databases'),
('Algorithms'),
('Linear Algebra'),
('Quantum Mechanics');

INSERT INTO Teachers (Name, Surname, Salary)
VALUES
('Ivan', 'Petrenko', 20000),
('Olena', 'Shevchenko', 25000),
('Andrii', 'Koval', 22000);

INSERT INTO Lectures (DayOfWeek, LectureRoom, SubjectId, TeacherId)
VALUES
(1, 'A-101', 1, 1),
(3, 'B-202', 2, 2),
(5, 'C-303', 3, 2),
(2, 'D-404', 4, 3);

INSERT INTO GroupsLectures (LectureId, GroupId)
VALUES
(1,1),
(2,1),
(3,3),
(4,4);

INSERT INTO Students (Name, Surname)
VALUES
('Alice', 'Smith'),
('Bob', 'Johnson'),
('Charlie', 'Williams'),
('Diana', 'Brown'),
('Ethan', 'Jones'),
('Fiona', 'Garcia'),
('George', 'Miller'),
('Hannah', 'Davis');

INSERT INTO GroupStudents (StudentId, GroupId)
VALUES

(1,1),
(2,1),
(3,1),


(4,2),
(5,2),


(6,3),
(7,3),


(8,4);
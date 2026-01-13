
DROP DATABASE IF EXISTS QLSinhVien;
CREATE DATABASE QLSinhVien;
USE QLSinhVien;

CREATE TABLE Department (
    DeptID CHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50)
);

CREATE TABLE Student (
    StudentID CHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID CHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Course (
    CourseID CHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

CREATE TABLE Enrollment (
    StudentID CHAR(6),
    CourseID CHAR(6),
    Score FLOAT,
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

INSERT INTO Department VALUES
('D001','Information Technology'),
('D002','Business');

INSERT INTO Student VALUES
('S00001','Nguyen Van A','Male','2003-01-01','D001'),
('S00002','Tran Thi B','Female','2003-02-02','D001'),
('S00003','Le Van C','Male','2003-03-03','D002');

INSERT INTO Course VALUES
('C00001','Database Systems',3),
('C00002','Programming',4);

INSERT INTO Enrollment VALUES
('S00001','C00001',8.5),
('S00002','C00001',9.5),
('S00003','C00001',7.0),
('S00001','C00002',8.0);

CREATE VIEW View_StudentBasic AS
SELECT s.StudentID, s.FullName, d.DeptName
FROM Student s
JOIN Department d ON s.DeptID = d.DeptID;

SELECT * FROM View_StudentBasic;

CREATE INDEX idx_student_fullname ON Student(FullName);

DELIMITER $$

CREATE PROCEDURE GetStudentsIT()
BEGIN
    SELECT s.StudentID, s.FullName, d.DeptName
    FROM Student s
    JOIN Department d ON s.DeptID = d.DeptID
    WHERE d.DeptName = 'Information Technology';
END$$

DELIMITER ;

CALL GetStudentsIT();

CREATE VIEW View_StudentCountByDept AS
SELECT d.DeptName, COUNT(s.StudentID) AS TotalStudents
FROM Department d
LEFT JOIN Student s ON d.DeptID = s.DeptID
GROUP BY d.DeptName;

SELECT *
FROM View_StudentCountByDept
ORDER BY TotalStudents DESC
LIMIT 1;

DELIMITER $$

CREATE PROCEDURE GetTopScoreStudent(IN p_CourseID CHAR(6))
BEGIN
    SELECT s.StudentID, s.FullName, e.Score
    FROM Enrollment e
    JOIN Student s ON e.StudentID = s.StudentID
    WHERE e.CourseID = p_CourseID
      AND e.Score = (
          SELECT MAX(Score)
          FROM Enrollment
          WHERE CourseID = p_CourseID
      );
END$$

DELIMITER ;

CALL GetTopScoreStudent('C00001');

CREATE VIEW View_IT_Enrollment_DB AS
SELECT e.StudentID, e.CourseID, e.Score
FROM Enrollment e
JOIN Student s ON e.StudentID = s.StudentID
JOIN Department d ON s.DeptID = d.DeptID
WHERE d.DeptName = 'Information Technology'
  AND e.CourseID = 'C00001'
WITH CHECK OPTION;

DELIMITER $$

CREATE PROCEDURE UpdateScore_IT_DB(
    IN p_StudentID CHAR(6),
    INOUT p_NewScore FLOAT
)
BEGIN
    IF p_NewScore > 10 THEN
        SET p_NewScore = 10;
    END IF;

    UPDATE View_IT_Enrollment_DB
    SET Score = p_NewScore
    WHERE StudentID = p_StudentID;
END$$

DELIMITER ;

SET @score = 11;
CALL UpdateScore_IT_DB('S00001', @score);
SELECT @score AS UpdatedScore;
SELECT * FROM View_IT_Enrollment_DB;

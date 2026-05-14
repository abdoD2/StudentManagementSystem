CREATE DATABASE StudentManagementSystem;
GO

USE StudentManagementSystem;
GO

CREATE TABLE Students (
    student_id INT PRIMARY KEY IDENTITY(1,1),
    names VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    department VARCHAR(100) NOT NULL,
    year INT NOT NULL CHECK (year BETWEEN 1 AND 5)
);

CREATE TABLE Courses (
    course_id INT PRIMARY KEY IDENTITY(1,1),
    title VARCHAR(100) NOT NULL,
    code VARCHAR(8) NOT NULL UNIQUE,
    credits INT NOT NULL CHECK (credits > 0),
    department VARCHAR(100) NOT NULL
);

CREATE TABLE Users (
    user_id INT PRIMARY KEY IDENTITY(1,1),
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('admin', 'staff', 'student')),
    student_id INT UNIQUE REFERENCES Students(student_id)
);

CREATE TABLE Enrollments (
    enrollment_id INT PRIMARY KEY IDENTITY(1,1),
    student_id INT NOT NULL REFERENCES Students(student_id),
    course_id INT NOT NULL REFERENCES Courses(course_id),
    semester VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('active', 'dropped', 'completed')),
    UNIQUE (student_id, course_id, semester)
);

CREATE TABLE Grades (
    grade_id INT PRIMARY KEY IDENTITY(1,1),
    enrollment_id INT NOT NULL REFERENCES Enrollments(enrollment_id),
    marks FLOAT NOT NULL CHECK (marks BETWEEN 0 AND 100),
    grade VARCHAR(2) NOT NULL,
    date_recorded DATE NOT NULL DEFAULT GETDATE()
);

CREATE TABLE Attendance (
    attendance_id INT PRIMARY KEY IDENTITY(1,1),
    enrollment_id INT NOT NULL REFERENCES Enrollments(enrollment_id),
    date DATE NOT NULL,
    status VARCHAR(10) NOT NULL CHECK (status IN ('present', 'absent', 'late')),
    UNIQUE (enrollment_id, date)
);
GO

INSERT INTO Students (names, email, phone, department, year) VALUES
('Abdulrahman Mohammed', 'abdulrahman@uni.edu', '01012345678', 'Computer Science', 2),
('Youssef Malak', 'youssef@uni.edu', '01123456789', 'Computer Science', 2),
('Mohammed Salah', 'msalah@uni.edu', '01234567890', 'Computer Science', 2),
('Shady Kerolos', 'shady@uni.edu', '01098765432', 'Computer Science', 2);

INSERT INTO Courses (title, code, credits, department) VALUES
('Database Systems', 'CS301', 3, 'Computer Science'),
('Data Structures', 'CS201', 3, 'Computer Science'),
('Operating Systems', 'CS302', 3, 'Computer Science'),
('Software Engineering', 'CS401', 3, 'Computer Science');

INSERT INTO Users (username, password_hash, role, student_id) VALUES
('admin', 'hashed_admin_pass', 'admin', NULL),
('staff01', 'hashed_staff_pass', 'staff', NULL),
('abdulrahman', 'hashed_pass_1', 'student', 1),
('youssef', 'hashed_pass_2', 'student', 2),
('msalah', 'hashed_pass_3', 'student', 3),
('shady', 'hashed_pass_4', 'student', 4);

INSERT INTO Enrollments (student_id, course_id, semester, status) VALUES
(1, 1, 'Spring 2026', 'active'),
(1, 2, 'Spring 2026', 'active'),
(2, 1, 'Spring 2026', 'active'),
(2, 3, 'Spring 2026', 'active'),
(3, 1, 'Spring 2026', 'active'),
(3, 4, 'Spring 2026', 'active'),
(4, 2, 'Spring 2026', 'active'),
(4, 3, 'Spring 2026', 'active');

INSERT INTO Grades (enrollment_id, marks, grade, date_recorded) VALUES
(1, 88.5, 'A', '2026-04-20'),
(2, 75.0, 'B', '2026-04-20'),
(3, 92.0, 'A+', '2026-04-20'),
(4, 60.0, 'C', '2026-04-20'),
(5, 55.0, 'D', '2026-04-20'),
(6, 78.0, 'B', '2026-04-20'),
(7, 83.0, 'A', '2026-04-20'),
(8, 49.0, 'F', '2026-04-20');

INSERT INTO Attendance (enrollment_id, date, status) VALUES
(1, '2026-04-01', 'present'),
(1, '2026-04-08', 'absent'),
(1, '2026-04-15', 'present'),
(2, '2026-04-01', 'present'),
(2, '2026-04-08', 'present'),
(3, '2026-04-01', 'late'),
(3, '2026-04-08', 'present'),
(4, '2026-04-01', 'present'),
(4, '2026-04-08', 'absent');
GO

SELECT * FROM Students;

SELECT * FROM Courses;

SELECT s.names AS student_name, c.title AS course_title, e.semester, e.status
FROM Enrollments e
JOIN Students s ON e.student_id = s.student_id
JOIN Courses c ON e.course_id = c.course_id;

SELECT s.names AS student_name, c.title AS course_title, g.marks, g.grade
FROM Grades g
JOIN Enrollments e ON g.enrollment_id = e.enrollment_id
JOIN Students s ON e.student_id = s.student_id
JOIN Courses c ON e.course_id = c.course_id
ORDER BY s.names;

SELECT s.names AS student_name, c.title AS course_title, a.date, a.status
FROM Attendance a
JOIN Enrollments e ON a.enrollment_id = e.enrollment_id
JOIN Students s ON e.student_id = s.student_id
JOIN Courses c ON e.course_id = c.course_id
WHERE s.student_id = 1;

SELECT s.names AS student_name, COUNT(*) AS total_absences
FROM Attendance a
JOIN Enrollments e ON a.enrollment_id = e.enrollment_id
JOIN Students s ON e.student_id = s.student_id
WHERE a.status = 'absent'
GROUP BY s.names
ORDER BY total_absences DESC;

SELECT c.title AS course_title, AVG(g.marks) AS average_marks
FROM Grades g
JOIN Enrollments e ON g.enrollment_id = e.enrollment_id
JOIN Courses c ON e.course_id = c.course_id
GROUP BY c.title
ORDER BY average_marks DESC;

SELECT s.names AS student_name, c.title AS course_title, g.marks, g.grade
FROM Grades g
JOIN Enrollments e ON g.enrollment_id = e.enrollment_id
JOIN Students s ON e.student_id = s.student_id
JOIN Courses c ON e.course_id = c.course_id
WHERE g.marks < 50;

SELECT * FROM Students
WHERE names LIKE '%Mohammed%';

SELECT s.names, s.department, e.semester, e.status
FROM Enrollments e
JOIN Students s ON e.student_id = s.student_id
JOIN Courses c ON e.course_id = c.course_id
WHERE c.title = 'Database Systems';

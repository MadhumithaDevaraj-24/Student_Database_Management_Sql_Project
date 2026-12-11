-- STUDENT DATABASE MANAGEMENT SYSTEM
-- SQL practical project for learning and demonstration
-- Database: MySQL 8.0+
-- IMPORTANT: Run this script in your own MySQL environment and review the
-- queries before sharing it as evidence of your practical work.

CREATE DATABASE IF NOT EXISTS student_management;
USE student_management;

-- 1. Create tables
DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS students;

CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    city VARCHAR(50),
    date_of_birth DATE
);

CREATE TABLE courses (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100) NOT NULL,
    instructor VARCHAR(100),
    course_fee DECIMAL(10,2) NOT NULL
);

CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    enrollment_date DATE NOT NULL,
    marks DECIMAL(5,2),
    status VARCHAR(20) DEFAULT 'Active',
    CONSTRAINT fk_enrollment_student
        FOREIGN KEY (student_id) REFERENCES students(student_id),
    CONSTRAINT fk_enrollment_course
        FOREIGN KEY (course_id) REFERENCES courses(course_id),
    CONSTRAINT chk_marks CHECK (marks IS NULL OR (marks BETWEEN 0 AND 100))
);

-- 2. Insert sample student records
INSERT INTO students (first_name, last_name, email, city, date_of_birth) VALUES
('Ananya', 'Ravi', 'ananya.ravi@example.com', 'Chennai', '2004-05-12'),
('Kavin', 'Raj', 'kavin.raj@example.com', 'Bengaluru', '2003-11-20'),
('Meera', 'Suresh', 'meera.suresh@example.com', 'Chennai', '2004-02-08'),
('Arjun', 'Kumar', 'arjun.kumar@example.com', 'Coimbatore', '2003-08-15'),
('Divya', 'Mohan', 'divya.mohan@example.com', 'Madurai', '2004-01-25');

-- 3. Insert sample course records
INSERT INTO courses (course_name, instructor, course_fee) VALUES
('Java Programming', 'Mr. Kumar', 2500.00),
('Database Management', 'Ms. Priya', 2200.00),
('Web Development', 'Mr. Arun', 3000.00),
('Python Programming', 'Ms. Nisha', 2700.00);

-- 4. Insert enrollment records
INSERT INTO enrollments
(student_id, course_id, enrollment_date, marks, status) VALUES
(1, 1, '2026-01-10', 88.50, 'Completed'),
(1, 2, '2026-01-12', 91.00, 'Completed'),
(2, 1, '2026-01-11', 76.00, 'Completed'),
(2, 3, '2026-02-01', 82.00, 'Completed'),
(3, 2, '2026-01-15', 95.00, 'Completed'),
(4, 4, '2026-02-05', 69.50, 'Completed'),
(5, 3, '2026-02-10', NULL, 'Active');

-- 5. Basic SELECT queries
-- Display all students
SELECT * FROM students;

-- Display students from Chennai
SELECT student_id, first_name, last_name, city
FROM students
WHERE city = 'Chennai';

-- Display students in alphabetical order
SELECT student_id, first_name, last_name
FROM students
ORDER BY first_name ASC;

-- 6. UPDATE and DELETE examples
-- Example update: change a student's city
UPDATE students
SET city = 'Tiruchirappalli'
WHERE student_id = 4;

-- Example delete is shown safely as a commented query.
-- Uncomment only if you intend to remove this sample enrollment:
-- DELETE FROM enrollments WHERE enrollment_id = 7;

-- 7. Aggregate functions
-- Count the total number of students
SELECT COUNT(*) AS total_students
FROM students;

-- Find the average, highest and lowest course marks
SELECT
    AVG(marks) AS average_marks,
    MAX(marks) AS highest_marks,
    MIN(marks) AS lowest_marks
FROM enrollments
WHERE marks IS NOT NULL;

-- Count students in each city
SELECT city, COUNT(*) AS student_count
FROM students
GROUP BY city
ORDER BY student_count DESC;

-- 8. INNER JOIN
-- Show students with their enrolled courses and marks
SELECT
    s.student_id,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    c.course_name,
    e.marks,
    e.status
FROM enrollments e
INNER JOIN students s ON e.student_id = s.student_id
INNER JOIN courses c ON e.course_id = c.course_id
ORDER BY student_name, c.course_name;

-- 9. LEFT JOIN
-- List every student, including students who have no enrollment
SELECT
    s.student_id,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    c.course_name
FROM students s
LEFT JOIN enrollments e ON s.student_id = e.student_id
LEFT JOIN courses c ON e.course_id = c.course_id
ORDER BY s.student_id;

-- 10. GROUP BY and HAVING
-- Show courses with at least two enrollments
SELECT
    c.course_name,
    COUNT(e.enrollment_id) AS total_enrollments
FROM courses c
LEFT JOIN enrollments e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name
HAVING COUNT(e.enrollment_id) >= 2;

-- 11. Subquery
-- Find students whose marks are above the overall average
SELECT DISTINCT
    s.student_id,
    s.first_name,
    s.last_name
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
WHERE e.marks > (
    SELECT AVG(marks)
    FROM enrollments
    WHERE marks IS NOT NULL
);

-- 12. CASE expression
-- Assign a grade to each completed enrollment
SELECT
    s.first_name,
    c.course_name,
    e.marks,
    CASE
        WHEN e.marks >= 90 THEN 'A'
        WHEN e.marks >= 80 THEN 'B'
        WHEN e.marks >= 70 THEN 'C'
        WHEN e.marks >= 60 THEN 'D'
        WHEN e.marks IS NULL THEN 'Not graded'
        ELSE 'Needs improvement'
    END AS grade
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id
ORDER BY s.first_name;

-- 13. Create a reusable view
CREATE OR REPLACE VIEW student_course_summary AS
SELECT
    s.student_id,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    COUNT(e.enrollment_id) AS courses_enrolled,
    ROUND(AVG(e.marks), 2) AS average_marks
FROM students s
LEFT JOIN enrollments e ON s.student_id = e.student_id
GROUP BY s.student_id, s.first_name, s.last_name;

-- View the summary
SELECT * FROM student_course_summary
ORDER BY student_name;

-- END OF PROJECT
